// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for src/review-html.ts — the operator review pages' rendering. The
// property under test: agent-written text can neither become markup on the page
// nor look different from its bytes (bidi overrides, zero-width characters).

import { diffLines } from "../src/diff.ts";
import { diffHref, manageHref, renderPlainText, renderUnifiedDiff, reviewText, sourceHref, versionReviewLinks } from "../src/review-html.ts";

let fails = 0;
function eq(label, got, want) {
  if (got === want) return console.log(`ok   ${label}`);
  console.log(`FAIL ${label}\n  want ${JSON.stringify(want)}\n  got  ${JSON.stringify(got)}`);
  fails++;
}

eq("markup is escaped", reviewText(`<script>alert("1")</script>&'`), "&lt;script&gt;alert(&quot;1&quot;)&lt;/script&gt;&amp;&#39;");
const mark = (cp) => `<span class="inv">U+${cp}</span>`;
for (const [name, cp] of [
  ["right-to-left override", "202E"],
  ["left-to-right isolate", "2066"],
  ["zero-width space", "200B"],
  ["zero-width joiner", "200D"],
  ["BOM", "FEFF"],
  ["NUL", "0000"],
  ["carriage return", "000D"],
  ["line separator", "2028"],
  ["Hangul filler", "3164"],
  ["tag character", "E0041"],
  ["shorthand format control", "1BCA0"],
  ["musical format control", "1D173"],
  ["Mongolian selector four", "180F"],
]) {
  eq(`${name} is made visible`, reviewText(`a${String.fromCodePoint(parseInt(cp, 16))}b`), `a${mark(cp)}b`);
}
eq("ordinary text, tabs, accents and emoji pass through", reviewText("\tcafé ☕️ 日本"), "\tcafé ☕️ 日本");

const html = renderUnifiedDiff(diffLines("a\n@@ -9 +9 @@\nz\n", "a\n<b>\nz\n").unified);
eq(
  "diff rows carry both line numbers; content that looks like a hunk header stays content",
  html,
  `<div class="hunk"><i></i><i></i>@@ -1,3 +1,3 @@</div>` +
    `<div class="ctx"><i>1</i><i>1</i> a</div>` +
    `<div class="del"><i>2</i><i></i>-@@ -9 +9 @@</div>` +
    `<div class="add"><i></i><i>2</i>+&lt;b&gt;</div>` +
    `<div class="ctx"><i>3</i><i>3</i> z</div>`,
);
eq("empty diff renders nothing", renderUnifiedDiff(""), "");
eq("plain text is numbered and escaped", renderPlainText("<a>\n\nb\n"), "<div><i>1</i>&lt;a&gt;</div><div><i>2</i></div><div><i>3</i>b</div>");
eq("very long text drops the numbering, not the escaping", renderPlainText("<\n".repeat(20001)), "&lt;\n".repeat(20001));

{
  // Unicode decides what is invisible, not a list someone has to keep complete.
  const missed = [];
  for (let cp = 0; cp < 0x110000; cp++) {
    if ((cp >= 0xd800 && cp < 0xe000) || cp === 0xfe0f) continue;
    const c = String.fromCodePoint(cp);
    if (/[\p{Cf}\p{Default_Ignorable_Code_Point}]/u.test(c) && !reviewText(c).includes("inv")) missed.push(cp.toString(16));
  }
  eq("no invisible or format character is missed", missed.join(" "), "");
}
{
  // Alternating, so no run-length trick could be what bounds it.
  const out = renderPlainText("\u0001\u200b".repeat(500_000));
  eq("very many invisible characters: still marked, in the compact form", out.slice(0, 16), "[U+0001][U+200B]");
  eq("...none left raw, and the page stays under 10x the text", `${/[\u0001\u200b]/.test(out)} ${out.length < 10_000_000}`, "false true");
}

const ID = "A".repeat(22);
eq("hrefs are attribute-escaped", diffHref(ID, 1, 2, "html"), `/d/${ID}/manage/diff?from=1&amp;to=2&amp;view=html`);
eq("from may be left to the default", diffHref(ID, null, 2), `/d/${ID}/manage/diff?to=2`);
eq("source href", sourceHref(ID, 3, "html"), `/d/${ID}/manage/source?version=3&amp;view=html`);
const labels = (...a) => [...versionReviewLinks(ID, ...a).matchAll(/>([^<]+)<\/a>/g)].map((m) => m[1]).join("|");
eq("row links: distinct bases", labels(5, 4, 3), "Diff vs published|Diff vs previous|Source");
eq("row links: previous IS published → one diff", labels(5, 4, 4), "Diff vs published|Source");
eq("row links: the published row itself", labels(4, 3, 4), "Diff vs previous|Source");
eq("row links: nothing published → the full text first", [labels(1, null, null), labels(2, 1, null)].join(" "), "Full text|Source Full text|Diff vs previous|Source");
eq("...which compares with an empty document", versionReviewLinks(ID, 2, 1, null).includes(`/d/${ID}/manage/diff?from=0&amp;to=2"`), true);
eq("manage href, plain and with the reviewed version", [manageHref(ID), manageHref(ID, 3)].join(" "), `/d/${ID}/manage /d/${ID}/manage?reviewed=3`);

if (fails) {
  console.error(`\n${fails} check(s) failed`);
  process.exit(1);
}
console.log("\nall review-html checks passed");
