// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Properties of the 4.0 read/write surfaces that a wire test can't see: that a
// refusal is decided BEFORE storage is touched, what one anonymous request may
// make the Worker read, that a revoked document's bytes stay unreachable even
// when they are still in R2, that the largest inputs stay inside the output caps,
// that a restore file can't attribute a note to someone who didn't write it, and
// that migration 0023 applies to a database already holding rows.
//
// The handlers reach the WASM sanitizer, so they are bundled here the way
// test/mcp-input-limits.test.mjs does it, then run against real SQLite with the
// real migrations and an in-memory R2. The wire half is test/e2e/refusals.sh.

import { mkdtemp, rm } from "node:fs/promises";
import { readdirSync, readFileSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { build } from "esbuild";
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

const temp = await mkdtemp(join(tmpdir(), "slopcafe-guards-"));
let m;
try {
  const outfile = join(temp, "bundle.mjs");
  await build({
    stdin: {
      contents: `
        export { serveDiff } from "./src/serve-diff.ts";
        export { serveManageDiff, serveManageSource } from "./src/manage-diff.ts";
        export { serveMarkdown, serveMarkdownBySlug } from "./src/serve-markdown.ts";
        export { addNote, deleteNote, listNotes, resolveNote, respondFromDocument } from "./src/notes-http.ts";
        export { publishDocumentCore, updateDocumentCore } from "./src/document-write.ts";
        export { addDocumentNoteCore } from "./src/document-notes.ts";
        export { exportBackupPage, restoreBackupCore } from "./src/backup.ts";
        export { parseBackupNdjson } from "./src/backup-format.ts";
        export { mintCsrfNonce, mintSessionCookieValue } from "./src/session.ts";
      `,
      resolveDir: fileURLToPath(new URL("..", import.meta.url)),
      loader: "ts",
    },
    outfile, bundle: true, format: "esm", platform: "node", conditions: ["workerd"], target: "node22",
    loader: { ".html": "text", ".md": "text", ".wasm": "binary" },
  });
  m = await import(pathToFileURL(outfile));
} finally {
  await rm(temp, { recursive: true, force: true });
}

// ----- fixtures ----------------------------------------------------------------

const ORIGIN = "https://slopcafe.example";
const OPERATOR_TOKEN = "operator-token-for-guard-tests-0123456789";
const op = { kind: "operator" };
const io = { d1: 0, r2: 0 };
const META = createD1();
const blobs = new Map();
const env = {
  META: { ...META, prepare: (sql) => (io.d1++, META.prepare(sql)) },
  DOCS: {
    put: async (k, v) => void blobs.set(k, typeof v === "string" ? new TextEncoder().encode(v) : new Uint8Array(v)),
    get: async (k) => {
      io.r2++;
      const b = blobs.get(k);
      return b === undefined ? null : { arrayBuffer: async () => b.slice().buffer, text: async () => new TextDecoder().decode(b), body: new Response(b).body, size: b.length };
    },
    // Deliberately does nothing: revoked bytes are "still there", so only the
    // read path can be what hides them.
    delete: async () => {},
  },
  HMAC_PEPPER: "pepper-for-guard-tests-0123456789",
  OPERATOR_TOKEN,
  STORAGE_CAP_BYTES: "2147483648",
};
const cost = async (f) => {
  io.d1 = io.r2 = 0;
  const res = await f();
  return { res, d1: io.d1, r2: io.r2 };
};
const publish = async (html, visibility, opts = {}) => {
  const r = await m.publishDocumentCore(env, html, op, ORIGIN, "html", opts, visibility);
  if (!r.ok) throw new Error(`publish: ${r.code}`);
  return r.public_id;
};
const update = async (id, html) => {
  const r = await m.updateDocumentCore(env, id, html, null, op, ORIGIN, "html");
  if (!r.ok) throw new Error(`update: ${r.code}`);
};
const req = (path, init) => new Request(ORIGIN + path, init);
const bearer = { headers: { authorization: `Bearer ${OPERATOR_TOKEN}` } };
const csrf = m.mintCsrfNonce();
const cookie = `awh_session=${await m.mintSessionCookieValue(OPERATOR_TOKEN, "1", Date.now(), 3600, csrf)}; awh_csrf=${csrf}`;
const browser = { headers: { cookie } };

const PUB = await publish("<h1>Public</h1><p>first</p>", "public", { slug: "guard-pub" });
await update(PUB, "<h1>Public</h1><p>STAGED</p>");
const PRIV = await publish("<h1>Private</h1><p>first</p>", "private", { slug: "guard-priv" });
await update(PRIV, "<h1>Private</h1><p>second</p>");
const DEAD = await publish("<h1>Dead</h1><p>DEADBYTES one</p>", "public");
await update(DEAD, "<h1>Dead</h1><p>DEADBYTES two</p>");
META.db.prepare("update documents set revoked_at = '2026-01-01T00:00:00.000Z' where public_id = ?").run(DEAD);
const GHOST = "ZZZZZZZZZZZZZZZZZZZZZZ";
const STATES = { public: PUB, private: PRIV, revoked: DEAD, nonexistent: GHOST };

// ----- 1. a refused caller costs no storage access ---------------------------------

const NOTE_ID = "33333333-3333-4333-8333-333333333333";
const json = (method) => ({ method, body: "{", headers: {} });
const DOORS = {
  "GET /diff": [401, (id, i) => m.serveDiff(id, req(`/d/${id}/diff?from=1&to=2`, i), env)],
  "GET /notes": [401, (id, i) => m.listNotes(id, req(`/d/${id}/notes`, i), env)],
  "POST /notes": [401, (id, i) => m.addNote(id, req(`/d/${id}/notes`, { ...json("POST"), ...i }), env)],
  "POST /respond": [401, (id, i) => m.respondFromDocument(id, req(`/d/${id}/respond`, { ...json("POST"), ...i }), env)],
  "POST note resolve": [401, (id, i) => m.resolveNote(id, NOTE_ID, req("/", { method: "POST", ...i }), env)],
  "DELETE note": [401, (id, i) => m.deleteNote(id, NOTE_ID, req("/", { method: "DELETE", ...i }), env, () => {})],
  "GET /manage/diff": [200, (id, i) => m.serveManageDiff(id, req(`/d/${id}/manage/diff?from=1&to=2`, i), env)],
  "GET /manage/source": [200, (id, i) => m.serveManageSource(id, req(`/d/${id}/manage/source?version=1`, i), env)],
};
for (const [door, [status, call]] of Object.entries(DOORS)) {
  for (const [who, init] of [["no credential", {}], ["a forged session", { headers: { cookie: "awh_session=e30.AAAA; awh_csrf=x" } }]]) {
    const seen = [];
    for (const id of Object.values(STATES)) {
      const { res, d1, r2 } = await cost(() => call(id, init));
      seen.push([res.status, d1, r2]);
    }
    check(`${door}: ${who} → ${status}, no D1, no R2, whatever the document`, seen, Object.keys(STATES).map(() => [status, 0, 0]));
  }
}
for (const door of ["GET /manage/diff", "GET /manage/source"]) {
  const res = await DOORS[door][1](PUB, {});
  const csp = res.headers.get("content-security-policy") ?? "";
  check(`${door}: the signed-out card has a CSP, no script and no form`, [csp.includes("default-src 'none'"), /<script|<form/i.test(await res.text())], [true, false]);
}

// ----- 2. what one anonymous request may cost ----------------------------------------

const twin = (id, headers = {}) => cost(() => m.serveMarkdown(id, req(`/d/${id}.md`, { headers }), env));
const slugTwin = (s) => cost(() => m.serveMarkdownBySlug(s, req(`/s/${s}.md`), env));
const spent = (c) => [c.res.status, c.d1, c.r2];
const ok = await twin(PUB);
check("twin: a hit reads one row and one blob", spent(ok), [200, 1, 1]);
const etag = ok.res.headers.get("etag");
const text = await ok.res.text();
check("twin: serves the promoted version only", [text.includes("first"), text.includes("STAGED")], [true, false]);
// (The random id is taken out first: one in a hundred contains "v2" itself.)
check("twin: no header mentions the newer version", [...ok.res.headers].filter(([k, v]) => /current|v2|note/i.test(`${k}: ${v}`.replaceAll(PUB, "<id>"))), []);
check("twin: a 304 reads one row, no blob", spent(await twin(PUB, { "if-none-match": etag })), [304, 1, 0]);
check("twin: a private document reads one row, no blob", spent(await twin(PRIV)), [404, 1, 0]);
check("twin: a private document is not a 304 either", spent(await twin(PRIV, { "if-none-match": "*" })), [404, 1, 0]);
check("twin: a revoked document whose bytes are still in R2", spent(await twin(DEAD)), [404, 1, 0]);
check("twin: a malformed id reads nothing", spent(await twin("nope")), [404, 0, 0]);
// The body is cached per isolate; the row that decides access never is.
check("twin: a repeat hit reads its row again, and no blob", spent(await twin(PUB)), [200, 1, 0]);
const bySlug = await slugTwin("guard-pub");
check("twin by slug: a hit reads two rows and shares the cached body", spent(bySlug), [200, 2, 0]);
const slugText = await bySlug.res.text();
check(
  "twin by slug: the header block is this request's own",
  [slugText.includes(`${ORIGIN}/s/guard-pub`), text.includes(`${ORIGIN}/s/guard-pub`), slugText.includes("first")],
  [true, false, true],
);
{
  const id = await publish("<h1>Cached</h1><p>CACHEDBYTES</p>", "public");
  const row = (col, value) => META.db.prepare(`update documents set ${col} = ? where public_id = ?`).run(value, id);
  check("cache: filled by the first hit", [spent(await twin(id)), spent(await twin(id))], [[200, 1, 1], [200, 1, 0]]);
  row("visibility", "private");
  const flipped = await twin(id);
  const ghost = await twin(GHOST);
  check("cache: made private, the text is gone at once", spent(flipped), [404, 1, 0]);
  check("cache: …with the same refusal as a missing document", await flipped.res.text(), await ghost.res.text());
  row("visibility", "public");
  row("revoked_at", "2026-01-01T00:00:00.000Z");
  check("cache: revoked, likewise", spent(await twin(id)), [404, 1, 0]);
  row("revoked_at", null);
  // A corpus restore can put other bytes under the same version number.
  blobs.set("restored/v1-key", new TextEncoder().encode("<p>RESTORED</p>"));
  META.db.prepare("update versions set r2_key = 'restored/v1-key' where document_id = (select id from documents where public_id = ?)").run(id);
  const again = await twin(id);
  const now = await again.res.text();
  check("cache: other bytes under the same version number are read", [spent(again), now.includes("RESTORED"), now.includes("CACHEDBYTES")], [[200, 1, 1], true, false]);
}
check("twin by slug: a private document costs no blob", spent(await slugTwin("guard-priv")), [404, 2, 0]);
check("twin by slug: an unknown slug costs no blob", spent(await slugTwin("guard-none")), [404, 2, 0]);
check("twin by slug: an invalid slug reads nothing", spent(await slugTwin("Not A Slug")), [404, 0, 0]);

// ----- 3. revoked bytes are unreachable for credentialed readers too --------------------

for (const view of ["markdown", "html", "source"]) {
  const q = view === "source" ? "representation=source" : `format=${view}`;
  const a = await cost(() => m.serveDiff(DEAD, req(`/d/${DEAD}/diff?from=1&to=2&${q}`, bearer), env));
  const b = await cost(() => m.serveManageDiff(DEAD, req(`/d/${DEAD}/manage/diff?from=1&to=2&view=${view}`, browser), env));
  const c = await cost(() => m.serveManageSource(DEAD, req(`/d/${DEAD}/manage/source?version=1&view=${view}`, browser), env));
  check(`revoked: diff, review and source pages (${view}) → 404 without reading a blob`, [a, b, c].map((x) => [x.res.status, x.r2]), [[404, 0], [404, 0], [404, 0]]);
  check(`revoked: ...and no bytes (${view})`, (await Promise.all([a, b, c].map((x) => x.res.text()))).some((t) => t.includes("DEADBYTES")), false);
}

// ----- 4. the largest inputs stay inside the caps ----------------------------------------

{
  // Two ~5 MB versions sharing nothing, many short lines and one long one.
  const rows = (s) => { let o = ""; for (let i = 0; o.length < 3_000_000; i++) o += `<p>${s}${i * 7919 % 100003}</p>`; return o; };
  const big = await publish(rows("a") + `<p>${"x ".repeat(900_000)}</p>`, "private");
  await update(big, rows("b") + `<p>${"y ".repeat(900_000)}</p>`);
  for (const q of ["", "&format=html", "&representation=source"]) {
    const res = await m.serveDiff(big, req(`/d/${big}/diff?from=1&to=2${q}`, bearer), env);
    const raw = await res.text();
    const d = JSON.parse(raw);
    check(`largest documents: diff${q || " (markdown)"} says it is truncated and stays small`, [res.status, d.truncated, d.truncated_by.length > 0, raw.length < 600_000], [200, true, true, true]);
  }
  const page = await (await m.serveManageDiff(big, req(`/d/${big}/manage/diff?from=1&to=2&view=html`, browser), env)).text();
  check("largest documents: the review page says so too", [/not the complete diff|differ too much|too large/i.test(page), page.length < 40_000_000], [true, true]);
}
{
  // Source made of characters the page draws as markers: a comment, so the
  // render stays tiny and nothing else limits it.
  const id = await publish(`<p>hi</p><!--${"\u0001".repeat(5_000_000)}-->`, "private");
  const res = await m.serveManageSource(id, req(`/d/${id}/manage/source`, browser), env);
  check("largest documents: view-source can't be inflated past what an isolate holds", [res.status, (await res.text()).length < 64 * 1024 * 1024], [200, true]);
}

// ----- 5. a note's attribution survives a restore, and can't be invented by one -------------

{
  const AGENT = "11111111-1111-4111-8111-111111111111";
  META.db.prepare("insert into agents (id, name) values (?, 'writer')").run(AGENT);
  const id = await publish("<p>noted</p>", "private");
  await m.addDocumentNoteCore(env, id, { body: "from the agent" }, { kind: "agent", agentId: AGENT, clientId: "client-1" });
  await m.addDocumentNoteCore(env, id, { body: "from the operator" }, op);
  const stored = () => META.db.prepare("select body, via, author_kind, author_agent_id, author_client_id from document_notes order by body").all().map((r) => ({ ...r }));
  const before = stored();
  const lines = [];
  let cursor = null;
  for await (const l of m.exportBackupPage(env, cursor, 200, ORIGIN)) lines.push(l);
  const docId = META.db.prepare("select id from documents where public_id = ?").get(id).id;
  const unit = lines.map((l) => JSON.parse(l)).filter((r) => (r.kind === "document" && r.id === docId) || r.document_id === docId);
  const restore = async (edit) => {
    const nd = unit.map((r) => JSON.stringify(r.kind === "document_note" ? edit(r) : r)).join("\n");
    return m.restoreBackupCore(env, m.parseBackupNdjson(nd), { mode: "apply", onConflict: "replace" }, ORIGIN);
  };
  const same = await restore((r) => r);
  check("restore: an unedited unit applies and changes no attribution", [same.ok, stored()], [true, before]);
  for (const [name, via, patch] of [
    ["an operator note carrying an agent's id", "operator", { author_agent_id: AGENT }],
    ["an operator note carrying an OAuth client", "operator", { author_client_id: "client-1" }],
    ["an agent note naming no agent", "agent", { author_agent_id: null }],
    ["an agent note relabelled as the operator's", "agent", { via: "operator" }],
  ]) {
    const r = await restore((n) => (n.via === via ? { ...n, ...patch } : n));
    check(`restore: ${name} is refused and nothing is written`, [r.ok, stored()], [false, before]);
  }
}

// ----- 6. migration 0023 over a database that already holds rows --------------------------------

{
  const db = new DatabaseSync(":memory:");
  const dir = fileURLToPath(new URL("../migrations/", import.meta.url));
  const files = readdirSync(dir).filter((n) => n.endsWith(".sql")).sort();
  const at = files.findIndex((f) => f.startsWith("0023_"));
  for (const f of files.slice(0, at)) db.exec(readFileSync(dir + f, "utf8"));
  db.exec("pragma foreign_keys = on");
  db.exec(`
    insert into agents (id, name) values ('a1', 'writer');
    insert into documents (id, public_id, created_by, visibility, updated_at) values
      ('d1', 'AAAAAAAAAAAAAAAAAAAAAA', 'a1', 'private', '2026-01-02T00:00:00.000Z'),
      ('d2', 'BBBBBBBBBBBBBBBBBBBBBB', null, 'public', '2026-01-03T00:00:00.000Z');
    insert into audit_events (id, at, kind, principal_kind, agent_id, client_id, key_id, document_id, outcome, detail, request_id) values
      ('e1', '2026-01-01T00:00:00.000Z', 'document_revoked', 'operator', null, null, null, 'AAAAAAAAAAAAAAAAAAAAAA', 'ok', '{"n":1}', 'ray1'),
      ('e2', '2026-01-02T00:00:00.000Z', 'mcp_auth_failed', 'agent', 'a1', 'c1', 'k1', null, 'denied', null, null);
  `);
  const rows = (sql) => db.prepare(sql).all().map((r) => ({ ...r }));
  const docCols = rows("select name from pragma_table_info('documents')").map((c) => `"${c.name}"`).join(",");
  const docs = rows(`select ${docCols} from documents order by id`);
  const events = rows("select * from audit_events order by id");
  db.exec("begin");
  for (const f of files.slice(at)) db.exec(readFileSync(dir + f, "utf8"));
  db.exec("commit");
  check("0023: every document row is unchanged", rows(`select ${docCols} from documents order by id`), docs);
  check("0023: every ledger row survives the rebuild verbatim", rows("select * from audit_events order by id").map((r) => ({ ...r })), events);
  check("0023: existing documents have no notes waiting", rows("select distinct open_notes_for_agent a, open_notes_for_operator o, last_note_at l from documents"), [{ a: 0, o: 0, l: null }]);
  check("0023: foreign keys and integrity check clean", [rows("pragma foreign_key_check"), rows("pragma integrity_check")], [[], [{ integrity_check: "ok" }]]);
  check("0023: the ledger's index is back", rows("select name from sqlite_master where type = 'index' and tbl_name = 'audit_events' and sql is not null").map((r) => r.name), ["audit_events_at"]);
  check(
    "0023: a note's attribution columns have no foreign key, so deleting an agent can't erase them",
    rows("select \"from\", \"table\" from pragma_foreign_key_list('document_notes')"),
    [{ from: "document_id", table: "documents" }],
  );
}

if (fails > 0) {
  console.log(`\n${fails} surface-guard test(s) FAILED`);
  process.exit(1);
}
console.log("\nall surface-guard tests passed");
