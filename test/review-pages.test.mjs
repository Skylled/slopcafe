// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// The operator's review → publish path: what the review pages show is what the
// "Make public" button publishes, and a diff says so when it leaves something
// out. Bundled handlers over real SQLite and the real sanitizer WASM, like
// test/surface-guards.test.mjs; the wire half is test/e2e/diff.sh.

import { mkdtemp, rm } from "node:fs/promises";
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

const temp = await mkdtemp(join(tmpdir(), "slopcafe-review-"));
let m;
try {
  const outfile = join(temp, "bundle.mjs");
  await build({
    stdin: {
      contents: `
        export { serveDiff } from "./src/serve-diff.ts";
        export { serveManageDiff, serveManageSource } from "./src/manage-diff.ts";
        export { serveManagePage, handleVisibilityForm } from "./src/manage.ts";
        export { publishDocumentCore, updateDocumentCore } from "./src/document-write.ts";
        export { promoteVersionCore } from "./src/document-lifecycle.ts";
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
const OPERATOR_TOKEN = "operator-token-for-review-tests-0123456789";
const op = { kind: "operator" };
const META = createD1();
const blobs = new Map();
const env = {
  META,
  DOCS: {
    put: async (k, v) => void blobs.set(k, typeof v === "string" ? new TextEncoder().encode(v) : new Uint8Array(v)),
    get: async (k) => {
      const b = blobs.get(k);
      return b === undefined ? null : { arrayBuffer: async () => b.slice().buffer, text: async () => new TextDecoder().decode(b), body: new Response(b).body, size: b.length };
    },
    delete: async () => {},
  },
  HMAC_PEPPER: "pepper-for-review-tests-0123456789",
  OPERATOR_TOKEN,
  STORAGE_CAP_BYTES: "2147483648",
};
const publish = async (versions, format = "html") => {
  const r = await m.publishDocumentCore(env, versions[0], op, ORIGIN, format, {}, "private");
  if (!r.ok) throw new Error(`publish: ${r.code}`);
  for (const v of versions.slice(1)) await update(r.public_id, v, format);
  return r.public_id;
};
const update = async (id, body, format = "html") => {
  const r = await m.updateDocumentCore(env, id, body, null, op, ORIGIN, format);
  if (!r.ok) throw new Error(`update: ${r.code}`);
};
const csrf = m.mintCsrfNonce();
const cookie = `awh_session=${await m.mintSessionCookieValue(OPERATOR_TOKEN, "1", Date.now(), 3600, csrf)}; awh_csrf=${csrf}`;
const browser = { headers: { cookie } };
const bearer = { headers: { authorization: `Bearer ${OPERATOR_TOKEN}` } };
const req = (path, init) => new Request(ORIGIN + path, init);
const text = async (res) => (await res).text();

const manage = (id, query = "", init = browser) => text(m.serveManagePage(id, req(`/d/${id}/manage${query}`, init), env));
const diffPage = (id, query = "") => text(m.serveManageDiff(id, req(`/d/${id}/manage/diff${query}`, browser), env));
const sourcePage = (id, query = "") => text(m.serveManageSource(id, req(`/d/${id}/manage/source${query}`, browser), env));
const diffJson = async (id, query = "") => {
  const res = await m.serveDiff(id, req(`/d/${id}/diff${query}`, bearer), env);
  return { ...(await res.json()), http: res.status };
};
const flip = async (id, reviewed) => {
  const body = new URLSearchParams({ csrf_token: csrf, visibility: "public", ...(reviewed ? { reviewed_version: reviewed } : {}) });
  const res = await m.handleVisibilityForm(id, req(`/d/${id}/visibility`, { method: "POST", headers: { cookie, "content-type": "application/x-www-form-urlencoded" }, body }), env);
  return { status: res.status, html: await res.text() };
};
const field = (html) => /name="reviewed_version" value="([^"]*)"/.exec(html)?.[1] ?? null;
const button = (html) => /<button type="submit">(Make [^<]*)<\/button>/.exec(html)?.[1] ?? null;
const warnings = (html) => [...html.matchAll(/<p class="notice warn">(.*?)<\/p>/g)].map((x) => x[1]).join("\n");
const backLink = (html) => /<a href="([^"]*)">← Manage/.exec(html)?.[1] ?? null;
const added = (html) => [...html.matchAll(/<div class="add">.*?<\/i><i>\d*<\/i>(.*?)<\/div>/g)].map((x) => x[1]);
const row = (id) => ({ ...META.db.prepare("select visibility, published_ver from documents where public_id = ?").get(id) });

// ----- 1. the reviewed version travels from the review page to the button ------------

{
  const id = await publish(["<p>one</p>", "<p>two</p>"]);
  check("diff page: Manage link names the version it showed", backLink(await diffPage(id, "?from=1&to=2")), `/d/${id}/manage?reviewed=2`);
  check("source page: so does its Manage link", backLink(await sourcePage(id, "?version=1")), `/d/${id}/manage?reviewed=1`);

  let html = await manage(id, "?reviewed=2");
  check("reviewed is current: form carries it, no warning", [field(html), button(html), warnings(html)], ["2", "Make public (publishes v2)", ""]);
  html = await manage(id);
  check("no review named: the form carries the version the button names", [field(html), button(html)], ["2", "Make public (publishes v2)"]);

  await update(id, "<p>three</p>");
  html = await manage(id, "?reviewed=2");
  check("a newer version arrived: the form still carries the reviewed one", field(html), "2");
  check("...the page says so, and links what changed since", [warnings(html).includes("v3 is newer than the v2 you reviewed"), warnings(html).includes(`/d/${id}/manage/diff?from=2&amp;to=3`)], [true, true]);

  const refused = await flip(id, field(html));
  check("...the click is refused and nothing is published", [refused.status, row(id)], [409, { visibility: "private", published_ver: null }]);
  check("...and the page it answers with still doesn't offer the unread version", [field(refused.html), (await flip(id, field(refused.html))).status, row(id).published_ver], ["2", 409, null]);

  html = await manage(id, "?reviewed=3");
  check("reviewing the newer version publishes exactly that", [(await flip(id, field(html))).status, row(id)], [200, { visibility: "public", published_ver: 3 }]);
  html = await manage(id, "?reviewed=2");
  check("a public document's form is unaffected", [field(html), button(html), warnings(html)], [null, "Make private", ""]);
}
{
  const id = await publish(["<p>one</p>", "<p>two</p>"]);
  const plain = await manage(id);
  for (const bad of ["0", "-1", "3", "1.5", "1e0", "+1", "x", "", "99999999999999999999", "%22%3E%3Cscript%3E"]) {
    check(`?reviewed=${bad} is ignored`, (await manage(id, `?reviewed=${bad}`)) === plain);
  }
  const card = await manage(id, "?reviewed=2", {});
  check("signed out: the sign-in link comes back to the reviewed version", card.includes(encodeURIComponent(`/d/${id}/manage?reviewed=2`)));
  check("signed out: a malformed value is dropped", await manage(id, "?reviewed=%22%3E", {}), await manage(id, "", {}));

  await m.promoteVersionCore(env, id, 1);
  const html = await manage(id, "?reviewed=2");
  check("a staged version: the button names THAT one", [button(html), field(html)], ["Make public (publishes v1)", null]);
}

// ----- 2. nothing published: the whole document is what would become public -----------

{
  const id = await publish(["<p>FIRST SECRET</p>", "<p>FIRST SECRET</p>\n<p>second</p>", "<p>FIRST SECRET</p>\n<p>second</p>\n<p>third</p>"]);
  let html = await diffPage(id);
  check("review default: every paragraph shows as added", added(html), ["+FIRST SECRET", "+", "+second", "+", "+third"]);
  check("...against an empty document, and says why", [html.includes("<h1>Review changes: empty → v3</h1>"), html.includes("Nothing is published yet")], [true, true]);
  check("...with that choice selected in the picker", html.includes(`<option value="0" selected>empty</option>`));
  check("...and no invented version link", /\/v\/0"|version=0/.test(html), false);
  html = await diffPage(id, "?from=2&to=3");
  check("an earlier version can still be chosen", added(html), ["+", "+third"]);
  const history = await manage(id);
  check("Manage links the full review of each version", [1, 2, 3].map((n) => history.includes(`/d/${id}/manage/diff?from=0&amp;to=${n}"`)), [true, true, true]);

  const d = await diffJson(id, "?from=0");
  check("API: from=0 compares with nothing", [d.http, d.from.version, d.from.title, d.to.version, d.added, d.removed, d.unified.startsWith("--- empty\n+++ v3\n@@ -0,0 +1,5 @@\n")], [200, 0, null, 3, 5, 0, true]);
  check("API: ...in every representation", await Promise.all(["&format=html", "&representation=source"].map(async (q) => (await diffJson(id, `?from=0${q}`)).unified.includes("+<p>FIRST SECRET</p>"))), [true, true]);
  check("API: the default base is unchanged", (await diffJson(id)).from.version, 2);
  check("API: to=0 is still refused", (await diffJson(id, "?to=0")).http, 400);

  await m.promoteVersionCore(env, id, 1);
  check("once something is published, that is the base again", (await diffPage(id)).includes("v1 → v3"));
  check("...and Manage stops offering the full review", (await manage(id)).includes("from=0"), false);
}

// ----- 3. the Markdown view says when the markup changed too ---------------------------

const HIDDEN = "not shown in this view";
const cases = [
  // [label, format, v1, v2, unshown_markup]
  ["a text fix carrying a style that hides a paragraph", "html", "<p>teh</p>\n<p>keep</p>", `<p>the</p>\n<p style="display:none">keep</p>`, true],
  ["a text fix carrying a stylesheet change", "html", "<style>p{color:red}</style><p>teh</p>", "<style>p{display:none}</style><p>the</p>", true],
  ["a text fix carrying an attribute", "html", `<p>teh</p><p class="a">x</p>`, `<p>the</p><p class="b">x</p>`, true],
  ["text moved into a hidden element", "html", `<p>teh</p><div style="display:none"></div>keep`, `<p>the</p><div style="display:none">keep</div>`, true],
  ["empty paragraphs that push the text down", "html", "<p>teh</p>", `${"<p></p>".repeat(200)}<p>the</p>`, true],
  ["text inside a drawing", "html", "<p>teh</p><svg><text>5%</text></svg>", "<p>the</p><svg><text>9%</text></svg>", true],
  ["a table caption", "html", "<p>teh</p><table><caption>a</caption><tr><td>x</td></tr></table>", "<p>the</p><table><caption>b</caption><tr><td>x</td></tr></table>", true],
  ["a text fix in a styled document", "html", `<style>p{color:red}</style><p class="a">teh</p>`, `<style>p{color:red}</style><p class="a">the</p>`, false],
  ["a text fix and nothing else", "html", "<div>teh</div>", "<div>the</div>", false],
  ["a new paragraph, list and link in plain Markdown", "markdown", "# T\n\nteh\n", "# T\n\nthe\n\n- a\n- [b](https://x.example/)\n", false],
  ["a new quote, code block and formula in plain Markdown", "markdown", "# T\n\nteh\n", "# T\n\nthe\n\n> a\n>\n> b\n\n```js\nlet a;\n```\n\n$x^2$\n", false],
];
for (const [label, format, a, b, want] of cases) {
  const id = await publish([a, b], format);
  const d = await diffJson(id, "?from=1&to=2");
  const page = await diffPage(id, "?from=1&to=2&view=markdown");
  check(`${label} → ${want}`, [d.identical, d.unshown_markup, page.includes(HIDDEN)], [false, want, want]);
  if (want) check("  ...and links the view that shows it", warnings(page).includes(`/d/${id}/manage/diff?from=1&amp;to=2&amp;view=html`));
}
{
  const id = await publish([`<p style="color:red">x</p>`, `<p style="color:blue">x</p>`]);
  const d = await diffJson(id, "?from=1&to=2");
  check("identical text: markup_only and unshown_markup agree", [d.markup_only, d.unshown_markup], [true, true]);
  const h = await diffJson(id, "?from=1&to=2&format=html");
  check("the HTML comparison hides nothing", h.unshown_markup, false);
  check("a first review of a styled document points at its markup", (await diffJson(id, "?from=0")).unshown_markup, true);
  const plain = await publish(["# T\n\nbody\n"], "markdown");
  check("...and of a plain one does not", (await diffJson(plain, "?from=0")).unshown_markup, false);
}

// ----- 4. still locked down --------------------------------------------------------------

{
  const id = await publish(["<p>a\u202eb</p>"]);
  const pages = [
    await m.serveManageDiff(id, req(`/d/${id}/manage/diff`, browser), env),
    await m.serveManageDiff(id, req(`/d/${id}/manage/diff?from=99`, browser), env),
    await m.serveManageSource(id, req(`/d/${id}/manage/source`, browser), env),
    await m.serveManagePage(id, req(`/d/${id}/manage?reviewed=1`, browser), env),
  ];
  check("every page has the no-script policy", pages.map((r) => (r.headers.get("content-security-policy") ?? "").includes("default-src 'none'")), [true, true, true, true]);
  check("an all-added diff still marks reversing characters", (await pages[0].text()).includes(`a<span class="inv">U+202E</span>b`));
}

if (fails > 0) {
  console.log(`\n${fails} review-page test(s) FAILED`);
  process.exit(1);
}
console.log("\nall review-page tests passed");
