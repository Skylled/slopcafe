// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * `maxNestingDepth(html)` — an O(n) maximum element-nesting depth of an HTML
 * string by a single left-to-right scan, building NO DOM.
 *
 * Why it exists (GitHub issue #42): `sanitize()` (html5ever tree-build +
 * markup5ever_rcdom drop) and the precise `maxDomDepth` are BOTH ~O(n²) in
 * nesting depth — a near-byte-cap depth-bomb (the 5 MiB input cap allows ~1M
 * nested `<div>`s) makes them spend seconds before the `too_deep` rejection
 * (issue #41) can fire. The write path runs THIS scan first, on the (cheaply,
 * O(n)) converted HTML, and rejects a depth-bomb BEFORE the quadratic parse
 * ever touches it — empirically ~1000× cheaper than the tree-build.
 *
 * It is an APPROXIMATE measure of open-tag nesting, NOT the exact parsed-DOM
 * depth — the precise `maxDomDepth` check downstream stays the authoritative
 * guard against the converter's stack overflow; this scan only refuses the
 * egregious cases early. Every approximation is deliberately biased to
 * OVER-count (refuse a pathological input early — a false `too_deep` at worst)
 * rather than UNDER-count (hand a bomb to the quadratic parse this screen
 * exists to keep it away from). Where it can still under-count, that is called
 * out below and bounded — every remaining case is capped at a constant, never
 * once per repeated unit, because only an ACCUMULATING under-count can hide a
 * bomb. The list:
 *   - EXACT. Void elements don't increment (they're leaves) and comments /
 *     doctype / CDATA / processing-instructions are skipped, as the parser
 *     does. Quoted attribute values are skipped when finding a tag's `>`, so
 *     `attr="a>b"` doesn't end the tag early.
 *   - EXACT, load-bearing. Tag NAMES are extracted the way the tokenizer
 *     extracts them — every character up to whitespace / `/` / `>` / EOF, so
 *     `<div=x>` is an element named `div=x`. A "name-shaped characters" scan
 *     truncates it to `div`, which makes `<div=x></div>` and `<div></div=x>`
 *     both look balanced while the real parser nests one level per repeat.
 *     See `tagNameEnd`.
 *   - EXACT, load-bearing. The self-closing flag is honoured ONLY inside
 *     foreign content (`<svg>`/`<math>`, minus HTML integration points). On an
 *     ordinary HTML element `/>` is a parse error the tree builder ignores, so
 *     `<div/>` OPENS a div — the cheapest bomb of all at 6 bytes per level, and
 *     `<b/>` at 4. Honouring it inside SVG is what keeps a legitimate
 *     `<svg><path/>×400</svg>` measuring 1 rather than 400.
 *   - EXACT. Raw-text element CONTENT (script/style/textarea/title/…) is skipped
 *     where the parser treats it as text. Inside `<svg>`/`<math>` it doesn't,
 *     so there `<style>` and `<title>` content is counted like any other.
 *   - EXACT, load-bearing. An HTML tag that can't live in foreign content ends
 *     it (`FOREIGN_BREAKOUT`), and formatting elements left open are reopened in
 *     every later block (`FORMATTING_ELEMENTS`). Both nest one level per repeat
 *     in markup that looks balanced.
 *   - LOAD-BEARING. A formatting element left open is FORGOTTEN only where the
 *     parser would act on its end tag. It does not behind a scope barrier (a
 *     table, cell or caption, `<object>`, `<template>`, an integration point),
 *     inside a `<select>`, or past a marker that a badly closed cell left
 *     behind. Forgetting one the parser keeps misses a level per repeat:
 *     `<p><b id=N>x</p><table><tr><td></b></td></tr></table>` once scanned as
 *     4 deep. In doubt this scan keeps the element, which over-counts.
 *   - LOAD-BEARING. Once an HTML element is open inside an integration point,
 *     end tags follow the HTML rules, and those never match an SVG or MathML
 *     element: `<svg><foreignObject><span></foreignObject></svg>` closes
 *     nothing and nests three levels per repeat.
 *   - OVER-counts. A start tag that the real parser would treat as implicitly
 *     closing an open sibling (`<li>` under an open `<li>`, a table cell under
 *     a cell) is pushed anyway — this scan tracks tags, not
 *     insertion modes, so a long run of unclosed siblings accumulates depth the
 *     real parse would not.
 *     That includes VALID markup: 512 `<li>`, `<tr><td>` or `<dt><dd>` in a
 *     row with their optional end tags left out are refused, though the parser
 *     nests none of them. So are several hundred `<p><b>x</p>` with the `<b>`
 *     never closed, which the parser holds to three identical copies as long
 *     as no text sits between the blocks. A cap of three here would be wrong
 *     the moment text does (`<p><b></p>x` nests one level per repeat).
 *   - OVER-counts. An element the parser may already have closed is kept under
 *     a `?` name (`distrust`): counted, and closed by its end tag only when
 *     nothing is open above it. That covers what was opened after a formatting
 *     element lost its place and before its end tag came, a formatting element
 *     whose end tag arrived inside a block it wraps (`<b><div></b></div>`), and
 *     every open formatting element once a cell has left its marker behind.
 *     The alternative, matching such an element later, takes real elements
 *     down with it: `<a id=N><div></a></div><foo/>` scanned flat.
 *   - OVER-counts. Deeply-nested DISALLOWED tags (`<foo>…`) DO count — they
 *     cost the same to parse, which is exactly what we're bounding.
 *   - LOAD-BEARING, exact for the common shapes. End tags run against a real
 *     (bounded) open-element stack: `</name>` pops to the nearest matching open
 *     element, and an end tag matching nothing open is IGNORED — exactly as the
 *     parser ignores it. Getting this wrong is what re-opened the quadratic
 *     path: the first cut of this scan decremented on ANY end tag, so
 *     `<div></foo>` scanned as depth 1 while the real parse nests one `<div>`
 *     per repeat (measured: 176 KB → 2.3 s in `sanitize()`, 4× per doubling).
 *     `</br>` needs no special case for the same reason — `br` is void, so it
 *     is never on the stack, and HTML5 in fact turns `</br>` into an INSERTED
 *     `<br>` leaf rather than a close.
 *   - OVER-counts. The pop search stops at a barrier element (which ones depends
 *     on the end tag, as in the spec) or after `MAX_CLOSE_SEARCH` entries;
 *     either way the end tag is ignored, leaving depth where it was.
 *   - UNDER-counts by 1, non-accumulating. `</p>` with no `<p>` open inserts an
 *     empty `<p>` and immediately closes it, and `</br>` inserts a `<br>` leaf,
 *     so the true max is one deeper for that instant; this scan ignores both
 *     tags entirely. A single level, never stacked, so it can't become a bomb.
 *   - UNDER-counts by at most half. The parser inserts `<tbody>` and `<tr>`
 *     around a bare `<td>`, so nested tables can really be twice as deep as they
 *     scan. The exact check after sanitizing refuses those.
 *   - UNDER-counts by 2, constant. A fragment is parsed into the `html > body`
 *     the parser implies around it, which this tag scan doesn't model. Measured:
 *     `<div></foo>`×200 scans as 200, `maxDomDepth` of the sanitized bytes says
 *     202. Harmless against a 512 cap with ~20× headroom over the converter's
 *     ~10k-deep overflow.
 *   - UNDER-counts by up to two thirds inside a `<select>`, where the parser
 *     nests what this scan takes for closed (`<select>` then
 *     `</em><u id=N><optgroup><p><option>` repeated: three levels per repeat,
 *     one counted). A constant factor, so the exact check still bounds the cost.
 * `test/sanitizer-conformance.test.mjs` compares this scan with the real parser
 * twice: on random tag soup, and on shapes built to leave a formatting element
 * open and then close it somewhere awkward. It is a screen, not a proof: each
 * rule above was found by that comparison, and a longer run may find another.
 * The count saturates at `cap` — see `DEPTH_SCAN_CAP`.
 */

/**
 * The scan's own ceiling, and the bound on its open-element stack. Once the
 * count reaches this the verdict can no longer change — the caller rejects at
 * `MAX_DOM_DEPTH` (512, document-write.ts) and this is one past it — so the scan returns
 * immediately instead of walking (and stacking) the rest of a bomb. That keeps
 * both the time and the memory a depth-bomb can cost O(1) past this point, and
 * it means a reported depth of exactly `DEPTH_SCAN_CAP` means "at least this
 * deep", not "exactly this deep".
 *
 * Must stay > document-write.ts's `MAX_DOM_DEPTH`, or the pre-screen would saturate below
 * the reject threshold and pass every bomb. depth.ts is a leaf module (no core
 * import — that would be circular, and would drag D1/R2/WASM into the pure
 * unit tests), so the coupling is this comment plus the `cap` parameter: a
 * caller with a different threshold passes its own.
 */
export const DEPTH_SCAN_CAP = 513;

/**
 * How far down the open-element stack a `</name>` may look for its match.
 * The real parser's search is bounded by the barrier set below; this is the
 * belt-and-braces bound that keeps the scan O(n) when an adversary stacks a
 * long run of NON-barrier elements (`<b>`×N) under a stream of end tags.
 * Giving up means "ignore the end tag", i.e. it over-counts — the safe way.
 * 32 is well past what unclosed real markup needs and keeps that adversarial
 * shape at ~290 ms for a full 5 MiB input (vs ~1 ms for an actual depth-bomb,
 * which saturates the cap and returns almost immediately).
 */
const MAX_CLOSE_SEARCH = 32;

/** Elements with no end tag — count as leaves, never increment depth. */
const VOID_ELEMENTS = new Set([
  "area", "base", "br", "col", "embed", "hr", "img", "input",
  "link", "meta", "param", "source", "track", "wbr",
  // Obsolete ones the parser still knows; `<image>` becomes an `<img>`.
  "basefont", "bgsound", "frame", "image", "keygen",
]);

/** Table parts: ignored by the parser when no table is open. */
const TABLE_PARTS = new Set(["caption", "colgroup", "tbody", "td", "tfoot", "th", "thead", "tr"]);

/** One each per document; the parser ignores a second one. */
const DOCUMENT_TAGS = new Set(["html", "head", "body"]);

/**
 * Formatting elements. Left open when something around them closes, they are
 * REOPENED in every block that follows: `<p><b id=1></p><p><b id=2></p>…` nests
 * one level deeper per paragraph, and N of them make about N²/2 elements
 * (measured: 17 KB in, 7.9 MB out, 15 s in `sanitize()`).
 */
const FORMATTING_ELEMENTS = new Set([
  "a", "b", "big", "code", "em", "font", "i", "nobr", "s", "small", "strike",
  "strong", "tt", "u",
]);
/** Leaving one of these forgets the formatting elements left open inside it. */
const FORMATTING_SCOPES = new Set(["td", "th", "caption"]);
/** Most reopened formatting elements accepted, over the whole document. */
const MAX_REOPENED = 200_000;
/**
 * HTML elements an end tag can't see past when it looks for the formatting
 * element it closes (the parser's "in scope" test, and its markers). With one
 * of these open, `</b>` leaves alone every `<b>` that lost its place before it
 * opened: `<p><b id=1></p><table><td></b></td></table>` nests one level per
 * repeat, although each `<b>` seems to get its end tag.
 */
const HTML_SCOPE_BARRIERS = new Set(["applet", "caption", "marquee", "object", "table", "td", "template", "th"]);
/** The ones that put a marker in the parser's list of formatting elements. */
const MARKER_ELEMENTS = new Set(["applet", "caption", "marquee", "object", "td", "template", "th"]);

/**
 * Elements that a block's end tag closes on its way but nothing else does:
 * `<span><li></span>` leaves both open. `</b>` takes just the `<b>` out from
 * around one.
 */
const SOFT_BARRIERS = new Set([
  "p", "li", "dd", "dt", ...TABLE_PARTS,
]);

/** Elements that `</form>` closes on its way; it leaves any other one open. */
const IMPLIED_END = new Set(["dd", "dt", "li", "optgroup", "option", "p", "rb", "rp", "rt", "rtc"]);

/**
 * Elements whose content the HTML parser tokenizes as TEXT (RAWTEXT / RCDATA /
 * PLAINTEXT), so nested-looking `<…>` inside them are never elements — skip
 * their content. `<noscript>` is one because html5ever parses with scripting
 * enabled, in ammonia and in the converter alike; reading its content as markup
 * would let an end tag in there close something that is still open.
 */
const RAWTEXT_ELEMENTS = new Set([
  "script", "style", "textarea", "title",
  "xmp", "iframe", "noembed", "noframes", "noscript", "plaintext",
]);

/**
 * Elements a `</name>` search must NOT look past, for a name with no rule of
 * its own (`</foo>`, `</span>`): the HTML spec's *special* category. Hitting one
 * means the end tag is IGNORED and depth stays where it was, the over-counting
 * direction. Load-bearing: without `div` in it, `<foo><div></foo>` would find
 * the `<foo>` past the open `<div>` and pop, scanning flat at 2 while the real
 * parse nests two levels per repeat.
 */
const SEARCH_BARRIER_ELEMENTS = new Set([
  "address", "applet", "article", "aside", "blockquote", "body", "button",
  "center", "details", "dialog", "dir", "div", "dl", "fieldset", "figcaption",
  "figure", "footer", "form", "frameset", "h1", "h2", "h3", "h4", "h5", "h6",
  "head", "header", "hgroup", "html", "listing", "main", "marquee", "menu",
  "nav", "object", "ol", "pre", "search", "section", "select",
  "summary", "table", "template", "ul",
]);

/** A block's own end tag closes everything above it except these. */
const BLOCK_SCOPE = new Set([
  "applet", "caption", "frameset", "html", "marquee", "object", "select",
  "table", "td", "template", "th",
]);
/** The same for `</table>`, `</tr>`, `</td>`, …. */
const TABLE_SCOPE = new Set(["frameset", "html", "select", "table", "template"]);

/** Start tags that close an open `<p>` first. */
const CLOSES_P = new Set([
  "address", "article", "aside", "blockquote", "center", "details", "dialog",
  "dir", "div", "dl", "fieldset", "figcaption", "figure", "footer", "form",
  "h1", "h2", "h3", "h4", "h5", "h6", "header", "hgroup", "hr", "li", "dd",
  "dt", "listing", "main", "menu", "nav", "ol", "p", "plaintext", "pre",
  "search", "section", "summary", "ul", "xmp",
]);

/**
 * How the parser reads the CHILDREN of an open element:
 *   - "html": HTML rules. `/>` is ignored, raw-text elements swallow markup.
 *   - "svg" / "math": foreign rules. `<path/>` really self-closes, `<style>` is
 *     an ordinary element whose content is markup, `<![CDATA[` is real.
 *   - "either": this scan can't tell. Opens are counted, nothing is skipped, and
 *     end tags inside a doubtful region are ignored, so the error is an
 *     over-count.
 *
 * Which one applies has to be right in BOTH directions. Reading HTML as foreign
 * honours a `/>` the parser ignores; reading foreign as HTML skips the content
 * of an SVG `<style>` or `<title>` that the parser nests. Either is one level
 * missed per repeat.
 */
type Mode = "html" | "svg" | "math" | "either";

/** SVG elements whose children are HTML. */
const SVG_HTML_POINTS = new Set(["foreignobject", "desc", "title"]);
/** MathML elements whose children are HTML, except for the two names below. */
const MATHML_TEXT_POINTS = new Set(["mi", "mo", "mn", "ms", "mtext"]);
const MATHML_IN_TEXT = new Set(["mglyph", "malignmark"]);

/**
 * HTML start tags that end foreign content: the parser closes the `<svg>` or
 * `<math>` around them first, so `<svg><div/></svg>` leaves a `<div>` open and
 * nests one level per repeat. (`<font>` does so only with a color, face or size
 * attribute.)
 */
const FOREIGN_BREAKOUT = new Set([
  "b", "big", "blockquote", "body", "br", "center", "code", "dd", "div", "dl",
  "dt", "em", "embed", "h1", "h2", "h3", "h4", "h5", "h6", "head", "hr", "i",
  "img", "li", "listing", "menu", "meta", "nobr", "ol", "p", "pre", "ruby",
  "s", "small", "span", "strike", "strong", "sub", "sup", "table", "tt", "u",
  "ul", "var",
]);
const FONT_BREAKOUT_NAMES = new Set(["color", "face", "size"]);

function isAsciiAlpha(code: number): boolean {
  return (code >= 0x41 && code <= 0x5a) || (code >= 0x61 && code <= 0x7a);
}

/**
 * End index of the tag name starting at `from`, matching the HTML tokenizer's
 * tag-name state exactly: every character is APPENDED to the name until
 * whitespace, `/`, `>`, or EOF terminates it.
 *
 * This is deliberately NOT a "name-shaped characters" test. `<div=x>` is an
 * element named `div=x`, not a `div` — so a later `</div>` cannot close it.
 * Truncating the name at the first odd character would make the scan believe
 * those two tags pair up, and each `<div=x></div>` repetition would then read
 * as depth 1 while the real parser nests one level deeper every time. The same
 * confusion runs the other way for `</div=x>`, an end tag that matches nothing
 * and which the parser simply drops. Both are accumulating under-counts — the
 * one direction this scan must never err in — so the name has to be extracted
 * the way the tokenizer extracts it. It also fixes the VOID/RAWTEXT lookups for
 * free: `<br"x>` is an unknown element the parser pushes, not a void `br`.
 */
function tagNameEnd(html: string, from: number, n: number): number {
  let j = from;
  while (j < n) {
    const c = html.charCodeAt(j);
    if (isWhitespace(c) || c === 0x2f /* / */ || c === 0x3e /* > */) break;
    j++;
  }
  return j;
}

function isWhitespace(code: number): boolean {
  return code === 0x20 || code === 0x09 || code === 0x0a || code === 0x0c || code === 0x0d;
}

function asciiLower(code: number): number {
  return code >= 0x41 && code <= 0x5a ? code + 0x20 : code;
}

/**
 * Find the `>` that closes the tag whose attributes start at `from`, following
 * the tokenizer's attribute states. A quote only opens a value right after `=`:
 * in `<p x">` it is part of a name, and treating it as an opening quote would
 * skip everything up to the next quote in the document, however many elements
 * that is. Returns the index of the `>` (or -1 if unterminated) and whether the
 * tag self-closes (`… />`; not `a=b/>`, where the slash belongs to the value).
 */
function findTagEnd(html: string, from: number): { gt: number; selfClosing: boolean } {
  const n = html.length;
  let i = from;
  for (;;) {
    let slash = false;
    while (i < n && (isWhitespace(html.charCodeAt(i)) || html.charCodeAt(i) === 0x2f)) {
      slash = html.charCodeAt(i) === 0x2f;
      i++;
    }
    if (i >= n) return { gt: -1, selfClosing: false };
    if (html.charCodeAt(i) === 0x3e /* > */) return { gt: i, selfClosing: slash };
    // Attribute name; a leading `=` is part of it.
    i++;
    while (i < n) {
      const c = html.charCodeAt(i);
      if (isWhitespace(c) || c === 0x2f || c === 0x3e || c === 0x3d /* = */) break;
      i++;
    }
    while (i < n && isWhitespace(html.charCodeAt(i))) i++;
    if (html.charCodeAt(i) !== 0x3d) continue;
    i++;
    while (i < n && isWhitespace(html.charCodeAt(i))) i++;
    const q = html.charCodeAt(i);
    if (q === 0x22 /* " */ || q === 0x27 /* ' */) {
      const close = html.indexOf(html[i]!, i + 1);
      if (close < 0) return { gt: -1, selfClosing: false };
      i = close + 1;
    } else {
      while (i < n && !isWhitespace(html.charCodeAt(i)) && html.charCodeAt(i) !== 0x3e) i++;
    }
  }
}

/**
 * Whether the start tag whose attributes run from `from` to `end` (its `>`, or
 * the end of the input) has an attribute NAMED `color`, `face` or `size`: what
 * makes `<font>` leave SVG or MathML content. Same attribute states as
 * `findTagEnd`, so one of those words inside a value does not count. Saying yes
 * when the parser says no would close foreign elements that are still open.
 */
function hasFontBreakoutAttr(html: string, from: number, end: number): boolean {
  let i = from;
  while (i < end) {
    const c = html.charCodeAt(i);
    if (isWhitespace(c) || c === 0x2f /* / */) {
      i++;
      continue;
    }
    // Attribute name; a leading `=` is part of it.
    let j = i + 1;
    while (j < end) {
      const d = html.charCodeAt(j);
      if (isWhitespace(d) || d === 0x2f || d === 0x3e || d === 0x3d /* = */) break;
      j++;
    }
    if (j - i <= 5 && FONT_BREAKOUT_NAMES.has(html.slice(i, j).toLowerCase())) return true;
    i = j;
    while (i < end && isWhitespace(html.charCodeAt(i))) i++;
    if (i >= end || html.charCodeAt(i) !== 0x3d) continue;
    i++;
    while (i < end && isWhitespace(html.charCodeAt(i))) i++;
    if (i >= end) break;
    const q = html.charCodeAt(i);
    if (q === 0x22 /* " */ || q === 0x27 /* ' */) {
      const close = html.indexOf(html[i]!, i + 1);
      if (close < 0 || close >= end) break;
      i = close + 1;
    } else {
      while (i < end && !isWhitespace(html.charCodeAt(i)) && html.charCodeAt(i) !== 0x3e) i++;
    }
  }
  return false;
}

/** Index just past the comment that starts at `from` (`<!--`), as the tokenizer
 *  ends it: `-->`, `--!>`, or at once for `<!-->` and `<!--->`. */
function commentEnd(html: string, from: number): number {
  const at = from + 4;
  if (html[at] === ">") return at + 1;
  if (html.startsWith("->", at)) return at + 2;
  const end = /--!?>/g;
  end.lastIndex = at;
  return end.test(html) ? end.lastIndex : html.length;
}

/**
 * Index just past the `</script>` that ends a script whose text starts at
 * `from`. After `<!--`, a nested `<script` … `</script>` pair is still text, so
 * the first `</script>` is not always the end.
 *
 * The pattern must stay linear on any input: it matches `-->` and never a run
 * of dashes (`--+>` rescans the run from every dash when no `>` follows, and a
 * megabyte of dashes then takes minutes). A longer run followed by `>` still
 * ends in `-->`, so nothing is lost.
 */
function findScriptClose(html: string, from: number): number {
  const re = /<!--|-->|<\/?script(?=[\s/>])/gi;
  re.lastIndex = from;
  let escaped = false;
  let nested = false;
  for (let m = re.exec(html); m; m = re.exec(html)) {
    const t = m[0]!;
    if (t === "<!--") {
      // Its two dashes can end the escape (`<!-->`), whether this is the first
      // `<!--` or a later one, so the next match starts at them either way.
      escaped = true;
      re.lastIndex = m.index + 2;
    } else if (t.endsWith(">")) {
      escaped = nested = false;
    } else if (t[1] !== "/") {
      if (escaped) nested = true;
    } else if (nested) {
      nested = false;
    } else {
      const { gt } = findTagEnd(html, re.lastIndex);
      return gt < 0 ? html.length : gt + 1;
    }
  }
  return html.length;
}

/**
 * From `from`, find the matching `</name…>` (ASCII-case-insensitive, the name
 * followed by whitespace / `/` / `>`) and return the index just past its `>`.
 * Unclosed raw text runs to EOF. No allocation — manual case-insensitive
 * compare keeps the whole scan O(n) even with many raw-text blocks.
 */
function findRawClose(html: string, from: number, lowerName: string): number {
  const n = html.length;
  const nameLen = lowerName.length;
  let i = from;
  while (i < n) {
    if (html.charCodeAt(i) === 0x3c /* < */ && html.charCodeAt(i + 1) === 0x2f /* / */) {
      let k = 0;
      while (k < nameLen && asciiLower(html.charCodeAt(i + 2 + k)) === lowerName.charCodeAt(k)) {
        k++;
      }
      if (k === nameLen) {
        const after = i + 2 + nameLen;
        const next = html.charCodeAt(after); // NaN past EOF
        if (Number.isNaN(next) || next === 0x3e || next === 0x2f || isWhitespace(next)) {
          const { gt } = findTagEnd(html, after);
          return gt < 0 ? n : gt + 1;
        }
      }
    }
    i++;
  }
  return n;
}

/** The open elements, outermost first, and how each one's children are read. */
type Stack = {
  names: string[];
  kids: Mode[];
  /** `unclosed.length` when each element opened. */
  marks: number[];
  /** Formatting elements that lost their place without an end tag of their own. */
  unclosed: string[];
  /** Indices in `names` of the open scope barriers, innermost last. */
  scopes: number[];
  /** Entries of `unclosed` below this are out of every end tag's reach for good. */
  floor: number;
  /** How many of each name are open: end tags matching nothing cost no search. */
  counts: Map<string, number>;
};

function tally(open: Stack, name: string, by: number): void {
  open.counts.set(name, (open.counts.get(name) ?? 0) + by);
}

function push(open: Stack, name: string, kids: Mode): void {
  const at = open.names.length;
  const own = modeAt(open, at);
  // An integration point (`<foreignObject>`, `<mtext>`, …) is a barrier too,
  // and so is anything this scan can't place.
  if (own === "html" ? HTML_SCOPE_BARRIERS.has(name) || kids === "either" : kids !== own || own === "either") {
    open.scopes.push(at);
  }
  open.names.push(name);
  open.kids.push(kids);
  open.marks.push(open.unclosed.length);
  tally(open, name, 1);
}

/** Where the entries of `unclosed` that an end tag can still reach begin. */
function scopeStart(open: Stack): number {
  const at = open.scopes[open.scopes.length - 1];
  return Math.max(open.floor, at === undefined ? 0 : open.marks[at]!);
}

/** Pop down to `length`. `closed` is the end tag's name, if one did this. */
function truncate(open: Stack, length: number, closed?: string): void {
  const { names, marks, scopes } = open;
  for (let k = length; k < names.length; k++) tally(open, names[k]!, -1);
  while (scopes.length > 0 && scopes[scopes.length - 1]! >= length) scopes.pop();
  // A cell or caption going away takes what was left open inside it. Only a
  // real one: an SVG element that happens to be called `td` has no such effect.
  // And only when it goes alone. The parser clears its list back to ONE marker
  // per closed cell, so `<td><object></td>` leaves the cell's own marker behind
  // for good: nothing before it is ever closed by an end tag again, and a new
  // `<a>` no longer replaces the last one. Then keep everything, out of reach.
  let end = names.length;
  let markers = 0;
  let cell = -1;
  for (let k = length; k < names.length; k++) {
    if (!MARKER_ELEMENTS.has(names[k]!) || modeAt(open, k) !== "html") continue;
    markers++;
    if (cell < 0 && FORMATTING_SCOPES.has(names[k]!)) cell = k;
  }
  const own = markers === 1 && MARKER_ELEMENTS.has(names[length]!) && names[length] === closed;
  const stale = markers > 1 || (markers === 1 && cell < 0 && !own);
  if (cell >= 0 && !stale) {
    open.unclosed.length = Math.min(open.unclosed.length, marks[cell]!);
    end = cell;
  }
  for (let k = length; k < end; k++) {
    const raw = names[k]!;
    // One this scan stopped trusting (`distrust`) is reopened all the same.
    const name = raw.charCodeAt(0) === 0x3f /* ? */ ? raw.slice(1) : raw;
    if (FORMATTING_ELEMENTS.has(name) && modeAt(open, k) === "html" && !(k === length && raw === closed)) {
      // Every later block reopens it — identical ones included: the parser
      // keeps only three of those in its list, but the copies it has already
      // reopened stay open (`<p><b></p>x` nests one level per repeat).
      open.unclosed.push(name);
    }
  }
  if (stale) {
    open.floor = open.unclosed.length;
    // The ones still open are hidden from a new `<a>` as well, and from the
    // careful way a formatting end tag closes its element.
    for (let k = 0; k < length; k++) {
      if (FORMATTING_ELEMENTS.has(names[k]!) && modeAt(open, k) === "html") distrust(open, k);
    }
  }
  names.length = length;
  open.kids.length = length;
  marks.length = length;
}

/**
 * `name` is closed (or replaced) for good: don't reopen it. Only where the
 * parser would act on it — nothing inside a `<select>` is, and a scope barrier
 * hides whatever lost its place before it opened.
 */
function forget(open: Stack, name: string): boolean {
  if (open.counts.get("select")) {
    // Maybe not an HTML `<select>` at all (`<svg><select>`), and then the end
    // tag does act, and may take the foreign content along.
    doubtForeign(open);
    return false;
  }
  const from = scopeStart(open);
  for (let at = open.unclosed.length - 1; at >= from; at--) {
    if (open.unclosed[at] === name) {
      open.unclosed.splice(at, 1);
      adopt(open, at);
      return true;
    }
  }
  return false;
}

/** Elements that stay open when a formatting element below them is closed. */
const STAYS_OPEN = new Set([...SEARCH_BARRIER_ELEMENTS, ...SOFT_BARRIERS].filter((name) => name !== "dialog" && name !== "search"));

/**
 * The entry that was at `at` in `unclosed` has just been closed for good. If
 * the parser had reopened it, it sat BELOW the ordinary elements opened since,
 * and closing it took them off the stack as well: after `<p><u>x</p><g></u>`
 * the `<g>` is gone, and a later `</g>` closes nothing. Left as it was, that
 * `</g>` took down whatever had been opened in between.
 *
 * Whether the parser had reopened it is more than this scan knows (it keeps
 * entries the parser has dropped). So those elements are neither removed nor
 * trusted: they stay counted under a `?` name, and their end tag is ignored
 * from then on — unless nothing is open above them — instead of falling
 * through to an element further down.
 * Block-level elements stay open either way, and so do formatting elements.
 */
function adopt(open: Stack, at: number): void {
  const { names, marks } = open;
  const barrier = open.scopes[open.scopes.length - 1] ?? -1;
  for (let k = names.length - 1; k > barrier && marks[k]! > at; k--) {
    const name = names[k]!;
    if (modeAt(open, k) !== "html" || FORMATTING_ELEMENTS.has(name) || STAYS_OPEN.has(name)) continue;
    distrust(open, k);
  }
}

/** Keep counting the element at `k`, but let its end tag find it only on top. */
function distrust(open: Stack, k: number): void {
  const name = open.names[k]!;
  if (name.startsWith("#") || name.startsWith("?")) return;
  open.names[k] = `?${name}`;
  tally(open, name, -1);
  tally(open, open.names[k]!, 1);
}

/**
 * The parser may just have closed the foreign content we are in: an end tag for
 * a formatting element it had reopened underneath takes everything above that
 * element with it. Stop trusting that we are still inside.
 */
function doubtForeign(open: Stack): void {
  const { kids } = open;
  for (let j = kids.length - 1; j >= 0 && (kids[j] === "svg" || kids[j] === "math"); j--) kids[j] = "either";
}

/** The mode in which the element at `k` was itself parsed. */
function modeAt(open: Stack, k: number): Mode {
  return k > 0 ? open.kids[k - 1]! : "html";
}

/**
 * Apply a `</name>` to the open-element stack, in place. Pops to the nearest
 * matching open element; an end tag that matches nothing — or whose match is
 * hidden behind a barrier / past the search bound — is IGNORED, exactly as the
 * parser ignores it, leaving the stack (and so the depth) untouched.
 */
function closeElement(open: Stack, name: string): void {
  const { names, kids } = open;
  let k = names.length - 1;
  // `</body>` and `</html>` close nothing yet, and a `<frameset>` may have been
  // ignored when it opened.
  if (name === "body" || name === "html" || name === "frameset") return;
  // An element that may be gone already (see `adopt`): with nothing above it,
  // closing it costs nothing either way.
  const top = names[k];
  if (top !== undefined && top.charCodeAt(0) === 0x3f /* ? */ && top.slice(1) === name) return truncate(open, k, top);
  if (!open.counts.get(name) && name !== "p" && name !== "br") {
    if (FORMATTING_ELEMENTS.has(name) && forget(open, name)) doubtForeign(open);
    return;
  }
  // Foreign content: the parser searches it to its root, past any name, before
  // the HTML rules get a say. `</p>` and `</br>` end it outright.
  const foreign = (m: Mode) => m === "svg" || m === "math";
  while (k >= 0 && foreign(kids[k]!)) {
    if (names[k] === name) return truncate(open, k, name);
    if (!foreign(modeAt(open, k))) {
      // `</p>` and `</br>` end the foreign content; `</p>` then closes a `<p>`
      // like any other. Leaving that `<p>` open would let a later `<p>` "close"
      // it, and everything opened since along with it.
      if (name === "p" || name === "br") {
        truncate(open, k);
        if (name === "br") return;
      }
      k--;
      break;
    }
    k--;
  }
  if (name === "form") {
    // Takes the form off the parser's stack but leaves what is open inside it.
    if (k < names.length - 1) return;
    while (k >= 0 && IMPLIED_END.has(names[k]!)) k--;
    if (names[k] === "form") truncate(open, k, name);
    return;
  }
  if (name === "template") {
    // Closes the nearest `<template>` whatever is open inside it: a table, a
    // cell, an `<object>`.
    for (const floor = Math.max(0, k + 1 - MAX_CLOSE_SEARCH); k >= floor; k--) {
      if (names[k] === name && modeAt(open, k) === "html") return truncate(open, k, name);
    }
    return;
  }
  const formatting = FORMATTING_ELEMENTS.has(name);
  const block = SEARCH_BARRIER_ELEMENTS.has(name) || SOFT_BARRIERS.has(name);
  const barrier = !block
    ? SEARCH_BARRIER_ELEMENTS
    : name === "table" || TABLE_PARTS.has(name)
      ? TABLE_SCOPE
      : BLOCK_SCOPE;
  let crossed = false;
  const floor = Math.max(0, k + 1 - MAX_CLOSE_SEARCH);
  for (; k >= floor; k--) {
    const openName = names[k]!;
    // Matched: this element and everything the parser would auto-close above
    // it come off together, so the new depth is this element's own index.
    if (openName === name) {
      // Once an HTML element is open inside an integration point, the HTML
      // rules are in charge and they only ever match an HTML element:
      // `<svg><foreignObject><span></foreignObject></svg>` closes nothing.
      if (k < names.length - 1 && modeAt(open, k) !== "html") break;
      if (!formatting || !crossed) return truncate(open, k, name);
      names.splice(k, 1);
      kids.splice(k, 1);
      open.marks.splice(k, 1);
      for (let j = 0; j < open.scopes.length; j++) if (open.scopes[j]! > k) open.scopes[j]!--;
      tally(open, name, -1);
      return;
    }
    // This may be the match, or it may be gone already (see `adopt`).
    if (openName.charCodeAt(0) === 0x3f /* ? */ && openName.slice(1) === name) break;
    // A cell or caption hides the formatting elements opened outside it.
    if (formatting && FORMATTING_SCOPES.has(openName) && modeAt(open, k) === "html") break;
    if (SOFT_BARRIERS.has(openName)) {
      if (!block && !formatting) break;
      crossed = true;
    }
    // An integration point stops the search as well: `<svg><desc></svg>`
    // closes nothing.
    if (barrier.has(openName) || modeAt(open, k) !== "html") break;
    if (name === "p" && openName === "button") break;
    if (name === "li" && (openName === "ol" || openName === "ul")) break;
  }
  const forgot = formatting && forget(open, name);
  // The match is out of this scan's sight, but the parser might reach it and
  // take foreign content down with it: stop trusting that we are still inside.
  if (forgot || names.includes(name)) doubtForeign(open);
  // And it may have taken the formatting element out from under a block:
  // `<a><div></a>` closes the `<a>`. A later `<a>` must not close it again,
  // with everything opened since.
  if (formatting && !forgot) {
    for (let j = names.length - 1; j >= 0; j--) {
      if (names[j] === name && modeAt(open, j) === "html") {
        distrust(open, j);
        break;
      }
    }
  }
}

/**
 * `<a>` with an `<a>` still open: the parser ends the outer one first, as if by
 * `</a>`. Where that end tag can't reach it (a table in between) the outer one
 * stays an ancestor but stops being an open `<a>`, so no later `</a>` may close
 * it — it would take everything opened since along. Behind a marker (a cell, an
 * `<object>`) the parser doesn't see the outer one at all and it stays as it is.
 */
function closeLink(open: Stack): void {
  if (open.counts.get("select")) return;
  if (!open.counts.get("a")) {
    forget(open, "a");
    return;
  }
  closeElement(open, "a");
  const { names } = open;
  for (let k = names.length - 1; k >= 0; k--) {
    if (modeAt(open, k) !== "html") continue;
    if (MARKER_ELEMENTS.has(names[k]!)) return;
    if (names[k] === "a") {
      names[k] = "#a";
      tally(open, "a", -1);
      tally(open, "#a", 1);
      return;
    }
  }
}

/** How the children of a `<name …>` parsed under `mode` will be read. */
function childMode(name: string, mode: Mode, open: Stack): Mode {
  if (mode === "svg") return SVG_HTML_POINTS.has(name) ? "html" : "svg";
  if (mode === "math") {
    if (MATHML_TEXT_POINTS.has(name)) return "html";
    // HTML or MathML, depending on its `encoding`.
    return name === "annotation-xml" ? "either" : "math";
  }
  if (mode === "either") return "either";
  if (name === "svg" || name === "math") {
    // Not even created inside a `<select>` or `<frameset>`, by some parsers.
    return open.names.includes("select") || open.names.includes("frameset") ? "either" : name;
  }
  if (MATHML_IN_TEXT.has(name) && MATHML_TEXT_POINTS.has(open.names[open.names.length - 1] ?? "")) {
    return "either";
  }
  return "html";
}

export function maxNestingDepth(html: string, cap: number = DEPTH_SCAN_CAP): number {
  const n = html.length;
  let i = 0;
  const open: Stack = { names: [], kids: [], marks: [], unclosed: [], scopes: [], floor: 0, counts: new Map() };
  const seen = new Set<string>();
  let reopened = 0;
  let max = 0;
  /** End tags before this index are ignored: text that may or may not be markup. */
  let deafUntil = 0;

  while (i < n) {
    const lt = html.indexOf("<", i);
    if (lt < 0) break;
    i = lt;
    const next = html.charCodeAt(i + 1); // NaN past EOF
    const mode = open.kids[open.kids.length - 1] ?? "html";

    // <!-- comment -->  ·  <!doctype …>  ·  <![CDATA[ … ]]>
    if (next === 0x21 /* ! */) {
      if (html.startsWith("<!--", i)) {
        i = commentEnd(html, i);
      } else if (mode !== "html" && html.startsWith("<![CDATA[", i)) {
        const end = html.indexOf("]]>", i + 9);
        const after = end < 0 ? n : end + 3;
        if (mode !== "either") {
          i = after;
        } else {
          deafUntil = Math.max(deafUntil, after);
          i += 9;
        }
      } else {
        const end = html.indexOf(">", i + 2);
        i = end < 0 ? n : end + 1;
      }
      continue;
    }

    // <? processing instruction (HTML5 parses as a bogus comment to `>`)
    if (next === 0x3f /* ? */) {
      const end = html.indexOf(">", i + 2);
      i = end < 0 ? n : end + 1;
      continue;
    }

    // </close>
    if (next === 0x2f /* / */) {
      if (!isAsciiAlpha(html.charCodeAt(i + 2))) {
        const end = html.indexOf(">", i + 2);
        i = end < 0 ? n : end + 1;
        continue;
      }
      const j = tagNameEnd(html, i + 2, n);
      const { gt } = findTagEnd(html, j);
      if (gt < 0) break; // an unterminated tag is dropped with the rest
      const name = html.slice(i + 2, j).toLowerCase();
      // A void end tag (`</br>`, `</img>`) can never match in HTML: void
      // elements are leaves and are never pushed. Skipping the search is just
      // the cheap way to say so.
      const isVoid = (mode === "html" || mode === "either") && VOID_ELEMENTS.has(name);
      if (i >= deafUntil && !isVoid) closeElement(open, name);
      i = gt + 1;
      continue;
    }

    // <open …>
    if (isAsciiAlpha(next)) {
      const j = tagNameEnd(html, i + 1, n);
      const name = html.slice(i + 1, j).toLowerCase();
      const { gt, selfClosing } = findTagEnd(html, j);
      const after = gt < 0 ? n : gt + 1;
      let own = mode;

      if (
        (mode === "svg" || mode === "math") &&
        (FOREIGN_BREAKOUT.has(name) ||
          (name === "font" && hasFontBreakoutAttr(html, j, gt < 0 ? n : gt)))
      ) {
        let k = open.names.length;
        while (k > 0 && (open.kids[k - 1] === "svg" || open.kids[k - 1] === "math")) k--;
        truncate(open, k);
        own = open.kids[k - 1] ?? "html";
      }

      if (RAWTEXT_ELEMENTS.has(name) && (own === "html" || own === "either")) {
        // Raw text inside a doubtful region: doubt the rest. (Also what keeps
        // this linear: each such tag would otherwise search for its own end.)
        const end = i < deafUntil ? n : name === "script" ? findScriptClose(html, after) : findRawClose(html, after, name);
        if (own === "html" && !open.names.includes("select") && !seen.has("frameset")) {
          // One level for the element itself; its content is text, so the stack
          // never actually carries it — the close tag is consumed right here.
          max = Math.max(max, open.names.length + open.unclosed.length + 1);
          if (max >= cap) return cap;
          i = end;
          continue;
        }
        // The parser may be ignoring this tag, and then its content is markup.
        deafUntil = Math.max(deafUntil, end);
      }

      // The self-closing flag is only ACKNOWLEDGED in foreign content. On an
      // ordinary HTML element `/>` is a parse error the tree builder ignores,
      // so `<div/>` OPENS a div — honouring it there under-counts by one level
      // per tag, the cheapest depth bomb of all (6 bytes each). Inside
      // `<svg>`/`<math>` it really does self-close, which is what keeps a
      // legitimate `<svg><path/>×400</svg>` measuring 1 instead of 400. The
      // `<svg/>` and `<math/>` tags themselves are acknowledged too.
      const opensForeign = own === "html" && childMode(name, own, open) !== "html" && !MATHML_IN_TEXT.has(name);
      const leaf = own === "svg" || own === "math" || opensForeign ? selfClosing : false;

      if (own === "html") {
        if (DOCUMENT_TAGS.has(name) && seen.has(name)) {
          i = after;
          continue;
        }
        if (DOCUMENT_TAGS.has(name) || name === "frameset") {
          seen.add(name);
        } else if (TABLE_PARTS.has(name) && !open.counts.get("table") && !open.counts.get("template")) {
          // Ignored outside a table. Directly inside a `<template>` they are
          // real, and a `<td>` there carries a marker like any other cell.
          i = after;
          continue;
        }
        if (CLOSES_P.has(name)) {
          closeElement(open, "p");
        } else if (name === "table") {
          // Closes an open `<p>` or not, depending on the doctype. Count it as
          // open but let no later `</p>` find it.
          const k = open.names.lastIndexOf("p");
          if (k >= 0) {
            open.names[k] = "#p";
            tally(open, "p", -1);
            tally(open, "#p", 1);
          }
        }
        // A new link closes the last one instead of nesting in it.
        if (name === "a") closeLink(open);
        reopened += open.unclosed.length;
        if (reopened > MAX_REOPENED) return cap;
      }

      if (!leaf && !((own === "html" || own === "either") && VOID_ELEMENTS.has(name))) {
        push(open, name, childMode(name, own, open));
        const depth = open.names.length + open.unclosed.length;
        if (depth > max) {
          max = depth;
          // Past the caller's reject threshold the answer can only get bigger,
          // so stop here — this is what keeps a bomb's cost O(bytes scanned so
          // far) instead of O(n²) in the stack it would otherwise build.
          if (max >= cap) return cap;
        }
      }
      i = after;
      continue;
    }

    // a bare '<' that doesn't start a tag — literal text
    i = lt + 1;
  }

  return max;
}
