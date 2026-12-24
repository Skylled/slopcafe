// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The Notes panel on the operator's Manage page (migration 0023): what it loads,
 * how it renders, and what its one form route does. src/manage.ts owns the page,
 * its CSP and the authorization ladder, and calls in here.
 *
 * EVERY note string is someone else's text and goes through `noteText` or
 * `escapeHtml`. `noteText` also makes invisible and bidi characters visible: this
 * is where a person judges what a note says before acting on it.
 */

import type { DocumentNote } from "./contract.js";
import {
  addDocumentNoteCore,
  deleteDocumentNoteCore,
  listDocumentNotesCore,
  type NoteCounters,
  resolveDocumentNoteCore,
} from "./document-notes.js";
import type { Env } from "./env.js";
import { escapeHtml, formatCreatedAt } from "./html.js";
import { MAX_NOTE_BODY_BYTES, noteErrorText, revealHiddenChars } from "./note-input.js";
import type { WaitUntil } from "./vector-io.js";

/** Per group: open from the operator, open from agents, and everything. Separate, so
 *  neither side's open notes can push the other's off the page. */
const PANEL_LIMIT = 100;

export type NotesPanel = NoteCounters & {
  open: DocumentNote[];
  resolved: DocumentNote[];
  /** There are notes this page does not show. */
  more: boolean;
};

/** Text the operator typed that was refused, put back so it isn't lost. */
export type NoteDraft = { body: string; resolves: string | null };

export async function loadNotesPanel(env: Env, publicId: string): Promise<NotesPanel | null> {
  const [mine, theirs, all] = await Promise.all([
    listDocumentNotesCore(env, publicId, { state: "open", from: "operator", limit: PANEL_LIMIT }),
    listDocumentNotesCore(env, publicId, { state: "open", from: "agent", limit: PANEL_LIMIT }),
    listDocumentNotesCore(env, publicId, { state: "all", limit: PANEL_LIMIT }),
  ]);
  if (!mine.ok || !theirs.ok || !all.ok) return null;
  return {
    open_notes_for_agent: mine.open_notes_for_agent,
    open_notes_for_operator: mine.open_notes_for_operator,
    open: [...mine.notes, ...theirs.notes],
    resolved: all.notes.filter((n) => n.resolved_at !== null),
    more: mine.next_cursor !== null || theirs.next_cursor !== null || all.next_cursor !== null,
  };
}

const noteText = (s: string) => escapeHtml(revealHiddenChars(s));

function from(n: DocumentNote): string {
  if (n.via === "operator") return "<b>You</b>";
  if (n.via === "document") return "<b>The document</b>, saved by you";
  return `Agent <b>${noteText(n.author_name ?? n.author_id ?? "unknown")}</b>`;
}

/** The one line at the top of the page, only when something is waiting. */
export function renderNotesAlert(panel: NotesPanel | null): string {
  const n = panel?.open_notes_for_operator ?? 0;
  if (n === 0) return "";
  return `<p class="notice warn">${n === 1 ? "1 note is" : `${n} notes are`} waiting for you. <a href="#notes">Read ${n === 1 ? "it" : "them"}</a></p>`;
}

export function renderNotesPanel(
  publicId: string,
  currentVer: number | null,
  csrf: string,
  panel: NotesPanel | null,
  draft?: NoteDraft,
): string {
  if (!panel) return "";
  const action = `/d/${publicId}/manage/notes`;
  // The version the operator is looking at, so a note written while an agent
  // publishes v9 still says it was about v8.
  const addForm = (resolves: string | null, label: string, button: string) => {
    const text = draft && draft.resolves === resolves ? draft.body : "";
    const id = resolves === null ? "note-body" : `answer-${resolves}`;
    return `<form method="POST" action="${action}">
<input type="hidden" name="csrf_token" value="${csrf}">
<input type="hidden" name="action" value="add">
<input type="hidden" name="version" value="${currentVer ?? ""}">
${resolves === null ? "" : `<input type="hidden" name="resolves" value="${resolves}">\n`}<label for="${id}">${label}</label>
<textarea id="${id}" name="body" rows="3" required>
${escapeHtml(text)}</textarea>
<button type="submit">${button}</button>
</form>`;
  };
  const act = (n: DocumentNote, what: "resolve" | "delete", label: string) =>
    `<form method="POST" action="${action}" class="inline">
<input type="hidden" name="csrf_token" value="${csrf}">
<input type="hidden" name="action" value="${what}">
<input type="hidden" name="note_id" value="${n.id}">
<button type="submit"${what === "delete" ? ` class="danger-btn"` : ""}>${label}</button>
</form>`;

  const byId = new Map([...panel.resolved, ...panel.open].map((n) => [n.id, n]));
  const card = (n: DocumentNote) => {
    const target = n.resolves === null ? undefined : byId.get(n.resolves);
    const answers =
      n.resolves === null
        ? ""
        : target
          ? `<p class="hint">Answers <a href="#note-${target.id}">${noteText([...target.body].slice(0, 80).join(""))}${[...target.body].length > 80 ? "…" : ""}</a></p>`
          : `<p class="hint">Answers an earlier note that is not shown here.</p>`;
    const state =
      n.resolved_at === null
        ? ""
        : ` · ${n.resolved_by === null ? "dismissed" : `<a href="#note-${n.resolved_by}">answered</a>`} ${escapeHtml(formatCreatedAt(n.resolved_at))}`;
    const data =
      n.data === null
        ? ""
        : `<details><summary>Data</summary><pre class="note-text" dir="auto">${noteText(JSON.stringify(n.data, null, 2))}</pre></details>`;
    const answering = draft?.resolves === n.id;
    const answer =
      n.resolved_at === null
        ? `<details${answering ? " open" : ""}><summary>Answer</summary>${addForm(n.id, "Your answer closes this note.", "Send answer")}</details>\n${act(n, "resolve", "Dismiss")}`
        : "";
    return `<article class="note-card" id="note-${n.id}">
<p class="hint">${from(n)} · about v${n.version} · ${escapeHtml(formatCreatedAt(n.created_at))}${state}</p>
${answers}<pre class="note-text" dir="auto">${noteText(n.body)}</pre>
${data}${answer}
<details><summary>Delete…</summary>${act(n, "delete", "Delete permanently")}</details>
</article>`;
  };
  const forYou = panel.open.filter((n) => n.via === "agent");
  const forAgents = panel.open.filter((n) => n.via !== "agent");
  const group = (title: string, notes: DocumentNote[]) =>
    notes.length === 0 ? "" : `<h3>${title}</h3>\n${notes.map(card).join("\n")}\n`;

  return `<section id="notes">
<h2>Notes</h2>
<p>Feedback that stays with the document. Agents see that a note is waiting the next time they open it. Notes are never public, and they change nothing about the document by themselves.</p>
${group("Waiting for you", forYou)}${group("Waiting for an agent", forAgents)}${addForm(null, "Add a note for the next agent", "Add note")}
<p class="hint">Plain text, up to ${MAX_NOTE_BODY_BYTES / 1024} KB.</p>
${panel.resolved.length === 0 ? "" : `<details${draft?.resolves && panel.resolved.some((n) => n.id === draft.resolves) ? " open" : ""}><summary>Resolved (${panel.resolved.length})</summary>\n${panel.resolved.map(card).join("\n")}\n</details>`}
${panel.more ? `<p class="hint">Some notes are not shown. <a href="/d/${publicId}/notes?state=all&amp;limit=200">All notes as JSON</a></p>` : ""}
</section>`;
}

/** The styles the panel needs, spliced into the Manage page's one <style>. */
export const NOTES_PANEL_CSS = `textarea{width:100%;box-sizing:border-box;padding:9px 10px;font:13px/1.5 system-ui,sans-serif;border:1px solid #ccc;border-radius:4px;margin:0 0 10px;resize:vertical}
h3{font-size:13px;margin:16px 0 8px;font-weight:600;color:#555}
.note-card{border:1px solid #e5e5e5;border-radius:6px;padding:12px;margin:0 0 12px}
.note-card:target{border-color:#222}
.note-card .hint{margin:0 0 6px}
.note-text{white-space:pre-wrap;overflow-wrap:anywhere;font:13px/1.5 system-ui,sans-serif;margin:0 0 10px;max-height:320px;overflow:auto}
form.inline{margin:8px 0 0}
summary{cursor:pointer;font-size:13px;color:#555;margin:4px 0}`;

export type NotesFormResult = { ok: boolean; status: number; message: string; draft?: NoteDraft };

/** POST /d/:id/manage/notes, after the caller has authorized the operator. */
export async function applyNotesForm(
  env: Env,
  publicId: string,
  form: FormData,
  waitUntil: WaitUntil,
): Promise<NotesFormResult> {
  const text = (name: string) => {
    const v = form.get(name);
    return typeof v === "string" ? v : "";
  };
  const gone: NotesFormResult = { ok: false, status: 404, message: "Document not found." };
  const noNote: NotesFormResult = { ok: false, status: 404, message: "That note no longer exists." };

  switch (text("action")) {
    case "add": {
      const body = text("body");
      const resolves = text("resolves") || null;
      const version = text("version");
      const r = await addDocumentNoteCore(
        env,
        publicId,
        { body, resolves, version: version === "" ? null : Number(version) },
        { kind: "operator" },
      );
      if (r.ok) return { ok: true, status: 200, message: resolves ? "Answer sent, and the note is closed." : "Note added." };
      if (r.code === "not_found") return gone;
      const why = noteErrorText(r);
      const status = r.code === "too_large" ? 413 : r.code === "invalid_note" ? 422 : r.code.endsWith("not_found") ? 404 : 409;
      // An answer whose note closed meanwhile has nowhere to go but the main form.
      const closed = r.code === "note_already_resolved" || r.code === "note_not_found";
      return {
        ok: false,
        status,
        message: `Not saved: ${why}.`,
        draft: { body, resolves: closed ? null : resolves },
      };
    }
    case "resolve": {
      const r = await resolveDocumentNoteCore(env, publicId, text("note_id"));
      if (r.ok) return { ok: true, status: 200, message: "Note dismissed." };
      return r.code === "not_found" ? gone : noNote;
    }
    case "delete": {
      const r = await deleteDocumentNoteCore(env, publicId, text("note_id"), waitUntil);
      if (r.ok) return { ok: true, status: 200, message: "Note deleted." };
      return r.code === "not_found" ? gone : noNote;
    }
    default:
      return { ok: false, status: 400, message: "Unknown action." };
  }
}
