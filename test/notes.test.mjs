// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Document notes (migration 0023): input rules, the core against real SQLite
// with the real migrations, and the HTTP door's auth ladder. The wire proof is
// test/e2e/notes.sh.

import { readFileSync } from "node:fs";
import { hmacSha256Hex } from "../src/auth.ts";
import {
  AddNoteResponseSchema,
  ListNotesResponseSchema,
  NoteViaSchema,
} from "../src/contract.ts";
import {
  addDocumentNoteCore,
  countDocumentsAwaitingOperatorCore,
  deleteDocumentNoteCore,
  listDocumentNotesCore,
  readNotesForContextCore,
  resolveDocumentNoteCore,
} from "../src/document-notes.ts";
import { listDocumentsCore } from "../src/document-query.ts";
import { revokeDocumentCore } from "../src/document-revoke.ts";
import {
  MAX_NOTE_BODY_BYTES,
  MAX_NOTE_DATA_BYTES,
  MAX_NOTES_AGENT,
  MAX_NOTES_OPERATOR,
  MAX_RESPONSE_BODY_BYTES,
  revealHiddenChars,
  validateNoteInput,
} from "../src/note-input.ts";
import { addNote, deleteNote, listNotes, resolveNote, respondFromDocument } from "../src/notes-http.ts";
import { applyNotesForm, loadNotesPanel, renderNotesAlert, renderNotesPanel } from "../src/notes-panel.ts";
import { parseHttpListParams } from "../src/pagination.ts";
import { mintCsrfNonce, mintSessionCookieValue } from "../src/session.ts";
import { createD1 } from "./support/d1-sqlite.mjs";

let fails = 0;
function check(label, actual, expected = true) {
  const ok = JSON.stringify(actual) === JSON.stringify(expected);
  console.log(`${ok ? "ok  " : "FAIL"} ${label}`);
  if (!ok) {
    console.log(`       want: ${JSON.stringify(expected)}\n       got:  ${JSON.stringify(actual)}`);
    fails++;
  }
}

// ----- 1. input rules --------------------------------------------------------

const code = (input, limits) => {
  const r = validateNoteInput(input, limits);
  return r.ok ? "ok" : r.code;
};
check("plain body", code({ body: "Section 3 is wrong" }), "ok");
check("missing body", code({}), "invalid_note");
// An answer closes the note it answers, so one that displays as nothing must be refused.
for (const cp of [
  0x200b, 0x2060, 0x00ad, 0x034f, 0x200e, 0x2800, 0x3164, 0x115f, 0x1160, 0xffa0, 0x17b4, 0x180b, 0xfe0f, 0xe0100,
  0xfeff, 0x3000, 0x2028, 0x1d159, 0x13441, 0x13442, 0x16fe4,
]) {
  const c = String.fromCodePoint(cp);
  check(`a body of only U+${cp.toString(16).toUpperCase()} is blank`, code({ body: ` ${c}\n${c}` }), "invalid_note");
}
check("one visible character among them is enough, and nothing is stripped", validateNoteInput({ body: "\u200Bx\u2060" }).note?.body, "\u200Bx\u2060");
check("a lone emoji is visible", code({ body: "\u2764\uFE0F" }), "ok");
check("blank body", code({ body: " \n\t " }), "invalid_note");
check("body at the byte limit", code({ body: "a".repeat(MAX_NOTE_BODY_BYTES) }), "ok");
check("one byte over", code({ body: "a".repeat(MAX_NOTE_BODY_BYTES + 1) }), "too_large");
check("the limit counts UTF-8 bytes, not characters", code({ body: "é".repeat(MAX_NOTE_BODY_BYTES / 2 + 1) }), "too_large");
check("CRLF from a textarea becomes LF", validateNoteInput({ body: "a\r\nb\rc" }).note.body, "a\nb\nc");
check("nothing else about the body changes", validateNoteInput({ body: "  a\t b  \n" }).note.body, "  a\t b  \n");
check("NUL is refused, not stripped", code({ body: "a\u0000b" }), "invalid_note");
check("escape is refused", code({ body: "a\u001b[31mb" }), "invalid_note");
check("a lone surrogate is refused", code({ body: "a\ud800b" }), "invalid_note");
check("emoji are fine", code({ body: "👍🏽 ok" }), "ok");
check("object data", validateNoteInput({ body: "x", data: { a: [1, null] } }).note.data, '{"a":[1,null]}');
check("array data", code({ body: "x", data: [] }), "ok");
for (const bad of ["s", 3, true]) check(`scalar data ${JSON.stringify(bad)}`, code({ body: "x", data: bad }), "invalid_note");
check("null data means none", validateNoteInput({ body: "x", data: null }).note.data, null);
check("oversize data", code({ body: "x", data: ["a".repeat(MAX_NOTE_DATA_BYTES)] }), "too_large");
let deep = [];
for (let i = 0; i < 50000; i++) deep = [deep];
check("a depth bomb is refused without recursing through it", code({ body: "x", data: deep }), "invalid_note");
// Direction controls and tag characters: refused by class, in the body and anywhere in data.
for (const cp of [0x202a, 0x202b, 0x202c, 0x202d, 0x202e, 0x2066, 0x2067, 0x2068, 0x2069]) {
  const c = String.fromCodePoint(cp);
  const r = validateNoteInput({ body: `a${c}b` });
  check(`U+${cp.toString(16).toUpperCase()} in a body is refused and named`, [r.code, /'body'.*direction/.test(r.message)], ["invalid_note", true]);
}
for (const cp of [0xe0000, 0xe0001, 0xe0041, 0xe007f]) {
  const r = validateNoteInput({ body: `a${String.fromCodePoint(cp)}b` });
  check(`U+${cp.toString(16).toUpperCase()} in a body is refused and named`, [r.code, /'body'.*tag character/.test(r.message)], ["invalid_note", true]);
}
for (const [what, data] of [
  ["a nested string value", { a: [{ b: "x\u202Ey" }] }],
  ["a key", { a: { "k\u2066": 1 } }],
  ["an array item", ["\u{E0041}"]],
]) {
  const r = validateNoteInput({ body: "x", data });
  check(`the same rule covers ${what} in data`, [r.code, /'data'/.test(r.message ?? "")], ["invalid_note", true]);
}
check("plain direction marks stay allowed", code({ body: "a\u200E\u200F\u061Cb", data: ["\u200F"] }), "ok");
check("right-to-left text needs no control and is fine", code({ body: "\u05E9\u05DC\u05D5\u05DD" }), "ok");
check("emoji joiners are fine", code({ body: "\u{1F469}\u200D\u{1F4BB}" }), "ok");
check("resolves must be a note id", code({ body: "x", resolves: "nope" }), "invalid_note");
check("version must be a positive integer", code({ body: "x", version: 0 }), "invalid_note");
check(
  "hidden characters are shown, emoji presentation and newlines are not touched",
  revealHiddenChars("a\u202Eb\u200Bc\u{E0041}\n❤\uFE0F"),
  "a[U+202E]b[U+200B]c[U+E0041]\n❤\uFE0F",
);
check("DEL and C1 controls, which note data may hold, are shown too", revealHiddenChars("a\u007Fb\u0085\u009Fc\u00A0é"), "a[U+007F]b[U+0085][U+009F]c\u00A0é");

const migration = readFileSync(new URL("../migrations/0023_document_notes.sql", import.meta.url), "utf8");
const sqlVia = [.../CHECK \(via IN \(([^)]*)\)/.exec(migration)[1].matchAll(/'(\w+)'/g)].map((m) => m[1]);
check("the via CHECK and NoteViaSchema are the same set", sqlVia, NoteViaSchema.options);

// ----- 2. the core against real SQLite --------------------------------------

const PEPPER = "test-pepper-0123456789abcdef";
const OPERATOR_TOKEN = "operator-token-for-notes-tests-0123456789";
const META = createD1();
const env = {
  META,
  HMAC_PEPPER: PEPPER,
  OPERATOR_TOKEN,
  DOCS: { delete: async () => {} },
};
const AGENT = "11111111-1111-4111-8111-111111111111";
const OTHER = "22222222-2222-4222-8222-222222222222";
META.db.prepare("insert into agents (id, name) values (?, 'writer'), (?, 'other')").run(AGENT, OTHER);

let n = 0;
/** A live doc with v1 static and v2 scripted (current). */
function makeDoc(visibility = "private") {
  n++;
  const id = `aaaaaaaa-0000-4000-8000-${String(n).padStart(12, "0")}`;
  const publicId = `doc${String(n).padStart(19, "0")}`;
  META.db
    .prepare(
      `insert into documents (id, public_id, created_by, visibility, updated_at) values (?, ?, ?, ?, '2020-01-01T00:00:00.000Z')`,
    )
    .run(id, publicId, AGENT, visibility);
  for (const [v, p] of [[1, "static"], [2, "scripted"]]) {
    META.db
      .prepare(
        `insert into versions (document_id, version_no, r2_key, size_bytes, sanitizer_v, script_profile) values (?, ?, ?, 1, 't', ?)`,
      )
      .run(id, v, `${id}/${v}`, p);
  }
  META.db.prepare("update documents set current_ver = 2 where id = ?").run(id);
  return { id, publicId };
}
const row = (id) =>
  META.db
    .prepare("select open_notes_for_agent a, open_notes_for_operator o, last_note_at l, updated_at u from documents where id = ?")
    .get(id);
const op = { kind: "operator" };
const agent = { kind: "agent", agentId: AGENT, clientId: "client-1" };

const d = makeDoc();
const fb = await addDocumentNoteCore(env, d.publicId, { body: "Go with option B", data: { choice: "B" } }, op);
check("operator note is stored with its provenance", [fb.ok, fb.note.via, fb.note.author_kind, fb.note.author_id, fb.note.version], [
  true, "operator", "operator", null, 2,
]);
check("data round-trips as JSON", fb.note.data, { choice: "B" });
check("it waits for an agent", [fb.open_notes_for_agent, fb.open_notes_for_operator], [1, 0]);
check("counters and last_note_at are on the document", [row(d.id).a, row(d.id).l === fb.note.created_at], [1, true]);
check("updated_at is stamped (the change feed notices)", row(d.id).u > "2020-01-02");

const reply = await addDocumentNoteCore(env, d.publicId, { body: "Done in v3", resolves: fb.note.id }, agent);
check("an agent's answer carries agent + OAuth client", [reply.note.via, reply.note.author_name, reply.note.author_client_id], [
  "agent", "writer", "client-1",
]);
check("it closes the question and waits for the operator", [reply.open_notes_for_agent, reply.open_notes_for_operator], [0, 1]);
let all = await listDocumentNotesCore(env, d.publicId, { state: "all", limit: 10 });
const answered = all.notes.find((x) => x.id === fb.note.id);
check("the answered note names its answer, stamped at the same instant", [answered.resolved_by, answered.resolved_at], [
  reply.note.id, reply.note.created_at,
]);
const open = await listDocumentNotesCore(env, d.publicId, { state: "open", limit: 10 });
check("state=open lists only the answer", open.notes.map((x) => x.id), [reply.note.id]);

const refuse = async (input, author = agent, id = d.publicId, door) =>
  (await addDocumentNoteCore(env, id, input, author, door)).code;
const before = row(d.id).u;
check("resolving a closed note", await refuse({ body: "again", resolves: fb.note.id }), "note_already_resolved");
check("resolving an unknown note", await refuse({ body: "x", resolves: OTHER }), "note_not_found");
const elsewhere = makeDoc();
check("a note can't be resolved from another document", await refuse({ body: "x", resolves: reply.note.id }, agent, elsewhere.publicId), "note_not_found");
check("an unknown version", await refuse({ body: "x", version: 9 }), "version_not_found");
check("an unknown document", await refuse({ body: "x" }, agent, "doc9999999999999999999"), "not_found");
check("refusals leave the document untouched", row(d.id).u, before);

const dismissed = await resolveDocumentNoteCore(env, d.publicId, reply.note.id);
check("operator dismissal", [dismissed.ok, dismissed.open_notes_for_operator], [true, 0]);
const again = await resolveDocumentNoteCore(env, d.publicId, reply.note.id);
check("dismissing twice keeps the first stamp", again.resolved_at, dismissed.resolved_at);
all = await listDocumentNotesCore(env, d.publicId, { state: "all", limit: 10 });
const gone = all.notes.find((x) => x.id === reply.note.id);
check("a dismissed note is resolved by no note", [gone.resolved_at !== null, gone.resolved_by], [true, null]);

// The document door.
const resp = await addDocumentNoteCore(env, d.publicId, { body: "Saved answers", version: 2 }, op, "document");
check("a response is via document, authored by the operator who saved it", [resp.note.via, resp.note.author_kind], ["document", "operator"]);
check("it waits for an agent", resp.open_notes_for_agent, 1);
check("a static version can't have composed one", await refuse({ body: "x", version: 1 }, op, d.publicId, "document"), "version_not_found");
check("responses have the tighter limit", await refuse({ body: "a".repeat(MAX_RESPONSE_BODY_BYTES + 1), version: 2 }, op, d.publicId, "document"), "too_large");
let threw = false;
await addDocumentNoteCore(env, d.publicId, { body: "x", version: 2 }, agent, "document").catch(() => (threw = true));
check("an agent can never author a document response", threw);

// Paging.
const page1 = await listDocumentNotesCore(env, d.publicId, { state: "all", limit: 2 });
const { decodeCursor } = await import("../src/pagination.ts");
const page2 = await listDocumentNotesCore(env, d.publicId, { state: "all", limit: 2, cursor: decodeCursor(page1.next_cursor) });
check("pages cover everything once", new Set([...page1.notes, ...page2.notes].map((x) => x.id)).size, 3);
check("the last page ends the walk", page2.next_cursor, null);

// Delete.
const waited = [];
const del = await deleteDocumentNoteCore(env, d.publicId, resp.note.id, (p) => waited.push(p));
await Promise.all(waited);
check("delete recounts", [del.ok, del.open_notes_for_agent], [true, 0]);
const event = META.db.prepare("select * from audit_events where kind = 'document_note_deleted'").get();
check("delete is audited: which note and whose, never its text", [event.document_id, JSON.parse(event.detail)], [
  d.publicId, { note_id: resp.note.id, via: "document", author_kind: "operator" },
]);
check("deleting it again", (await deleteDocumentNoteCore(env, d.publicId, resp.note.id)).code, "note_not_found");
await deleteDocumentNoteCore(env, d.publicId, reply.note.id);
await deleteDocumentNoteCore(env, d.publicId, fb.note.id);
check("last_note_at clears with the last note", row(d.id).l, null);

// Whose note it was outlives the note.
const theirs = await addDocumentNoteCore(env, d.publicId, { body: "to be deleted" }, agent);
await deleteDocumentNoteCore(env, d.publicId, theirs.note.id, (p) => waited.push(p));
await Promise.all(waited);
const whose = META.db.prepare("select agent_id, detail from audit_events where detail like ?").get(`%${theirs.note.id}%`);
check("a deleted agent note's author is in the ledger, apart from the acting principal", [whose.agent_id, JSON.parse(whose.detail)], [
  null, { note_id: theirs.note.id, via: "agent", author_kind: "agent", author_agent_id: AGENT },
]);

// A bounded read: the operator's open notes come first, whatever arrived after them.
const busy = makeDoc();
const at = (i) => `2026-02-01T00:00:${String(i).padStart(2, "0")}.000Z`;
const put = META.db.prepare(
  `insert into document_notes (id, document_id, created_at, via, author_kind, version_no, body, resolved_at) values (?, ?, ?, ?, ?, 2, ?, ?)`,
);
put.run("op-closed", busy.id, at(0), "operator", "operator", "x", at(1));
put.run("op-old", busy.id, at(1), "operator", "operator", "x", null);
put.run("op-doc", busy.id, at(2), "document", "operator", "x", null);
for (let i = 0; i < 25; i++) put.run(`ag-${String(i).padStart(2, "0")}`, busy.id, at(10 + i), "agent", "agent", "x", null);
META.db.prepare("update documents set open_notes_for_agent = 2, open_notes_for_operator = 25 where id = ?").run(busy.id);
const ctx = await readNotesForContextCore(env, busy.publicId, "open");
check("context read: the operator's open notes lead, newest first, then the rest newest first", ctx.notes.slice(0, 4).map((x) => x.id), [
  "op-doc", "op-old", "ag-24", "ag-23",
]);
check("context read: still capped, and the count is honest", [ctx.notes.length, ctx.notes_omitted], [20, 7]);
const ctxAll = await readNotesForContextCore(env, busy.publicId, "all");
check("a closed operator note has no priority", [ctxAll.notes.slice(0, 3).map((x) => x.id), ctxAll.notes_omitted], [["op-doc", "op-old", "ag-24"], 8]);
META.db.prepare("update document_notes set body = ? where document_id = ? and via = 'agent'").run("b".repeat(MAX_NOTE_BODY_BYTES), busy.id);
const ctxBig = await readNotesForContextCore(env, busy.publicId, "open");
check("large notes can't push them past the byte budget either", [ctxBig.notes.map((x) => x.id).slice(0, 2), ctxBig.notes.length + ctxBig.notes_omitted], [["op-doc", "op-old"], 27]);
const paged = await listDocumentNotesCore(env, busy.publicId, { state: "open", limit: 2 });
check("the paged list stays newest first", paged.notes.map((x) => x.id), ["ag-24", "ag-23"]);
// Neither side's open notes can push the other's off the Manage page.
for (let i = 0; i < 100; i++) put.run(`more-${i}`, busy.id, at(40), "agent", "agent", "x", null);
const crowded = await loadNotesPanel(env, busy.publicId);
check("panel: the operator's own open notes stay on it", ["op-doc", "op-old"].every((id) => crowded.open.some((x) => x.id === id)));
check("panel: it says some notes are not shown", crowded.more);
const quiet = makeDoc();
put.run("q-agent", quiet.id, at(0), "agent", "agent", "x", null);
for (let i = 0; i < 100; i++) put.run(`q-${i}`, quiet.id, at(1), "document", "operator", "x", null);
check("panel: nor do the operator's push an agent's off", (await loadNotesPanel(env, quiet.publicId)).open.some((x) => x.id === "q-agent"));

// The cap: an agent in a loop can't take the operator's room.
const full = makeDoc();
const ins = META.db.prepare(
  `insert into document_notes (id, document_id, created_at, via, author_kind, version_no, body) values (?, ?, '2026-01-01T00:00:00.000Z', 'agent', 'agent', 1, 'x')`,
);
for (let i = 0; i < MAX_NOTES_AGENT; i++) ins.run(`f-${i}`, full.id);
check("an agent hits its cap", await refuse({ body: "x" }, agent, full.publicId), "notes_full");
check("the operator still gets through", (await addDocumentNoteCore(env, full.publicId, { body: "stop" }, op)).ok);
for (let i = MAX_NOTES_AGENT + 1; i < MAX_NOTES_OPERATOR; i++) ins.run(`f-${i}`, full.id);
check("up to the operator's own cap", await refuse({ body: "x" }, op, full.publicId), "notes_full");

// Filter + stat + revoke.
const listed = async (q) => {
  const p = parseHttpListParams(new URL(`https://x/d?${q}`));
  return p.ok ? (await listDocumentsCore(env, p)).documents.map((x) => x.public_id) : p.code;
};
const fresh = makeDoc();
await addDocumentNoteCore(env, fresh.publicId, { body: "please fix" }, op);
check("open_notes=for_agent", (await listed("open_notes=for_agent")).includes(fresh.publicId));
check("open_notes=for_operator excludes it", !(await listed("open_notes=for_operator")).includes(fresh.publicId));
check("an unknown value is refused", await listed("open_notes=mine"), "bad_request");
check("the console count and the filter agree", await countDocumentsAwaitingOperatorCore(env), (await listed("open_notes=for_operator")).length);
await revokeDocumentCore(env, fresh.publicId);
check("revoke purges the notes", META.db.prepare("select count(*) c from document_notes where document_id = ?").get(fresh.id).c, 0);
check("and zeroes the counters", [row(fresh.id).a, row(fresh.id).o, row(fresh.id).l], [0, 0, null]);
check("a revoked document takes no notes", await refuse({ body: "x" }, op, fresh.publicId), "not_found");
// Every reader above checks for a revoke first, so only an INSERT that checks again
// stops a note landing between the two: a revoke that commits just before the batch.
// `version` is named because a revoke nulls `current_ver`, which would refuse it anyway.
const raced = makeDoc();
const racingEnv = {
  ...env,
  META: {
    ...META,
    batch: async (stmts) => {
      await revokeDocumentCore(env, raced.publicId);
      return META.batch(stmts);
    },
  },
};
const lost = await addDocumentNoteCore(racingEnv, raced.publicId, { body: "x", version: 2 }, op);
check("a revoke that wins the race refuses the note", lost.code, "not_found");
check("and leaves no note behind it", META.db.prepare("select count(*) c from document_notes where document_id = ?").get(raced.id).c, 0);
check("and lists none", (await listDocumentNotesCore(env, fresh.publicId, { state: "all", limit: 5 })).code, "not_found");

// ----- 3. the HTTP doors -----------------------------------------------------

const SECRET = "b".repeat(43);
const KEY = `awh_abcdefgh.${SECRET}`;
META.db
  .prepare("insert into agent_keys (id, agent_id, key_prefix, key_hash) values (?, ?, 'abcdefgh', ?)")
  .run("33333333-3333-4333-8333-333333333333", AGENT, await hmacSha256Hex(SECRET, PEPPER));
const agentBearer = { authorization: `Bearer ${KEY}` };
const http = makeDoc("public");
const url = `https://slopcafe.test/d/${http.publicId}/notes`;
const csrf = mintCsrfNonce();
const cookie = `awh_session=${await mintSessionCookieValue(OPERATOR_TOKEN, "1", Date.now(), 3600, csrf)}`;
const post = (u, headers, body) =>
  new Request(u, { method: "POST", headers: { "content-type": "application/json", ...headers }, body: JSON.stringify(body) });
const status = async (r) => {
  const j = await r.json();
  return `${r.status} ${j.error ?? "ok"}`;
};
const bearer = { authorization: `Bearer ${OPERATOR_TOKEN}` };

check("anonymous list", await status(await listNotes(http.publicId, new Request(url), env)), "401 unauthorized");
check("anonymous add", await status(await addNote(http.publicId, post(url, {}, { body: "x" }), env)), "401 unauthorized");
check("cookie without the nonce", await status(await addNote(http.publicId, post(url, { cookie }, { body: "x" }), env)), "403 csrf_failed");
check(
  "a bad key never falls through to the cookie",
  await status(await addNote(http.publicId, post(url, { cookie, "x-csrf-token": csrf, authorization: "Bearer awh_abcdefgh.wrong" }, { body: "x" }), env)),
  "401 unauthorized",
);
const viaKey = await (await addNote(http.publicId, post(url, { ...agentBearer, cookie }, { body: "from an agent" }), env)).json();
check("an agent key is recorded as that agent, even beside an operator cookie", [viaKey.note?.via, viaKey.note?.author_id], ["agent", AGENT]);
const viaCookie = await addNote(http.publicId, post(url, { cookie, "x-csrf-token": csrf }, { body: "hi" }), env);
const viaCookieBody = await viaCookie.json();
check("cookie with the nonce", [viaCookie.status, viaCookieBody.note?.via], [201, "operator"]);
check("add response matches the contract", AddNoteResponseSchema.safeParse(viaCookieBody).success);
check("via can't be claimed", await status(await addNote(http.publicId, post(url, bearer, { body: "x", via: "document" }), env)), "400 bad_request");
check("not JSON", await status(await addNote(http.publicId, new Request(url, { method: "POST", headers: bearer, body: "{" }), env)), "400 bad_json");
const list = await (await listNotes(http.publicId, new Request(url, { headers: bearer }), env)).json();
check("list response matches the contract", ListNotesResponseSchema.safeParse(list).success);
check("a list of notes says in-band that its text is untrusted", list.notes_untrusted, true);
check("bad state", await status(await listNotes(http.publicId, new Request(`${url}?state=closed`, { headers: bearer }), env)), "400 bad_request");

const respond = `https://slopcafe.test/d/${http.publicId}/respond`;
const rung3 = {
  ...env,
  APP_ORIGIN: "https://slopcafe.test",
  CONTENT_ORIGIN: "https://content.test",
  ORIGIN_LABEL_KEY: "k".repeat(48),
  ALLOW_DOCUMENT_SCRIPTS: "true",
};
const signed = { cookie, "x-csrf-token": csrf };
const save = (e, h, b = { body: "answers", version: 2 }) => respondFromDocument(http.publicId, post(respond, h, b), e);
check("respond: scripts off", await status(await save(env, signed)), "404 not_found");
check("respond: a program can't use it", await status(await save(rung3, bearer)), "401 unauthorized");
check("respond: nor an agent", await status(await save(rung3, agentBearer)), "401 unauthorized");
check("respond: anonymous", await status(await save(rung3, {})), "401 unauthorized");
check("respond: no nonce", await status(await save(rung3, { cookie })), "403 csrf_failed");
check("respond: version is required", await status(await save(rung3, signed, { body: "x" })), "400 bad_request");
check("respond: it can't resolve", await status(await save(rung3, signed, { body: "x", version: 2, resolves: viaCookieBody.note.id })), "400 bad_request");
const saved = await (await save(rung3, signed)).json();
check("respond: saved as via document at the version on screen", [saved.note?.via, saved.note?.version], ["document", 2]);

check("agents can't dismiss", await status(await resolveNote(http.publicId, saved.note.id, new Request(url, { method: "POST", headers: agentBearer }), env)), "401 unauthorized");
check("agents can't delete", await status(await deleteNote(http.publicId, saved.note.id, new Request(url, { method: "DELETE", headers: agentBearer }), env, () => {})), "401 unauthorized");
check("operator deletes", await status(await deleteNote(http.publicId, saved.note.id, new Request(url, { method: "DELETE", headers: bearer }), env, () => {})), "200 ok");

// ----- the Manage page's panel -------------------------------------------------

const formOf = (fields) => {
  const f = new FormData();
  for (const [k, v] of Object.entries(fields)) f.set(k, v);
  return f;
};
const RLO = String.fromCodePoint(0x202e);
const evil = `</pre><script>alert(1)</script>"txt`;
const hostile = await addDocumentNoteCore(
  env,
  http.publicId,
  { body: evil, data: { "<img src=x onerror=1>": evil } },
  { kind: "agent", agentId: AGENT },
);
check("hostile note stored as written", hostile.note?.body, evil);
// The input rule refuses an override now; the page must not depend on that.
META.db.prepare("update document_notes set body = ? where id = ?").run(`${evil}${RLO}`, hostile.note.id);
const panel = await loadNotesPanel(env, http.publicId);
const html = renderNotesPanel(http.publicId, 2, "nonce", panel, { body: "</textarea><b>x", resolves: null });
check("panel: no note text becomes markup", /<script|<img|<b>x|<\/textarea><b/.test(html), false);
check("panel: a bidi override is shown, not obeyed", [html.includes(RLO), html.includes("[U+202E]")], [false, true]);
check("panel: every form carries the nonce", html.match(/<form /g).length, html.match(/name="csrf_token" value="nonce"/g).length);
check("panel: a refused draft comes back", html.includes("&lt;/textarea&gt;&lt;b&gt;x</textarea>"));
check("panel: the alert counts what waits for the operator", renderNotesAlert(panel).includes(`${panel.open_notes_for_operator} note`));
check("panel: no alert when nothing waits", renderNotesAlert({ ...panel, open_notes_for_operator: 0 }), "");
const refused = await applyNotesForm(env, http.publicId, formOf({ action: "add", body: "é".repeat(MAX_NOTE_BODY_BYTES), version: "2" }), () => {});
check("form: over the limit keeps the text", [refused.ok, refused.status, refused.draft?.body.length], [false, 413, MAX_NOTE_BODY_BYTES]);
const viaForm = await applyNotesForm(env, http.publicId, formOf({ action: "add", body: "ok", version: "1", resolves: hostile.note.id }), () => {});
check("form: answer", [viaForm.ok, viaForm.status], [true, 200]);
const late = await applyNotesForm(env, http.publicId, formOf({ action: "add", body: "me too", version: "1", resolves: hostile.note.id }), () => {});
check("form: a late answer falls back to the main form", [late.status, late.draft], [409, { body: "me too", resolves: null }]);
check("form: unknown action", (await applyNotesForm(env, http.publicId, formOf({ action: "promote" }), () => {})).status, 400);

if (fails > 0) {
  console.log(`\n${fails} notes test(s) FAILED`);
  process.exit(1);
}
console.log("\nall notes tests passed");
