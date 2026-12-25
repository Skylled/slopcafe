// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Math, end to end through the REAL sanitizer WASM and the TypeScript around it:
// Markdown → MathML → sanitize → advisories → title → text channel. The Rust
// suite owns the allowlist and the converter; this file owns the seams, which
// are string contracts between two languages.
//
// Needs sanitizer/pkg (`npm run build:wasm`), like test/docs-bundle.test.mjs.

import { existsSync, readFileSync } from "node:fs";
import { detectAdvisories } from "../src/advisories.ts";
import { maxNestingDepth } from "../src/depth.ts";
import { deriveTitleFromHtml } from "../src/metadata.ts";

const wasm = new URL("../sanitizer/pkg/sanitizer_bg.wasm", import.meta.url);
if (!existsSync(wasm)) {
  console.log("FAIL sanitizer/pkg is missing — run `npm run build:wasm` first");
  process.exit(1);
}
const m = await import("../sanitizer/pkg/sanitizer.js");
m.initSync({ module: new WebAssembly.Module(readFileSync(wasm)) });

let fails = 0;
function check(label, got, want) {
  const ok = JSON.stringify(got) === JSON.stringify(want);
  console.log(`${ok ? "ok  " : "FAIL"} ${label}`);
  if (!ok) {
    console.log(`  want: ${JSON.stringify(want)}\n  got:  ${JSON.stringify(got)}`);
    fails++;
  }
}

/** What the write core does with a Markdown body (`screenAndPrepare`). */
function write(md, sanitize = m.sanitize) {
  const html = m.markdown_to_html(md);
  const cleaned = sanitize(html);
  return { html, cleaned, adv: detectAdvisories(html, cleaned), text: m.html_to_markdown(cleaned).trim() };
}
const has = (list, needle) => list.some((e) => e.includes(needle));

// --- the happy path ----------------------------------------------------------
for (const [name, sanitize] of [["static", m.sanitize], ["scripted", m.sanitize_scripted]]) {
  const w = write(String.raw`Mass: $E = mc^2$.` + "\n\n$$\n\\frac{a}{b}\n$$", sanitize);
  check(`${name}: H carries MathML`, [w.cleaned.includes("<msup>"), w.cleaned.includes('<math display="block">')], [true, true]);
  check(`${name}: the text channel returns the TeX`, w.text, "Mass: $E = mc^2$.\n\n$$\\frac{a}{b}$$");
  check(`${name}: no advisories`, w.adv, { stripped: [], will_not_render: [] });
  check(`${name}: math alone doesn't raise modified`, w.cleaned, w.html);
}

// --- fallback ↔ advisory (the regex must match Rust's exact spelling) --------
{
  const w = write(String.raw`$\ce{H2O}$, $\ce{CO2}$, $\foo<1$ and $x$`);
  check("fallback: one advisory for all of them", w.adv.will_not_render.length, 1);
  const a = w.adv.will_not_render[0] ?? "";
  check("fallback: counts them", a.startsWith("3 formulas "), true);
  check("fallback: names the commands, unescaped", [a.includes('"\\ce"'), a.includes('"\\foo"')], [true, true]);
  check("fallback: nothing reported as stripped", w.adv.stripped, []);
  check("fallback: reads back as TeX", w.text.startsWith(String.raw`$\ce{H2O}$, $\ce{CO2}$`), true);
}
check("prose dollars: no advisory", write("costs $5 to $10, or $5–$10").adv, { stripped: [], will_not_render: [] });
check("a hand-written <code> isn't a formula", detectAdvisories("", '<code class="x">$x$</code>').will_not_render, []);
{
  // A scripted document may hold that markup in a string; nothing is untypeset.
  const html = m.sanitize_scripted(`<p>k</p><script>const s = '<code class="math-unrendered" title="math not typeset: x">';</script>`);
  check("the fallback's markup in a script isn't a formula", detectAdvisories(html, html, { profile: "scripted" }).will_not_render, []);
}

// --- hand-written MathML -----------------------------------------------------
{
  const run = (html) => detectAdvisories(html, m.sanitize(html)).stripped;
  check("clean MathML: nothing stripped", run("<math><mfrac><mi>a</mi><mi>b</mi></mfrac></math>"), []);
  const open = run("<p>k</p><math><mi>a</mi><mtext><b>x</b></mtext></math><math><mi>b</mi></math>");
  check("HTML in math: the removal is explained", open.length >= 1 && open[0].startsWith("2 <math> (removed with its content"), true);
  check("HTML in math: no '<mi> … text kept' lines", has(open, "<mi> (not in"), false);
  const xml = run('<math><semantics><mi>x</mi><annotation-xml encoding="text/html"><p>y</p></annotation-xml></semantics></math>');
  check("annotation-xml: says its content went too", has(xml, "1 <annotation-xml> (removed with its content"), true);
  const claim = '<math><semantics><mi>x</mi><annotation encoding="application/x-tex">y</annotation></semantics></math>';
  check("an annotation that isn't the formula's TeX is dropped", m.sanitize(claim), "<math><semantics><mi>x</mi></semantics></math>");
  check("…and the author is told why", run(claim).map((s) => s.slice(0, 40)), ["1 <annotation> (a TeX annotation is kept"]);
  const own = m.markdown_to_html("$\\frac{a}{b}$");
  check("our own output republished as HTML keeps its TeX", [m.sanitize(own), run(own)], [own, []]);
  check("maction: reported by name", has(run("<math><maction><mi>x</mi></maction></math>"), "<maction>"), true);
}

// --- titles ------------------------------------------------------------------
check("H1 with math → TeX once, no loose tokens", deriveTitleFromHtml(write("# On $x^2$ and $a<b$").cleaned), "On $x^2$ and $a<b$");
check("title fallback (no H1)", deriveTitleFromHtml(write("Let $n$ be").cleaned), "Let $n$ be");
check("H1 with bare MathML keeps its tokens", deriveTitleFromHtml("<h1>A <math><mi>x</mi></math></h1>"), "A x");
{
  const title = (attrs) => deriveTitleFromHtml(
    `<h1>A <math><semantics><mi>x</mi><annotation ${attrs}>hidden</annotation></semantics></math></h1>`,
  );
  check("title: the annotation may carry other attributes", title('id="t" encoding="Application/X-TeX"'), "A $hidden$");
  check("title: an annotation nobody sees stays out", title('encoding="text/plain"'), "A x");
}

// --- depth guards ------------------------------------------------------------
{
  const row = Array(8).fill(String.raw`\frac{\sqrt{x_{1}^{2}}}{y}`).join(" & ");
  const heavy = write(`$$\\begin{bmatrix} ${Array(8).fill(row).join(" \\\\ ")} \\end{bmatrix}$$`);
  check("heavy formula: typeset", heavy.cleaned.includes("<mtable"), true);
  check("heavy formula: far under the 512 depth limit", maxNestingDepth(heavy.html) < 40, true);
  const deep = `$${"\\sqrt{".repeat(45)}x${"}".repeat(45)}$`;
  check("deep formula: typeset", m.markdown_to_html(deep).includes("<msqrt>"), true);
  check("deep formula: pre-screen depth is bounded", maxNestingDepth(m.markdown_to_html(deep)) < 120, true);
  check("deep formula: precise depth agrees", m.max_dom_depth(m.sanitize(m.markdown_to_html(deep))) < 120, true);

  // Each of these overflows the converter's WASM stack, or doubles its work per
  // repetition, if it gets through. A trap would also break every check after it.
  for (const [name, tex] of Object.entries({
    braces: "{".repeat(2000) + "x" + "}".repeat(2000),
    "command chain": "\\hat ".repeat(2000) + "x",
    "unclosed delimiters": "\\lfloor x".repeat(60),
    "self-nesting macro": String.raw`\def\a{\a\a}\a`,
  })) {
    const t0 = performance.now();
    const w = write(`$${tex}$ then $y$`);
    check(`pathological (${name}): shown as TeX, reported, module still works`,
      [w.html.includes("math-unrendered"), w.adv.will_not_render.length, w.cleaned.includes("<mi>y</mi>")], [true, 1, true]);
    check(`pathological (${name}): quick`, performance.now() - t0 < 2000, true);
  }
}

console.log(fails === 0 ? "\nall math checks passed" : `\n${fails} FAILED`);
process.exit(fails === 0 ? 0 : 1);
