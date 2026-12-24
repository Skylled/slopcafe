// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// What only the shipped WASM can show. The Rust suite (sanitizer/tests/) runs
// natively, where the stack is larger and slower code still finishes; this file
// repeats the size, depth and never-traps guarantees on the release build, and
// compares the TypeScript depth pre-screen with the parser it stands in for.
//
// Deterministic: fixed seeds. Needs sanitizer/pkg (`npm run build:wasm`).

import { existsSync, readFileSync } from "node:fs";
import { withoutScripts } from "../src/advisories.ts";
import { DEPTH_SCAN_CAP, maxNestingDepth } from "../src/depth.ts";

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

function rng(seed) {
  let s = seed;
  return (n) => {
    s = (Math.imul(s, 1103515245) + 12345) & 0x7fffffff;
    return (s >>> 8) % n;
  };
}
const MAX_DOM_DEPTH = 512; // src/document-write.ts

// --- the pre-screen sees every depth bomb ------------------------------------
// Random tag soup, repeated so that a unit leaving anything open becomes a bomb.
// Under-counting by a constant or by half is allowed (the exact check follows);
// missing a level per repeat is not. The scan is known to miss about one soup in
// 25,000 (misnested tables and selects), hence a small allowance.
{
  const NAMES = ["div", "p", "b", "a", "i", "span", "svg", "math", "g", "mi", "mtext", "mrow", "desc", "title",
    "foreignObject", "annotation", "style", "script", "textarea", "table", "tr", "td", "li", "ul", "dd", "select",
    "option", "button", "form", "h1", "ruby", "rt", "br", "foo", "noscript", "font color=x"];
  const LITERAL = ["<!--", "-->", "<!-->", "<![CDATA[", "]]>", 'x"', "'", ">", "x", '<p a="', "<div/>", "<g/>"];
  const r = rng(5);
  const REPEAT = 60;
  const missed = [];
  let bombs = 0;
  const N = 4000;
  for (let i = 0; i < N; i++) {
    let unit = "";
    for (let k = 2 + r(7); k > 0; k--) {
      const name = NAMES[r(NAMES.length)];
      const kind = r(8);
      unit += kind < 4 ? `<${name}>` : kind < 7 ? `</${name.split(" ")[0]}>` : LITERAL[r(LITERAL.length)];
    }
    const html = unit.repeat(REPEAT);
    const real = m.max_dom_depth(html);
    if (real >= REPEAT) bombs++;
    if (real > 2 * maxNestingDepth(html) + 25) missed.push(`${unit} (real ${real})`);
  }
  check("depth: the generator produces bombs", bombs > N / 10, true);
  check("depth: the pre-screen misses at most one", missed.slice(0, missed.length > 1 ? 5 : 0), []);
}
{
  // The same question asked on purpose: leave a formatting element open, then
  // offer its end tag (or a start tag that would replace it) somewhere the
  // parser may or may not act on it. Wherever the screen "forgets" the element
  // and the parser does not, each repeat nests one level it never sees. The
  // random soup above almost never builds these, and they used to get through:
  // `<p><b id=N>x</p><table><tr><td></b></td></tr></table>` scanned as 4 deep.
  const FMT = ["b", "i", "code", "font", "nobr", "em", "s", "u", "strong", "small", "tt", "big", "strike", "a"];
  const LEAVE = [
    (f, i) => `<p><${f} id=${i}>x</p>`, (f, i) => `<p><${f} id=${i}></p>`, (f, i) => `<div><${f} id=${i}>x</div>`,
    (f, i) => `<li><${f} id=${i}>x</li>`, (f, i) => `<${f} id=${i}>`, (f, i) => `<p><${f}></p>x`,
    (f, i) => `<blockquote><${f} id=${i}>x</blockquote>`, (f, i) => `<table><${f} id=${i}><tr><td>`,
  ];
  const AROUND = [
    ["<table><tr><td>", "</td></tr></table>"], ["<table><caption>", "</caption></table>"], ["<table>", "</table>"],
    ["<svg><td><foreignObject>", "</foreignObject></td></svg>"], ["<svg><foreignObject>", "</foreignObject></svg>"],
    ["<svg><desc>", "</desc></svg>"], ["<svg>", "</svg>"], ["<svg><g>", "</g></svg>"], ["<math><mtext>", "</mtext></math>"],
    ["<math><mi>", "</mi></math>"], ["<math>", "</math>"], ["<math><th><mtext>", "</mtext></th></math>"],
    ["<select>", "</select>"], ["<select><option>", "</select>"], ["<template>", "</template>"], ["<object>", "</object>"],
    ["<marquee>", "</marquee>"], ["<button>", "</button>"], ["<div>", "</div>"], ["<ul><li>", "</li></ul>"],
    ["<table><tr><td><object>", "</td></tr></table>"], ["<table><tr><td><select>", "</select></td></tr></table>"],
    ["<svg><foreignObject><table><tr><td>", "</td></tr></table></foreignObject></svg>"], ["<p>", "</p>"], ["", ""],
  ];
  const INSIDE = [
    (f) => `</${f}>`, (f) => `x</${f}>`, (f) => `<span></${f}>`, (f) => `<p></${f}></p>`, (f) => `<${f}></${f}>`, () => "<a>",
    (f) => `<div></${f}></div>`, (f) => `<br></${f}>`, (f) => `<${f}>`, (f) => `<td></${f}>`, (f) => `<svg></${f}>`, () => "</p>",
    (f) => `<select></${f}>`, () => "x", () => "",
  ];
  const AFTER = ["", "", "x", "<p>x</p>", "<foo/>", "</p>", "<p>"];
  const r = rng(11);
  const REPEAT = 60;
  const N = Number(process.env.CONFORMANCE_ROUNDS ?? 1) * 1500;
  const missed = [];
  let bombs = 0;
  for (let n = 0; n < N; n++) {
    const parts = [];
    for (let k = 1 + r(2); k > 0; k--) {
      const f = FMT[r(FMT.length)];
      const leave = LEAVE[r(LEAVE.length)];
      const [open, close] = AROUND[r(AROUND.length)];
      const inside = INSIDE[r(INSIDE.length)](f);
      const after = AFTER[r(AFTER.length)];
      const closed = r(5) > 0;
      parts.push((i) => leave(f, i) + open + inside + (closed ? close : "") + after);
    }
    let html = "";
    for (let i = 0; i < REPEAT; i++) for (const part of parts) html += part(i);
    const real = m.max_dom_depth(html);
    if (real >= REPEAT) bombs++;
    const scan = maxNestingDepth(html);
    // At the cap the screen has already refused it, however deep it really is.
    if (scan < DEPTH_SCAN_CAP && real > 2 * scan + 25) missed.push(`${parts.map((part) => part(0)).join("")} (real ${real}, scan ${scan})`);
  }
  check("depth: the formatting scenarios produce bombs", bombs > N / 10, true);
  check("depth: the pre-screen misses none of them", missed.slice(0, 5), []);
}
// Script text and `<font>` attributes: the two places where the screen follows
// the tokenizer's finer states. A script it ends too late, or a `<font>` it
// wrongly takes out of SVG, hides a level per repeat.
{
  const SCRIPT = ["<!--", "-->", "<!-->", "--", "-", ">", "<script>", "<script ", "</script>", "</script >", "<", "!", "x", " "];
  const FONT = ['<font x=" color ">', "<font x=a/size>", "<font color=x>", "<font SIZE>", "<font/face>", "<font =color>",
    '<font a="b"face=c>', "<font x='>' y=size>", "<font>", "</font>", "<svg>", "</svg>", "<g>", "<b>", "<div>", "</div>"];
  const r = rng(13);
  const REPEAT = 60;
  const N = Number(process.env.CONFORMANCE_ROUNDS ?? 1) * 1500;
  const missed = [];
  let bombs = 0;
  for (let i = 0; i < N; i++) {
    let unit;
    if (i % 2) {
      unit = "<script>";
      for (let k = 1 + r(8); k > 0; k--) unit += SCRIPT[r(SCRIPT.length)];
      unit += "</script><div>";
    } else {
      unit = "<svg>";
      for (let k = 1 + r(5); k > 0; k--) unit += FONT[r(FONT.length)];
    }
    const html = unit.repeat(REPEAT);
    const real = m.max_dom_depth(html);
    if (real >= REPEAT) bombs++;
    const scan = maxNestingDepth(html);
    if (scan < DEPTH_SCAN_CAP && real > 2 * scan + 25) missed.push(`${unit} (real ${real}, scan ${scan})`);
  }
  check("depth: the script and font scenarios produce bombs", bombs > N / 10, true);
  check("depth: the pre-screen misses none of the script and font scenarios", missed.slice(0, 5), []);
}
{
  // The bundled documents: the screen must not refuse what the parser accepts.
  const worst = ["publishing-guide", "http-api", "spec-solo", "for-agents"].map((name) => {
    const html = readFileSync(new URL(`../src/generated/docs/${name}.html`, import.meta.url), "utf8");
    return maxNestingDepth(html) - m.max_dom_depth(html);
  });
  check("depth: real documents are not over-counted", worst.every((d) => d <= 4), true);
}

// --- at the limit, nothing overflows the WASM stack --------------------------
for (const [name, open, close] of [
  ["div", "<div>", "</div>"],
  ["b", "<b>", "</b>"],
  ["blockquote", "<blockquote>", "</blockquote>"],
  ["list", "<ul><li>", "</li></ul>"],
  ["pre", "<pre>", "</pre>"],
  ["code", "<code>", "</code>"],
  ["definition", "<dl><dd>", "</dd></dl>"],
  ["table", "<table><tbody><tr><td>", "</td></tr></tbody></table>"],
  ["svg", "<g>", "</g>"],
  ["math", "<mrow>", "</mrow>"],
  ["math scripts", "<msup><mi>x</mi>", "</msup>"],
]) {
  const levels = Math.floor((MAX_DOM_DEPTH - 4) / (open.split("<").length - 1 - (open.includes("</") ? 1 : 0)));
  const body = open.repeat(levels) + "x" + close.repeat(levels);
  const html = name.startsWith("math") ? `<math>${body}</math>` : name === "svg" ? `<svg>${body}</svg>` : body;
  const outcome = [m.sanitize, m.sanitize_scripted].map((clean) => {
    try {
      const out = clean(html);
      m.html_to_markdown(out);
      return m.max_dom_depth(out) <= MAX_DOM_DEPTH + 1 && out.length > levels;
    } catch (e) {
      return String(e);
    }
  });
  check(`limit: ${name} nested to ${levels} is handled by both profiles`, outcome, [true, true]);
}
{
  const levels = MAX_DOM_DEPTH - 4;
  const text = m.html_to_markdown(m.sanitize_scripted("<dialog>".repeat(levels) + "x" + "</dialog>".repeat(levels)));
  check(`limit: dialog nested to ${levels} converts`, text.split("[/dialog]").length - 1, levels);
}
check(
  "limit: Markdown nested past it is refused before the sanitizer",
  maxNestingDepth(m.markdown_to_html(">".repeat(600) + " x")),
  DEPTH_SCAN_CAP,
);
{
  // Math adds depth of its own; together they still have to be caught.
  const md = `${">".repeat(480)} $${"\\sqrt{".repeat(45)}x${"}".repeat(45)}$`;
  const html = m.markdown_to_html(md);
  check("limit: deep math inside deep quotes is refused", [html.includes("<math"), maxNestingDepth(html)], [true, DEPTH_SCAN_CAP]);
}

// --- random TeX and Markdown: never a trap, and bounded output ---------------
{
  const ATOMS = ["$", "$$", "x", "1", "^", "_", "{", "}", "&", "\\\\", "%", "\n", "\n\n", " ", "`", "|", "[", "](u)", "# ",
    "> ", "- ", "<b>", "\\frac", "\\sqrt", "\\hat", "\\text{", "\\left(", "\\right)", "\\begin{matrix}", "\\end{matrix}",
    "\\begin{aligned}", "\\end{aligned}", "(\\begin{matrix})\\end{matrix}", "\\pmod{", "\\bra", "\\boxed{x}", "\\href{javascript:alert(1)}{x}", "\\def\\a{\\a\\a}\\a",
    "\\lfloor", "\\char`x", "\\not", "é", "𝐱", "\\", "\\unknown", "~~", "```\n"];
  const r = rng(9);
  let trap = null;
  let math = 0;
  for (let i = 0; i < 6000 && !trap; i++) {
    let md = "";
    for (let k = 1 + r(25); k > 0; k--) md += ATOMS[r(ATOMS.length)];
    if (i % 2) md = `$${md}$`;
    try {
      const html = m.markdown_to_html(md);
      math += html.includes("<math") ? 1 : 0;
      for (const clean of [m.sanitize, m.sanitize_scripted]) m.html_to_markdown(clean(html));
    } catch (e) {
      trap = `${JSON.stringify(md)}: ${e}`;
    }
  }
  check("tex: no input traps the module", trap, null);
  check("tex: the generator produces formulas", math > 300, true);

  // 1 MiB of each. The work and output budgets are per document, so repeating a
  // formula can't multiply them. Generous times: this guards against quadratics.
  for (const unit of ["$", "$x ", "$\\foo$ ", "$$x\n", "`$", "$\\frac{a}{b}$ ", `$${"x+".repeat(900)}x$ `]) {
    const md = unit.repeat(Math.ceil((1 << 20) / unit.length));
    const t0 = performance.now();
    const html = m.markdown_to_html(md);
    const label = JSON.stringify(unit.slice(0, 16));
    check(`tex: 1 MiB of ${label} is quick and bounded`, [performance.now() - t0 < 8000, html.length < 16 * md.length], [true, true]);
  }
}

// --- scripts and math in one document, across the language boundary ----------
{
  const html = m.sanitize_scripted(
    m.markdown_to_html("k $a^2$") +
      `<script id="s">const h = '<math><mi>z</mi></math>';</script><style>math{color:red}</style>`,
  );
  check("mixed: withoutScripts keeps the formula and drops both raw texts", m.html_to_markdown(withoutScripts(html)), "k $a^2$\n");
}

console.log(fails === 0 ? "\nall sanitizer conformance checks passed" : `\n${fails} FAILED`);
process.exit(fails === 0 ? 0 : 1);
