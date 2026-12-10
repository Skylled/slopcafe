// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for per-document content origins, QL-871 implementation PR 2:
//   - src/serve-content.ts — `withContentOrigin` (host dispatch in all three
//     config modes) and the content branch (host-to-path binding, Service-Worker
//     rejection, the framed-only `Sec-Fetch-Dest` gate, capability tokens,
//     publication pinning, revoke, conditional GET, link redirects, cookie
//     self-healing, hardening headers);
//   - src/serve-policy.ts — the CSP builders;
//   - src/serve-shell.ts — the shells' iframe src + exact frame-src + the
//     "Document not loading?" entry, and their byte-identity in single mode.
// src/serve.ts (app-origin `/raw` + `/v/:n/raw` going Bearer-only with a bare
// CSP sandbox at rung 2, and `serveBySlug`'s shell) imports the WASM sanitizer
// through the document cores, so it can't load under this runner; those are
// proven over HTTP by test/e2e/content-domain.sh.
//
// Runs against a stub D1 (`prepare(sql).bind(...).first()`, answered from an
// in-memory table by recognising each query) and a stub R2. Every D1 `prepare`
// is counted, so "refused BEFORE D1" is asserted, not assumed. (`serveBySlug`'s
// shell reads the full DocumentListing projection, so it is exercised by
// test/e2e/content-domain.sh rather than stubbed here.)

import { mintContentCap } from "../src/content-cap.ts";
import { docOriginLabel } from "../src/content-origin.ts";
import { withContentOrigin } from "../src/serve-content.ts";
import { BEARER_RAW_CSP, contentRawCsp, RAW_CSP, SANDBOX, SHELL_CSP, shellCspFor } from "../src/serve-policy.ts";
import { serveHomepage, serveShell, serveVersionShell, VIEWER_HELP_PATH } from "../src/serve-shell.ts";
import { mintSessionCookieValue } from "../src/session.ts";

let fails = 0;
function check(label, got, want) {
  const okEq = got === want;
  console.log(`${okEq ? "ok  " : "FAIL"} ${label}`);
  if (!okEq) {
    console.log(`  want: ${JSON.stringify(want)}`);
    console.log(`  got:  ${JSON.stringify(got)}`);
    fails++;
  }
}
const logged = [];
console.error = (...args) => logged.push(JSON.stringify(args));
console.warn = () => {};

// ---- fixtures ---------------------------------------------------------------

const KEY = "label-key-for-tests-0123456789abcdefghijklmnop"; // ≥32 chars
const PEPPER = "pepper-for-tests-0123456789abcdef";
const OPERATOR_TOKEN = "operator-token-for-tests-0123456789abcdef";

const PUB = "AAAAAAAAAAAAAAAAAAAAAA"; // public, published v1, current v2 (staged)
const PRIV = "BBBBBBBBBBBBBBBBBBBBB_"; // private, current v3
const DEAD = "CCCCCCCCCCCCCCCCCCCCC-"; // public but revoked
const MD = "DDDDDDDDDDDDDDDDDDDDDD"; // public markdown doc
const GHOST = "ZZZZZZZZZZZZZZZZZZZZZZ"; // nonexistent

function makeDocs() {
  return {
    [PUB]: {
      revoked_at: null, visibility: "public", current_ver: 2, published_ver: 1, created_at: "2026-12-01T00:00:00.000Z", agent_name: "agent-a",
      versions: { 1: { fmt: "html", title: "Pub v1" }, 2: { fmt: "html", title: "Pub v2 STAGED" } },
    },
    [PRIV]: {
      revoked_at: null, visibility: "private", current_ver: 3, published_ver: null, created_at: "2026-12-01T00:00:00.000Z", agent_name: "agent-b",
      versions: { 1: { fmt: "html", title: "Priv v1" }, 2: { fmt: "html", title: "Priv v2" }, 3: { fmt: "html", title: "Priv v3" } },
    },
    [DEAD]: {
      revoked_at: "2026-12-02T00:00:00.000Z", visibility: "public", current_ver: null, published_ver: 1, created_at: "2026-12-01T00:00:00.000Z", agent_name: null,
      versions: { 1: { fmt: "html", title: "Dead v1" } },
    },
    [MD]: {
      revoked_at: null, visibility: "public", current_ver: 1, published_ver: 1, created_at: "2026-12-01T00:00:00.000Z", agent_name: "agent-a",
      versions: { 1: { fmt: "markdown", title: "Md v1" } },
    },
  };
}
const r2key = (id, n) => `${id}/v${n}-nonce`;

function makeEnv(vars = {}) {
  const docs = makeDocs();
  const stats = { d1: 0, r2: 0 };
  const served = (d) => (d.visibility === "public" && d.published_ver !== null ? d.published_ver : d.current_ver);
  const vrow = (id, n) => {
    const d = docs[id];
    const v = d?.versions[n];
    if (!v) return null;
    return { r2_key: r2key(id, n), version_no: n, source_format: v.fmt, title: v.title, description: null, created_at: d.created_at };
  };
  function answer(sql, args) {
    if (sql.includes("select d.revoked_at, d.visibility, v.r2_key")) {
      // content live raw: served version
      const d = docs[args[0]];
      if (!d) return null;
      const v = vrow(args[0], served(d));
      return v && { revoked_at: d.revoked_at, visibility: d.visibility, ...v };
    }
    if (sql.includes("select d.revoked_at, d.visibility, d.current_ver, v.r2_key")) {
      // app-origin serveRaw
      const d = docs[args[0]];
      if (!d) return null;
      const v = vrow(args[0], served(d));
      return v && { revoked_at: d.revoked_at, visibility: d.visibility, current_ver: d.current_ver, ...v };
    }
    if (sql.includes("select v.r2_key, v.version_no, v.source_format")) {
      // exact version of a live doc: bind(versionNo, publicId)
      const [n, id] = args;
      const d = docs[id];
      if (!d || d.revoked_at) return null;
      return vrow(id, n);
    }
    if (sql.includes("select d.revoked_at, d.created_at, d.current_ver, d.published_ver")) {
      const d = docs[args[0]];
      if (!d) return null;
      const v = vrow(args[0], served(d) ?? 0);
      return {
        revoked_at: d.revoked_at, created_at: d.created_at, current_ver: d.current_ver, published_ver: d.published_ver,
        visibility: d.visibility, agent_name: d.agent_name, doc_title: v?.title ?? null, doc_description: null,
      };
    }
    if (sql.includes("select d.revoked_at, d.visibility, v.title as doc_title")) {
      const d = docs[args[0]];
      if (!d) return null;
      const v = vrow(args[0], served(d) ?? 0);
      return { revoked_at: d.revoked_at, visibility: d.visibility, doc_title: v?.title ?? null, doc_description: null };
    }
    if (sql.includes("select d.current_ver, v.version_no, v.created_at, v.title")) {
      const [n, id] = args;
      const d = docs[id];
      if (!d || d.revoked_at) return null;
      const v = vrow(id, n);
      return v && { current_ver: d.current_ver, version_no: n, created_at: v.created_at, title: v.title };
    }
    throw new Error(`unexpected SQL in stub: ${sql.slice(0, 80)}`);
  }
  const META = {
    prepare(sql) {
      stats.d1++;
      let args = [];
      const stmt = {
        bind(...a) { args = a; return stmt; },
        async first() { return answer(sql, args); },
      };
      return stmt;
    },
  };
  const DOCS = {
    async get(key) {
      stats.r2++;
      const text = `<p>bytes of ${key}</p>`;
      return { body: new Response(text).body };
    },
  };
  return {
    env: { META, DOCS, HMAC_PEPPER: PEPPER, OPERATOR_TOKEN, ...vars },
    stats,
    docs,
  };
}

const MULTI = { APP_ORIGIN: "https://slopcafe.com", CONTENT_ORIGIN: "https://slopcafe.tech", ORIGIN_LABEL_KEY: KEY };
const APP = "https://slopcafe.com";
const label = async (id) => docOriginLabel(id, KEY);
const docHost = async (id) => `${await label(id)}.slopcafe.tech`;

// The app stack behind the dispatcher is a stub that tags its responses, so a
// test can tell "reached the app" from "answered by the content branch".
const appStub = {
  async fetch(req) {
    return new Response(`APP ${new URL(req.url).host}${new URL(req.url).pathname}`, { status: 299, headers: { "x-app": "1" } });
  },
};
const handler = withContentOrigin(appStub);
const ctx = { waitUntil() {}, passThroughOnException() {} };

async function hit(env, url, init = {}) {
  return handler.fetch(new Request(url, init), env, ctx);
}
const iframe = { "sec-fetch-dest": "iframe" };
const reachedApp = (res) => res.headers.get("x-app") === "1";

async function liveCap(id, v, opts = {}) {
  return mintContentCap({ scope: "live", publicId: id, version: v, nowMs: Date.now(), pepper: PEPPER, epoch: "1", ...opts });
}
async function versionCap(id, v, opts = {}) {
  return mintContentCap({ scope: "version", publicId: id, version: v, nowMs: Date.now(), pepper: PEPPER, epoch: "1", ...opts });
}

// ---- CSP builders -------------------------------------------------------------

check("shellCspFor(null) === SHELL_CSP (single mode byte-identity)", shellCspFor(null), SHELL_CSP);
{
  const o = "https://abcdefghijklmnopqrstuvwxyz.slopcafe.tech";
  const csp = shellCspFor(o);
  check("shellCspFor: exact frame-src", csp.includes(`frame-src ${o};`), true);
  check("shellCspFor: no 'self' frame-src left", csp.includes("frame-src 'self'"), false);
  check("shellCspFor: no wildcard", csp.includes("*"), false);
  check("shellCspFor: everything else unchanged", csp.replace(`frame-src ${o}`, "frame-src 'self'"), SHELL_CSP);
}
{
  const csp = contentRawCsp(APP);
  const dirs = csp.split("; ");
  for (const d of [
    "default-src 'none'",
    "worker-src 'none'",
    "child-src 'none'",
    "frame-src 'none'",
    "object-src 'none'",
    "manifest-src 'none'",
    `frame-ancestors ${APP}`,
    "base-uri 'none'",
    "form-action 'none'",
    `sandbox ${SANDBOX}`,
  ]) check(`contentRawCsp has "${d}"`, dirs.includes(d), true);
  check("contentRawCsp: never a script-src", csp.includes("script-src"), false);
  check("contentRawCsp: never allow-scripts / allow-same-origin", /allow-scripts|allow-same-origin/.test(csp), false);
  check("contentRawCsp: no frame-ancestors 'self'", csp.includes("frame-ancestors 'self'"), false);
}
check("BEARER_RAW_CSP = RAW_CSP + bare sandbox", BEARER_RAW_CSP, `${RAW_CSP}; sandbox`);
check("BEARER_RAW_CSP ends in a flagless sandbox", BEARER_RAW_CSP.endsWith("; sandbox"), true);

// ---- dispatch: single mode is a pass-through ------------------------------------

{
  const { env, stats } = makeEnv({});
  for (const url of [
    "https://slopcafe.com/d/x",
    `https://${await docHost(PUB)}/d/${PUB}/raw`,
    "https://agent-web-host.example.workers.dev/healthz",
    "https://slopcafe.tech/",
  ]) {
    const res = await hit(env, url);
    check(`single: ${new URL(url).host} reaches the app`, reachedApp(res), true);
  }
  check("single: dispatcher reads no D1", stats.d1, 0);
}
{
  // CONTENT_ORIGIN set to whitespace only is still single (PR 1's trim rule).
  const { env } = makeEnv({ CONTENT_ORIGIN: "   " });
  check("single: whitespace CONTENT_ORIGIN passes through", reachedApp(await hit(env, "https://anything.example/")), true);
}

// ---- dispatch: invalid mode serves no content host ------------------------------

{
  const { env } = makeEnv({ CONTENT_ORIGIN: "https://slopcafe.tech", APP_ORIGIN: "https://slopcafe.com" }); // no label key
  const host = await docHost(PUB);
  check("invalid: app host reaches the app", reachedApp(await hit(env, "https://slopcafe.com/")), true);
  check("invalid: app host with :443 reaches the app", reachedApp(await hit(env, "https://slopcafe.com:443/")), true);
  const doc = await hit(env, `https://${host}/d/${PUB}/raw`, { headers: iframe });
  check("invalid: well-formed content host → 404", doc.status, 404);
  check("invalid: content host never reaches the app", reachedApp(doc), false);
  check("invalid: content apex → 404", (await hit(env, "https://slopcafe.tech/")).status, 404);
  check("invalid: workers.dev → 404", (await hit(env, "https://x.workers.dev/")).status, 404);
}
{
  // APP_ORIGIN itself unusable: nothing can be classified safely → every host 404s.
  const { env } = makeEnv({ CONTENT_ORIGIN: "https://slopcafe.tech", APP_ORIGIN: "slopcafe.com", ORIGIN_LABEL_KEY: KEY });
  check("invalid (bad APP_ORIGIN): app-looking host → 404", (await hit(env, "https://slopcafe.com/")).status, 404);
}
{
  // CONTENT_ORIGIN garbage + a valid APP_ORIGIN: app still served.
  const { env } = makeEnv({ CONTENT_ORIGIN: "not a url", APP_ORIGIN: "https://slopcafe.com", ORIGIN_LABEL_KEY: KEY });
  check("invalid (bad CONTENT_ORIGIN): app host still served", reachedApp(await hit(env, "https://slopcafe.com/healthz")), true);
}
{
  // APP_ORIGIN under the content hostname (same_site): even the "app" host is refused.
  const { env } = makeEnv({ CONTENT_ORIGIN: "https://slopcafe.tech", APP_ORIGIN: "https://www.slopcafe.tech", ORIGIN_LABEL_KEY: KEY });
  check("invalid (app under content host): refused", (await hit(env, "https://www.slopcafe.tech/")).status, 404);
}

// ---- dispatch: multi mode ---------------------------------------------------------

{
  const { env } = makeEnv(MULTI);
  const host = await docHost(PUB);
  check("multi: exact app host → app", reachedApp(await hit(env, "https://slopcafe.com/d/x")), true);
  check("multi: app host, uppercase → app (URL lowercases)", reachedApp(await hit(env, "https://SLOPCAFE.COM/")), true);
  for (const h of [
    "www.slopcafe.com",
    "agent-web-host.kyle.workers.dev",
    "abc123.agent-web-host.kyle.workers.dev",
    "www.slopcafe.tech",
    "a.b.slopcafe.tech",
    `x.${host}`,
    "foo.slopcafe.tech",
    `${(await label(PUB)).slice(1)}.slopcafe.tech`,
    `${host}.`,
    `${host}:8443`,
    "slopcafe.tech.evil.example",
    `${await label(PUB)}.slopcafe.tech.evil.example`,
  ]) {
    const res = await hit(env, `https://${h}/d/${PUB}/raw`, { headers: iframe });
    check(`multi: ${h} → 404`, res.status, 404);
    check(`multi: ${h} never reaches the app`, reachedApp(res), false);
  }
  const upper = await hit(env, `https://${host.toUpperCase()}:443/d/${PUB}/raw`, { headers: iframe });
  check("multi: uppercase content host + default port is normalized and served", upper.status, 200);

  // Apex: GET 302 → app home; other methods 404.
  const apex = await hit(env, "https://slopcafe.tech/anything?x=1");
  check("apex: GET → 302", apex.status, 302);
  check("apex: → APP_ORIGIN/ (path and query dropped)", apex.headers.get("location"), `${APP}/`);
  check("apex: no-referrer", apex.headers.get("referrer-policy"), "no-referrer");
  check("apex: never reaches the app", reachedApp(apex), false);
  check("apex: POST → 404", (await hit(env, "https://slopcafe.tech/", { method: "POST" })).status, 404);
  check("apex: /docs is not served", (await hit(env, "https://slopcafe.tech/docs")).status, 302);
}

// ---- content branch: app-surface paths are all 404 on a content host -----------

{
  const { env, stats } = makeEnv(MULTI);
  const host = await docHost(PUB);
  for (const [method, path] of [
    ["GET", "/"],
    ["GET", "/mcp"],
    ["POST", "/mcp"],
    ["POST", "/register"],
    ["POST", "/token"],
    ["GET", "/authorize"],
    ["GET", "/login"],
    ["GET", "/admin/console"],
    ["GET", "/admin/documents"],
    ["GET", "/openapi.json"],
    ["GET", "/healthz"],
    ["GET", "/shell.js"],
    ["GET", "/.well-known/oauth-authorization-server"],
    ["GET", "/.well-known/assetlinks.json"],
    ["OPTIONS", `/d/${PUB}/raw`],
    ["HEAD", `/d/${PUB}/raw`],
    ["PUT", `/d/${PUB}`],
    ["DELETE", `/d/${PUB}`],
    ["GET", `/d/${PUB}/raw/`],
    ["GET", "/d/short/raw"],
    ["GET", `/d/${PUB}/v/0/raw`],
    ["GET", `/d/${PUB}/v/01/raw`],
  ]) {
    const res = await hit(env, `https://${host}${path}`, { method, headers: { ...iframe, authorization: `Bearer ${OPERATOR_TOKEN}` } });
    check(`content host: ${method} ${path} → 404`, res.status, 404);
    check(`content host: ${method} ${path} never reaches the app`, reachedApp(res), false);
    check(`content host: ${method} ${path} sets no cookie`, res.headers.get("set-cookie"), null);
  }
  check("content host: none of those touched D1", stats.d1, 0);
}

// ---- content branch: binding, Service-Worker, framed-only gate (all before D1) ----

{
  const { env, stats } = makeEnv(MULTI);
  const hostA = await docHost(PUB);
  const hostB = await docHost(PRIV);

  // Cross-document: A's origin can't serve B's bytes, framed or top-level.
  for (const dest of ["iframe", "document", null]) {
    const headers = dest ? { "sec-fetch-dest": dest } : {};
    const res = await hit(env, `https://${hostA}/d/${PRIV}/raw`, { headers });
    check(`binding: <docA>/d/<docB>/raw (dest=${dest}) → 404`, res.status, 404);
    const v = await hit(env, `https://${hostA}/d/${PRIV}/v/1/raw`, { headers });
    check(`binding: <docA>/d/<docB>/v/1/raw (dest=${dest}) → 404`, v.status, 404);
  }
  // A label for a nonexistent id still only binds to that id.
  check("binding: ghost id on PUB's host → 404", (await hit(env, `https://${hostA}/d/${GHOST}/raw`, { headers: iframe })).status, 404);

  // Service-Worker header → 404 on every path.
  check("Service-Worker header → 404", (await hit(env, `https://${hostA}/d/${PUB}/raw`, { headers: { ...iframe, "service-worker": "script" } })).status, 404);

  // Framed-only gate.
  const top = await hit(env, `https://${hostB}/d/${PRIV}/raw?t=secret.token`, { headers: { "sec-fetch-dest": "document" } });
  check("gate: document → 302", top.status, 302);
  check("gate: document → viewer, ?t= stripped", top.headers.get("location"), `${APP}/d/${PRIV}`);
  check("gate: 302 no-referrer", top.headers.get("referrer-policy"), "no-referrer");
  check("gate: 302 no-store", top.headers.get("cache-control"), "no-store");
  check("gate: 302 Vary", top.headers.get("vary"), "Sec-Fetch-Dest");
  const topV = await hit(env, `https://${hostB}/d/${PRIV}/v/2/raw?t=x.y&z=1`, { headers: { "sec-fetch-dest": "document" } });
  check("gate: version document → /d/:id/v/:n, query stripped", topV.headers.get("location"), `${APP}/d/${PRIV}/v/2`);
  // Top-level redirect for a GHOST id on its own host: syntactic, so no oracle.
  const ghostHost = await docHost(GHOST);
  const ghostTop = await hit(env, `https://${ghostHost}/d/${GHOST}/raw`, { headers: { "sec-fetch-dest": "document" } });
  check("gate: ghost doc top-level gets the same 302 (no existence oracle)", ghostTop.status, 302);
  for (const dest of [null, "", "empty", "object", "embed", "frame", "image", "script", "worker", "IFRAME"]) {
    const headers = dest === null ? {} : { "sec-fetch-dest": dest };
    const res = await hit(env, `https://${hostA}/d/${PUB}/raw`, { headers });
    check(`gate: Sec-Fetch-Dest=${JSON.stringify(dest)} → 404`, res.status, 404);
    check(`gate: Sec-Fetch-Dest=${JSON.stringify(dest)} → Vary`, res.headers.get("vary"), "Sec-Fetch-Dest");
  }
  check("binding + gate refusals never touched D1", stats.d1, 0);
}

// ---- content branch: the byte routes ----------------------------------------------

{
  const { env, stats, docs } = makeEnv(MULTI);
  const hostPub = await docHost(PUB);
  const hostPriv = await docHost(PRIV);

  // Public: serves the PROMOTED version, ignores ?t=.
  const pub = await hit(env, `https://${hostPub}/d/${PUB}/raw`, { headers: iframe });
  check("public: 200", pub.status, 200);
  check("public: serves published_ver (v1), not the staged v2", await pub.text(), `<p>bytes of ${r2key(PUB, 1)}</p>`);
  check("public: ETag names the served version", pub.headers.get("etag"), '"v1"');
  check("public: text/html only", pub.headers.get("content-type"), "text/html; charset=utf-8");
  check("public: content CSP", pub.headers.get("content-security-policy"), contentRawCsp(APP));
  check("public: Vary", pub.headers.get("vary"), "Sec-Fetch-Dest");
  check("public: no-store", pub.headers.get("cache-control"), "no-store");
  check("public: no-referrer", pub.headers.get("referrer-policy"), "no-referrer");
  check("public: nosniff", pub.headers.get("x-content-type-options"), "nosniff");
  check("public: Permissions-Policy deny-all", pub.headers.get("permissions-policy")?.startsWith("camera=(), microphone=()"), true);
  check("public: Origin-Agent-Cluster", pub.headers.get("origin-agent-cluster"), "?1");
  check("public: CORP same-origin", pub.headers.get("cross-origin-resource-policy"), "same-origin");
  check("public: DNS prefetch off", pub.headers.get("x-dns-prefetch-control"), "off");
  check("public: never x-doc-current-version", pub.headers.get("x-doc-current-version"), null);
  check("public: never Set-Cookie", pub.headers.get("set-cookie"), null);
  check("public: no Clear-Site-Data without a cookie", pub.headers.get("clear-site-data"), null);

  // A live token for the STAGED version can't lift the pin on a public doc.
  const stagedTok = await liveCap(PUB, 2);
  const pinned = await hit(env, `https://${hostPub}/d/${PUB}/raw?t=${stagedTok}`, { headers: iframe });
  check("public + token for staged v2: still serves v1 (token ignored)", await pinned.text(), `<p>bytes of ${r2key(PUB, 1)}</p>`);

  // Credentials are ignored on a content host: the operator Bearer doesn't open a private doc.
  const privNoTok = await hit(env, `https://${hostPriv}/d/${PRIV}/raw`, {
    headers: { ...iframe, authorization: `Bearer ${OPERATOR_TOKEN}` },
  });
  check("private, no token (even with operator Bearer) → 404", privNoTok.status, 404);

  // Private with a valid live token: serves exactly token.v.
  const tok3 = await liveCap(PRIV, 3);
  const priv = await hit(env, `https://${hostPriv}/d/${PRIV}/raw?t=${tok3}`, { headers: iframe });
  check("private + live token: 200", priv.status, 200);
  check("private + live token: serves v3", await priv.text(), `<p>bytes of ${r2key(PRIV, 3)}</p>`);
  const tok2 = await liveCap(PRIV, 2);
  const priv2 = await hit(env, `https://${hostPriv}/d/${PRIV}/raw?t=${tok2}`, { headers: iframe });
  check("private + token naming v2: serves exactly v2", await priv2.text(), `<p>bytes of ${r2key(PRIV, 2)}</p>`);

  // Token failures are all the same opaque 404.
  const bads = {
    "token for another doc": await liveCap(PUB, 1),
    "version-scope token on the live route": await versionCap(PRIV, 3),
    "expired token": await liveCap(PRIV, 3, { nowMs: Date.now() - 10 * 60 * 1000 }),
    "wrong epoch": await liveCap(PRIV, 3, { epoch: "2" }),
    "wrong pepper": await liveCap(PRIV, 3, { pepper: "another-pepper-0123456789abcdef0" }),
    "token for a missing version": await liveCap(PRIV, 9),
    garbage: "not-a-token",
    "tampered sig": `${tok3.slice(0, -1)}${tok3.endsWith("0") ? "1" : "0"}`,
  };
  const notFoundBody = await (await hit(env, `https://${hostPriv}/d/${PRIV}/raw`, { headers: iframe })).text();
  for (const [name, t] of Object.entries(bads)) {
    const res = await hit(env, `https://${hostPriv}/d/${PRIV}/raw?t=${encodeURIComponent(t)}`, { headers: iframe });
    check(`private: ${name} → 404`, res.status, 404);
    check(`private: ${name} → same body as no token`, await res.text(), notFoundBody);
  }

  // A pepper-less deployment can't verify anything: private is 404.
  {
    const { env: e2 } = makeEnv({ ...MULTI, HMAC_PEPPER: "" });
    const res = await hit(e2, `https://${hostPriv}/d/${PRIV}/raw?t=${tok3}`, { headers: iframe });
    check("private: unset HMAC_PEPPER fails closed", res.status, 404);
  }

  // Revoked: instant kill, token or not.
  const hostDead = await docHost(DEAD);
  check("revoked public doc → 404", (await hit(env, `https://${hostDead}/d/${DEAD}/raw`, { headers: iframe })).status, 404);
  docs[PRIV].revoked_at = "2026-12-03T00:00:00.000Z";
  check("revoked private doc with a valid token → 404", (await hit(env, `https://${hostPriv}/d/${PRIV}/raw?t=${tok3}`, { headers: iframe })).status, 404);
  docs[PRIV].revoked_at = null;

  // Ghost: same opaque 404.
  const ghostHost = await docHost(GHOST);
  const ghost = await hit(env, `https://${ghostHost}/d/${GHOST}/raw`, { headers: iframe });
  check("ghost doc → 404", ghost.status, 404);
  check("ghost doc → same body as a private no-token 404", await ghost.text(), notFoundBody);

  // Conditional GET after the gate.
  const r2Before = stats.r2;
  const cond = await hit(env, `https://${hostPub}/d/${PUB}/raw`, { headers: { ...iframe, "if-none-match": '"v1"' } });
  check("conditional: 304", cond.status, 304);
  check("conditional: no R2 read", stats.r2, r2Before);
  check("conditional: 304 Vary", cond.headers.get("vary"), "Sec-Fetch-Dest");
  const condPriv = await hit(env, `https://${hostPriv}/d/${PRIV}/raw`, { headers: { ...iframe, "if-none-match": '"v3"' } });
  check("conditional: no token → 404, not 304 (no oracle)", condPriv.status, 404);
  const condStale = await hit(env, `https://${hostPub}/d/${PUB}/raw`, { headers: { ...iframe, "if-none-match": '"v2"' } });
  check("conditional: staged tag doesn't match the served version", condStale.status, 200);

  // Markdown gets the reader theme.
  const hostMd = await docHost(MD);
  const md = await hit(env, `https://${hostMd}/d/${MD}/raw`, { headers: iframe });
  check("markdown: reading theme prefixed", (await md.text()).startsWith("<!doctype html>\n<style>"), true);

  // Version route: token ALWAYS required, even for a public doc.
  check("version: public doc, no token → 404", (await hit(env, `https://${hostPub}/d/${PUB}/v/2/raw`, { headers: iframe })).status, 404);
  const vt = await versionCap(PUB, 2);
  const ver = await hit(env, `https://${hostPub}/d/${PUB}/v/2/raw?t=${vt}`, { headers: iframe });
  check("version: valid token → 200", ver.status, 200);
  check("version: serves exactly v2 (the staged version)", await ver.text(), `<p>bytes of ${r2key(PUB, 2)}</p>`);
  check("version: content CSP", ver.headers.get("content-security-policy"), contentRawCsp(APP));
  check("version: token for v2 doesn't open v1", (await hit(env, `https://${hostPub}/d/${PUB}/v/1/raw?t=${vt}`, { headers: iframe })).status, 404);
  check("version: live token doesn't open /v/:n/raw", (await hit(env, `https://${hostPub}/d/${PUB}/v/1/raw?t=${await liveCap(PUB, 1)}`, { headers: iframe })).status, 404);
  check("version: missing version → 404", (await hit(env, `https://${hostPub}/d/${PUB}/v/9/raw?t=${await versionCap(PUB, 9)}`, { headers: iframe })).status, 404);
  check("version: revoked doc → 404", (await hit(env, `https://${hostDead}/d/${DEAD}/v/1/raw?t=${await versionCap(DEAD, 1)}`, { headers: iframe })).status, 404);
  const vCond = await hit(env, `https://${hostPub}/d/${PUB}/v/2/raw?t=${vt}`, { headers: { ...iframe, "if-none-match": '"v2"' } });
  check("version: 304 after the token gate", vCond.status, 304);
}

// ---- content branch: syntactic link redirects --------------------------------------

{
  const { env, stats } = makeEnv(MULTI);
  const host = await docHost(PUB);
  for (const [path, want] of [
    ["/s/other-doc", `${APP}/s/other-doc`],
    ["/s/other-doc?follow_redirects=true", `${APP}/s/other-doc?follow_redirects=true`],
    ["/docs", `${APP}/docs`],
    ["/docs/http-api", `${APP}/docs/http-api`],
    [`/d/${PRIV}`, `${APP}/d/${PRIV}`],
    [`/d/${PRIV}/v/2`, `${APP}/d/${PRIV}/v/2`],
    [`/d/${PRIV}/manage`, `${APP}/d/${PRIV}/manage`],
    [`/d/${PRIV}/text`, `${APP}/d/${PRIV}/text`],
    [`/d/${PRIV}/reset`, `${APP}/d/${PRIV}/reset`], // PR 4a routes this before the redirect
    ["/d/whatever", `${APP}/d/whatever`],
  ]) {
    const res = await hit(env, `https://${host}${path}`);
    check(`redirect: ${path} → 302`, res.status, 302);
    check(`redirect: ${path} → ${want}`, res.headers.get("location"), want);
    check(`redirect: ${path} no-referrer`, res.headers.get("referrer-policy"), "no-referrer");
  }
  for (const path of ["/s//evil.example", "/d//evil.example", "/docs//evil.example", "/s/%2F%2Fevil.example/x/../..//y", "/docs/a/raw", "/s/x/raw", "/d/x/raw"]) {
    const res = await hit(env, `https://${host}${path}`);
    const loc = res.headers.get("location");
    check(`redirect safety: ${path} never leaves APP_ORIGIN`, loc === null || new URL(loc).origin === APP, true);
  }
  // A backslash in the request line: URL parsing turns it into "/", so it can
  // only ever arrive as "//" — which is refused.
  const bs = await hit(env, `https://${host}/s/\\evil.example`);
  check("redirect safety: backslash path → 404", bs.status, 404);
  check("redirect safety: '//' path → 404", (await hit(env, `https://${host}/s//evil.example`)).status, 404);
  check("redirect safety: '/raw' paths never redirect", (await hit(env, `https://${host}/s/x/raw`)).status, 404);
  check("redirects never touched D1", stats.d1, 0);
}

// ---- content branch: cookie self-healing --------------------------------------------

{
  const { env } = makeEnv(MULTI);
  const host = await docHost(PUB);
  const withCookie = { cookie: "stray=1" };
  const r200 = await hit(env, `https://${host}/d/${PUB}/raw`, { headers: { ...iframe, ...withCookie } });
  check("cookie: 200 still served", r200.status, 200);
  check("cookie: Clear-Site-Data on the 200", r200.headers.get("clear-site-data"), '"cookies"');
  const r404 = await hit(env, `https://${host}/mcp`, { headers: withCookie });
  check("cookie: Clear-Site-Data on a 404", r404.headers.get("clear-site-data"), '"cookies"');
  const r302 = await hit(env, `https://${host}/s/x`, { headers: withCookie });
  check("cookie: Clear-Site-Data on a 302", r302.headers.get("clear-site-data"), '"cookies"');
  const apex = await hit(env, "https://slopcafe.tech/", { headers: withCookie });
  check("cookie: Clear-Site-Data on the apex", apex.headers.get("clear-site-data"), '"cookies"');
  const empty = await hit(env, `https://${host}/d/${PUB}/raw`, { headers: { ...iframe, cookie: "  " } });
  check("cookie: whitespace-only Cookie → no Clear-Site-Data", empty.headers.get("clear-site-data"), null);
  // A cookie is never read as a credential here: the operator session doesn't open a private doc.
  const session = await mintSessionCookieValue(OPERATOR_TOKEN, "1", Date.now(), 3600, "csrf");
  const priv = await hit(env, `https://${await docHost(PRIV)}/d/${PRIV}/raw`, { headers: { ...iframe, cookie: `awh_session=${session}` } });
  check("cookie: operator session on a content host doesn't open a private doc", priv.status, 404);
}

// ---- dev pair (http + port) ----------------------------------------------------------

{
  const DEV = { APP_ORIGIN: "http://127.0.0.1:8787", CONTENT_ORIGIN: "http://localhost:8787", ORIGIN_LABEL_KEY: KEY };
  const { env } = makeEnv(DEV);
  const host = `${await label(PUB)}.localhost:8787`;
  check("dev: app host → app", reachedApp(await hit(env, "http://127.0.0.1:8787/healthz")), true);
  const res = await hit(env, `http://${host}/d/${PUB}/raw`, { headers: iframe });
  check("dev: content host serves", res.status, 200);
  check("dev: frame-ancestors is the dev app origin", res.headers.get("content-security-policy").includes("frame-ancestors http://127.0.0.1:8787;"), true);
  const top = await hit(env, `http://${host}/d/${PUB}/raw`, { headers: { "sec-fetch-dest": "document" } });
  check("dev: top-level → dev viewer", top.headers.get("location"), `http://127.0.0.1:8787/d/${PUB}`);
  check("dev: localhost apex → 302 to the dev app", (await hit(env, "http://localhost:8787/")).headers.get("location"), "http://127.0.0.1:8787/");
  check("dev: wrong port → 404", (await hit(env, `http://${await label(PUB)}.localhost:9999/d/${PUB}/raw`, { headers: iframe })).status, 404);
}

// ---- unhandled errors on the content branch are value-free ----------------------------

{
  const { env } = makeEnv(MULTI);
  env.DOCS = { async get() { throw new Error(`boom ${PRIV} t=secret`); } };
  logged.length = 0;
  const res = await hit(env, `https://${await docHost(PUB)}/d/${PUB}/raw`, { headers: iframe });
  check("throw: 500", res.status, 500);
  check("throw: logged", logged.length, 1);
  check("throw: log carries no message/URL", /secret|BBBB|slopcafe/.test(logged[0]), false);
}

// ---- app-origin shells ---------------------------------------------------------------

function iframeSrcOf(html) {
  return /<iframe[^>]* src="([^"]*)"/.exec(html)?.[1] ?? null;
}
const browserReq = (url, headers = {}) => new Request(url, { headers });
const operatorCookie = async () => `awh_session=${await mintSessionCookieValue(OPERATOR_TOKEN, "1", Date.now(), 3600, "csrf")}`;

{
  // Single mode: same-origin relative src, SHELL_CSP, no help entry.
  const { env } = makeEnv({});
  const res = await serveShell(PUB, browserReq(`${APP}/d/${PUB}`), env, APP);
  const html = await res.text();
  check("shell (single): relative iframe src", iframeSrcOf(html), `/d/${PUB}/raw`);
  check("shell (single): SHELL_CSP unchanged", res.headers.get("content-security-policy"), SHELL_CSP);
  check("shell (single): no help entry", html.includes(VIEWER_HELP_PATH), false);
  check("shell (single): no token anywhere", html.includes("?t="), false);
  const priv = await serveShell(PRIV, browserReq(`${APP}/d/${PRIV}`, { cookie: await operatorCookie() }), env, APP);
  check("shell (single, private, operator): relative src, no token", iframeSrcOf(await priv.text()), `/d/${PRIV}/raw`);
  const home = await serveHomepage({ ...env, HOMEPAGE_PUBLIC_ID: PUB }, APP);
  check("homepage (single): relative src", iframeSrcOf(await home.text()), `/d/${PUB}/raw`);
  check("homepage (single): SHELL_CSP", home.headers.get("content-security-policy"), SHELL_CSP);
  const ver = await serveVersionShell(PUB, 2, browserReq(`${APP}/d/${PUB}/v/2`, { authorization: `Bearer ${OPERATOR_TOKEN}` }), env, APP);
  check("version shell (single): relative src", iframeSrcOf(await ver.text()), `/d/${PUB}/v/2/raw`);
  check("version shell (single): SHELL_CSP", ver.headers.get("content-security-policy"), SHELL_CSP);
}
{
  // Invalid mode behaves like single on the app.
  const { env } = makeEnv({ CONTENT_ORIGIN: "https://slopcafe.tech", APP_ORIGIN: APP });
  const res = await serveShell(PUB, browserReq(`${APP}/d/${PUB}`), env, APP);
  check("shell (invalid): relative src", iframeSrcOf(await res.text()), `/d/${PUB}/raw`);
  check("shell (invalid): SHELL_CSP", res.headers.get("content-security-policy"), SHELL_CSP);
}
{
  const { env } = makeEnv(MULTI);
  const pubOrigin = `https://${await docHost(PUB)}`;
  const privOrigin = `https://${await docHost(PRIV)}`;

  const pub = await serveShell(PUB, browserReq(`${APP}/d/${PUB}`), env, APP);
  const pubHtml = await pub.text();
  check("shell (multi, public): src on the doc origin, no token", iframeSrcOf(pubHtml), `${pubOrigin}/d/${PUB}/raw`);
  check("shell (multi, public): exact frame-src", pub.headers.get("content-security-policy"), shellCspFor(pubOrigin));
  check("shell (multi): sandbox attribute unchanged", pubHtml.includes(`<iframe sandbox="${SANDBOX}"`), true);
  check("shell (multi): no-referrer on the iframe", pubHtml.includes('referrerpolicy="no-referrer"'), true);
  check("shell (multi): 'Document not loading?' entry", pubHtml.includes(`href="${VIEWER_HELP_PATH}">Document not loading?</a>`), true);

  // Private + operator cookie: a live token pinned to the served (current) version.
  const priv = await serveShell(PRIV, browserReq(`${APP}/d/${PRIV}`, { cookie: await operatorCookie() }), env, APP);
  const src = iframeSrcOf(await priv.text());
  check("shell (multi, private): src on its own origin", src?.startsWith(`${privOrigin}/d/${PRIV}/raw?t=`), true);
  check("shell (multi, private): exact frame-src", priv.headers.get("content-security-policy"), shellCspFor(privOrigin));
  // …and that token actually opens the frame on the content branch.
  const framed = await hit(env, src, { headers: iframe });
  check("shell → content round-trip: minted token serves the private doc", framed.status, 200);
  check("shell → content round-trip: serves the served version (v3)", await framed.text(), `<p>bytes of ${r2key(PRIV, 3)}</p>`);
  // Anonymous still gets the browser 404 for a private shell (no token minted).
  check("shell (multi, private, anonymous): 404", (await serveShell(PRIV, browserReq(`${APP}/d/${PRIV}`), env, APP)).status, 404);

  const home = await serveHomepage({ ...env, HOMEPAGE_PUBLIC_ID: PUB }, APP);
  const homeHtml = await home.text();
  check("homepage (multi): src on the homepage doc's origin", iframeSrcOf(homeHtml), `${pubOrigin}/d/${PUB}/raw`);
  check("homepage (multi): exact frame-src", home.headers.get("content-security-policy"), shellCspFor(pubOrigin));

  // Version shell: ALWAYS a version token, public doc included.
  const ver = await serveVersionShell(PUB, 2, browserReq(`${APP}/d/${PUB}/v/2`, { cookie: await operatorCookie() }), env, APP);
  const verHtml = await ver.text();
  const vsrc = iframeSrcOf(verHtml);
  check("version shell (multi): src on the doc origin with ?t=", vsrc?.startsWith(`${pubOrigin}/d/${PUB}/v/2/raw?t=`), true);
  check("version shell (multi): exact frame-src", ver.headers.get("content-security-policy"), shellCspFor(pubOrigin));
  check("version shell (multi): help link", verHtml.includes(`href="${VIEWER_HELP_PATH}"`), true);
  const vframed = await hit(env, vsrc, { headers: iframe });
  check("version shell → content round-trip: 200", vframed.status, 200);
  check("version shell → content round-trip: exactly v2", await vframed.text(), `<p>bytes of ${r2key(PUB, 2)}</p>`);
  // The version token can't be replayed on the live route.
  const t = new URL(vsrc).searchParams.get("t");
  check("version token replayed on /raw (public: ignored, serves the pin)", await (await hit(env, `${pubOrigin}/d/${PUB}/raw?t=${t}`, { headers: iframe })).text(), `<p>bytes of ${r2key(PUB, 1)}</p>`);
}

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall serve-content tests passed");
}
