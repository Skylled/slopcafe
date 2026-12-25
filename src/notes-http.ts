// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * HTTP handlers for document notes (migration 0023). Thin: auth, input shape and
 * error mapping; the rules live in src/document-notes.ts.
 *
 *   GET    /d/:id/notes                               reader (operator or agent)
 *   POST   /d/:id/notes                               reader; a cookie needs X-CSRF-Token
 *   POST   /d/:id/respond                             operator COOKIE session + CSRF only
 *   POST   /admin/documents/:id/notes/:note_id/resolve  operator
 *   DELETE /admin/documents/:id/notes/:note_id          operator
 *
 * `/respond` is a route of its own rather than a `via` field on POST /notes: the
 * door decides the provenance. It is what the viewer shell calls after a human
 * clicks Save on its bar and then confirms, so it accepts the browser session and nothing else — a
 * Bearer caller is a program, and no program may claim a human confirmed it.
 */

import { type Author, resolveBearerPrincipal } from "./access.js";
import { documentNotFound, jsonError } from "./admin-response.js";
import type { AddNoteResponse, DeleteNoteResponse, ListNotesResponse, ResolveNoteResponse } from "./contract.js";
import { allowDocumentScripts } from "./content-origin.js";
import {
  addDocumentNoteCore,
  deleteDocumentNoteCore,
  listDocumentNotesCore,
  resolveDocumentNoteCore,
} from "./document-notes.js";
import type { Env } from "./env.js";
import { readBodyWithLimit } from "./http-body.js";
import { type NoteInput, noteErrorText } from "./note-input.js";
import { parseNoteListParams } from "./pagination.js";
import { requireReader, unauthorizedJson } from "./serve-policy.js";
import { requireOperator } from "./session.js";
import type { WaitUntil } from "./vector-io.js";

const AUTH_HINT = "valid agent key or operator token required";

/** Room for the largest legal note with every character JSON-escaped. */
const MAX_NOTE_REQUEST_BYTES = 160 * 1024;

export async function listNotes(publicId: string, req: Request, env: Env): Promise<Response> {
  const denied = await requireReader(req, env, AUTH_HINT);
  if (denied) return denied;
  const params = parseNoteListParams(new URL(req.url));
  if (!params.ok) return jsonError(400, params.code, params.message);
  const r = await listDocumentNotesCore(env, publicId, params);
  if (!r.ok) return documentNotFound(publicId);
  const { ok: _ok, ...rest } = r;
  return Response.json({ public_id: publicId, state: params.state, notes_untrusted: true, ...rest } satisfies ListNotesResponse, {
    headers: { "cache-control": "private, no-store" },
  });
}

/**
 * Who is writing. An `Authorization` header is an explicit credential and is
 * judged ALONE — a bad key must fail, not fall through to an ambient cookie and
 * be recorded as the operator. Without one, `requireOperator` takes the browser
 * session and (this being an unsafe method) demands `X-CSRF-Token`; bare
 * `requireReader` would accept the cookie without it.
 */
async function noteAuthor(req: Request, env: Env): Promise<Author | Response> {
  if (req.headers.has("authorization")) {
    const p = await resolveBearerPrincipal(req, env);
    return p.kind === "anonymous" ? unauthorizedJson(AUTH_HINT) : p;
  }
  return (await requireOperator(req, env)) ?? { kind: "operator" };
}

export async function addNote(publicId: string, req: Request, env: Env): Promise<Response> {
  const author = await noteAuthor(req, env);
  if (author instanceof Response) return author;
  const input = await readNoteInput(req, ["body", "data", "resolves", "version"]);
  if (input instanceof Response) return input;
  return addResult(publicId, await addDocumentNoteCore(env, publicId, input, author));
}

export async function respondFromDocument(publicId: string, req: Request, env: Env): Promise<Response> {
  if (req.headers.has("authorization")) {
    return unauthorizedJson("this route takes the operator's browser session only; use POST /d/:id/notes");
  }
  const denied = await requireOperator(req, env);
  if (denied) return denied;
  // No version of anything runs script on this instance, so nothing can have
  // composed a response. Same answer as a route that isn't there.
  if (!allowDocumentScripts(env)) return documentNotFound(publicId);
  const input = await readNoteInput(req, ["body", "data", "version"]);
  if (input instanceof Response) return input;
  if (input.version === undefined) return jsonError(400, "bad_request", "'version' is required");
  return addResult(publicId, await addDocumentNoteCore(env, publicId, input, { kind: "operator" }, "document"));
}

async function readNoteInput(req: Request, allowed: string[]): Promise<NoteInput | Response> {
  const read = await readBodyWithLimit(req, MAX_NOTE_REQUEST_BYTES);
  if (!read.ok) {
    return jsonError(413, "too_large", `request body exceeds ${read.limit} bytes`, { limit: read.limit });
  }
  let json: unknown;
  try {
    json = JSON.parse(new TextDecoder("utf-8", { fatal: true, ignoreBOM: false }).decode(read.bytes));
  } catch {
    return jsonError(400, "bad_json", "invalid JSON body");
  }
  if (typeof json !== "object" || json === null || Array.isArray(json)) {
    return jsonError(400, "bad_request", "expected a JSON object");
  }
  // Loud on an unknown field: a caller sending `via` or `author` believes it can
  // set provenance, and silently dropping it would leave that belief standing.
  const unknown = Object.keys(json).filter((k) => !allowed.includes(k));
  if (unknown.length > 0) {
    return jsonError(400, "bad_request", `unknown field; this route takes: ${allowed.join(", ")}`);
  }
  return json as NoteInput;
}

const NOTE_ERROR_STATUS = {
  invalid_note: 422,
  too_large: 413,
  note_not_found: 404,
  note_already_resolved: 409,
  notes_full: 409,
  version_not_found: 404,
} as const;

function addResult(publicId: string, r: Awaited<ReturnType<typeof addDocumentNoteCore>>): Response {
  if (r.ok) {
    const { ok: _ok, ...rest } = r;
    return Response.json({ public_id: publicId, ...rest } satisfies AddNoteResponse, { status: 201 });
  }
  if (r.code === "not_found") return documentNotFound(publicId);
  const extra: Record<string, unknown> =
    r.code === "too_large" || r.code === "notes_full"
      ? { limit: r.limit }
      : r.code === "version_not_found"
        ? { version: r.version }
        : {};
  return jsonError(NOTE_ERROR_STATUS[r.code], r.code, noteErrorText(r), extra);
}

const noteNotFound = () => jsonError(404, "note_not_found", noteErrorText({ code: "note_not_found" }));

export async function resolveNote(publicId: string, noteId: string, req: Request, env: Env): Promise<Response> {
  const denied = await requireOperator(req, env);
  if (denied) return denied;
  const r = await resolveDocumentNoteCore(env, publicId, noteId);
  if (!r.ok) return r.code === "not_found" ? documentNotFound(publicId) : noteNotFound();
  const { ok: _ok, ...rest } = r;
  return Response.json({ public_id: publicId, note_id: noteId, ...rest } satisfies ResolveNoteResponse);
}

export async function deleteNote(
  publicId: string,
  noteId: string,
  req: Request,
  env: Env,
  waitUntil: WaitUntil,
): Promise<Response> {
  const denied = await requireOperator(req, env);
  if (denied) return denied;
  const r = await deleteDocumentNoteCore(env, publicId, noteId, waitUntil);
  if (!r.ok) return r.code === "not_found" ? documentNotFound(publicId) : noteNotFound();
  const { ok: _ok, ...rest } = r;
  return Response.json({ public_id: publicId, note_id: noteId, deleted: true, ...rest } satisfies DeleteNoteResponse);
}
