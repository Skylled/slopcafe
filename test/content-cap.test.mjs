// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for the pure content-capability token core in src/content-cap.ts
// (QL-871 PR 1; docs/design/content-domain-design.md §6). Pure — explicit
// nowMs/pepper/epoch, no env. Needs the .ts resolver because content-cap.ts
// imports auth.ts / ids.ts.
//
// What a bug here would do: let a token for one document, version or scope
// open another; let an expired or forged token through; or make verification
// do unbounded work on a hostile `?t=` before the signature is checked.

import { createHmac } from "node:crypto";
import {
  CONTENT_CAP_MAX_LENGTH,
  CONTENT_CAP_TTL_MS,
  mintContentCap,
  verifyContentCap,
} from "../src/content-cap.ts";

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

const NOW = Date.parse("2026-12-10T12:00:00.000Z");
const PEPPER = "pepper-0123456789abcdef0123456789abcdef";
const EPOCH = "1";
const A = "laRU1tPauJXTPmbDleESkA";
const B = "AAAAAAAAAAAAAAAAAAAAAA";

const b64url = (s) => Buffer.from(s, "utf8").toString("base64url");
const hmacHex = (msg, key) => createHmac("sha256", key).update(msg).digest("hex");
/** Forge a token with the REAL key but an arbitrary payload, to probe field checks. */
const signWith = (payloadObjOrString, pepper = PEPPER, epoch = EPOCH) => {
  const raw = typeof payloadObjOrString === "string" ? payloadObjOrString : JSON.stringify(payloadObjOrString);
  const p = b64url(raw);
  const key = hmacHex(`awh-content-cap/v${epoch}`, pepper);
  return `${p}.${hmacHex(p, key)}`;
};

const live = (extra = {}) => ({ scope: "live", publicId: A, nowMs: NOW, pepper: PEPPER, epoch: EPOCH, ...extra });

// ----- mint → verify round-trip ---------------------------------------------

const tLive = await mintContentCap({ scope: "live", publicId: A, version: 3, nowMs: NOW, pepper: PEPPER, epoch: EPOCH });
check("mint: live token minted", typeof tLive, "string");
check("mint: token is URL-safe without encoding", /^[A-Za-z0-9_-]+\.[0-9a-f]{64}$/.test(tLive), true);
check("mint: well under the max length", tLive.length < CONTENT_CAP_MAX_LENGTH, true);

const p = await verifyContentCap(tLive, live());
check("verify: live round-trip", p !== null, true);
check("verify: pv", p?.pv, 1);
check("verify: scope", p?.s, "live");
check("verify: doc", p?.d, A);
check("verify: version carried (caller serves exactly this)", p?.v, 3);
check("verify: exp = now + default TTL", p?.exp, NOW + CONTENT_CAP_TTL_MS);
check("default TTL is 5 minutes", CONTENT_CAP_TTL_MS, 300000);
check("verify: live with matching expected version", (await verifyContentCap(tLive, live({ version: 3 }))) !== null, true);
check("verify: live with a different expected version", await verifyContentCap(tLive, live({ version: 4 })), null);

// The signing-key derivation is pinned against an independent node:crypto
// computation, so a silent change to the label or key order fails here.
check("mint: signature matches the documented derivation", tLive, signWith(Buffer.from(tLive.split(".")[0], "base64url").toString("utf8")));
check(
  "mint: payload is exactly {pv,s,d,v,exp}",
  Buffer.from(tLive.split(".")[0], "base64url").toString("utf8"),
  JSON.stringify({ pv: 1, s: "live", d: A, v: 3, exp: NOW + CONTENT_CAP_TTL_MS }),
);

const tVer = await mintContentCap({ scope: "version", publicId: A, version: 2, nowMs: NOW, pepper: PEPPER, epoch: EPOCH, ttlMs: 60000 });
check("verify: version round-trip", (await verifyContentCap(tVer, { scope: "version", publicId: A, version: 2, nowMs: NOW, pepper: PEPPER, epoch: EPOCH }))?.v, 2);
check("verify: custom TTL honored", (await verifyContentCap(tVer, { scope: "version", publicId: A, version: 2, nowMs: NOW, pepper: PEPPER, epoch: EPOCH }))?.exp, NOW + 60000);

// ----- scope / document / version binding -----------------------------------

check("scope: live token refused on a version route", await verifyContentCap(tLive, { ...live(), scope: "version", version: 3 }), null);
check("scope: version token refused on the live route", await verifyContentCap(tVer, live()), null);
check("scope: version route requires an expected version", await verifyContentCap(tVer, { ...live(), scope: "version" }), null);
check("version: v must equal the path's n", await verifyContentCap(tVer, { ...live(), scope: "version", version: 3 }), null);
check("doc: token for A refused for B", await verifyContentCap(tLive, live({ publicId: B })), null);
check("doc: malformed expected id refused", await verifyContentCap(tLive, live({ publicId: "nope" })), null);
check("verify: unknown route scope refused", await verifyContentCap(tLive, live({ scope: "admin" })), null);
check("verify: non-integer expected version refused", await verifyContentCap(tLive, live({ version: 3.5 })), null);

// ----- expiry ---------------------------------------------------------------

const exp = NOW + CONTENT_CAP_TTL_MS;
check("expiry: valid 1 ms before exp", (await verifyContentCap(tLive, live({ nowMs: exp - 1 }))) !== null, true);
check("expiry: refused exactly at exp", await verifyContentCap(tLive, live({ nowMs: exp })), null);
check("expiry: refused after exp", await verifyContentCap(tLive, live({ nowMs: exp + 1 })), null);
check("expiry: NaN clock refused", await verifyContentCap(tLive, live({ nowMs: NaN })), null);

// ----- key rotation ---------------------------------------------------------

check("rotation: CAP_EPOCH bump invalidates", await verifyContentCap(tLive, live({ epoch: "2" })), null);
check("rotation: HMAC_PEPPER rotation invalidates", await verifyContentCap(tLive, live({ pepper: PEPPER + "x" })), null);
const tEpoch2 = await mintContentCap({ scope: "live", publicId: A, version: 3, nowMs: NOW, pepper: PEPPER, epoch: "2" });
check("rotation: a new-epoch token verifies under the new epoch", (await verifyContentCap(tEpoch2, live({ epoch: "2" }))) !== null, true);
check("rotation: a new-epoch token fails under the old epoch", await verifyContentCap(tEpoch2, live()), null);

// ----- pepper unset → fail closed both ways ---------------------------------

check("mint: empty pepper → null", await mintContentCap({ scope: "live", publicId: A, version: 1, nowMs: NOW, pepper: "", epoch: EPOCH }), null);
check("mint: undefined pepper → null", await mintContentCap({ scope: "live", publicId: A, version: 1, nowMs: NOW, pepper: undefined, epoch: EPOCH }), null);
check("verify: empty pepper → null", await verifyContentCap(tLive, live({ pepper: "" })), null);
check("verify: undefined pepper → null", await verifyContentCap(tLive, live({ pepper: undefined })), null);
// A token signed under an EMPTY key must not verify when the pepper is unset.
check("verify: token signed with empty key refused when pepper unset", await verifyContentCap(signWith({ pv: 1, s: "live", d: A, v: 1, exp: NOW + 1000 }, ""), live({ pepper: "" })), null);

// ----- mint input validation ------------------------------------------------

const mint = (o) => mintContentCap({ scope: "live", publicId: A, version: 1, nowMs: NOW, pepper: PEPPER, epoch: EPOCH, ...o });
check("mint: bad id → null", await mint({ publicId: "short" }), null);
check("mint: version 0 → null", await mint({ version: 0 }), null);
check("mint: version -1 → null", await mint({ version: -1 }), null);
check("mint: version 1.5 → null", await mint({ version: 1.5 }), null);
check("mint: version unsafe integer → null", await mint({ version: 2 ** 53 }), null);
check("mint: version as string → null", await mint({ version: "1" }), null);
check("mint: unknown scope → null", await mint({ scope: "operator" }), null);
check("mint: zero TTL → null", await mint({ ttlMs: 0 }), null);
check("mint: negative TTL → null", await mint({ ttlMs: -1 }), null);
check("mint: NaN clock → null", await mint({ nowMs: NaN }), null);

// ----- tamper & malformed tokens --------------------------------------------

const [payloadB64, sig] = tLive.split(".");
const flip = (s, i) => s.slice(0, i) + (s[i] === "a" ? "b" : "a") + s.slice(i + 1);
check("tamper: flipped signature char", await verifyContentCap(`${payloadB64}.${flip(sig, 10)}`, live()), null);
check("tamper: flipped payload char", await verifyContentCap(`${flip(payloadB64, 5)}.${sig}`, live()), null);
const swapped = b64url(JSON.stringify({ pv: 1, s: "live", d: B, v: 3, exp: NOW + CONTENT_CAP_TTL_MS }));
check("tamper: payload swapped for doc B under A's signature", await verifyContentCap(`${swapped}.${sig}`, live({ publicId: B })), null);
check("malformed: uppercase hex signature refused", await verifyContentCap(`${payloadB64}.${sig.toUpperCase()}`, live()), null);
check("malformed: 63-char signature refused", await verifyContentCap(`${payloadB64}.${sig.slice(1)}`, live()), null);
check("malformed: 65-char signature refused", await verifyContentCap(`${payloadB64}.${sig}0`, live()), null);
check("malformed: non-hex signature refused", await verifyContentCap(`${payloadB64}.${"z".repeat(64)}`, live()), null);
check("malformed: oversized signature refused before compare", await verifyContentCap(`${payloadB64}.${"a".repeat(100000)}`, live()), null);
check("malformed: token over the length cap refused", await verifyContentCap("a".repeat(CONTENT_CAP_MAX_LENGTH + 1), live()), null);
check("malformed: no dot", await verifyContentCap(payloadB64 + sig, live()), null);
check("malformed: two dots", await verifyContentCap(`${payloadB64}.x.${sig}`, live()), null);
check("malformed: empty payload", await verifyContentCap(`.${sig}`, live()), null);
check("malformed: empty signature", await verifyContentCap(`${payloadB64}.`, live()), null);
check("malformed: empty token", await verifyContentCap("", live()), null);
check("malformed: null token", await verifyContentCap(null, live()), null);
check("malformed: non-string token", await verifyContentCap(12345, live()), null);
check("malformed: padded base64 payload refused", await verifyContentCap(`${payloadB64}=.${sig}`, live()), null);

// ----- field checks on CORRECTLY SIGNED payloads ----------------------------
// These prove the checks after the HMAC are real, not just covered by it.

const good = { pv: 1, s: "live", d: A, v: 3, exp: NOW + 1000 };
check("signed: the forging helper produces a valid token", (await verifyContentCap(signWith(good), live()))?.v, 3);
const fieldCase = async (label, payload) => check(label, await verifyContentCap(signWith(payload), live()), null);
await fieldCase("signed: pv 2 refused", { ...good, pv: 2 });
await fieldCase("signed: pv '1' (string) refused", { ...good, pv: "1" });
await fieldCase("signed: pv missing refused", { s: "live", d: A, v: 3, exp: NOW + 1000 });
await fieldCase("signed: scope 'version' refused on live route", { ...good, s: "version" });
await fieldCase("signed: d as array refused", { ...good, d: [A] });
await fieldCase("signed: d as object refused", { ...good, d: { toString: A } });
await fieldCase("signed: d case-variant refused", { ...good, d: A.toLowerCase() });
await fieldCase("signed: d with whitespace refused", { ...good, d: ` ${A}` });
await fieldCase("signed: v 0 refused", { ...good, v: 0 });
await fieldCase("signed: v -3 refused", { ...good, v: -3 });
await fieldCase("signed: v 3.5 refused", { ...good, v: 3.5 });
await fieldCase("signed: v '3' (string) refused", { ...good, v: "3" });
await fieldCase("signed: v 2^53 refused", { ...good, v: 2 ** 53 });
await fieldCase("signed: v missing refused", { pv: 1, s: "live", d: A, exp: NOW + 1000 });
await fieldCase("signed: exp as string refused", { ...good, exp: String(NOW + 1000) });
await fieldCase("signed: exp missing refused", { pv: 1, s: "live", d: A, v: 3 });
await fieldCase("signed: exp in the past refused", { ...good, exp: NOW - 1 });
check("signed: exp 1e400 (Infinity after parse) refused", await verifyContentCap(signWith(`{"pv":1,"s":"live","d":"${A}","v":3,"exp":1e400}`), live()), null);
check("signed: JSON array payload refused", await verifyContentCap(signWith(`[1,"live"]`), live()), null);
check("signed: JSON null payload refused", await verifyContentCap(signWith("null"), live()), null);
check("signed: non-JSON payload refused", await verifyContentCap(signWith("not json"), live()), null);
// Extra fields are ignored, and never echoed back: the returned payload is rebuilt.
const extra = await verifyContentCap(signWith({ ...good, admin: true }), live());
check("signed: extra field tolerated", extra?.v, 3);
check("signed: extra field not echoed", extra && "admin" in extra, false);

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall content-cap tests passed");
}
