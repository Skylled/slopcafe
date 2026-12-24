// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for the pure half of the Markdown twin (src/markdown-twin.ts) and
// for /llms.txt (src/llms-txt.ts). The gated read (canRead + SERVED_VER_SQL)
// needs D1/R2 and is proven by test/e2e/markdown-twin.sh; the source scan at
// the end pins that it still routes through both.

import { readFileSync } from "node:fs";
import { parseIfMatch } from "../src/conditional.ts";
import { PUBLIC_ID_RE } from "../src/ids.ts";
import { llmsTxt, serveLlmsTxt } from "../src/llms-txt.ts";
import {
  etagListMatches,
  markdownAlternateLink,
  markdownEtag,
  markdownHeaderBlock,
  markdownTarget,
  markdownTwinUrl,
  prefersMarkdown,
} from "../src/markdown-twin.ts";
import { validateSlugInput } from "../src/metadata.ts";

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

// --- negotiation: who must NOT be moved off the HTML -------------------------
const CHROME =
  "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7";
for (const [label, accept] of [
  ["no header", null],
  ["empty", ""],
  ["curl / the Dart client", "*/*"],
  ["Chrome", CHROME],
  ["Firefox", "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"],
  ["JSON", "application/json"],
  ["text wildcard", "text/*"],
  ["plain text", "text/plain"],
  ["HTML preferred", "text/html, text/markdown;q=0.9"],
  ["XHTML preferred", "application/xhtml+xml, text/markdown;q=0.5"],
  ["wildcard preferred", "text/markdown;q=0.5, */*"],
  ["text wildcard preferred", "text/markdown;q=0.5, text/*;q=0.8"],
  ["Markdown refused", "text/markdown;q=0"],
  ["malformed q disqualifies the range", "text/markdown;q=high"],
  ["out-of-range q disqualifies the range", "text/markdown;q=7"],
  ["a lookalike type", "text/markdownish"],
  ["a parameter that merely contains the type", 'text/html;x="text/markdown"'],
]) {
  check(`HTML: ${label}`, prefersMarkdown(accept), false);
}

// --- negotiation: who gets Markdown ------------------------------------------
for (const [label, accept] of [
  ["exact", "text/markdown"],
  ["legacy alias", "text/x-markdown"],
  ["case and whitespace", "  Text/Markdown ; Q=0.9 , text/html;q=0.8"],
  ["with a charset", "text/markdown; charset=utf-8"],
  ["agent fetch tool (tie with HTML)", "text/markdown, text/html, */*"],
  ["tie, HTML first", "text/html, text/markdown"],
  ["low quality but unopposed", "text/markdown;q=0.1"],
  ["exact HTML quality beats the wildcard's", "text/markdown;q=0.5, text/html;q=0.1, */*"],
]) {
  check(`Markdown: ${label}`, prefersMarkdown(accept), true);
}

// --- addressing --------------------------------------------------------------
const ID = "0EtsEq6cnCeuOhBKO6ICzA";
check("id suffix", markdownTarget(`${ID}.md`, null), ID);
check("slug suffix", markdownTarget("my-doc.md", CHROME), "my-doc");
check("no suffix, browser", markdownTarget(ID, CHROME), null);
check("no suffix, negotiated", markdownTarget(ID, "text/markdown"), ID);
check("only ONE suffix is peeled", markdownTarget("a.md.md", null), "a.md");
check("bare suffix is an empty handle", markdownTarget(".md", null), "");
check("suffix is case-sensitive", markdownTarget("a.MD", null), null);
// The no-collision claim: no real handle can contain the suffix's dot.
check("public_id charset has no dot", PUBLIC_ID_RE.test("0EtsEq6cnCeuOhBKO6I.md"), false);
check("slug charset has no dot", validateSlugInput("my-doc.md").ok, false);
check("twin URL", markdownTwinUrl("https://x.test/s/a"), "https://x.test/s/a.md");
check(
  "Link header",
  markdownAlternateLink("https://x.test/s/a"),
  '<https://x.test/s/a.md>; rel="alternate"; type="text/markdown"',
);

// --- validator ---------------------------------------------------------------
const TAG = markdownEtag(ID, 3, "awh-md-v3");
check("tag", TAG, `"md1-${ID}-v3-awh-md-v3"`);
check("tag moves with the converter", TAG === markdownEtag(ID, 3, "awh-md-v4"), false);
check("tag moves with the document", TAG === markdownEtag("A".repeat(22), 3, "awh-md-v3"), false);
check("exact match", etagListMatches(TAG, TAG), true);
check("weak + list match", etagListMatches(`"x", W/${TAG}`, TAG), true);
check("wildcard", etagListMatches("*", TAG), true);
check("absent", etagListMatches(null, TAG), false);
for (const html of ['"v3"', 'W/"v3"', "v3", "3"]) {
  check(`the HTML's ${html} never matches`, etagListMatches(html, TAG), false);
}
check("as If-Match it is refused, not read as a version", parseIfMatch(TAG).kind, "invalid");

// --- header block ------------------------------------------------------------
const base = { url: "https://x.test/s/a", version: 2, createdAt: "2026-01-02T03:04:05.678Z" };
check(
  "full block",
  markdownHeaderBlock({ ...base, title: "Q3 \"plan\"", description: "All: of it" }),
  '---\ntitle: "Q3 \\"plan\\""\ndescription: "All: of it"\nurl: "https://x.test/s/a"\nversion: 2\ncreated: "2026-01-02T03:04:05.678Z"\n---\n\n',
);
check(
  "always present, even with no metadata",
  markdownHeaderBlock({ ...base, title: null, description: "" }),
  '---\nurl: "https://x.test/s/a"\nversion: 2\ncreated: "2026-01-02T03:04:05.678Z"\n---\n\n',
);
const hostile = markdownHeaderBlock({
  ...base,
  title: 'x"\n---\nversion: 99\u2028tags: [a]\u0085\u202eevil',
  description: "d\r\n---\r\n# Not the body",
});
check("a hostile title/description adds no line", hostile.split(/\r\n|[\n\r\u0085\u2028\u2029]/).length, 9);
check("…and closes no block", hostile.match(/^---$/gm).length, 2);
check("bidi override is stripped", hostile.includes("\u202e"), false);

// --- /llms.txt ---------------------------------------------------------------
const txt = llmsTxt("https://x.test");
for (const needle of [
  "https://x.test/s/<slug>.md",
  "https://x.test/d/<public_id>.md",
  "https://x.test/docs)",
  "https://x.test/openapi.json",
  "https://x.test/mcp",
]) {
  check(`llms.txt names ${needle}`, txt.includes(needle), true);
}
check("llms.txt bakes in no other host", /https?:\/\/(?!x\.test)/.test(txt), false);
const registry = JSON.parse(readFileSync(new URL("../scripts/platform-docs.json", import.meta.url), "utf8"));
const names = new Set(JSON.stringify(registry).match(/"name":"[^"]+"/g).map((m) => m.slice(8, -1)));
for (const [, name] of txt.matchAll(/\/docs\/([a-z0-9-]+)\)/g)) {
  check(`llms.txt links a bundled doc: ${name}`, names.has(name), true);
}
const res = serveLlmsTxt("https://x.test");
check("llms.txt type", res.headers.get("content-type"), "text/plain; charset=utf-8");
check("llms.txt nosniff", res.headers.get("x-content-type-options"), "nosniff");
check("llms.txt CSP sandbox", /default-src 'none'.*\bsandbox$/.test(res.headers.get("content-security-policy")), true);

// --- the gated read keeps its two rules --------------------------------------
const src = readFileSync(new URL("../src/serve-markdown.ts", import.meta.url), "utf8").replace(/\/\*[\s\S]*?\*\/|\/\/.*$/gm, "");
check("joins through SERVED_VER_SQL", src.includes("v.version_no = ${SERVED_VER_SQL}"), true);
check("never touches current_ver / updated_at / the source blob", /current_ver|updated_at|source_r2_key/.test(src), false);
check("gates with canRead", src.includes("!canRead(principal"), true);
check("the gate precedes the 304", src.indexOf("!canRead(principal") < src.indexOf("status: 304"), true);
check("the 304 precedes the cache and the blob", [src.indexOf("status: 304") < src.indexOf("converted.get("), src.indexOf("converted.get(") < src.indexOf("DOCS.get(")], [true, true]);

if (fails > 0) {
  console.log(`\n${fails} markdown-twin test(s) FAILED`);
  process.exit(1);
}
console.log("\nall markdown-twin tests passed");
