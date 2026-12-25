// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// src/script-review.ts: which scripted versions render live. The two places that
// apply it are driven in test/serve-content.test.mjs.

import { isReviewedVersion } from "../src/script-review.ts";

let fails = 0;
for (const [label, version_no, author_kind, published_ver, want] of [
  ["agent, never published", 1, "agent", null, false],
  ["agent, published", 2, "agent", 2, true],
  ["agent, newer than the published version", 3, "agent", 2, false],
  ["agent, older than the published version", 1, "agent", 2, false],
  ["operator, never published", 1, "operator", null, true],
  ["operator, not the published version", 3, "operator", 2, true],
  ["unknown author, unpublished", 1, null, null, false],
  ["unknown author, published", 1, null, 1, true],
  ["an unrecognised author kind earns nothing", 1, "Operator", null, false],
  // A query that forgot a column must not read as reviewed.
  ["missing columns", undefined, undefined, undefined, false],
]) {
  const got = isReviewedVersion({ version_no, author_kind, published_ver });
  if (got === want) console.log(`ok   ${label}`);
  else {
    console.log(`FAIL ${label}: want ${want}, got ${got}`);
    fails++;
  }
}
if (fails > 0) {
  console.error(`\n${fails} script-review test(s) FAILED`);
  process.exit(1);
}
console.log("\nall script-review tests passed");
