// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Document notes (migration 0023, docs/design/document-notes-design.md): the
 * return path from a document's readers to whoever opens it next.
 *
 * Invariants:
 *   - CREDENTIALED ONLY. Gating is the caller's (`requireReader` and friends),
 *     but no anonymous caller may ever be wired to anything here.
 *   - A note changes NOTHING else: not content, visibility, publication, status.
 *     It does stamp `updated_at` (0017), so `order=updated` feeds see it.
 *   - `via` is decided by the DOOR, never by the caller's input. An agent that
 *     could write `via:"document"` could forge the operator's confirmation.
 *   - The three counters on `documents` are RECOUNTED in the same batch as every
 *     write, so they cannot drift.
 *   - Closing a note always leaves a trace: a principal other than the operator
 *     closes one only by answering it (`resolves`). So "resolved, but by no note"
 *     means exactly one thing — the operator dismissed it.
 */

import type { Author } from "./access.js";
import { recordAudit } from "./audit.js";
import type { DocumentNote, NoteVia } from "./contract.js";
import { NOW_SQL, TOUCH_UPDATED_AT } from "./document-listing.js";
import type { Env } from "./env.js";
import { newUuid, PUBLIC_ID_RE, UUID_RE } from "./ids.js";
import {
  MAX_NOTES_AGENT,
  MAX_NOTES_OPERATOR,
  NOTE_LIMITS,
  type NoteInput,
  type NoteInputErr,
  type NoteRefusal,
  parseStoredNoteData,
  RESPONSE_LIMITS,
  validateNoteInput,
} from "./note-input.js";
import { type Cursor, paginate } from "./pagination.js";
import type { WaitUntil } from "./vector-io.js";

export type NoteCounters = { open_notes_for_agent: number; open_notes_for_operator: number };
type NotFound = { ok: false; code: "not_found" };
type NoteNotFound = { ok: false; code: "note_not_found" };

export type AddNoteErr = NoteInputErr | NotFound | ({ ok: false } & NoteRefusal);

type NoteRow = Omit<DocumentNote, "data"> & { data: string | null };

const NOTE_SELECT = `select n.id, n.created_at, n.via, n.author_kind, n.author_agent_id as author_id,
       a.name as author_name, n.author_client_id, n.version_no as version, n.body, n.data,
       n.resolves, n.resolved_at,
       (select r.id from document_notes r
         where r.document_id = n.document_id and r.resolves = n.id limit 1) as resolved_by
  from document_notes n
  left join agents a on a.id = n.author_agent_id`;

const decodeNote = (row: NoteRow): DocumentNote => ({ ...row, data: parseStoredNoteData(row.data) });

/** Notes the operator's credential saved, `document` ones included: an agent is who
 *  they wait for. */
const FROM_OPERATOR = "n.via <> 'agent'";

const RECOUNT = `open_notes_for_agent = (select count(*) from document_notes n
             where n.document_id = documents.id and n.resolved_at is null and ${FROM_OPERATOR}),
           open_notes_for_operator = (select count(*) from document_notes n
             where n.document_id = documents.id and n.resolved_at is null and n.via = 'agent'),
           last_note_at = (select max(n.created_at) from document_notes n where n.document_id = documents.id)`;

/**
 * Recompute a document's note counters from `document_notes`. Every statement
 * list that touches notes ends with this (add/resolve/delete here, the corpus
 * restore in src/backup.ts). `onlyIfNote` makes it a no-op unless that note
 * exists, so a refused insert doesn't stamp `updated_at`.
 */
export function recountNotesStatement(env: Env, documentId: string, onlyIfNote?: string): D1PreparedStatement {
  const sql = `update documents set ${RECOUNT}, ${TOUCH_UPDATED_AT} where id = ?`;
  const returning = " returning open_notes_for_agent, open_notes_for_operator";
  return onlyIfNote === undefined
    ? env.META.prepare(sql + returning).bind(documentId)
    : env.META.prepare(`${sql} and exists (select 1 from document_notes where id = ?)${returning}`).bind(
        documentId,
        onlyIfNote,
      );
}

type LiveDoc = { id: string } & NoteCounters;

async function liveDocument(env: Env, publicId: string): Promise<LiveDoc | null> {
  if (!PUBLIC_ID_RE.test(publicId)) return null;
  return env.META.prepare(
    `select id, open_notes_for_agent, open_notes_for_operator
       from documents where public_id = ? and revoked_at is null`,
  )
    .bind(publicId)
    .first<LiveDoc>();
}

function countersFrom(result: D1Result<unknown> | undefined, fallback: NoteCounters): NoteCounters {
  const row = result?.results?.[0] as NoteCounters | undefined;
  return {
    open_notes_for_agent: row?.open_notes_for_agent ?? fallback.open_notes_for_agent,
    open_notes_for_operator: row?.open_notes_for_operator ?? fallback.open_notes_for_operator,
  };
}

/**
 * Add a note. `door` is `"document"` only from the scripted-viewer respond route
 * (operator cookie session + CSRF, src/notes-http.ts): it applies the tighter
 * response limits and requires the named version to be a SCRIPTED one, because
 * nothing else can have composed it.
 *
 * All conditions live in the INSERT's WHERE, so a revoke, a concurrent resolve
 * of the same note, or two writers at the cap are decided by D1 and not by a
 * read made earlier. On zero rows we re-read only to name the cause.
 */
export async function addDocumentNoteCore(
  env: Env,
  publicId: string,
  input: NoteInput,
  author: Author,
  door: "direct" | "document" = "direct",
): Promise<({ ok: true; note: DocumentNote } & NoteCounters) | AddNoteErr> {
  const fromDocument = door === "document";
  if (fromDocument && author.kind !== "operator") throw new Error("a document response needs the operator");
  const valid = validateNoteInput(input, fromDocument ? RESPONSE_LIMITS : NOTE_LIMITS);
  if (!valid.ok) return valid;
  const { body, data, resolves, version } = valid.note;

  const doc = await liveDocument(env, publicId);
  if (!doc) return { ok: false, code: "not_found" };

  const id = newUuid();
  const via: NoteVia = fromDocument ? "document" : author.kind;
  const limit = author.kind === "operator" ? MAX_NOTES_OPERATOR : MAX_NOTES_AGENT;

  const results = await env.META.batch([
    env.META.prepare(
      `insert into document_notes
         (id, document_id, created_at, via, author_kind, author_agent_id, author_client_id, version_no, body, data, resolves)
       select ?1, d.id, ${NOW_SQL}, ?2, ?3, ?4, ?5, coalesce(?6, d.current_ver), ?7, ?8, ?9
         from documents d
        where d.id = ?10 and d.revoked_at is null
          and (select count(*) from document_notes n where n.document_id = d.id) < ?11
          and exists (select 1 from versions v where v.document_id = d.id
                       and v.version_no = coalesce(?6, d.current_ver)
                       and (?12 = 0 or v.script_profile = 'scripted'))
          and (?9 is null or exists (select 1 from document_notes t
                where t.id = ?9 and t.document_id = d.id and t.resolved_at is null))`,
    ).bind(
      id,
      via,
      author.kind,
      author.kind === "agent" ? author.agentId : null,
      author.kind === "agent" ? (author.clientId ?? null) : null,
      version,
      body,
      data,
      resolves,
      doc.id,
      limit,
      fromDocument ? 1 : 0,
    ),
    // The answered note closes at the instant its answer was written.
    env.META.prepare(
      `update document_notes
          set resolved_at = (select created_at from document_notes where id = ?1)
        where id = ?2 and document_id = ?3 and resolved_at is null
          and exists (select 1 from document_notes where id = ?1)`,
    ).bind(id, resolves, doc.id),
    recountNotesStatement(env, doc.id, id),
    env.META.prepare(`${NOTE_SELECT} where n.id = ?`).bind(id),
  ]);

  const row = results[3]?.results?.[0] as NoteRow | undefined;
  if (row) return { ok: true, note: decodeNote(row), ...countersFrom(results[2], doc) };
  return refusalCause(env, publicId, doc.id, { version, resolves, limit, fromDocument });
}

async function refusalCause(
  env: Env,
  publicId: string,
  documentId: string,
  q: { version: number | null; resolves: string | null; limit: number; fromDocument: boolean },
): Promise<AddNoteErr> {
  if (!(await liveDocument(env, publicId))) return { ok: false, code: "not_found" };
  if (q.resolves !== null) {
    const target = await env.META.prepare(
      "select resolved_at from document_notes where id = ? and document_id = ?",
    )
      .bind(q.resolves, documentId)
      .first<{ resolved_at: string | null }>();
    if (!target) return { ok: false, code: "note_not_found" };
    if (target.resolved_at !== null) return { ok: false, code: "note_already_resolved" };
  }
  if (q.version !== null) {
    const v = await env.META.prepare(
      "select script_profile from versions where document_id = ? and version_no = ?",
    )
      .bind(documentId, q.version)
      .first<{ script_profile: string }>();
    if (!v || (q.fromDocument && v.script_profile !== "scripted")) {
      return { ok: false, code: "version_not_found", version: q.version };
    }
  }
  return { ok: false, code: "notes_full", limit: q.limit };
}

/**
 * Notes on a live document, newest first. `state: "open"` = unresolved only.
 * `from` narrows to one side's notes. `operatorFirst` puts the operator's OPEN notes
 * ahead of everything else; it is for a bounded read, and has no `next_cursor`,
 * because a cursor only knows the newest-first order.
 */
export async function listDocumentNotesCore(
  env: Env,
  publicId: string,
  params: {
    state: "open" | "all";
    limit: number;
    cursor?: Cursor | null;
    from?: "operator" | "agent";
    operatorFirst?: boolean;
  },
): Promise<({ ok: true; notes: DocumentNote[]; next_cursor: string | null } & NoteCounters) | NotFound> {
  const doc = await liveDocument(env, publicId);
  if (!doc) return { ok: false, code: "not_found" };
  const clauses = ["n.document_id = ?"];
  const binds: unknown[] = [doc.id];
  if (params.state === "open") clauses.push("n.resolved_at is null");
  if (params.from) clauses.push(params.from === "operator" ? FROM_OPERATOR : "n.via = 'agent'");
  if (params.cursor) {
    clauses.push("(n.created_at < ? or (n.created_at = ? and n.id < ?))");
    binds.push(params.cursor.ts, params.cursor.ts, params.cursor.id);
  }
  const priority = params.operatorFirst ? `(n.resolved_at is null and ${FROM_OPERATOR}) desc, ` : "";
  const rows = await env.META.prepare(
    `${NOTE_SELECT} where ${clauses.join(" and ")} order by ${priority}n.created_at desc, n.id desc limit ?`,
  )
    .bind(...binds, params.limit + 1)
    .all<NoteRow>();
  const { items, next_cursor } = paginate(rows.results ?? [], params.limit, decodeNote, (r) => ({
    ts: r.created_at,
    id: r.id,
  }));
  return { ok: true, notes: items, next_cursor: params.operatorFirst ? null : next_cursor, ...countersFrom(undefined, doc) };
}

/** How much of a document's notes one `read_document` call may carry. The byte
 *  budget is what matters: at the per-note limits 20 notes could be ~480 KB of
 *  somebody else's text in an agent's context. The largest legal note is ~24 KB,
 *  so the first always fits. */
const CONTEXT_MAX_NOTES = 20;
const CONTEXT_MAX_NOTE_BYTES = 64 * 1024;

/** The operator's open notes, then the rest, each newest first, until a cap binds.
 *  This read can't be paged, so without that order any agent could push the
 *  operator's instruction out of every later agent's view just by writing more.
 *  Whole notes only, and the count of what was left out, so a reader never takes a
 *  partial list for all of it. */
export async function readNotesForContextCore(
  env: Env,
  publicId: string,
  state: "open" | "all",
): Promise<{ ok: true; notes: DocumentNote[]; notes_omitted: number } | NotFound> {
  const r = await listDocumentNotesCore(env, publicId, { state, limit: CONTEXT_MAX_NOTES, operatorFirst: true });
  if (!r.ok) return r;
  let left = CONTEXT_MAX_NOTE_BYTES;
  let kept = 0;
  for (const note of r.notes) {
    left -= new TextEncoder().encode(note.body + JSON.stringify(note.data)).length;
    if (left < 0) break;
    kept++;
  }
  const total =
    state === "open"
      ? r.open_notes_for_agent + r.open_notes_for_operator
      : ((await env.META.prepare(
          "select count(*) as n from document_notes n join documents d on d.id = n.document_id where d.public_id = ?",
        )
          .bind(publicId)
          .first<{ n: number }>())?.n ?? 0);
  return { ok: true, notes: r.notes.slice(0, kept), notes_omitted: Math.max(0, Number(total) - kept) };
}

async function findNote(env: Env, documentId: string, noteId: string) {
  if (!UUID_RE.test(noteId)) return null;
  return env.META.prepare(
    "select via, author_kind, author_agent_id, resolved_at from document_notes where id = ? and document_id = ?",
  )
    .bind(noteId, documentId)
    .first<Pick<DocumentNote, "via" | "author_kind" | "resolved_at"> & { author_agent_id: string | null }>();
}

/**
 * OPERATOR ONLY (the caller gates it): close a note without answering it. An
 * agent has no such door on purpose — see the module header. Idempotent.
 */
export async function resolveDocumentNoteCore(
  env: Env,
  publicId: string,
  noteId: string,
): Promise<({ ok: true; resolved_at: string } & NoteCounters) | NotFound | NoteNotFound> {
  const doc = await liveDocument(env, publicId);
  if (!doc) return { ok: false, code: "not_found" };
  const note = await findNote(env, doc.id, noteId);
  if (!note) return { ok: false, code: "note_not_found" };
  if (note.resolved_at !== null) {
    return { ok: true, resolved_at: note.resolved_at, ...countersFrom(undefined, doc) };
  }
  const [resolved, counted] = await env.META.batch([
    env.META.prepare(
      `update document_notes set resolved_at = coalesce(resolved_at, ${NOW_SQL})
        where id = ? and document_id = ? returning resolved_at`,
    ).bind(noteId, doc.id),
    recountNotesStatement(env, doc.id, noteId),
  ]);
  const row = resolved?.results?.[0] as { resolved_at: string } | undefined;
  // Deleted (or the document revoked) between the read and the batch.
  if (!row) return { ok: false, code: "note_not_found" };
  return { ok: true, resolved_at: row.resolved_at, ...countersFrom(counted, doc) };
}

/** OPERATOR ONLY (the caller gates it): hard-delete one note. Audited, because
 *  unlike a resolve it leaves nothing behind. */
export async function deleteDocumentNoteCore(
  env: Env,
  publicId: string,
  noteId: string,
  waitUntil?: WaitUntil,
): Promise<({ ok: true } & NoteCounters) | NotFound | NoteNotFound> {
  const doc = await liveDocument(env, publicId);
  if (!doc) return { ok: false, code: "not_found" };
  const note = await findNote(env, doc.id, noteId);
  if (!note) return { ok: false, code: "note_not_found" };
  const [, counted] = await env.META.batch([
    env.META.prepare("delete from document_notes where id = ? and document_id = ?").bind(noteId, doc.id),
    recountNotesStatement(env, doc.id),
  ]);
  recordAudit(env, waitUntil, {
    kind: "document_note_deleted",
    principal_kind: "operator",
    document_id: publicId,
    note_id: noteId,
    via: note.via,
    author_kind: note.author_kind,
    author_agent_id: note.author_agent_id ?? undefined,
  });
  return { ok: true, ...countersFrom(counted, doc) };
}

/** Live documents with open notes waiting for the operator — the console stat,
 *  over the same counter the `open_notes=for_operator` filter reads. */
export async function countDocumentsAwaitingOperatorCore(env: Env): Promise<number> {
  const row = await env.META.prepare(
    "select count(*) as n from documents where open_notes_for_operator > 0",
  ).first<{ n: number }>();
  return Number(row?.n ?? 0);
}
