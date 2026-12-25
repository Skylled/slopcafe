// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// The Bearer byte fail-safe (src/script-withhold.ts): which representation of a
// scripted version a request gets, its validator, and the placeholder itself.
// The wiring in src/serve.ts is proven by test/e2e/{script-profile,scripted-docs}.sh.

import {
  etagForVersion,
  etagForWithheldVersion,
  ifNoneMatchSatisfied,
  ifNoneMatchWithheld,
  parseIfMatch,
} from "../src/conditional.ts";
import { acceptsScriptedBytes, byteRepresentation, withheldPlaceholder } from "../src/script-withhold.ts";

let fails = 0;
function check(label, got, want) {
  const ok = JSON.stringify(got) === JSON.stringify(want);
  console.log(`${ok ? "ok  " : "FAIL"} ${label}`);
  if (!ok) {
    console.log(`  want: ${JSON.stringify(want)}`);
    console.log(`  got:  ${JSON.stringify(got)}`);
    fails++;
  }
}
const H = (o) => new Headers(o);
const AUTH = { authorization: "Bearer awh_x" };

// ----- the opt-in ------------------------------------------------------------
check("no header → no opt-in", acceptsScriptedBytes(H({})), false);
check("scripted → opt-in", acceptsScriptedBytes(H({ "X-Accept-Script-Profile": "scripted" })), true);
check("case + space tolerated", acceptsScriptedBytes(H({ "x-accept-script-profile": " Scripted " })), true);
check("list tolerated", acceptsScriptedBytes(H({ "x-accept-script-profile": "static, scripted" })), true);
for (const v of ["static", "", "*", "true", "1", "scripted2", "unscripted"]) {
  check(`${JSON.stringify(v)} is not an opt-in`, acceptsScriptedBytes(H({ "x-accept-script-profile": v })), false);
}

// ----- representation choice -------------------------------------------------
const stat = byteRepresentation(H(AUTH), "static", 3);
check("static: never withheld, plain ETag, NO added headers", stat, { withheld: false, etag: '"v3"', headers: {} });

const held = byteRepresentation(H(AUTH), "scripted", 3);
check("scripted + credential, no opt-in → withheld", held.withheld, true);
check("withheld: says so", held.headers["x-script-withheld"], "1");
check("withheld: own ETag", held.etag, '"v3-withheld"');

const real = byteRepresentation(H({ ...AUTH, "x-accept-script-profile": "scripted" }), "scripted", 3);
check("scripted + opt-in → real bytes", real.withheld, false);
check("opt-in: plain ETag", real.etag, '"v3"');
check("opt-in: no withheld marker", "x-script-withheld" in real.headers, false);
check("both scripted representations Vary alike", real.headers.vary, held.headers.vary);
check("Vary names the opt-in header", /x-accept-script-profile/i.test(held.headers.vary), true);

// The viewer's own iframe (no Authorization) must keep getting the document.
check("scripted, no credential header → not withheld", byteRepresentation(H({}), "scripted", 3).withheld, false);

// ----- validators never cross representations --------------------------------
check("tags differ", etagForVersion(3) === etagForWithheldVersion(3), false);
for (const v of ['"v3"', "v3", "3", 'W/"v3"', '"v2", "v3"', '"v2-withheld"', null, ""]) {
  check(`placeholder 304 refused for ${v}`, ifNoneMatchWithheld(v, 3), false);
}
check("placeholder revalidates against its own tag", ifNoneMatchWithheld('"v3-withheld"', 3), true);
check("… weakened by a proxy too", ifNoneMatchWithheld('W/"v3-withheld"', 3), true);
check("… and *", ifNoneMatchWithheld("*", 3), true);
check("real bytes 304 refused for the placeholder's tag", ifNoneMatchSatisfied('"v3-withheld"', 3), false);

// ----- the placeholder tag is no base for a write ----------------------------
check("If-Match refuses the placeholder's tag: it is no base for a write", parseIfMatch(held.etag), { kind: "withheld" });
check("… only that exact suffix", parseIfMatch('"v3-other"'), { kind: "invalid" });
check("… and only with the v", parseIfMatch('"3-withheld"'), { kind: "invalid" });

// ----- the placeholder page --------------------------------------------------
const page = withheldPlaceholder("https://slopcafe.example/d/AAAAAAAAAAAAAAAAAAAAAA");
check("page: no script, handler, frame or external load", /<script|<iframe|<img|<link|\son\w+=|url\(|@import/i.test(page), false);
check("page: says it is scripted", page.includes("Scripted document"), true);
check("page: links the viewer", page.includes('<a href="https://slopcafe.example/d/AAAAAAAAAAAAAAAAAAAAAA">'), true);
check("page: names the opt-in header", page.includes("X-Accept-Script-Profile: scripted"), true);
check("page: escapes the URL", withheldPlaceholder('https://x/"><b>').includes('"><b>'), false);

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
}
console.log("\nall script-withhold tests passed");
