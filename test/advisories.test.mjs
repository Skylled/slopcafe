// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Regex-level coverage for src/advisories.ts — same negative-assertion
// shape as sanitizer/src/lib.rs tests. Each case: given (input, cleaned),
// the advisory output should contain (or not contain) certain entries.
//
// Critical: the entity-encoded-script case verifies we don't false-positive
// on legitimate text content that mentions stripped tags. False positives
// here would tell an agent it lost something it actually kept.
//
// Runs under Node's native TS strip via `--experimental-strip-types`.

import { detectAdvisories, SPARSE_TEXT_CHARS, withoutScripts } from "../src/advisories.ts";

const cases = [
  // [label, input, fakeCleaned, expectStripped[], expectWillNotRender[]]
  ["script stripped", "<script>alert(1)</script>", "", ["<script>"], []],
  // <style> is allowed (sanitizer v1.4): it survives, so there is NO stripped
  // advisory for it (false advisory would tell an agent its stylesheet vanished).
  [
    "style block survives — not stripped",
    "<style>.fr-btn{color:#222}</style><p>x</p>",
    "<style>.fr-btn{color:#222}</style><p>x</p>",
    [],
    [],
  ],
  // External URL inside a surviving stylesheet → will_not_render (CSP blocks it).
  [
    "external @import in CSS — will_not_render",
    "<style>@import url(\"https://x.example/a.css\");</style>",
    "<style>@import url(\"https://x.example/a.css\");</style>",
    [],
    ["external URL in CSS"],
  ],
  [
    "external url() background in CSS — will_not_render",
    "<style>.b{background:url(https://x.example/p.png)}</style>",
    "<style>.b{background:url(https://x.example/p.png)}</style>",
    [],
    ["external URL in CSS"],
  ],
  // data:/relative URLs in CSS are allowed by CSP — no advisory.
  [
    "data: URI in CSS — no advisory",
    "<style>.b{background:url(data:image/svg+xml,%3Csvg/%3E)}</style>",
    "<style>.b{background:url(data:image/svg+xml,%3Csvg/%3E)}</style>",
    [],
    [],
  ],
  [
    "link stylesheet stripped",
    "<link rel=\"stylesheet\" href=\"https://x.css\"><p>x</p>",
    "<p>x</p>",
    ["<link rel=stylesheet>"],
    [],
  ],
  ["iframe stripped", "<iframe src=\"//x\"></iframe>", "", ["<iframe>"], []],
  // <meta> reports two ways. An http-equiv meta keeps the security reason; a
  // boilerplate head meta gets the accurate "safe to omit" one. The rules
  // partition the family, so a document carrying both reports each exactly
  // once (the exact-count assertion below is what pins the no-double-report).
  [
    "meta http-equiv stripped — security reason",
    "<meta http-equiv=\"refresh\" content=\"0\">",
    "",
    ["<meta http-equiv>"],
    [],
  ],
  [
    "meta charset stripped — boilerplate reason, not the redirect warning",
    "<meta charset=\"UTF-8\"><p>x</p>",
    "<p>x</p>",
    ["head boilerplate"],
    [],
  ],
  [
    "meta viewport stripped — boilerplate reason",
    "<meta name=\"viewport\" content=\"width=device-width\"><p>x</p>",
    "<p>x</p>",
    ["head boilerplate"],
    [],
  ],
  [
    "both meta kinds — one advisory each, no double-report",
    "<meta charset=\"UTF-8\"><meta http-equiv=\"refresh\" content=\"0\"><p>x</p>",
    "<p>x</p>",
    ["head boilerplate", "<meta http-equiv>"],
    [],
  ],
  // <metadata> is an SVG element, not a head meta — the `[\s>]` after the name
  // keeps it out of both meta rules (the generic detector reports it instead).
  [
    "svg metadata is not a meta advisory",
    "<svg><metadata>x</metadata></svg>",
    "<svg></svg>",
    ["<metadata>"],
    [],
  ],
  ["form stripped", "<form action=\"/x\"><input></form>", "", ["<form>"], []],
  [
    "inline handler stripped",
    "<a href=\"https://x\" onclick=\"alert(1)\">x</a>",
    "<a href=\"https://x\" rel=\"noopener noreferrer\">x</a>",
    ["inline event handler"],
    [],
  ],
  [
    "javascript: URL stripped",
    "<a href=\"javascript:alert(1)\">x</a>",
    "<a rel=\"noopener noreferrer\">x</a>",
    ["javascript: URL"],
    [],
  ],
  [
    "data: URL in href stripped",
    "<a href=\"data:text/html,x\">x</a>",
    "<a rel=\"noopener noreferrer\">x</a>",
    ["data: URL"],
    [],
  ],
  [
    "data: URL in img src stripped",
    "<img src=\"data:image/png;base64,xxx\">",
    "<img>",
    ["data: URL"],
    [],
  ],
  [
    "aria-owns stripped",
    "<div aria-owns=\"victim\">x</div>",
    "<div>x</div>",
    ["IDREF-typed aria-*"],
    [],
  ],
  [
    "comment stripped",
    "<!-- hi --><p>x</p>",
    "<p>x</p>",
    ["HTML comment"],
    [],
  ],
  [
    "entity-encoded script — NOT stripped (false-positive guard)",
    "<p>The &lt;script&gt; tag is dangerous</p>",
    "<p>The &lt;script&gt; tag is dangerous</p>",
    [],
    [],
  ],
  [
    "external img survives — will_not_render",
    "<img src=\"https://example.com/a.png\">",
    "<img src=\"https://example.com/a.png\">",
    [],
    ["<img> with external src"],
  ],
  [
    "no changes — empty",
    "<h1>hi</h1><p>world</p>",
    "<h1>hi</h1><p>world</p>",
    [],
    [],
  ],
  [
    // Fragment/relative links still strip target — they navigate in-frame.
    // External http(s) links KEEP target="_blank" post-sanitizer-v1.2, so they
    // would NOT trigger this advisory (covered by the Rust sanitizer corpus).
    "target=_blank stripped on a non-external link",
    "<a href=\"#section\" target=\"_blank\">x</a>",
    "<a href=\"#section\" rel=\"noopener noreferrer\">x</a>",
    ["target= stripped"],
    [],
  ],
  // --- generic stripped-element detector (catch-all behind specific rules) ---
  [
    // No specific rule names <dialog>; the generic element-diff must catch it.
    "unknown element stripped (generic)",
    "<dialog>hi</dialog>",
    "hi",
    ["<dialog>"],
    [],
  ],
  [
    // Count reflects how many instances were removed.
    "unknown element count (generic)",
    "<canvas></canvas><canvas></canvas>",
    "",
    ["2 <canvas>"],
    [],
  ],
  [
    // html/head/body are allowed-but-unwrapped — losing the wrappers is NOT a
    // strip, so the generic detector must stay silent (no false positive).
    "structural wrappers unwrapped — not flagged",
    "<html><head></head><body><p>x</p></body></html>",
    "<p>x</p>",
    [],
    [],
  ],
  [
    // A tag name living inside a comment must not read as a missing element —
    // only the comment itself is reported.
    "tag inside comment — only comment flagged",
    "<!-- <dialog> --><p>x</p>",
    "<p>x</p>",
    ["HTML comment"],
    [],
  ],
  [
    // A tag name inside a stripped <script> body must not be double-reported as
    // a missing element — only the <script> is.
    "tag inside script body — only script flagged",
    "<script><dialog></dialog></script><p>x</p>",
    "<p>x</p>",
    ["<script>"],
    [],
  ],
  [
    // Prose that mentions an unsupported tag (entity-encoded) is not a strip.
    "entity-encoded unknown tag — not flagged",
    "<p>Use the &lt;dialog&gt; element</p>",
    "<p>Use the &lt;dialog&gt; element</p>",
    [],
    [],
  ],
  [
    // A mis-nested but ALLOWED tag (bare <td> outside a table) is dropped by
    // html5ever, not the allowlist — the generic detector must stay silent
    // rather than falsely claim it isn't in the allowlist.
    "context-sensitive allowed tag dropped by html5ever — not flagged",
    "<td>orphan cell</td>",
    "orphan cell",
    [],
    [],
  ],
];

let fails = 0;
for (const [label, input, cleaned, wantStripped, wantWNR] of cases) {
  const got = detectAdvisories(input, cleaned);
  const okS = wantStripped.every((needle) =>
    got.stripped.some((entry) => entry.toLowerCase().includes(needle.toLowerCase())),
  );
  const noExtraS = wantStripped.length === got.stripped.length || got.stripped.length >= wantStripped.length;
  const okW = wantWNR.every((needle) =>
    got.will_not_render.some((entry) => entry.toLowerCase().includes(needle.toLowerCase())),
  );
  const exactCountS = got.stripped.length === wantStripped.length;
  const exactCountW = got.will_not_render.length === wantWNR.length;
  const passed = okS && okW && exactCountS && exactCountW;
  console.log(`${passed ? "ok  " : "FAIL"} ${label}`);
  if (!passed) {
    console.log(`  want stripped: ${JSON.stringify(wantStripped)}`);
    console.log(`  got  stripped: ${JSON.stringify(got.stripped)}`);
    console.log(`  want will_not_render: ${JSON.stringify(wantWNR)}`);
    console.log(`  got  will_not_render: ${JSON.stringify(got.will_not_render)}`);
    fails++;
  }
}
// ---------------------------------------------------------------------------
// QL-871 PR 3: scripted-profile advisories. Pairs are (input, what
// `sanitize_scripted` emits), so a kept <script> never trips the static rule.
// ---------------------------------------------------------------------------
function scriptedCase(label, input, cleaned, staticTextLength, want) {
  const got = detectAdvisories(input, cleaned, { profile: "scripted", staticTextLength });
  const passed = want(got);
  console.log(`${passed ? "ok  " : "FAIL"} ${label}`);
  if (!passed) {
    console.log(`  got: ${JSON.stringify(got)}`);
    fails++;
  }
}
const prose = "x".repeat(200);
scriptedCase(
  "scripted: a kept inline <script> is NOT reported stripped",
  `<p>${prose}</p><script>go()</script>`,
  `<p>${prose}</p><script>go()</script>`,
  200,
  (g) => g.stripped.length === 0 && g.will_not_render.length === 0,
);
scriptedCase(
  "scripted: <script src> reports the dropped src",
  `<p>${prose}</p><script src="https://e.example/a.js"></script>`,
  `<p>${prose}</p><script></script>`,
  200,
  (g) => g.stripped.length === 1 && g.stripped[0].startsWith("1 <script src>"),
);
scriptedCase(
  "scripted: type=module reports the neutralization",
  `<p>${prose}</p><script type="module">import x from "./y.js"</script>`,
  `<p>${prose}</p><script type="text/plain">import x from "./y.js"</script>`,
  200,
  (g) => g.stripped.length === 1 && g.stripped[0].startsWith("1 <script type> rewritten to text/plain"),
);
scriptedCase(
  "scripted: an authored text/plain data block is NOT a neutralization",
  `<p>${prose}</p><script type="text/plain">notes</script>`,
  `<p>${prose}</p><script type="text/plain">notes</script>`,
  200,
  (g) => g.stripped.length === 0,
);
// The built-by-script advisory. `built(cleaned, n)` is whether it fires.
const isBuilt = (e) => e.startsWith("body built by script");
function builtCase(label, cleaned, staticTextLength, fires) {
  scriptedCase(label, cleaned, cleaned, staticTextLength, (g) =>
    fires ? g.will_not_render.length === 1 && isBuilt(g.will_not_render[0]) : g.will_not_render.length === 0,
  );
}
scriptedCase(
  "scripted: an empty shell filled by script → advisory naming NO static text and the remedy",
  `<div id="app"></div><script>render()</script>`,
  `<div id="app"></div><script>render()</script>`,
  0,
  (g) =>
    g.will_not_render.length === 1 &&
    g.will_not_render[0].includes("NO static text outside <script>") &&
    g.will_not_render[0].includes("in static HTML and let the script enhance it"),
);
scriptedCase(
  "scripted: a bare heading over a built body → advisory with the count",
  `<h1>Report</h1><div id="app"></div><script>render()</script>`,
  `<h1>Report</h1><div id="app"></div><script>render()</script>`,
  7,
  (g) => g.will_not_render.length === 1 && g.will_not_render[0].includes("only 7 characters of static text"),
);
builtCase("scripted: code length never counts as content", `<div id="app"></div><script>${"a();".repeat(500)}</script>`, 0, true);
builtCase("scripted: a data block beside the script doesn't hide it", `<script type="application/json" id="d">{}</script><script>r()</script>`, 0, true);
builtCase("scripted: controls that exist only inside script strings don't count", `<div id="app"></div><script>app.innerHTML = "<button>x</button>"</script>`, 0, true);
builtCase("scripted: at the threshold, no advisory", `<p>x</p><script>r()</script>`, SPARSE_TEXT_CHARS, false);
builtCase("scripted: one below the threshold fires", `<p>x</p><script>r()</script>`, SPARSE_TEXT_CHARS - 1, true);
builtCase("scripted: a terse tool with static controls is not built by script", `<h1>Counter</h1><button id="b">+1</button><script>r()</script>`, 14, false);
builtCase("scripted: short but script-free is not built by script", `<p>Hi</p>`, 2, false);
builtCase("scripted: only a data block runs nothing", `<p>Hi</p><script type="application/json">{}</script>`, 2, false);
builtCase("scripted: an emptied <script src> runs nothing", `<p>Hi</p><script></script>`, 2, false);
{
  const html = `<style>/* <script> */ .x{}</style><p>a</p><script id="s">var h = "<style>";</script><p>b</p>`;
  const got = withoutScripts(html);
  const passed = got === "<p>a</p><p>b</p>";
  console.log(`${passed ? "ok  " : "FAIL"} withoutScripts: raw text naming the other element doesn't mispair`);
  if (!passed) { console.log(`  got: ${got}`); fails++; }
}
scriptedCase(
  "scripted: on*= still reported (the scripted profile strips it too)",
  `<p>${prose}</p><button onclick="x()">b</button>`,
  `<p>${prose}</p><button>b</button>`,
  200,
  (g) => g.stripped.some((e) => e.includes("on*")),
);
{
  // Static writes never get scripted advisories, even with a tiny body.
  const g = detectAdvisories("<p>a</p>", "<p>a</p>");
  const passed = g.stripped.length === 0 && g.will_not_render.length === 0;
  console.log(`${passed ? "ok  " : "FAIL"} static: no sparse-text advisory without the scripted profile`);
  if (!passed) fails++;
}

{
  // The opt-in hint (QL-871 PR 4b): only on a static write, only on the
  // <script> entry, only when the caller says the instance runs scripts.
  const input = '<p onclick="x()">a</p><script>1</script><iframe src="y"></iframe>';
  const cleaned = "<p>a</p>";
  const plain = detectAdvisories(input, cleaned);
  const on = detectAdvisories(input, cleaned, { scriptsAvailable: true });
  const scripted = detectAdvisories(input, cleaned, { scriptsAvailable: true, profile: "scripted", staticTextLength: 200 });
  const hinted = (g) => g.stripped.filter((e) => /X-Doc-Script-Profile/.test(e));
  const cases = [
    ["hint: silent by default", hinted(plain).length === 0],
    ["hint: silent when the instance has scripts off",
      JSON.stringify(detectAdvisories(input, cleaned, { scriptsAvailable: false })) === JSON.stringify(plain)],
    ["hint: on exactly the <script> entry", hinted(on).length === 1 && hinted(on)[0].startsWith("1 <script>")],
    ["hint: names both doors", /script_profile "scripted" \(MCP\)/.test(hinted(on)[0] ?? "")],
    ["hint: every other entry unchanged", JSON.stringify(on.stripped.slice(1)) === JSON.stringify(plain.stripped.slice(1))],
    ["hint: never on a scripted write", hinted(scripted).length === 0],
    ["hint: nothing stripped → nothing said", detectAdvisories("<p>a</p>", "<p>a</p>", { scriptsAvailable: true }).stripped.length === 0],
  ];
  for (const [label, passed] of cases) {
    console.log(`${passed ? "ok  " : "FAIL"} ${label}`);
    if (!passed) fails++;
  }
}

process.exit(fails === 0 ? 0 : 1);
