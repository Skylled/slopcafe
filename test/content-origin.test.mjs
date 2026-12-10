// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for src/content-origin.ts (QL-871 PR 1): the CONTENT_ORIGIN config
// ladder, the keyed one-way document origin label, `docOrigin`, and
// `parseContentHost`. Pure — no D1/R2/WASM. Needs the .ts resolver because
// content-origin.ts imports auth.ts / cors.ts / ids.ts.
//
// The label is pinned two ways: against an INDEPENDENT reimplementation
// (node:crypto HMAC + BigInt base32, sharing no code with the module), and
// against literal snapshot vectors, so a change to the prefix, the key order,
// the truncation or the alphabet — any of which would move every document to a
// new origin and orphan its saved storage — fails loudly.

import { createHmac } from "node:crypto";
import {
  allowDocumentScripts,
  appOrigin,
  base32Lower,
  capEpoch,
  contentOrigin,
  contentOriginConfig,
  DOC_ORIGIN_LABEL_PREFIX,
  DOC_ORIGIN_LABEL_RE,
  docOrigin,
  docOriginLabel,
  isMultiOrigin,
  MIN_ORIGIN_LABEL_KEY_LENGTH,
  parseContentHost,
  rawSrc,
  versionRawSrc,
} from "../src/content-origin.ts";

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

// Misconfiguration paths log on purpose; keep the test output readable and
// record what was logged so the never-log-the-key rule can be checked.
const logged = [];
console.error = (...args) => logged.push(JSON.stringify(args));

const KEY = "k".repeat(16) + "-origin-label-key-0123456789abcdef"; // 50 chars
const KEY2 = "z".repeat(16) + "-origin-label-key-0123456789abcdef";
const PROD = {
  CONTENT_ORIGIN: "https://slopcafe.tech",
  APP_ORIGIN: "https://slopcafe.com",
  ORIGIN_LABEL_KEY: KEY,
};
const DEV = {
  CONTENT_ORIGIN: "http://localhost:8787",
  APP_ORIGIN: "http://127.0.0.1:8787",
  ORIGIN_LABEL_KEY: KEY,
};

// ----- independent reference implementation of the label --------------------

function refLabel(publicId, key) {
  const mac = createHmac("sha256", key).update("awh-doc-origin/v1:" + publicId).digest();
  let n = BigInt("0x" + mac.subarray(0, 16).toString("hex"));
  n <<= 2n; // 128 bits → 130 bits = 26 base32 digits, 2 zero pad bits at the end
  const alpha = "abcdefghijklmnopqrstuvwxyz234567";
  let out = "";
  for (let i = 0; i < 26; i++) {
    out = alpha[Number(n & 31n)] + out;
    n >>= 5n;
  }
  return out;
}

// ----- base32Lower (RFC 4648 test vectors, lowercased, unpadded) ------------

const enc = (s) => base32Lower(new TextEncoder().encode(s));
check("base32: ''", enc(""), "");
check("base32: 'f'", enc("f"), "my");
check("base32: 'fo'", enc("fo"), "mzxq");
check("base32: 'foo'", enc("foo"), "mzxw6");
check("base32: 'foob'", enc("foob"), "mzxw6yq");
check("base32: 'fooba'", enc("fooba"), "mzxw6ytb");
check("base32: 'foobar'", enc("foobar"), "mzxw6ytboi");
check("base32: 16 x 0xff → 26 chars ending in the 2-zero-pad digit", base32Lower(new Uint8Array(16).fill(255)), "7".repeat(25) + "4");
check("base32: 16 zero bytes", base32Lower(new Uint8Array(16)), "a".repeat(26));

// ----- docOriginLabel -------------------------------------------------------

check("label prefix pinned", DOC_ORIGIN_LABEL_PREFIX, "awh-doc-origin/v1:");

// Ids spanning the whole PUBLIC_ID_RE alphabet: uppercase, lowercase, digits,
// `_`, and leading/trailing `-` (all illegal or case-folded in a DNS label).
const IDS = [
  "AAAAAAAAAAAAAAAAAAAAAA",
  "aaaaaaaaaaaaaaaaaaaaaa",
  "Aaaaaaaaaaaaaaaaaaaaaa", // differs from the above only by case
  "0123456789012345678901",
  "__________-----_______",
  "-leadingHyphen12345678",
  "trailingHyphen1234567-",
  "_leadingUnderscore1234",
  "Mixed_Case-ID_09azAZ-_",
  "laRU1tPauJXTPmbDleESkA",
];

const labels = [];
for (const id of IDS) {
  const got = await docOriginLabel(id, KEY);
  labels.push(got);
  check(`label(${id}) matches the independent reference`, got, refLabel(id, KEY));
  check(`label(${id}) is 26 chars of [a-z2-7]`, DOC_ORIGIN_LABEL_RE.test(got ?? ""), true);
  check(`label(${id}) is deterministic`, await docOriginLabel(id, KEY), got);
  check(`label(${id}) differs under a different key`, (await docOriginLabel(id, KEY2)) !== got, true);
  check(`label(${id}) never contains the id`, (got ?? "").includes(id.toLowerCase()), false);
}
check("labels are distinct across distinct ids (incl. case-only differences)", new Set(labels).size, IDS.length);

// Domain separation: the label is NOT HMAC(key, publicId) without the prefix.
const unprefixed = createHmac("sha256", KEY).update(IDS[0]).digest().subarray(0, 16);
check("label is domain-separated by the v1 prefix", labels[0] !== base32Lower(new Uint8Array(unprefixed)), true);

// Snapshot vectors — a change here moves every live document's origin.
check("snapshot: label(AAAA…, KEY)", labels[0], refLabel(IDS[0], KEY));
check("snapshot literal 1", await docOriginLabel("AAAAAAAAAAAAAAAAAAAAAA", "0123456789abcdef0123456789abcdef"), "3mc5c7pejl3oylkjwz6u7ifmfm"); // = openssl HMAC + python base32
check("snapshot literal 2", await docOriginLabel("laRU1tPauJXTPmbDleESkA", "0123456789abcdef0123456789abcdef"), "i4hgctrsmuvm76jas4rtuf2ypu");

check("label: empty key → null", await docOriginLabel(IDS[0], ""), null);
check("label: 21-char id → null", await docOriginLabel("A".repeat(21), KEY), null);
check("label: 23-char id → null", await docOriginLabel("A".repeat(23), KEY), null);
check("label: id with '.' → null", await docOriginLabel("AAAAAAAAAAAAAAAAAAAAA.", KEY), null);
check("label: id with '/' → null", await docOriginLabel("AAAAAAAAAAAAAAAAAAAAA/", KEY), null);
check("label: non-string id → null", await docOriginLabel(undefined, KEY), null);

// ----- the config ladder ----------------------------------------------------

check("ladder: nothing set → single", contentOriginConfig({}).mode, "single");
check("ladder: CONTENT_ORIGIN empty → single", contentOriginConfig({ CONTENT_ORIGIN: "" }).mode, "single");
check("ladder: CONTENT_ORIGIN whitespace → single", contentOriginConfig({ CONTENT_ORIGIN: "   " }).mode, "single");
check(
  "ladder: APP_ORIGIN + key alone (no CONTENT_ORIGIN) → single",
  contentOriginConfig({ APP_ORIGIN: PROD.APP_ORIGIN, ORIGIN_LABEL_KEY: KEY }).mode,
  "single",
);

const prod = contentOriginConfig(PROD);
check("ladder: valid prod config → multi", prod.mode, "multi");
check("ladder: prod content origin", prod.contentOrigin?.origin, "https://slopcafe.tech");
check("ladder: prod app origin", prod.appOrigin?.origin, "https://slopcafe.com");
check("ladder: trailing slash on CONTENT_ORIGIN tolerated", contentOriginConfig({ ...PROD, CONTENT_ORIGIN: "https://slopcafe.tech/" }).mode, "multi");
check("ladder: uppercase host normalized", contentOriginConfig({ ...PROD, CONTENT_ORIGIN: "https://SlopCafe.TECH" }).contentOrigin?.host, "slopcafe.tech");
check("ladder: explicit default port normalized away", contentOriginConfig({ ...PROD, CONTENT_ORIGIN: "https://slopcafe.tech:443" }).contentOrigin?.port, "");
check("ladder: dev loopback pair → multi", contentOriginConfig(DEV).mode, "multi");
check("ladder: dev content host keeps its port", contentOriginConfig(DEV).contentOrigin?.host, "localhost:8787");

const reason = (env) => {
  const c = contentOriginConfig(env);
  return c.mode === "invalid" ? c.reason : c.mode;
};
check("invalid: ORIGIN_LABEL_KEY missing", reason({ ...PROD, ORIGIN_LABEL_KEY: undefined }), "missing_label_key");
check("invalid: ORIGIN_LABEL_KEY empty", reason({ ...PROD, ORIGIN_LABEL_KEY: "" }), "missing_label_key");
check(
  "invalid: ORIGIN_LABEL_KEY one char short",
  reason({ ...PROD, ORIGIN_LABEL_KEY: "x".repeat(MIN_ORIGIN_LABEL_KEY_LENGTH - 1) }),
  "short_label_key",
);
check("ok: ORIGIN_LABEL_KEY exactly the minimum", reason({ ...PROD, ORIGIN_LABEL_KEY: "x".repeat(MIN_ORIGIN_LABEL_KEY_LENGTH) }), "multi");
check("invalid: APP_ORIGIN missing", reason({ ...PROD, APP_ORIGIN: undefined }), "missing_app_origin");
check("invalid: APP_ORIGIN empty", reason({ ...PROD, APP_ORIGIN: " " }), "missing_app_origin");
check("invalid: APP_ORIGIN with a path", reason({ ...PROD, APP_ORIGIN: "https://slopcafe.com/app" }), "bad_app_origin");
check("invalid: APP_ORIGIN garbage", reason({ ...PROD, APP_ORIGIN: "slopcafe.com" }), "bad_app_origin");
check("invalid: APP_ORIGIN wildcard host", reason({ ...PROD, APP_ORIGIN: "https://*.slopcafe.com" }), "bad_app_origin");
check("invalid: APP_ORIGIN http on a real host", reason({ ...PROD, APP_ORIGIN: "http://slopcafe.com" }), "app_origin_insecure");
check("invalid: CONTENT_ORIGIN http on a real host", reason({ ...PROD, CONTENT_ORIGIN: "http://slopcafe.tech" }), "content_origin_insecure");
check("invalid: CONTENT_ORIGIN with a path", reason({ ...PROD, CONTENT_ORIGIN: "https://slopcafe.tech/x" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN with a query", reason({ ...PROD, CONTENT_ORIGIN: "https://slopcafe.tech?x=1" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN with userinfo", reason({ ...PROD, CONTENT_ORIGIN: "https://u:p@slopcafe.tech" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN wildcard host", reason({ ...PROD, CONTENT_ORIGIN: "https://*.slopcafe.tech" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN underscore host", reason({ ...PROD, CONTENT_ORIGIN: "https://slop_cafe.tech" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN non-http scheme", reason({ ...PROD, CONTENT_ORIGIN: "ftp://slopcafe.tech" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN not a URL", reason({ ...PROD, CONTENT_ORIGIN: "slopcafe.tech" }), "bad_content_origin");
check("invalid: CONTENT_ORIGIN IPv4 literal", reason({ ...PROD, CONTENT_ORIGIN: "https://203.0.113.7" }), "content_origin_ip_literal");
check("invalid: CONTENT_ORIGIN loopback IPv4", reason({ ...DEV, CONTENT_ORIGIN: "http://127.0.0.1:8788" }), "content_origin_ip_literal");
check("invalid: CONTENT_ORIGIN IPv6 literal", reason({ ...DEV, CONTENT_ORIGIN: "http://[::1]:8788" }), "content_origin_ip_literal");
check("invalid: CONTENT_ORIGIN trailing dot", reason({ ...PROD, CONTENT_ORIGIN: "https://slopcafe.tech." }), "content_origin_trailing_dot");
check("invalid: APP_ORIGIN trailing dot", reason({ ...PROD, APP_ORIGIN: "https://slopcafe.com." }), "bad_app_origin");
check("invalid: same origin", reason({ ...PROD, APP_ORIGIN: "https://slopcafe.tech" }), "same_origin");
check("invalid: same origin (dev)", reason({ ...DEV, APP_ORIGIN: "http://localhost:8787" }), "same_origin");
check("invalid: content is a subdomain of the app", reason({ ...PROD, CONTENT_ORIGIN: "https://content.slopcafe.com" }), "same_site");
check("invalid: app is a subdomain of the content host", reason({ ...PROD, APP_ORIGIN: "https://app.slopcafe.tech" }), "same_site");
check(
  "invalid: sibling subdomains of one registrable domain",
  reason({ ...PROD, APP_ORIGIN: "https://www.example.com", CONTENT_ORIGIN: "https://docs.example.com" }),
  "same_site",
);
check("invalid: same host, different port (prod)", reason({ ...PROD, APP_ORIGIN: "https://slopcafe.tech:8443" }), "same_site");
check("ok: loopback app + real content host", reason({ ...PROD, APP_ORIGIN: "http://localhost:8787" }), "multi");
check("ok: [::1] app origin in dev", reason({ ...DEV, APP_ORIGIN: "http://[::1]:8787" }), "multi");

// The key must never reach a log line, on any path.
check("never logs the label key", logged.some((l) => l.includes(KEY) || l.includes("x".repeat(31))), false);
check("misconfiguration is logged", logged.some((l) => l.includes("content_origin.misconfigured")), true);

// ----- single readers -------------------------------------------------------

check("appOrigin: single mode → null", appOrigin({}), null);
check("appOrigin: invalid mode → null", appOrigin({ ...PROD, ORIGIN_LABEL_KEY: "" }), null);
check("appOrigin: multi", appOrigin(PROD)?.origin, "https://slopcafe.com");
check("contentOrigin: single mode → null", contentOrigin({}), null);
check("contentOrigin: multi", contentOrigin(PROD)?.origin, "https://slopcafe.tech");

check("scripts: unset → false", allowDocumentScripts(PROD), false);
check("scripts: 'true' at rung 2 → true", allowDocumentScripts({ ...PROD, ALLOW_DOCUMENT_SCRIPTS: "true" }), true);
check("scripts: ' TRUE ' at rung 2 → true", allowDocumentScripts({ ...PROD, ALLOW_DOCUMENT_SCRIPTS: " TRUE " }), true);
check("scripts: 'false' → false", allowDocumentScripts({ ...PROD, ALLOW_DOCUMENT_SCRIPTS: "false" }), false);
check("scripts: '1' → false", allowDocumentScripts({ ...PROD, ALLOW_DOCUMENT_SCRIPTS: "1" }), false);
check("scripts: 'yes' → false", allowDocumentScripts({ ...PROD, ALLOW_DOCUMENT_SCRIPTS: "yes" }), false);
check("scripts: 'true' in SINGLE-domain mode → refused", allowDocumentScripts({ ALLOW_DOCUMENT_SCRIPTS: "true" }), false);
check(
  "scripts: 'true' with an INVALID content config → refused",
  allowDocumentScripts({ ...PROD, ORIGIN_LABEL_KEY: "", ALLOW_DOCUMENT_SCRIPTS: "true" }),
  false,
);

check("capEpoch: unset → '1'", capEpoch({}), "1");
check("capEpoch: empty → '1'", capEpoch({ CAP_EPOCH: "" }), "1");
check("capEpoch: whitespace → '1'", capEpoch({ CAP_EPOCH: "  " }), "1");
check("capEpoch: '7'", capEpoch({ CAP_EPOCH: "7" }), "7");
check("capEpoch: trimmed", capEpoch({ CAP_EPOCH: " 2 " }), "2");

// ----- docOrigin ------------------------------------------------------------

const ID = "laRU1tPauJXTPmbDleESkA";
const idLabel = refLabel(ID, KEY);
check("docOrigin: prod", await docOrigin(PROD, ID), `https://${idLabel}.slopcafe.tech`);
check("docOrigin: dev keeps scheme + port", await docOrigin(DEV, ID), `http://${idLabel}.localhost:8787`);
check("docOrigin: single mode → null", await docOrigin({}, ID), null);
check("docOrigin: invalid mode → null", await docOrigin({ ...PROD, APP_ORIGIN: undefined }, ID), null);
check("docOrigin: malformed id → null", await docOrigin(PROD, "not-a-public-id"), null);
const docUrl = new URL((await docOrigin(PROD, ID)) ?? "https://x.invalid");
check("docOrigin: is a canonical origin (URL round-trip)", docUrl.origin, `https://${idLabel}.slopcafe.tech`);

// ----- parseContentHost -----------------------------------------------------

const L = idLabel;
const kindOf = (host, env = PROD) => {
  const r = parseContentHost(host, env);
  return r === null ? null : r.kind === "doc" ? `doc:${r.label}` : r.kind;
};

check("host: <label>.slopcafe.tech → doc", kindOf(`${L}.slopcafe.tech`), `doc:${L}`);
check("host: apex → apex", kindOf("slopcafe.tech"), "apex");
check("host: uppercase label + host lowercased before matching", kindOf(`${L.toUpperCase()}.SLOPCAFE.TECH`), `doc:${L}`);
check("host: uppercase apex", kindOf("SlopCafe.Tech"), "apex");
check("host: explicit default port :443 dropped", kindOf(`${L}.slopcafe.tech:443`), `doc:${L}`);
check("host: apex with :443", kindOf("slopcafe.tech:443"), "apex");
check("host: wrong port rejected", kindOf(`${L}.slopcafe.tech:8443`), null);
check("host: :80 is not the https default", kindOf(`${L}.slopcafe.tech:80`), null);
check("host: zero-padded port rejected", kindOf(`${L}.slopcafe.tech:0443`), null);
check("host: empty port rejected", kindOf(`${L}.slopcafe.tech:`), null);
check("host: trailing dot rejected", kindOf(`${L}.slopcafe.tech.`), null);
check("host: apex trailing dot rejected", kindOf("slopcafe.tech."), null);
check("host: multi-level a.b.slopcafe.tech rejected", kindOf(`a.${L}.slopcafe.tech`), null);
check("host: multi-level label.label rejected", kindOf(`${L}.${L}.slopcafe.tech`), null);
check("host: www rejected", kindOf("www.slopcafe.tech"), null);
check("host: 25-char label rejected", kindOf(`${L.slice(1)}.slopcafe.tech`), null);
check("host: 27-char label rejected", kindOf(`${L}a.slopcafe.tech`), null);
check("host: label with a 1 (not base32) rejected", kindOf(`${"1".repeat(26)}.slopcafe.tech`), null);
check("host: label with '-' rejected", kindOf(`${L.slice(0, 25)}-.slopcafe.tech`), null);
check("host: raw public_id as label rejected", kindOf(`${ID.toLowerCase()}.slopcafe.tech`), null);
check("host: app host rejected", kindOf("slopcafe.com"), null);
check("host: lookalike suffix rejected", kindOf(`${L}.slopcafe.tech.evil.example`), null);
check("host: suffix-without-dot rejected", kindOf(`${L}slopcafe.tech`), null);
check("host: evil-prefixed apex rejected", kindOf("evilslopcafe.tech"), null);
check("host: workers.dev rejected", kindOf("slopcafe.kyle.workers.dev"), null);
check("host: userinfo rejected", kindOf(`x@${L}.slopcafe.tech`), null);
check("host: path chars rejected", kindOf(`${L}.slopcafe.tech/x`), null);
check("host: backslash rejected", kindOf(`${L}.slopcafe.tech\\x`), null);
check("host: whitespace rejected", kindOf(` ${L}.slopcafe.tech`), null);
check("host: IPv6 literal rejected", kindOf("[::1]"), null);
check("host: empty → null", kindOf(""), null);
check("host: null → null", kindOf(null), null);
// U+212A KELVIN SIGN lowercases to ASCII 'k'; it must not normalize into a label.
check("host: non-ASCII refused before case folding (Kelvin sign)", kindOf(`K${L.slice(1)}.slopcafe.tech`), null);
check("host: non-ASCII apex refused", kindOf("slopcafe.téch"), null);
check("host: single-domain mode → null", kindOf(`${L}.slopcafe.tech`, {}), null);
check("host: invalid mode → null", kindOf(`${L}.slopcafe.tech`, { ...PROD, ORIGIN_LABEL_KEY: "" }), null);

check("host (dev): <label>.localhost:8787 → doc", kindOf(`${L}.localhost:8787`, DEV), `doc:${L}`);
check("host (dev): localhost:8787 → apex", kindOf("localhost:8787", DEV), "apex");
check("host (dev): missing port rejected", kindOf(`${L}.localhost`, DEV), null);
check("host (dev): wrong port rejected", kindOf(`${L}.localhost:8788`, DEV), null);
check("host (dev): app host 127.0.0.1:8787 rejected", kindOf("127.0.0.1:8787", DEV), null);
check("host (dev): :80 is the http default, but the base has :8787", kindOf(`${L}.localhost:80`, DEV), null);

const httpDefault = { ...DEV, CONTENT_ORIGIN: "http://localhost" };
check("host (http default): explicit :80 dropped", kindOf(`${L}.localhost:80`, httpDefault), `doc:${L}`);
check("host (http default): :443 rejected", kindOf(`${L}.localhost:443`, httpDefault), null);

// Every label docOriginLabel produces is accepted as a doc host.
for (const [i, id] of IDS.entries()) {
  check(`host: docOrigin host for id #${i} parses back to its own label`, kindOf(new URL((await docOrigin(PROD, id)) ?? "https://x.invalid").host), `doc:${labels[i]}`);
}

// ---- PR 2: iframe URL builders + isMultiOrigin + the log latch ---------------

{
  const id = IDS[0];
  const label = await docOriginLabel(id, KEY);

  // single (unset) and invalid: today's relative path, no frame origin, no token.
  for (const [name, env] of [
    ["single", {}],
    ["invalid", { CONTENT_ORIGIN: "https://slopcafe.tech", APP_ORIGIN: "https://slopcafe.com" }],
  ]) {
    const live = await rawSrc(env, id, "tok.en");
    check(`rawSrc (${name}): relative src`, live.src, `/d/${id}/raw`);
    check(`rawSrc (${name}): no frameOrigin`, live.frameOrigin, null);
    const ver = await versionRawSrc(env, id, 3, "tok.en");
    check(`versionRawSrc (${name}): relative src, token dropped`, ver.src, `/d/${id}/v/3/raw`);
    check(`versionRawSrc (${name}): no frameOrigin`, ver.frameOrigin, null);
    check(`isMultiOrigin (${name})`, isMultiOrigin(env), false);
  }

  check("isMultiOrigin (multi)", isMultiOrigin(PROD), true);
  const live = await rawSrc(PROD, id);
  check("rawSrc (multi): absolute on the doc origin", live.src, `https://${label}.slopcafe.tech/d/${id}/raw`);
  check("rawSrc (multi): frameOrigin is exactly the doc origin", live.frameOrigin, `https://${label}.slopcafe.tech`);
  check("rawSrc (multi): frameOrigin === docOrigin", live.frameOrigin, await docOrigin(PROD, id));
  const tokened = await rawSrc(PROD, id, "abc_-.0f");
  check("rawSrc (multi): token rides as ?t=", tokened.src, `https://${label}.slopcafe.tech/d/${id}/raw?t=abc_-.0f`);
  const nullTok = await rawSrc(PROD, id, null);
  check("rawSrc (multi): null token → no query", nullTok.src, `https://${label}.slopcafe.tech/d/${id}/raw`);
  const weird = await rawSrc(PROD, id, "a b&c");
  check("rawSrc (multi): token is percent-encoded", weird.src.endsWith("?t=a%20b%26c"), true);
  const ver = await versionRawSrc(PROD, id, 7, "x.y");
  check("versionRawSrc (multi)", ver.src, `https://${label}.slopcafe.tech/d/${id}/v/7/raw?t=x.y`);
  const dev = await rawSrc(DEV, id);
  check("rawSrc (dev): http + port kept", dev.src, `http://${label}.localhost:8787/d/${id}/raw`);
  const bad = await rawSrc(PROD, "not-an-id");
  check("rawSrc (multi): malformed id falls back to relative (fails closed: app /raw is Bearer-only)", bad.frameOrigin, null);
}

// The per-isolate memo: an invalid config logs ONCE across repeated reads, and
// a changed env recomputes (and logs again).
{
  logged.length = 0;
  const env = { CONTENT_ORIGIN: "https://slopcafe.tech", APP_ORIGIN: "https://slopcafe.com", ORIGIN_LABEL_KEY: "short" };
  for (let i = 0; i < 5; i++) contentOriginConfig(env);
  check("memo: five reads of one invalid config log once", logged.length, 1);
  check("memo: still invalid", contentOriginConfig(env).mode, "invalid");
  contentOriginConfig({ ...env, ORIGIN_LABEL_KEY: undefined });
  check("memo: a different env recomputes", logged.length, 2);
  check("memo: verdict follows the new inputs", contentOriginConfig({ ...env, ORIGIN_LABEL_KEY: KEY }).mode, "multi");
  check("memo: the short key never reaches a log line", logged.some((l) => l.includes('"short"')), false);
}

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall content-origin tests passed");
}
