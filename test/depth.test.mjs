// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for src/depth.ts — the O(n) `maxNestingDepth` byte scan the write
// path runs as a cheap pre-screen to reject depth-bombs BEFORE the ~O(n²)
// sanitize/tree-build (GitHub issue #42). Pure function, same Node-strip-types
// harness as the other test/*.test.mjs files. The end-to-end "reject before
// sanitize" wiring is exercised via wrangler dev (no D1 mock in v1).

import { maxNestingDepth, DEPTH_SCAN_CAP } from "../src/depth.ts";

let fails = 0;
function check(label, got, want) {
  const ok = got === want;
  console.log(`${ok ? "ok  " : "FAIL"} ${label}`);
  if (!ok) {
    console.log(`  want: ${want}`);
    console.log(`  got:  ${got}`);
    fails++;
  }
}

// ----- basics ---------------------------------------------------------------

check("empty string", maxNestingDepth(""), 0);
check("plain text, no tags", maxNestingDepth("hello world"), 0);
check("single element", maxNestingDepth("<p>hi</p>"), 1);
check("siblings, not nested", maxNestingDepth("<p>a</p><p>b</p><p>c</p>"), 1);
check("two levels", maxNestingDepth("<div><p>x</p></div>"), 2);
check(
  "full document wrapper",
  maxNestingDepth("<html><head></head><body><div><p>x</p></div></body></html>"),
  4,
);

// ----- nested-element depth IS the count ------------------------------------

check("nested divs ×10", maxNestingDepth("<div>".repeat(10) + "</div>".repeat(10)), 10);
check(
  "unclosed nested opens still count (auto-closed by a real parser)",
  maxNestingDepth("<div>".repeat(500)),
  500,
);
check(
  "DISALLOWED nested tags count too (same parse cost)",
  maxNestingDepth("<foo>".repeat(400) + "</foo>".repeat(400)),
  400,
);

// ----- end tags run against an open-element stack ---------------------------
// The scan's load-bearing property: an end tag that matches nothing open is
// IGNORED (as the parser ignores it), so it can't "close" a level that is in
// fact still open. The first cut of this scan decremented on ANY end tag, so
// every case below scanned as depth 1 while the real parse nested one element
// per repeat — which put the ~O(n²) sanitize path this screen exists to close
// right back within reach (176 KB of `<div></foo>` = 2.3 s in sanitize).

check("an unmatched end tag does not close the open element", maxNestingDepth("<div></foo>"), 1);
check(
  "unmatched end tags: real nesting is counted, not cancelled",
  maxNestingDepth("<div></foo>".repeat(300)),
  300,
);
check(
  "</p> with no open <p> is an INSERTED element, not a close",
  maxNestingDepth("<div></p>".repeat(300)),
  300,
);
check(
  "</br> is an INSERTED <br> leaf, not a close",
  maxNestingDepth("<div></br>".repeat(300)),
  300,
);
check("an end tag with nothing open at all is a no-op", maxNestingDepth("</div></div></div>"), 0);
check("end tags past the open element don't go negative", maxNestingDepth("<p>x</p></p></p><b>y</b>"), 1);
check("end tag matching is case-insensitive", maxNestingDepth("<div></DIV><div></div>"), 1);
check("end tag name stops at whitespace", maxNestingDepth("<div></div ><div></div>"), 1);
check("</> is not an end tag", maxNestingDepth("<div></><p>x</p></div>"), 2);

// A matching end tag pops the whole run above it — the elements a real parser
// would auto-close go with it, so honest markup measures its honest depth.
check("a close pops the unclosed elements above it", maxNestingDepth("<div><p>a<p>b</div><div>c</div>"), 2);
check(
  "properly closed list/table markup measures its true depth",
  maxNestingDepth("<ul>" + "<li>x</li>".repeat(200) + "</ul>"),
  2,
);
check(
  "unclosed <li> siblings accumulate (a deliberate over-count, never an under-count)",
  maxNestingDepth("<ul><li>a<li>b<li>c</ul>"),
  4,
);

// The search stops at a barrier element, so a stray end tag can't reach past a
// block boundary and flatten the count. `<foo><div></foo>` is the case that
// makes the barrier set load-bearing: the real parse ignores the `</foo>` over
// the special `<div>` and nests two levels per repeat (×200 → maxDomDepth 202),
// so a search that crossed the `<div>` to reach the `<foo>` would scan it flat.
check("an unknown end tag can't close through a barrier", maxNestingDepth("<foo><div></foo>".repeat(100)), 200);
check("a stray end tag can't close through a barrier", maxNestingDepth("<div><table></div>".repeat(100)), 200);
check(
  "but it does cross non-barrier elements to its match",
  maxNestingDepth("<div><span><b>x</div><div>y</div>"),
  3,
);

// ----- the count saturates at the cap ---------------------------------------
// Past the caller's reject threshold the verdict can't change, so the scan
// stops rather than stacking the rest of a bomb.

check("a depth-bomb saturates at the cap", maxNestingDepth("<div>".repeat(20000)), DEPTH_SCAN_CAP);
check(
  "an unmatched-end-tag bomb saturates too (the old scan reported 1)",
  maxNestingDepth("<div></foo>".repeat(20000)),
  DEPTH_SCAN_CAP,
);
check("the cap is one past document-write.ts's MAX_DOM_DEPTH (512)", DEPTH_SCAN_CAP, 513);
check("an explicit cap saturates there", maxNestingDepth("<div>".repeat(50), 10), 10);
check("input under an explicit cap is unaffected", maxNestingDepth("<div>".repeat(9), 10), 9);

// ----- void elements never inflate depth (the key false-positive guard) -----

check("a run of <br> is depth 0", maxNestingDepth("<br>".repeat(600)), 0);
check("paragraph full of <br> is depth 1", maxNestingDepth("<p>" + "<br>".repeat(600) + "</p>"), 1);
check(
  "void siblings (img/hr/input) don't nest",
  maxNestingDepth("<div>" + "<img src=x><hr><input>".repeat(300) + "</div>"),
  1,
);

// ----- self-closing tags are leaves -----------------------------------------

check(
  "self-closing SVG primitives don't nest",
  maxNestingDepth("<svg>" + "<rect/><circle/>".repeat(400) + "</svg>"),
  1,
);

// ----- comments / doctype / PI are skipped ----------------------------------

check("markup inside a comment is not counted", maxNestingDepth("<!--" + "<div>".repeat(600) + "-->"), 0);
check(
  "comment between real elements",
  maxNestingDepth("<div><!-- <div><div><div> --><p>x</p></div>"),
  2,
);
check("doctype is skipped", maxNestingDepth("<!doctype html><p>x</p>"), 1);

// ----- raw-text element CONTENT is skipped ----------------------------------

check("<style> CSS with angle brackets is not counted", maxNestingDepth("<style>" + "<div>".repeat(600) + "</style>"), 1);
check("<script> body with markup is not counted", maxNestingDepth("<script>" + "<a><b><c>".repeat(300) + "</script>"), 1);
check("<title> rcdata is not counted", maxNestingDepth("<title>a<b>c<d>e</title>"), 1);
check("<textarea> content is not counted", maxNestingDepth("<textarea>" + "<li>".repeat(600) + "</textarea>"), 1);
check(
  "unclosed <style> runs to EOF (no count of its content)",
  maxNestingDepth("<p>x</p><style>" + "<div>".repeat(600)),
  1,
);

// …and raw-text content can't reach the open-element stack either: an end tag
// inside CSS/JS/title text is text, so it must neither close a real element
// (which would under-count) nor be left half-parsed.
check(
  "end tags inside raw text don't close the elements around it",
  maxNestingDepth("<div><style>" + "</div>".repeat(50) + "</style><p>x</p></div>"),
  2,
);
check(
  "rcdata content is skipped, and the element after it still nests",
  maxNestingDepth("<div><title>a</div>b</title><p><b>x</b></p></div>"),
  3,
);
check(
  "a raw-text element is one level, whatever is nested around it",
  maxNestingDepth("<div><p><script>" + "<i>".repeat(300) + "</script></p></div>"),
  3,
);

// ----- quoted attribute values don't break the tag scan ---------------------

check("'>' inside an attribute value doesn't end the tag", maxNestingDepth('<a title="a>b">x</a>'), 1);
check(
  "'<' / '</…>' inside an attribute value is not a tag",
  maxNestingDepth('<a data="<div></div>"><span>x</span></a>'),
  2,
);

// ----- mixed realistic content stays shallow --------------------------------

check(
  "a typical report nests only a few levels",
  maxNestingDepth(
    "<section><h1>Title</h1><p>intro <strong>bold</strong></p>" +
      "<table><thead><tr><th>a</th></tr></thead><tbody><tr><td>1</td></tr></tbody></table>" +
      "<ul><li>one</li><li>two</li></ul></section>",
  ),
  5, // deepest path: section > table > thead/tbody > tr > th/td
);

// ----- tokenizer-accurate tag names (accumulating under-count bypasses) -----
//
// Each of these repeats a unit that the real parser nests one level deeper
// every time, while a name-shaped-characters scan reads them as balanced (or
// as leaves) and reports a flat depth. A flat reading here is exactly what
// lets a multi-megabyte depth bomb walk past the pre-screen and into the
// ~O(n²) sanitize path that issue #42 added this scan to protect.

check(
  "the HTML self-closing flag is IGNORED on ordinary elements — <div/> opens a div",
  maxNestingDepth("<div/>".repeat(300)),
  300,
);

check(
  "…including the shortest form, <b/> at 4 bytes per level",
  maxNestingDepth("<b/>".repeat(300)),
  300,
);

check(
  "…but foreign content really does self-close, so legitimate SVG stays flat",
  maxNestingDepth("<svg>" + "<path/>".repeat(400) + "</svg>"),
  1,
);

check(
  "an HTML integration point inside SVG switches back to HTML rules",
  maxNestingDepth("<svg><foreignObject>" + "<div/>".repeat(300)),
  302, // svg > foreignObject > 300 nested divs
);

check(
  "an end-tag name the tokenizer would extend closes nothing (</div=x>)",
  maxNestingDepth("<div></div=x>".repeat(300)),
  300,
);

check(
  "a start-tag name the tokenizer would extend can't be closed by the short name",
  maxNestingDepth("<div=x></div>".repeat(300)),
  300,
);

check(
  "…and the same for a name extended by '.' rather than '='",
  maxNestingDepth("<div></div.>".repeat(300)),
  300,
);

check(
  'a name-extended void lookalike is not void — <br"x> is an unknown element',
  maxNestingDepth('<br"x>'.repeat(300)),
  300,
);

// ----- markup that looks balanced but nests one level per repeat ------------
// Each unit below leaves an element open every time in a real parser (the
// depths were measured with `max_dom_depth`), so ×600 has to hit the cap.

for (const unit of [
  // HTML tags end foreign content, so the outer end tag closes nothing.
  "<svg><div/></svg>",
  "<math><b></math>",
  '<math><font color="red"></math>',
  "<svg></p><foo/></svg>",
  // In foreign content these are ordinary elements, not raw text.
  "<svg><style><g>",
  "<svg><title><div>",
  "<math><mrow><![CDATA[></mrow>]]>",
  // An integration point hides the elements outside it.
  "<div><svg><desc></div>",
  // Formatting elements are reopened in every later block.
  "<p><b></p>x",
  // `</form>` leaves its content open; an ignored tag closes nothing.
  "<form><foo></form>",
  "<tr><foo></tr>",
  "<dd><foo><li></foo>",
  // Quotes, comments and script text end where the tokenizer says they do.
  '<div></p a="></div>">',
  "<div><script><!--<script></script></div>--></script>",
]) {
  check(`nests per repeat: ${unit}`, maxNestingDepth(unit.repeat(600)), DEPTH_SCAN_CAP);
}
check("one stray quote doesn't hide the rest", maxNestingDepth('<p ">' + "<div>".repeat(600)), DEPTH_SCAN_CAP);
check("`<!-->` doesn't hide the rest", maxNestingDepth("<!-->" + "<div>".repeat(600)), DEPTH_SCAN_CAP);
check(
  "many blocks reopening many formatting elements are refused",
  maxNestingDepth(Array.from({ length: 300 }, (_, i) => `<p><b id=${i}></p>`).join("") + "<p>x</p>".repeat(5000)),
  DEPTH_SCAN_CAP,
);
check(
  "…but a few stray ones in a long document are not",
  maxNestingDepth("<p><b>a</p>".repeat(3) + "<p>x <i>y</i></p>".repeat(20000)),
  5,
);
check("a table cell keeps its stray formatting to itself", maxNestingDepth("<table>" + "<tr><td><b>x</td></tr>".repeat(600)), 4);

// An end tag closes a formatting element only where the parser can still reach
// it. Behind a cell, a caption, an `<object>`, a `<template>`, an integration
// point or a `<select>` it is ignored, so the element is still reopened in
// every later block: one level per repeat, in markup where each `<b>` seems to
// get its `</b>`.
const repeated = (unit, n = 600) => Array.from({ length: n }, (_, i) => unit(i)).join("");
for (const [label, unit] of [
  ["in a table cell", (i) => `<p><b id=${i}>x</p><table><tr><td></b></td></tr></table>`],
  ["in a table cell, after text", (i) => `<p><b id=${i}>x</p><table><tr><td>y</b></td></tr></table>`],
  ["in a caption", (i) => `<p><i id=${i}>x</p><table><caption></i></caption></table>`],
  ["in a <select>", (i) => `<p><b id=${i}>x</p><select><option></b></select>`],
  ["in an <object>", (i) => `<blockquote><s id=${i}>x</blockquote><object></s></object>`],
  ["in a <template>", (i) => `<blockquote><small id=${i}>x</blockquote><template><div></small></div></template>`],
  ["in <math><mtext>", (i) => `<p><small id=${i}>x</p><math><mtext></small></mtext></math>`],
  ["in <svg><desc>", (i) => `<p><b id=${i}>x</p><svg><desc><br></b></desc></svg>`],
  ["opened before a cell, closed inside it", (i) => `<table><b id=${i}><tr><td></b></td></tr></table>`],
]) {
  check(`an end tag ${label} leaves the element to be reopened`, maxNestingDepth(repeated(unit)), DEPTH_SCAN_CAP);
}
// Only a real table cell forgets what was left open inside it. An SVG or MathML
// element that is merely NAMED `td` does not.
for (const unit of [
  (i) => `<svg><td><foreignObject><p><b id=${i}>x</p></foreignObject></td></svg>`,
  (i) => `<svg><caption><foreignObject><p><b id=${i}>x</p></foreignObject></caption></svg>`,
  (i) => `<math><th><mtext><p><b id=${i}>x</p></mtext></th></math>`,
]) {
  check(`a foreign element named like a cell hides nothing: ${unit(0)}`, maxNestingDepth(repeated(unit)), DEPTH_SCAN_CAP);
}
// …and where the parser does act on the end tag, so does the scan.
check("an end tag at the same level still closes it", maxNestingDepth(repeated((i) => `<p><b id=${i}>x</p></b>`)), 2);
check("an end tag directly inside <svg> still closes it", maxNestingDepth(repeated((i) => `<p><b id=${i}>x</p><svg></b></svg>`)) < 8, true);
check("formatting closed inside its own cell stays there", maxNestingDepth(repeated((i) => `<table><tr><td><p><b id=${i}>x</p></b></td></tr></table>`)), 5);

// An HTML element left open inside an integration point keeps the foreign
// content around it open: from there the HTML rules are in charge, and they
// never match an SVG or MathML element.
for (const unit of [
  "<svg><foreignObject><span></foreignObject></svg>",
  "<svg><desc><span></desc></svg>",
  "<svg><title><i></title></svg>",
  "<math><mtext><span></mtext></math>",
  "<math><mi><i></mi></math>",
]) {
  check(`nests per repeat: ${unit}`, maxNestingDepth(unit.repeat(600)), DEPTH_SCAN_CAP);
}
check("…closed properly, it nests nothing", maxNestingDepth("<svg><foreignObject><span></span></foreignObject></svg>".repeat(600)), 3);
check("ordinary MathML still closes", maxNestingDepth("<math><mrow><mi>x</mi><mo>+</mo></mrow></math>".repeat(600)), 3);
// A formatting end tag can take the foreign content it sits in down with it.
// What follows is then HTML again, where `/>` closes nothing.
check(
  "after `</b>` inside <svg>, `/>` is no longer trusted",
  maxNestingDepth("<p><b></p><p><svg></b>" + "<foo/>".repeat(600)),
  DEPTH_SCAN_CAP,
);
// `</p>` inside foreign content ends it AND closes the paragraph. Leaving the
// paragraph open let the next `<p>` "close" it, with everything opened since.
check(
  "`</p>` inside <svg> closes the paragraph as well",
  maxNestingDepth(repeated((i) => `<mtext><p><nobr id=${i}></p><p><svg></nobr></p>`)),
  DEPTH_SCAN_CAP,
);
check("…and a paragraph closed that way nests nothing", maxNestingDepth("<p><svg></p><p>x</p>".repeat(600)), 2);
// A cell closed with an `<object>` still open leaves its marker behind, and a
// new `<a>` then no longer replaces the one already reopened.
check(
  "a marker left behind stops `<a>` replacing the last one",
  maxNestingDepth(repeated((i) => `<li><a id=${i}>x</li>y<table><tr><td><object></td></tr></table>`)),
  DEPTH_SCAN_CAP,
);
check(
  "…a cell closed properly leaves none",
  maxNestingDepth(repeated((i) => `<li><a id=${i}>x</li>y<table><tr><td><object></object></td></tr></table>`)),
  5,
);
// `<a>` inside an open `<a>` ends the outer one. Counting both as open let a
// later `</a>` close the one that was already gone, with the `<span>` above it.
check(
  "a link opened inside a link leaves one open, not two",
  maxNestingDepth("<b>" + repeated((i) => `</a><span></a><a id=${i}><a id=${i}>`)),
  DEPTH_SCAN_CAP,
);
check("…and nested links by themselves stay flat", maxNestingDepth(repeated((i) => `<a href="/d/${i}">x<a href="/d/${i}b">y</a>`)), 1);
// Closing a reopened formatting element takes the ordinary elements above it
// along. Their own end tag then closes nothing, and must not be matched against
// something further down: here it took the unclosed `<span>` with it.
check(
  "an element closed along with a formatting element is not closed twice",
  maxNestingDepth(repeated((i) => `</u><span></g><p><u id=${i}>x</p><g>`)),
  DEPTH_SCAN_CAP,
);
check("…a formatting element closed late costs nothing", maxNestingDepth(repeated((i) => `<p><b id=${i}>x</p><span>y</b>z</span>`)) < 8, true);
// Table parts are real directly inside a `<template>`, cell markers included.
check(
  "a cell left open in a <template> leaves its marker behind",
  maxNestingDepth(repeated((i) => `<p><a id=${i}></p>x<template><td></template>`)),
  DEPTH_SCAN_CAP,
);
check("…and `</template>` closes whatever is open inside", maxNestingDepth("<template><table><tr><td><object></template>".repeat(600)), 5);
// An end tag this scan can't follow may still have closed its element:
// `<a><div></a>` takes the `<a>` out from under the `<div>`. Believing it still
// open let the next `<a>` close it again, along with the `<foo>` opened since.
check(
  "a link closed from inside a block is not closed again by the next link",
  maxNestingDepth(repeated((i) => `<a id=${i}><svg><g><div></a></div></g></svg><foo/>`)),
  DEPTH_SCAN_CAP,
);
// With a marker left behind, an open `<a>` below it is hidden from the next one.
check(
  "a link below a marker left behind is not closed by the next link",
  maxNestingDepth(repeated((i) => `<a id=${i}><table><tr><td><object></a></td></tr></table><p>x</p>`)),
  DEPTH_SCAN_CAP,
);
check("…a block inside a link, properly closed, nests nothing", maxNestingDepth(repeated((i) => `<a href="/d/${i}"><div>card</div></a>`)), 2);
// KNOWN over-count, pinned so that a change to it is a decision: the parser
// closes this `<b>`, the scan can't be sure and keeps counting it.
check("bold closed inside a block it wraps is counted as still open", maxNestingDepth(repeated((i) => `<b id=${i}><div>x</b>y</div>`)), DEPTH_SCAN_CAP);
// An SVG element that is merely called `select` protects nothing: the end tag
// closes the reopened `<a>` and the `<svg>` with it, so `<foo/>` is HTML again.
check(
  "an SVG element named select does not make end tags inert",
  maxNestingDepth(repeated((i) => `<blockquote><a id=${i}>x</blockquote><svg><select></a><foo/>`)),
  DEPTH_SCAN_CAP,
);
// Ordinary documents are untouched by any of this.
check("links and bold in paragraphs", maxNestingDepth(repeated((i) => `<p>see <a href="/d/${i}">this</a> and <b>that</b></p>`)), 2);
check(
  "links and bold in table cells",
  maxNestingDepth("<table>" + repeated((i) => `<tr><td><a href="/d/${i}">x</a></td><td><b>y</b></td></tr>`) + "</table>"),
  4,
);
check("`a=b/>` is a value, `a=\"b\"/>` self-closes", [maxNestingDepth("<svg>" + "<g a=b/>".repeat(9)), maxNestingDepth("<svg>" + '<g a="b"/>'.repeat(9))].join(), "10,1");

// A script's text. After `<!--`, a later `<!--` supplies the two dashes that end
// the escape (`<!--<!-->`), so the `</script>` after it is the real end tag.
check(
  "a second comment opener inside a script can end the escape",
  maxNestingDepth("<script><!--<!--><script></script>" + "<div>".repeat(600)),
  DEPTH_SCAN_CAP,
);
check(
  "…and without it the inner script pair is still text",
  maxNestingDepth("<script><!--<script></script>" + "<div>".repeat(600) + "</script>"),
  1,
);
{
  // A long run of dashes that never reaches `>`: one pass, not one per dash.
  // (128 KB took about eight seconds when it was one per dash.)
  const t0 = performance.now();
  const depth = maxNestingDepth("<script>" + "-".repeat(1 << 17));
  check("a long run of dashes inside a script is scanned once", [depth, performance.now() - t0 < 2000].join(), "1,true");
}
// `<font>` leaves SVG only for an ATTRIBUTE named color, face or size. One of
// those words inside a value changes nothing, and the elements keep nesting.
check("`color` inside a quoted value keeps <font> in SVG", maxNestingDepth(repeated(() => '<svg><font x=" color ">')), DEPTH_SCAN_CAP);
check("…and so does `size` after a slash in an unquoted value", maxNestingDepth(repeated(() => "<svg><font x=a/size>")), DEPTH_SCAN_CAP);
check("…and `size` as a value closes with its <svg>", maxNestingDepth(repeated(() => "<svg><font x='>' y=size></svg>")), 2);
// With the attribute, `<font>` is HTML again and `</svg>` closes nothing.
for (const tag of ["<font color=x>", "<font SIZE>", "<font/face>", '<font a="b"face=c>', "<font x='>' size=1>", "<font =x color>"]) {
  check(`${tag} leaves SVG and stays open`, maxNestingDepth(repeated(() => `<svg>${tag}</svg>`)), DEPTH_SCAN_CAP);
}

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall depth tests passed");
}
