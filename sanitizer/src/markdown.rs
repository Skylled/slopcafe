// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

//! HTML → Markdown emitter for sanitized Slopcafe bytes.
//!
//! Walks the `html5ever`-parsed DOM and emits GitHub-Flavored Markdown.
//! Called from `html_to_markdown()` in the parent module at read time, on
//! bytes that have already been through `sanitize()` — never on raw agent
//! input. Two reasons that order matters: (1) the text path reflects exactly
//! what the renderer would show; (2) anything the sanitizer strips can't
//! leak back through the text channel.
//!
//! The input space is bounded by Ammonia's allowlist (see `make_builder`
//! in the parent module), which lets us hand-roll a tight tag matcher
//! instead of pulling in a general-purpose HTML→Markdown crate. Unknown
//! or not-explicitly-handled tags fall through transparently — we recurse
//! into their children so text survives even when structure is lost.
//!
//! Design choices worth flagging:
//!  - Two parses (one in sanitize, one here) instead of one shared pass.
//!    Buys decoupling: the renderer and the text view operate on the same
//!    stored bytes, neither depends on the other's internals.
//!  - Per-line prefix stack rather than indent counters. Keeps list
//!    nesting and blockquote nesting composable with the same primitive.
//!  - Tables buffered into a row matrix before emit. GFM requires the
//!    header-divider row, which can't be written until the column count
//!    is known.
//!  - SVG collapses to `[Image: <alt>]` using `<title>` / `<desc>` /
//!    `aria-label` in that order. Agents reading text care that a visual
//!    was there and what it depicted — not the path data.
//!  - Scripts and form controls exist only in SCRIPTED documents; their whole
//!    notation lives in the `scripted` submodule. Every path into it is an
//!    element the static allowlist drops, so static output can't move with it.
//!  - `<math>` collapses to the TeX it carries as an annotation (`$…$`), so an
//!    agent reads the formula its author wrote, not a pile of tokens.
//!  - Output is budgeted (`output_budget`). Line prefixes repeat per line and
//!    fences grow with their content, so a small document could otherwise ask
//!    for a very large text. Every write goes through `put` (dropped once the
//!    budget is gone) or `close` (the end of a construct already begun, whose
//!    room was set aside by `reserve`), so a cut never leaves a fence, code
//!    span or link open, and the notice that ends a cut text can't land in one.

use std::borrow::Cow;
use std::cell::RefCell;

use html5ever::driver::{parse_document, ParseOpts};
use html5ever::interface::{Attribute, ElementFlags, ExpandedName, NodeOrText, QuirksMode, TreeSink};
use html5ever::tendril::{StrTendril, TendrilSink};
use html5ever::QualName;
use markup5ever_rcdom::{Handle, NodeData, RcDom};

mod scripted;

/// The tree both passes in this file read: `RcDom`'s, built without one step.
///
/// For every `</option>` it reads, `RcDom` looks through the whole `<select>`
/// for a `<selectedcontent>` to copy the option into, so a list of n options
/// costs n² (16,000 of them: four seconds). Nothing here wants that copy.
/// Sanitized HTML can't hold the element, the sanitizer's own parse doesn't
/// make the copy either, and where the element does exist the copy would only
/// say the chosen option twice. Everything else goes to `RcDom` unchanged;
/// the hooks it leaves at the trait's defaults stay there.
struct Dom(RcDom);

/// Parse `html` as a whole document, in time linear in its length.
fn parse(html: &str) -> RcDom {
    parse_document(Dom(RcDom::default()), ParseOpts::default()).one(html)
}

impl TreeSink for Dom {
    type Output = RcDom;
    type Handle = Handle;
    type ElemName<'a>
        = ExpandedName<'a>
    where
        Self: 'a;

    fn finish(self) -> RcDom {
        self.0
    }
    // Nobody reads the list `RcDom` keeps, and its length is the author's to choose.
    fn parse_error(&self, _msg: Cow<'static, str>) {}
    fn get_document(&self) -> Handle {
        self.0.get_document()
    }
    fn get_template_contents(&self, target: &Handle) -> Handle {
        self.0.get_template_contents(target)
    }
    fn set_quirks_mode(&self, mode: QuirksMode) {
        self.0.set_quirks_mode(mode)
    }
    fn same_node(&self, x: &Handle, y: &Handle) -> bool {
        self.0.same_node(x, y)
    }
    fn elem_name<'a>(&'a self, target: &'a Handle) -> ExpandedName<'a> {
        self.0.elem_name(target)
    }
    fn create_element(&self, name: QualName, attrs: Vec<Attribute>, flags: ElementFlags) -> Handle {
        self.0.create_element(name, attrs, flags)
    }
    fn create_comment(&self, text: StrTendril) -> Handle {
        self.0.create_comment(text)
    }
    fn create_pi(&self, target: StrTendril, data: StrTendril) -> Handle {
        self.0.create_pi(target, data)
    }
    fn append(&self, parent: &Handle, child: NodeOrText<Handle>) {
        self.0.append(parent, child)
    }
    fn append_before_sibling(&self, sibling: &Handle, child: NodeOrText<Handle>) {
        self.0.append_before_sibling(sibling, child)
    }
    fn append_based_on_parent_node(&self, element: &Handle, prev_element: &Handle, child: NodeOrText<Handle>) {
        self.0.append_based_on_parent_node(element, prev_element, child)
    }
    fn append_doctype_to_document(&self, name: StrTendril, public_id: StrTendril, system_id: StrTendril) {
        self.0.append_doctype_to_document(name, public_id, system_id)
    }
    fn add_attrs_if_missing(&self, target: &Handle, attrs: Vec<Attribute>) {
        self.0.add_attrs_if_missing(target, attrs)
    }
    fn remove_from_parent(&self, target: &Handle) {
        self.0.remove_from_parent(target)
    }
    fn reparent_children(&self, node: &Handle, new_parent: &Handle) {
        self.0.reparent_children(node, new_parent)
    }
    fn is_mathml_annotation_xml_integration_point(&self, target: &Handle) -> bool {
        self.0.is_mathml_annotation_xml_integration_point(target)
    }
}

/// Public entry — convert a sanitized HTML string to GFM Markdown.
pub fn convert(html: &str) -> String {
    let dom = parse(html);
    let mut em = Emitter::new(output_budget(html.len()));
    em.walk(&dom.document);
    em.finish()
}

/// Most text one conversion may produce, not counting `CUT_NOTICE`. Real
/// documents come out smaller than their HTML (the bundled docs reach 0.98x),
/// and text made only of characters that need a backslash doubles.
fn output_budget(html_len: usize) -> usize {
    html_len * 2 + 64 * 1024
}

/// Ends a text that ran into its budget. In the converter's own notation: see
/// `MARKER_KINDS`, which keeps document text from writing it.
const CUT_NOTICE: &str = "[document text elided: the output limit was reached here; \
                          full body via format:\"html\" or representation:\"source\"]";

/// Maximum node-nesting depth of `html`'s parsed DOM.
///
/// Measured **iteratively** with an explicit work-stack — it never recurses, so
/// it cannot overflow on the very input it exists to screen. `convert()` above
/// (and the `search`/`collect_text` helpers) DO recurse, and the deployed WASM
/// build has a small (~1 MiB) stack, so a pathologically deep document hard-
/// aborts the isolate (GitHub issue #41). The write path calls this first and
/// REJECTS anything past `MAX_DOM_DEPTH` before `convert()` ever runs, so no
/// depth-bomb reaches storage (and thus no stored doc can crash a read).
///
/// `html5ever` wraps a fragment in `html`>`head`/`body`, so a bare top-level
/// element reports ~3; the cap has ~10× headroom over real content regardless.
pub fn max_depth(html: &str) -> u32 {
    let dom = parse(html);
    let mut max = 0u32;
    // (node, depth) work-stack — mirrors ammonia's own stack-safe `clean_dom`.
    // CLONE the root handle rather than moving `dom.document` out: `dom` must
    // stay fully alive for the whole traversal (it owns the tree), or the moved
    // root drops the rest of the DOM and we'd walk an empty document.
    let mut stack: Vec<(Handle, u32)> = vec![(dom.document.clone(), 0)];
    while let Some((node, depth)) = stack.pop() {
        if depth > max {
            max = depth;
        }
        for child in node.children.borrow().iter() {
            stack.push((child.clone(), depth + 1));
        }
    }
    max
}

#[derive(Clone, Copy, Debug)]
enum ListKind {
    Unordered,
    /// Ordered list; tracks the next item number (1-based).
    Ordered(u32),
}

struct Emitter {
    out: String,
    /// Re-emitted at the start of every line within the current context.
    /// Grows for nested blockquotes (`> `) and list continuations (spaces);
    /// shrinks back as we exit those scopes.
    line_prefix: String,
    /// Active list contexts, outermost first. `<li>` consults the inner-
    /// most entry to choose marker and (for ordered) the next number.
    list_stack: Vec<ListKind>,
    /// Suppress whitespace collapsing + Markdown escaping for the current
    /// text run. Set inside `<pre>` and inside SVG title/desc extraction.
    raw_text: bool,
    /// Schedules a paragraph break (`\n\n` + prefix) before the next visible
    /// content. Block-level entries set this; the next emit consumes it.
    pending_break: bool,
    /// True until any visible content has been emitted — suppresses the
    /// leading paragraph break that block boundaries would otherwise add.
    /// Markup alone (`**`, `> `) leaves it set: see `start_line_block`.
    at_doc_start: bool,
    /// While `at_doc_start`: how much of `out` is blockquote prefix, i.e. still
    /// the start of a line as far as Markdown is concerned.
    quote_len: usize,
    /// Longest `out` may grow, less what open constructs have reserved.
    limit: usize,
    /// The budget is gone: nothing more is written, except closers.
    full: bool,
    /// True while rendering inside a `<th>`/`<td>` sub-emitter. GFM splits a
    /// table row on `|` before inline/code parsing runs, so a literal pipe
    /// must be escaped (`\|`) even inside a code span. `emit_text` already
    /// escapes `|` universally; this flag extends that to the raw-text path
    /// (`emit_raw`, used by inline `<code>`/`<pre>`) so code-span pipes in a
    /// cell don't break the row.
    in_table_cell: bool,
    /// > 0 while inside a construct that can't contain a fenced block (heading,
    /// inline wrapper, `<pre>`, table). Scripts met there wait in
    /// `held_scripts` and are emitted right after the outermost one closes.
    hold_scripts: u32,
    held_scripts: Vec<Handle>,
    /// Script/data bytes emitted so far, against the per-document limit.
    code_bytes: usize,
    /// Set by the first control marker; always false for a static document.
    has_markers: bool,
    /// Inside `<s>`/`<del>`. A second `~~` would make `~~~~`, which opens a
    /// fenced block at the start of a line.
    in_strike: bool,
}

/// Elements whose Markdown form a fenced block would break apart.
fn holds_scripts(local: &str) -> bool {
    matches!(
        local,
        "h1" | "h2" | "h3" | "h4" | "h5" | "h6" | "pre" | "code" | "strong" | "b" | "em"
            | "i" | "s" | "del" | "a" | "dt" | "table" | "svg" | "select" | "button"
    )
}

impl Emitter {
    fn new(limit: usize) -> Self {
        Self {
            out: String::new(),
            line_prefix: String::new(),
            list_stack: Vec::new(),
            raw_text: false,
            pending_break: false,
            at_doc_start: true,
            quote_len: 0,
            limit,
            full: false,
            in_table_cell: false,
            hold_scripts: 0,
            held_scripts: Vec::new(),
            code_bytes: 0,
            has_markers: false,
            in_strike: false,
        }
    }

    /// Append `s` whole, or not at all once the budget is spent. Anything that
    /// must not be split (an escape, a line break and its prefix) is one call.
    fn put(&mut self, s: &str) {
        if !self.full {
            self.close(s);
        }
    }

    fn put_char(&mut self, c: char) {
        self.put(c.encode_utf8(&mut [0; 4]));
    }

    /// `put` for the end of a construct whose content may have been cut. False
    /// if there was no room, which `reserve` rules out for a fixed closer.
    fn close(&mut self, s: &str) -> bool {
        let fits = self.out.len() + s.len() <= self.limit;
        if fits {
            self.out.push_str(s);
        } else {
            self.full = true;
        }
        fits
    }

    /// Set `n` bytes aside for a closer; give them back with `release`.
    fn reserve(&mut self, n: usize) -> bool {
        if self.full || self.out.len() + n > self.limit {
            self.full = true;
            return false;
        }
        self.limit -= n;
        true
    }

    fn release(&mut self, n: usize) {
        self.limit += n;
    }

    /// Trim trailing whitespace and end with exactly one newline.
    fn finish(mut self) -> String {
        while self.out.ends_with(|c: char| c.is_whitespace()) {
            self.out.pop();
        }
        if self.full {
            if !self.out.is_empty() {
                self.out.push_str("\n\n");
            }
            self.out.push_str(CUT_NOTICE);
        }
        if !self.out.is_empty() {
            self.out.push('\n');
        }
        self.out
    }

    fn walk(&mut self, node: &Handle) {
        if self.full {
            return;
        }
        match &node.data {
            NodeData::Document => self.walk_children(node),
            NodeData::Element { name, attrs, .. } => {
                let local = name.local.as_ref();
                let holds = holds_scripts(local);
                if holds {
                    self.hold_scripts += 1;
                }
                match local {
                    // Structural wrappers: descend transparently.
                    "html" | "body" => self.walk_children(node),
                    // `<head>` carries no rendered content, except that a
                    // `<script>` opening the document is parsed into it.
                    "head" => {
                        self.hold_descendant_scripts(node);
                        self.emit_held_scripts();
                    }
                    // `<title>` is metadata, not document content.
                    "title" => {}
                    // CSS is not content; <noscript> never survives.
                    "style" | "noscript" => {}
                    // Scripted profile only (awh-md-v4) — see `scripted`.
                    "script" => self.script(node),
                    "button" | "input" | "select" | "option" | "optgroup" | "textarea"
                    | "canvas" | "dialog" => self.control(local, node, attrs),

                    // Headings — `#` count matches the level.
                    "h1" | "h2" | "h3" | "h4" | "h5" | "h6" => {
                        let level = local.as_bytes()[1] - b'0';
                        self.start_line_block();
                        self.flush_pending();
                        self.put(&"###### "[6 - level as usize..]);
                        self.walk_children(node);
                        self.end_line_block();
                    }

                    // Paragraph-ish blocks.
                    "p" | "div" | "section" | "article" | "aside" | "header"
                    | "footer" | "nav" | "hgroup" | "figure" | "figcaption"
                    | "details" | "summary" => {
                        self.start_block();
                        self.walk_children(node);
                        self.end_block();
                    }

                    "hr" => {
                        self.start_line_block();
                        self.flush_pending();
                        self.put("---");
                        self.end_line_block();
                    }

                    // Soft line break inside a paragraph.
                    "br" => self.emit_hard_break(),

                    // Code: fenced block inside `<pre>`, inline span otherwise.
                    "pre" => self.emit_pre(node),
                    // A formula that couldn't be typeset: its text already IS
                    // `$tex$`, so hand it back as math, not as a code span.
                    "code" if !self.raw_text && is_unrendered_math(attrs) => {
                        self.emit_unrendered_math(node)
                    }
                    "code" => {
                        if self.raw_text {
                            // Already inside a fenced `<pre>`; render raw.
                            self.walk_children(node);
                        } else {
                            self.emit_code_span(node);
                        }
                    }

                    // Inline emphasis.
                    "strong" | "b" => self.wrap_inline(node, "**", "**"),
                    "em" | "i" => self.wrap_inline(node, "*", "*"),
                    "s" | "del" if self.in_strike => self.walk_children(node),
                    "s" | "del" => {
                        self.in_strike = true;
                        self.wrap_inline(node, "~~", "~~");
                        self.in_strike = false;
                    }

                    // No Markdown analogue — emit text only.
                    "u" | "kbd" | "samp" | "var" | "cite" | "q" | "abbr"
                    | "dfn" | "mark" | "time" | "data" | "small" | "sub"
                    | "sup" | "ins" | "bdi" | "bdo" | "ruby" | "rt" | "rp"
                    | "span" => self.walk_children(node),

                    // Blockquote: extend line prefix with `> ` for nesting.
                    "blockquote" => self.emit_blockquote(node),

                    // Lists.
                    "ul" => self.walk_list(node, ListKind::Unordered),
                    "ol" => self.walk_list(node, ListKind::Ordered(1)),
                    "li" => self.walk_list_item(node),
                    "dl" => {
                        self.start_block();
                        self.walk_children(node);
                        self.end_block();
                    }
                    "dt" => {
                        self.start_line_block();
                        self.flush_pending();
                        if self.reserve(2) {
                            self.put("**");
                            self.walk_children(node);
                            self.release(2);
                            self.close("**");
                        }
                        self.end_line_block();
                    }
                    "dd" => {
                        self.start_line_block();
                        self.flush_pending();
                        self.put(": ");
                        self.walk_children(node);
                        self.end_line_block();
                    }

                    "a" => self.emit_link(node, attrs),

                    "table" => {
                        self.emit_table(node);
                        // Cells render through sub-emitters whose held scripts
                        // are discarded; the outermost table collects them all.
                        if !self.in_table_cell {
                            self.hold_descendant_scripts(node);
                        }
                    }
                    // Cells/rows are handled inside `emit_table`; if we
                    // land on one outside that context, just walk through.
                    "thead" | "tbody" | "tfoot" | "tr" | "th" | "td"
                    | "caption" | "colgroup" | "col" => self.walk_children(node),

                    "svg" => {
                        self.emit_svg(node, attrs);
                        self.hold_descendant_scripts(node);
                    }
                    "math" => self.emit_math(node, attrs),

                    // Unknown / not explicitly handled: walk through so text
                    // content survives even when structure is lost.
                    _ => self.walk_children(node),
                }
                if holds {
                    self.hold_scripts -= 1;
                    if self.hold_scripts == 0 && !self.held_scripts.is_empty() {
                        self.emit_held_scripts();
                    }
                }
            }
            NodeData::Text { contents } => {
                let text = contents.borrow();
                if text.is_empty() {
                    return;
                }
                if self.raw_text {
                    self.emit_raw(&text);
                } else {
                    self.emit_text(&text);
                }
            }
            // Comments shouldn't survive the sanitizer; drop everything else.
            _ => {}
        }
    }

    fn walk_children(&mut self, node: &Handle) {
        for child in node.children.borrow().iter() {
            self.walk(child);
        }
    }

    /// Schedule a paragraph break before the next visible content. Idempotent
    /// — adjacent `start_block`/`end_block` calls collapse into one break.
    fn start_block(&mut self) {
        if !self.at_doc_start {
            self.pending_break = true;
        }
    }

    /// Mirror of `start_block` for the closing edge. Same effect; reads
    /// better at call sites that bracket a block.
    fn end_block(&mut self) {
        if !self.at_doc_start {
            self.pending_break = true;
        }
    }

    /// `start_block` for a construct Markdown only recognises at the start of a
    /// line (a fence, heading, table, …). At the start of the document `out` can
    /// already hold markup, and `**` or `# ` in front of a fence would keep it
    /// from opening: the code in it would then read as Markdown.
    fn start_line_block(&mut self) {
        if self.at_doc_start && self.out.len() > self.quote_len {
            self.at_doc_start = false;
        }
        self.start_block();
    }

    /// `end_block` for a construct that wrote markup of its own, so there is a
    /// line to end even when it held no text.
    fn end_line_block(&mut self) {
        self.at_doc_start = false;
        self.end_block();
    }

    /// Flush a pending paragraph break: writes `\n\n` + `line_prefix` once.
    /// No-op at the document start or when there's nothing to flush.
    fn flush_pending(&mut self) {
        if !self.pending_break {
            return;
        }
        self.pending_break = false;
        if self.at_doc_start {
            return;
        }
        // Strip trailing inline whitespace before the break.
        while self.out.ends_with(' ') || self.out.ends_with('\t') {
            self.out.pop();
        }
        self.new_line(if self.out.ends_with('\n') { "\n" } else { "\n\n" });
    }

    /// `br`, a run of characters ending in a line break, then `line_prefix`.
    fn new_line(&mut self, br: &str) {
        // One piece: a line of a quoted fence without its prefix would end it.
        if !self.full && self.out.len() + br.len() + self.line_prefix.len() > self.limit {
            self.full = true;
        }
        if !self.full {
            self.out.push_str(br);
            self.out.push_str(&self.line_prefix);
        }
    }

    /// GFM hard break (`  \n`) — used by `<br>` inside a paragraph.
    fn emit_hard_break(&mut self) {
        if self.out.is_empty() || self.out.ends_with('\n') {
            return;
        }
        self.new_line("  \n");
    }

    /// Emit a text run with Markdown escaping and whitespace collapsing.
    /// Whitespace-only runs collapse to at most one inter-word space.
    fn emit_text(&mut self, s: &str) {
        if s.chars().all(|c| c.is_whitespace()) {
            // Inter-word whitespace inside an inline run — keep one space
            // unless the buffer already ends in whitespace or we're at the
            // start of a (pending) block.
            if self.pending_break {
                return;
            }
            if !self.out.is_empty() && !self.out.ends_with(|c: char| c.is_whitespace()) {
                self.put(" ");
            }
            return;
        }
        self.flush_pending();
        self.at_doc_start = false;
        // Keep a control marker and the text after it separate words, so
        // `<input>(required)` can't read as a `[…](…)` link.
        if self.has_markers && self.out.ends_with(']') && !self.out.ends_with("\\]") {
            self.put(" ");
        }
        let mut prev_space = self.out.is_empty()
            || self.out.ends_with(|c: char| c.is_whitespace());
        for c in s.chars() {
            if self.full {
                return;
            }
            if c.is_whitespace() {
                if !prev_space {
                    self.put(" ");
                    prev_space = true;
                }
                continue;
            }
            prev_space = false;
            // Conservative escape set: any of these can start a Markdown
            // construct in some position. Escaping universally is safer
            // than tracking line/inline context.
            match c {
                '\\' | '`' | '*' | '_' | '[' | ']' | '<' | '>' | '|' | '#' | '~' => {
                    self.put_escaped(c);
                }
                _ => self.put_char(c),
            }
        }
    }

    fn put_escaped(&mut self, c: char) {
        let mut pair = [b'\\', 0, 0, 0, 0];
        let n = c.encode_utf8(&mut pair[1..]).len();
        self.put(std::str::from_utf8(&pair[..=n]).unwrap_or_default());
    }

    /// Raw text run (inside `<pre>` or SVG title/desc): no escaping,
    /// preserve whitespace, re-emit `line_prefix` on every newline so
    /// blockquote/list nesting stays intact.
    fn emit_raw(&mut self, s: &str) {
        self.flush_pending();
        self.at_doc_start = false;
        for c in s.chars() {
            if self.full {
                return;
            }
            if c == '\n' {
                self.new_line("\n");
            } else {
                // A literal `|` inside a table cell splits the GFM row even
                // when it sits in a code span — the table parser runs before
                // inline/code parsing. Raw runs skip `emit_text`'s escaping,
                // so escape it here when we're rendering a cell.
                if c == '|' && self.in_table_cell {
                    self.put("\\|");
                } else {
                    self.put_char(c);
                }
            }
        }
    }

    /// Code block. `#[inline(never)]` here and below: `walk` recurses through
    /// these, and the shipped stack is 1 MiB, so its own frame stays small.
    #[inline(never)]
    fn emit_pre(&mut self, node: &Handle) {
        self.start_line_block();
        self.flush_pending();
        // Room for a cut block to end properly: two minimal fences and a line.
        let room = 2 * 3 + 1 + self.line_prefix.len();
        if !self.reserve(room) {
            return;
        }
        // The fence is sized to the CONTENT, so emit the content first and
        // insert the opening fence after — measuring what we actually emitted
        // (a link's URL, an inline `<code>` run) rather than re-deriving it from
        // the text nodes. See `fence_len` for why a fixed ``` fence is a
        // correctness bug, not a cosmetic one.
        let fence_at = self.out.len();
        self.new_line("\n");
        let was = std::mem::replace(&mut self.raw_text, true);
        self.walk_children(node);
        self.raw_text = was;
        self.release(room);
        if self.out.len() == fence_at {
            return; // the budget ended before the first line
        }

        let fence = "`".repeat(fence_len(&self.out[fence_at..]));
        let end = if self.out.ends_with('\n') {
            fence.clone()
        } else {
            format!("\n{}{fence}", self.line_prefix)
        };
        if self.out.len() + fence.len() + end.len() > self.limit {
            self.full = true;
            self.out.truncate(fence_at);
            return;
        }
        self.out.push_str(&end);
        // Only the block's own bytes move — `fence_at` is where this `<pre>`
        // started and nothing has been appended past it.
        self.out.insert_str(fence_at, &fence);
        self.end_line_block();
    }

    /// Blockquote: extend the line prefix with `> ` for nesting.
    #[inline(never)]
    fn emit_blockquote(&mut self, node: &Handle) {
        self.start_block();
        self.flush_pending();
        let at_line_start = self.at_doc_start && self.out.len() == self.quote_len;
        self.line_prefix.push_str("> ");
        self.new_line("");
        if at_line_start {
            self.quote_len = self.out.len();
        }
        // Walking children will produce its own block breaks, which
        // `flush_pending` will indent with the new prefix.
        self.walk_children(node);
        self.line_prefix.truncate(self.line_prefix.len() - 2);
        self.end_line_block();
    }

    /// `<code>` outside `<pre>`: a code span that its own content cannot leave.
    ///
    /// The content is unescaped, so it must stay on one line (a blank line ends
    /// the paragraph, and a line-start ``` opens a fence, whatever span was
    /// open) and its delimiter must outgrow any backtick run inside. Otherwise
    /// document text could write a bare `[input …]` or a ```js line, which only
    /// `scripted` may produce. A line break becomes a space, which is what both
    /// HTML and CommonMark make of one here.
    #[inline(never)]
    fn emit_code_span(&mut self, node: &Handle) {
        let undo = (self.out.len(), self.pending_break, self.at_doc_start);
        self.flush_pending();
        self.at_doc_start = false;
        // Two one-backtick delimiters and a space before them.
        if !self.reserve(3) {
            return;
        }
        let at = self.out.len();
        let was = std::mem::replace(&mut self.raw_text, true);
        // The lines are about to be joined, so give them no prefix to remove.
        let prefix = std::mem::take(&mut self.line_prefix);
        self.walk_children(node);
        self.line_prefix = prefix;
        self.raw_text = was;
        self.release(3);

        let mut body = self.out.split_off(at);
        if body.contains('\n') {
            body = body.replace('\n', " ").trim().to_string();
        }
        // Three empty spans in a row would otherwise be a fence.
        if body.is_empty() {
            self.out.truncate(undo.0);
            (self.pending_break, self.at_doc_start) = (undo.1, undo.2);
            return;
        }
        self.push_code_span(&body);
    }

    /// Write `body`, already on one line, between delimiters that outgrow any
    /// backtick run inside it.
    fn push_code_span(&mut self, body: &str) {
        // Touching spans would merge their delimiters into a longer run, and
        // the pairing could then leave part of one span outside any code.
        let gap = if self.out.ends_with('`') { " " } else { "" };
        let run = longest_backtick_run(body);
        let delim = "`".repeat(run + 1);
        // CommonMark strips one space from each side; needed only when a
        // backtick would touch the delimiter, harmless for the rest.
        let pad = if run > 0 { " " } else { "" };
        self.close(&format!("{gap}{delim}{pad}{body}{pad}{delim}"));
    }

    /// Wrap an inline element with prefix/suffix markers. If no content
    /// gets emitted, undo the markers so we don't leave bare `****` etc.
    fn wrap_inline(&mut self, node: &Handle, open: &str, close: &str) {
        self.flush_pending();
        if !self.reserve(close.len()) {
            return;
        }
        let buf = self.out.len();
        self.put(open);
        let before = self.out.len();
        self.walk_children(node);
        self.release(close.len());
        if self.out.len() == before {
            self.out.truncate(buf);
            return;
        }
        self.close(close);
    }

    fn walk_list(&mut self, node: &Handle, kind: ListKind) {
        // Only the outermost list gets a paragraph break around it; nested
        // lists are part of their containing item and must stay attached
        // (a blank line would end the outer list in Markdown's eyes).
        let nested = !self.list_stack.is_empty();
        if !nested {
            self.start_block();
        }
        self.list_stack.push(kind);
        self.walk_children(node);
        self.list_stack.pop();
        if !nested {
            self.end_block();
        }
    }

    fn walk_list_item(&mut self, node: &Handle) {
        let marker = match self.list_stack.last_mut() {
            Some(ListKind::Ordered(n)) => {
                let m = format!("{}. ", *n);
                *n += 1;
                m
            }
            _ => "- ".to_string(),
        };

        // Nesting is already baked into `line_prefix`: each enclosing `<li>`
        // pushed its own continuation indent before recursing into us. We
        // just need a fresh line at that prefix, then the marker.
        if self.out.is_empty() {
            self.new_line("");
        } else if !self.out.ends_with('\n') {
            self.new_line("\n");
        }
        self.put(&marker);

        // Continuation lines inside this item must align under the text
        // after the marker. Push that width onto the prefix stack for the
        // duration of the children walk — nested `<li>`s inherit it.
        let cont = " ".repeat(marker.chars().count());
        self.line_prefix.push_str(&cont);
        // A blank line inside a list item would terminate the list in
        // Markdown's grammar. Suppress any pending break and let the
        // item's content flow inline.
        self.pending_break = false;
        self.at_doc_start = false;
        self.walk_children(node);
        self.line_prefix.truncate(self.line_prefix.len() - cont.len());
        // Items don't trigger paragraph breaks — the next `<li>` will
        // handle its own newline.
        self.pending_break = false;
    }

    fn emit_link(&mut self, node: &Handle, attrs: &RefCell<Vec<Attribute>>) {
        let href = attrs
            .borrow()
            .iter()
            .find(|a| a.name.local.as_ref() == "href")
            .map(|a| one_line_url(&a.value));

        let tail = href.as_deref().map(link_tail);
        let tail_len = tail.as_ref().map_or(0, String::len);

        self.flush_pending();
        if !self.reserve(tail_len) {
            return;
        }
        let buf_start = self.out.len();
        self.put("[");
        let text_start = self.out.len();
        self.walk_children(node);
        let empty_text = self.out.len() == text_start;
        self.release(tail_len);
        match (href, tail) {
            (Some(h), Some(tail)) => {
                if empty_text {
                    // No inner text — fall back to the URL as visible text.
                    for c in h.chars() {
                        match c {
                            '[' | ']' | '\\' => self.put_escaped(c),
                            _ => self.put_char(c),
                        }
                    }
                }
                if (empty_text && self.full) || !self.close(&tail) {
                    self.out.truncate(buf_start); // no half links
                }
            }
            // Contentless anchor — undo entirely.
            _ if empty_text => self.out.truncate(buf_start),
            // Anchor with no href — strip the bracket, keep text.
            _ => self.out.replace_range(buf_start..text_start, ""),
        }
    }

    #[inline(never)]
    fn emit_table(&mut self, node: &Handle) {
        // Two lines (the paragraph break) before it, plus the delimiter row.
        let line = 3 + self.line_prefix.len();
        let mut table = Table {
            line,
            left: self.limit.saturating_sub(self.out.len() + 2 * line),
            ..Table::default()
        };
        table.collect(node);
        if table.rows.is_empty() {
            self.full |= table.full;
            return;
        }

        self.start_line_block();
        self.flush_pending();
        // GFM requires a header row. Default to the first row if no `<thead>`.
        let header_idx = table.header_row.unwrap_or(0);
        for (i, row) in table.rows.iter().enumerate() {
            if i > 0 {
                self.out.push('\n');
                self.out.push_str(&self.line_prefix);
            }
            self.out.push('|');
            for cell in row {
                self.out.push(' ');
                self.out.push_str(cell);
                self.out.push_str(" |");
            }
            // The header and delimiter rows set the column count and must agree
            // on it. A shorter body row is valid GFM, and stays as it is: padded,
            // one wide row would widen all the others.
            if i == header_idx {
                self.out.push_str(&"  |".repeat(table.cols - row.len()));
                self.out.push('\n');
                self.out.push_str(&self.line_prefix);
                self.out.push('|');
                self.out.push_str(&" --- |".repeat(table.cols));
            }
        }
        self.full |= table.full;
        self.end_line_block();
    }

    /// SVG → `[Image: <alt>] `. Alt text comes from the first descendant
    /// `<title>`, then first `<desc>`, then the root `aria-label`. SVGs
    /// with none of those are *omitted entirely* — a bare `[Image]`
    /// placeholder tells the reader nothing, and the agent that authored
    /// it can fix it by adding a `<title>` (which also helps screen-reader
    /// users). The trailing space ensures `[Image: …]` doesn't concatenate
    /// against the next inline content when the source HTML had no
    /// whitespace between the SVG and its neighbor; `flush_pending` and
    /// `emit_text` strip/collapse it away in the cases where it'd matter.
    fn emit_svg(&mut self, node: &Handle, attrs: &RefCell<Vec<Attribute>>) {
        let mut title: Option<String> = None;
        let mut desc: Option<String> = None;
        fn search(node: &Handle, title: &mut Option<String>, desc: &mut Option<String>) {
            if let NodeData::Element { name, .. } = &node.data {
                let local = name.local.as_ref();
                if local == "title" && title.is_none() {
                    *title = Some(collect_text(node));
                    return;
                }
                if local == "desc" && desc.is_none() {
                    *desc = Some(collect_text(node));
                    return;
                }
            }
            for c in node.children.borrow().iter() {
                search(c, title, desc);
            }
        }
        for c in node.children.borrow().iter() {
            search(c, &mut title, &mut desc);
        }
        let aria_label = attrs
            .borrow()
            .iter()
            .find(|a| a.name.local.as_ref() == "aria-label")
            .map(|a| a.value.to_string());

        let alt: Option<String> = match (title, desc, aria_label) {
            (Some(t), Some(d), _) if !t.trim().is_empty() && !d.trim().is_empty() => {
                Some(format!("{} — {}", t.trim(), d.trim()))
            }
            (Some(t), _, _) if !t.trim().is_empty() => Some(t.trim().to_string()),
            (_, Some(d), _) if !d.trim().is_empty() => Some(d.trim().to_string()),
            (_, _, Some(a)) if !a.trim().is_empty() => Some(a.trim().to_string()),
            _ => None,
        };

        // No usable alt → drop the SVG entirely. Don't touch `pending_break`
        // or `at_doc_start`: the SVG is simply not part of the text view.
        let Some(s) = alt else { return };
        // One line, or the alt text could write a line of its own (a fake
        // ```js fence) into the text channel.
        let s = s.split_whitespace().collect::<Vec<_>>().join(" ");

        self.flush_pending();
        self.at_doc_start = false;
        let mut image = String::from("[Image: ");
        for c in s.chars() {
            let escape = match c {
                '[' | ']' | '\\' => true,
                // A tag, or a backtick that would pair with a later code span.
                '<' | '>' | '`' => !self.raw_text,
                '|' => self.in_table_cell,
                _ => false,
            };
            if escape {
                image.push('\\');
            }
            image.push(c);
        }
        image.push_str("] ");
        self.put(&image);
    }

    // ----- math (awh-md-v4) -------------------------------------------------

    /// `<math>` → the TeX it was written in, delimited the way the Markdown
    /// ingress reads it back; without a TeX annotation (hand-written MathML), a
    /// linear text form.
    fn emit_math(&mut self, node: &Handle, attrs: &RefCell<Vec<Attribute>>) {
        let display = attrs
            .borrow()
            .iter()
            .any(|a| a.name.local.as_ref() == "display" && a.value.eq_ignore_ascii_case("block"));
        match tex_annotation(node) {
            Some(tex) => self.emit_tex(&tex, display),
            None => {
                let mut linear = String::new();
                linear_math(node, &mut linear);
                if self.raw_text {
                    self.emit_raw(linear.trim());
                } else {
                    self.emit_text(linear.trim());
                }
            }
        }
    }

    fn emit_unrendered_math(&mut self, node: &Handle) {
        let text = collect_text(node);
        let t = text.trim();
        if let Some(tex) = t.strip_prefix("$$").and_then(|t| t.strip_suffix("$$")) {
            self.emit_tex(tex, true);
        } else if let Some(tex) = t.strip_prefix('$').and_then(|t| t.strip_suffix('$')) {
            self.emit_tex(tex, false);
        } else {
            self.emit_text_code_span(t);
        }
    }

    /// Emit `$tex$` / `$$tex$$`. TeX goes out unescaped (backslashes and
    /// underscores are its syntax), so TeX that could end the span early, or
    /// write a line or a marker that only this converter may write, is emitted
    /// as a code span instead (`is_delimitable`, `lay_out`).
    fn emit_tex(&mut self, tex: &str, display: bool) {
        let tex = tex.trim();
        if tex.is_empty() {
            return;
        }
        if self.raw_text {
            self.emit_raw(tex);
            return;
        }
        if !is_delimitable(tex) {
            self.emit_text_code_span(tex);
            return;
        }
        // A heading, link, emphasis or table cell can't hold a paragraph, and a
        // heading or cell can't hold a line break either.
        let inline = self.hold_scripts > 0 || self.in_table_cell;
        let Some(body) = lay_out(&defuse_tags(tex), inline) else {
            self.emit_text_code_span(tex);
            return;
        };
        if !display || inline {
            let fence = if display { "$$" } else { "$" };
            self.flush_pending();
            self.at_doc_start = false;
            // `$a$$b$` and `5$$x$` don't read back as they were meant.
            let gap = if self.out.ends_with('$') { " " } else { "" };
            self.emit_whole(&format!("{gap}{fence}{body}{fence}"));
            return;
        }
        // Display math stands as its own paragraph.
        self.start_line_block();
        self.flush_pending();
        self.at_doc_start = false;
        let nl = if body.contains('\n') { "\n" } else { "" };
        self.emit_whole(&format!("$${nl}{body}{nl}$$"));
        self.end_block();
    }

    /// `emit_raw` for text that means nothing cut short.
    fn emit_whole(&mut self, s: &str) {
        let at = self.out.len();
        self.emit_raw(s);
        if self.full {
            self.out.truncate(at);
        }
    }

    /// A code span around literal text (math that can't go between dollars),
    /// on one line. `emit_code_span` is its twin for a `<code>` element.
    fn emit_text_code_span(&mut self, s: &str) {
        let mut flat = s.split_whitespace().collect::<Vec<_>>().join(" ");
        if flat.is_empty() {
            return; // empty spans in a row would be a fence
        }
        if self.in_table_cell {
            flat = flat.replace('|', "\\|");
        }
        self.flush_pending();
        self.at_doc_start = false;
        self.push_code_span(&flat);
    }
}

/// The cells of one `<table>`, rendered and buffered: GFM's delimiter row can't
/// be written until the column count is known.
#[derive(Default)]
struct Table {
    rows: Vec<Vec<String>>,
    header_row: Option<usize>,
    cols: usize,
    /// What a row costs besides its cells.
    line: usize,
    /// Output bytes still free. Charged as cells are buffered, for everything
    /// `emit_table` will write, so its own writes need no check.
    left: usize,
    full: bool,
}

impl Table {
    /// `<thead>`/`<tbody>`/`<tfoot>` are transparent; each `<tr>` contributes one row.
    fn collect(&mut self, node: &Handle) {
        match element_name(node) {
            Some("tr") => return self.collect_row(node),
            // Caption could be emitted above the table; skip for v1.
            Some("caption" | "colgroup") => return,
            _ => {}
        }
        let before = self.rows.len();
        for c in node.children.borrow().iter() {
            if self.full {
                break;
            }
            self.collect(c);
        }
        // GFM tables have exactly one header row; if `<thead>` contained any
        // rows, mark the last as the divider.
        if element_name(node) == Some("thead") && self.rows.len() > before {
            self.header_row = Some(self.rows.len() - 1);
        }
    }

    fn charge(&mut self, n: usize) -> bool {
        self.full |= n > self.left;
        self.left = self.left.saturating_sub(n);
        !self.full
    }

    /// Render the cells via sub-emitters, then flatten — GFM table cells are
    /// single-line. The `in_table_cell` flag makes both the text and raw-text
    /// paths escape `|` as `\|`, so a pipe survives the row split even inside an
    /// inline-code span.
    fn collect_row(&mut self, tr: &Handle) {
        let mut row: Vec<String> = Vec::new();
        for c in tr.children.borrow().iter() {
            if !matches!(element_name(c), Some("th" | "td")) {
                continue;
            }
            // Its separators, and a wider header and delimiter row.
            let columns = if row.len() == self.cols { "  | --- |".len() } else { 0 };
            let line = if row.is_empty() { self.line } else { 0 };
            if !self.charge(3 + columns + line) {
                break;
            }
            let mut sub = Emitter::new(self.left);
            sub.at_doc_start = false;
            sub.in_table_cell = true;
            sub.hold_scripts = 1;
            sub.walk_children(c);
            self.full |= sub.full;
            let cell = sub.out.trim_end().replace('\n', " ");
            self.left -= cell.len();
            row.push(cell);
            self.cols = self.cols.max(row.len());
            if self.full {
                break;
            }
        }
        if !row.is_empty() {
            self.rows.push(row);
        }
    }
}

/// `<code class="math-unrendered">` — the Markdown ingress's fallback.
fn is_unrendered_math(attrs: &RefCell<Vec<Attribute>>) -> bool {
    attrs.borrow().iter().any(|a| {
        a.name.local.as_ref() == "class"
            && a.value.split_ascii_whitespace().any(|c| c == crate::math::FALLBACK_CLASS)
    })
}

fn element_name(node: &Handle) -> Option<&str> {
    match &node.data {
        NodeData::Element { name, .. } => Some(name.local.as_ref()),
        _ => None,
    }
}

/// `](url)`. Escapes `(` and `)`; leaves URL-encoded content alone (don't
/// double-escape).
fn link_tail(url: &str) -> String {
    let mut out = String::from("](");
    for c in url.chars() {
        if matches!(c, '(' | ')' | '\\') {
            out.push('\\');
        }
        out.push(c);
    }
    out.push(')');
    out
}

/// The TeX in `<semantics>`'s `<annotation encoding="application/x-tex">`.
/// Looked for only where it is meaningful (a direct child of a `<semantics>`
/// at the top of the formula, possibly under one `<mrow>`/`<mstyle>`).
fn tex_annotation(math: &Handle) -> Option<String> {
    fn find(node: &Handle, levels: u32) -> Option<String> {
        for c in node.children.borrow().iter() {
            match element_name(c) {
                Some("annotation") => {
                    let NodeData::Element { attrs, .. } = &c.data else { continue };
                    let is_tex = attrs.borrow().iter().any(|a| {
                        a.name.local.as_ref() == "encoding"
                            && a.value.eq_ignore_ascii_case(crate::math::TEX_ENCODING)
                    });
                    if is_tex {
                        let tex = collect_text(c);
                        if !tex.trim().is_empty() {
                            return Some(tex);
                        }
                    }
                }
                Some("semantics" | "mrow" | "mstyle") if levels > 0 => {
                    if let Some(t) = find(c, levels - 1) {
                        return Some(t);
                    }
                }
                _ => {}
            }
        }
        None
    }
    find(math, 2)
}

/// How every marker and elision notice starts (`scripted`, `emit_svg`). An
/// unescaped one outside code has to be real, inside math as much as in prose.
const MARKER_KINDS: &[&str] = &[
    "input", "select", "button", "textarea", "canvas", "dialog", "/dialog", "js block",
    "json block", "text block", "Image:", "document text",
];

fn contains_marker(tex: &str) -> bool {
    tex.match_indices('[').any(|(i, _)| {
        MARKER_KINDS.iter().any(|kind| {
            // Any white space may stand where the marker has one space. Only a
            // prefix of the rest is ever looked at.
            let mut rest = &tex[i + 1..];
            for word in kind.split(' ') {
                let Some(after) = rest.trim_start().strip_prefix(word) else { return false };
                rest = after;
                if !rest.is_empty() && !rest.starts_with(|c: char| c.is_whitespace() || c == ']') {
                    return false;
                }
            }
            true
        })
    })
}

/// Can `tex` sit between dollars and be read back as the same span, without
/// looking like anything else? A backtick can't: it would pair with the next
/// code span's delimiter, which Markdown reads before math.
fn is_delimitable(tex: &str) -> bool {
    if tex.contains('`') || contains_marker(tex) {
        return false;
    }
    let mut depth = 0i32;
    let mut escaped = false;
    for c in tex.chars() {
        match c {
            _ if escaped => {
                escaped = false;
                continue;
            }
            '\\' => escaped = true,
            '$' => return false,
            '{' => depth += 1,
            '}' => {
                depth -= 1;
                if depth < 0 {
                    return false;
                }
            }
            _ => {}
        }
    }
    // A trailing backslash would escape the closing dollar.
    depth == 0 && !escaped && !tex.lines().any(|l| l.trim().is_empty())
}

/// Insert a space into anything that reads as the start of an HTML tag
/// (`a<b` → `a< b`). TeX ignores the space; a Markdown reader that does NOT
/// know `$…$` would otherwise see live markup that the sanitizer had escaped
/// (the same hazard `fence_len` closes for `<pre>`).
fn defuse_tags(tex: &str) -> String {
    let mut out = String::with_capacity(tex.len());
    let mut chars = tex.chars().peekable();
    while let Some(c) = chars.next() {
        out.push(c);
        if c == '<' && chars.peek().is_some_and(|n| n.is_ascii_alphabetic() || matches!(n, '/' | '!' | '?')) {
            out.push(' ');
        }
    }
    out
}

/// The TeX as it goes between its dollars. Its own line breaks stay unless the
/// place takes only one line, or a line would start a Markdown block and cut the
/// span short; then the lines are joined. `None` when they can't be, because a
/// `%` comment would swallow what follows it.
fn lay_out(tex: &str, one_line: bool) -> Option<String> {
    if !tex.contains('\n') {
        return Some(tex.to_string());
    }
    // The first line counts too: a multi-line display body starts on its own.
    if !one_line && !tex.lines().any(starts_a_line_construct) {
        return Some(tex.to_string());
    }
    if tex.lines().any(|l| crate::math::strip_tex_comment(l).len() < l.len()) {
        return None;
    }
    Some(tex.lines().map(str::trim).collect::<Vec<_>>().join(" "))
}

/// `starts_a_block`, plus what doesn't interrupt a paragraph but still reads as
/// a block to a line-based reader: a fence.
fn starts_a_line_construct(line: &str) -> bool {
    let l = line.trim();
    crate::math::starts_a_block(l) || l.starts_with("~~~")
}

/// Linear reading of Presentation MathML: `(a+b)/(2a)`, `x^2`, `sqrt(x)`.
/// For a reader, not a parser — it favours legibility over completeness.
fn linear_math(node: &Handle, out: &mut String) {
    let kids: Vec<Handle> = match &node.data {
        NodeData::Text { .. } => return, // inter-element whitespace
        _ => node
            .children
            .borrow()
            .iter()
            .filter(|c| element_name(c).is_some())
            .cloned()
            .collect(),
    };
    let arg = |i: usize| -> String {
        let mut s = String::new();
        if let Some(k) = kids.get(i) {
            linear_math(k, &mut s);
        }
        let s = s.trim().to_string();
        // One token (or an already bracketed group) needs no parentheses.
        let bracketed = s.starts_with('(') && s.find(')') == Some(s.len() - 1);
        if s.chars().all(|c| c.is_alphanumeric() || c == '.') || s.chars().count() == 1 || bracketed {
            s
        } else {
            format!("({s})")
        }
    };
    match element_name(node).unwrap_or("") {
        "mi" | "mn" | "mtext" | "ms" => out.push_str(
            &collect_text(node).split_whitespace().collect::<Vec<_>>().join(" "),
        ),
        "mo" => {
            let t = collect_text(node);
            // Invisible operators (function application, times, separator, plus).
            let t = t.trim().trim_matches(|c| ('\u{2061}'..='\u{2064}').contains(&c));
            let spaced = matches!(
                t,
                "=" | "+" | "-" | "−" | "±" | "×" | "⋅" | "<" | ">" | "≤" | "≥" | "≠" | "≈" | "≡"
                    | "∈" | "∉" | "⊂" | "⊆" | "∪" | "∩" | "→" | "←" | "⇒" | "⇔" | "↦" | "∣" | "∧" | "∨"
            );
            if spaced {
                out.push_str(&format!(" {t} "));
            } else {
                out.push_str(t);
                if t == "," || t == ";" {
                    out.push(' ');
                }
            }
        }
        "mspace" => out.push(' '),
        "mphantom" | "annotation" | "mprescripts" => {}
        // Only the first child is presentation; the rest annotate it.
        "semantics" => {
            if let Some(k) = kids.first() {
                linear_math(k, out);
            }
        }
        "mfrac" => out.push_str(&format!("{}/{}", arg(0), arg(1))),
        "msqrt" => {
            let mut s = String::new();
            kids.iter().for_each(|k| linear_math(k, &mut s));
            out.push_str(&format!("sqrt({})", s.trim()));
        }
        "mroot" => out.push_str(&format!("root({}, {})", arg(0), arg(1))),
        "msub" | "munder" => out.push_str(&format!("{}_{}", arg(0), arg(1))),
        "msup" | "mover" => out.push_str(&format!("{}^{}", arg(0), arg(1))),
        "msubsup" | "munderover" => out.push_str(&format!("{}_{}^{}", arg(0), arg(1), arg(2))),
        "mtable" | "mtr" => {
            let (sep, open, close) = if element_name(node) == Some("mtable") {
                ("; ", "[", "]")
            } else {
                (", ", "", "")
            };
            let parts: Vec<String> = kids
                .iter()
                .map(|k| {
                    let mut s = String::new();
                    linear_math(k, &mut s);
                    s.trim().to_string()
                })
                .collect();
            out.push_str(&format!("{open}{}{close}", parts.join(sep)));
        }
        _ => kids.iter().for_each(|k| linear_math(k, out)),
    }
}

/// Opening/closing fence length for a `<pre>` block: three backticks, or one
/// more than the longest backtick run in `content` when that's longer.
///
/// CommonMark closes a fenced block at the first run of **>= the opening
/// length**, so a fixed ``` fence lets any `<pre>` containing ``` terminate its
/// own block — the remainder is then re-read as document-level Markdown. That's
/// a round-trip amplification bug, not a cosmetic one: text the sanitizer had
/// safely escaped (`&lt;img …&gt;`) comes back out as a bare line and becomes a
/// LIVE element if the markdown is re-published. It also mangled the
/// on-platform authoring guide, whose ```pack manifest example read as an empty
/// code block plus loose prose to any agent reading it as markdown.
fn fence_len(content: &str) -> usize {
    (longest_backtick_run(content) + 1).max(3)
}

/// An `href` as the browser reads it: tabs and line breaks are dropped (the URL
/// parser ignores them), and spaces, angle brackets and backticks are encoded.
/// Verbatim, a line break would let a link write whole lines into the text
/// channel, `<b>` would be a tag there, and a backtick would pair with a later
/// code span and turn that span's content loose.
fn one_line_url(href: &str) -> String {
    let mut out = String::with_capacity(href.len());
    for c in href.trim().chars() {
        match c {
            '\t' | '\n' | '\r' => {}
            ' ' => out.push_str("%20"),
            '`' => out.push_str("%60"),
            '<' => out.push_str("%3C"),
            '>' => out.push_str("%3E"),
            _ => out.push(c),
        }
    }
    out
}

fn longest_backtick_run(content: &str) -> usize {
    let mut longest = 0usize;
    let mut run = 0usize;
    for c in content.bytes() {
        if c == b'`' {
            run += 1;
            longest = longest.max(run);
        } else {
            run = 0;
        }
    }
    longest
}

/// Concatenate every descendant text node into a single string. Used where we
/// want raw text rather than Markdown: SVG `<title>`/`<desc>` alt text, and the
/// labels of scripted controls. Script bodies are never label text.
fn collect_text(node: &Handle) -> String {
    let mut out = String::new();
    fn walk(node: &Handle, out: &mut String) {
        match &node.data {
            NodeData::Text { contents } => out.push_str(&contents.borrow()),
            NodeData::Element { name, .. } if name.local.as_ref() == "script" => {}
            // Its text nodes are the tokens AND the TeX: read it once, as math.
            NodeData::Element { name, .. } if name.local.as_ref() == "math" => linear_math(node, out),
            _ => {
                for c in node.children.borrow().iter() {
                    walk(c, out);
                }
            }
        }
    }
    walk(node, &mut out);
    out
}

// ============================================================================
// Tests — input/output corpus for the converter.
//
// Mostly positive assertions ("given X, produces Y") — unlike the sanitizer
// tests, where negative assertions are the safety property. Here the safety
// property is "no script/style content leaks into text," and that's covered
// by the post-sanitization tests at the bottom. The scripted profile, where
// script IS content, is covered by tests/scripted_text.rs.
// ============================================================================

#[cfg(test)]
mod tests {
    use super::{convert, max_depth, parse, Emitter, CUT_NOTICE};
    use crate::{markdown_to_html, sanitize};

    /// Assert exact equality. Most tests use this since the converter is
    /// deterministic and we want regressions to break loudly.
    fn assert_md(html: &str, want: &str) {
        let got = convert(html);
        assert_eq!(
            got, want,
            "\n  input:    {:?}\n  expected: {:?}\n  got:      {:?}",
            html, want, got
        );
    }

    /// Looser assertion when whitespace specifics aren't load-bearing.
    fn assert_contains(html: &str, needle: &str) {
        let got = convert(html);
        assert!(
            got.contains(needle),
            "\n  input:  {:?}\n  needle: {:?}\n  got:    {:?}",
            html, needle, got
        );
    }

    // ----- headings ---------------------------------------------------------

    #[test]
    fn headings_preserve_level() {
        assert_md("<h1>One</h1>", "# One\n");
        assert_md("<h2>Two</h2>", "## Two\n");
        assert_md("<h6>Six</h6>", "###### Six\n");
    }

    #[test]
    fn headings_separated_from_paragraph() {
        assert_md(
            "<h1>Title</h1><p>Body</p>",
            "# Title\n\nBody\n",
        );
    }

    // ----- paragraphs + inline ---------------------------------------------

    #[test]
    fn paragraphs_blank_line_separated() {
        assert_md("<p>A</p><p>B</p>", "A\n\nB\n");
    }

    #[test]
    fn strong_and_em() {
        assert_md(
            "<p><strong>bold</strong> and <em>italic</em></p>",
            "**bold** and *italic*\n",
        );
    }

    #[test]
    fn empty_inline_emitted_nothing() {
        // Bare `****` would be a parse problem for downstream consumers.
        assert_md("<p><strong></strong>after</p>", "after\n");
    }

    #[test]
    fn inline_code_uses_backticks() {
        assert_md("<p>see <code>foo()</code></p>", "see `foo()`\n");
    }

    #[test]
    fn strikethrough_uses_tilde() {
        assert_md("<p><del>gone</del></p>", "~~gone~~\n");
    }

    // ----- escaping --------------------------------------------------------

    #[test]
    fn escapes_markdown_specials_in_text() {
        // `*` `_` `[` `]` etc. would otherwise turn plain text into syntax.
        assert_md(
            r#"<p>use _name_ for [refs]</p>"#,
            "use \\_name\\_ for \\[refs\\]\n",
        );
    }

    #[test]
    fn collapses_internal_whitespace() {
        assert_md(
            "<p>a    b\n\tc</p>",
            "a b c\n",
        );
    }

    // ----- links ------------------------------------------------------------

    #[test]
    fn link_with_href_and_text() {
        assert_md(
            r#"<p><a href="https://example.com">site</a></p>"#,
            "[site](https://example.com)\n",
        );
    }

    #[test]
    fn link_without_text_falls_back_to_href() {
        assert_md(
            r#"<p><a href="https://example.com"></a></p>"#,
            "[https://example.com](https://example.com)\n",
        );
    }

    #[test]
    fn anchor_without_href_keeps_only_text() {
        assert_md(
            "<p><a>label</a></p>",
            "label\n",
        );
    }

    #[test]
    fn link_escapes_parens_in_url() {
        assert_md(
            r#"<p><a href="https://example.com/x(y)">x</a></p>"#,
            "[x](https://example.com/x\\(y\\))\n",
        );
    }

    // ----- lists ------------------------------------------------------------

    #[test]
    fn unordered_list_uses_dashes() {
        assert_md(
            "<ul><li>a</li><li>b</li></ul>",
            "- a\n- b\n",
        );
    }

    #[test]
    fn ordered_list_numbers_from_one() {
        assert_md(
            "<ol><li>a</li><li>b</li><li>c</li></ol>",
            "1. a\n2. b\n3. c\n",
        );
    }

    #[test]
    fn nested_unordered_list_indents() {
        // Nested lists must stay attached (no blank line between levels) or
        // GFM treats the inner as a separate list.
        assert_md(
            "<ul><li>top<ul><li>nested</li></ul></li></ul>",
            "- top\n  - nested\n",
        );
    }

    #[test]
    fn ordered_inside_unordered() {
        assert_md(
            "<ul><li>outer<ol><li>one</li><li>two</li></ol></li></ul>",
            "- outer\n  1. one\n  2. two\n",
        );
    }

    // ----- blockquote -------------------------------------------------------

    #[test]
    fn blockquote_prefixes_lines() {
        assert_md(
            "<blockquote><p>quoted</p></blockquote>",
            "> quoted\n",
        );
    }

    #[test]
    fn blockquote_paragraph_break_inside() {
        assert_contains(
            "<blockquote><p>one</p><p>two</p></blockquote>",
            "> one",
        );
        assert_contains(
            "<blockquote><p>one</p><p>two</p></blockquote>",
            "> two",
        );
    }

    // ----- code block -------------------------------------------------------

    #[test]
    fn pre_emits_fenced_block() {
        assert_md(
            "<pre>let x = 1;\nlet y = 2;</pre>",
            "```\nlet x = 1;\nlet y = 2;\n```\n",
        );
    }

    #[test]
    fn pre_with_code_doesnt_double_fence() {
        assert_md(
            "<pre><code>x</code></pre>",
            "```\nx\n```\n",
        );
    }

    #[test]
    fn pre_fence_widens_past_backticks_in_content() {
        // CommonMark closes a fenced block at the first run of >= the opening
        // length, so content containing ``` needs a longer fence or it escapes
        // the block and the rest re-reads as document-level Markdown.
        assert_md(
            "<pre>a\n```\nb</pre>",
            "````\na\n```\nb\n````\n",
        );
        assert_md(
            "<pre>a\n````\nb</pre>",
            "`````\na\n````\nb\n`````\n",
        );
    }

    #[test]
    fn pre_fence_floor_is_three_backticks() {
        // A short run doesn't shrink the fence below CommonMark's minimum.
        assert_md("<pre>x`y</pre>", "```\nx`y\n```\n");
        assert_md("<pre>x``y</pre>", "```\nx``y\n```\n");
    }

    #[test]
    fn pre_fence_survives_a_markdown_round_trip() {
        // The amplification the widened fence prevents: read a doc as markdown,
        // re-publish it as markdown. With a fixed ``` fence the escaped TEXT
        // `&lt;img …&gt;` broke out of the code block and came back as a live
        // <img> element (and the rest of the block was destroyed).
        let stored = sanitize("<pre>example:\n```\n&lt;img src=x&gt;\n```\nend</pre>");
        let md = convert(&stored);
        let republished = sanitize(&markdown_to_html(&md));
        assert!(
            !republished.contains("<img"),
            "inert text was promoted to live markup: {:?}",
            republished
        );
        assert!(
            republished.contains("&lt;img src=x&gt;"),
            "code-block content lost on round trip: {:?}",
            republished
        );
        assert!(republished.contains("end"), "block tail lost: {:?}", republished);
    }

    // ----- breaks -----------------------------------------------------------

    #[test]
    fn hr_emits_thematic_break() {
        assert_md("<p>a</p><hr><p>b</p>", "a\n\n---\n\nb\n");
    }

    #[test]
    fn br_emits_hard_break() {
        assert_md("<p>line one<br>line two</p>", "line one  \nline two\n");
    }

    // ----- SVG → [Image: …] -------------------------------------------------

    #[test]
    fn svg_with_title_becomes_alt() {
        assert_md(
            "<p>before <svg><title>chart</title><rect/></svg> after</p>",
            "before [Image: chart] after\n",
        );
    }

    #[test]
    fn svg_with_title_and_desc_joins_with_em_dash() {
        assert_contains(
            "<p><svg><title>Q4</title><desc>Revenue by quarter</desc></svg></p>",
            "[Image: Q4 — Revenue by quarter]",
        );
    }

    #[test]
    fn svg_with_aria_label_only() {
        assert_contains(
            r#"<p><svg aria-label="status indicator"><circle/></svg></p>"#,
            "[Image: status indicator]",
        );
    }

    #[test]
    fn svg_with_no_alt_info_is_dropped() {
        // No <title>, no <desc>, no aria-label → the SVG carries no signal
        // for a text reader, so we omit it entirely rather than leaving a
        // bare [Image] placeholder. Surrounding text closes up around it.
        assert_md(
            "<p>before<svg><circle cx=\"5\" cy=\"5\" r=\"4\"/></svg>after</p>",
            "beforeafter\n",
        );
    }

    #[test]
    fn svg_with_no_alt_at_paragraph_top_level_collapses_paragraph() {
        // An entire paragraph whose only content is a useless SVG produces
        // no markdown content. The block boundaries collapse against each
        // other since there's nothing inside to flush.
        assert_md(
            "<p>before</p><p><svg><circle/></svg></p><p>after</p>",
            "before\n\nafter\n",
        );
    }

    #[test]
    fn svg_adds_trailing_space_when_html_had_none() {
        // The source HTML doesn't separate the SVG from the next word, but
        // an LLM reading text shouldn't have to parse "][word" — emit a
        // space to keep the placeholder a distinct token.
        assert_md(
            "<p>chart<svg><title>q4</title></svg>continues</p>",
            "chart[Image: q4] continues\n",
        );
    }

    #[test]
    fn svg_trailing_space_does_not_double_when_html_had_one() {
        // If the source HTML already has whitespace after the SVG, our
        // trailing space gets collapsed by emit_text — no double space.
        assert_md(
            "<p>before <svg><title>q4</title></svg> after</p>",
            "before [Image: q4] after\n",
        );
    }

    #[test]
    fn svg_trailing_space_stripped_at_block_break() {
        // Block transitions strip trailing inline whitespace, so an SVG at
        // the end of a paragraph doesn't leave a hanging space before \n\n.
        assert_md(
            "<p>chart: <svg><title>q4</title></svg></p><p>next</p>",
            "chart: [Image: q4]\n\nnext\n",
        );
    }

    #[test]
    fn svg_path_data_does_not_leak() {
        // Critical: path d="..." attributes are visual noise for an agent
        // reading the doc as text. They must not appear in the output.
        let html = r#"<p><svg><title>arrow</title><path d="M10 10 L 90 90 Z"/></svg></p>"#;
        let got = convert(html);
        assert!(!got.contains("M10 10"), "path data leaked: {:?}", got);
        assert!(got.contains("[Image: arrow]"), "got: {:?}", got);
    }

    // ----- tables -----------------------------------------------------------

    #[test]
    fn table_with_thead_emits_header_divider() {
        assert_md(
            "<table><thead><tr><th>A</th><th>B</th></tr></thead>\
             <tbody><tr><td>1</td><td>2</td></tr></tbody></table>",
            "| A | B |\n| --- | --- |\n| 1 | 2 |\n",
        );
    }

    #[test]
    fn table_without_thead_treats_first_row_as_header() {
        assert_md(
            "<table><tr><td>A</td><td>B</td></tr><tr><td>1</td><td>2</td></tr></table>",
            "| A | B |\n| --- | --- |\n| 1 | 2 |\n",
        );
    }

    #[test]
    fn table_escapes_pipe_in_cell() {
        assert_md(
            "<table><tr><td>a|b</td><td>c</td></tr></table>",
            "| a\\|b | c |\n| --- | --- |\n",
        );
    }

    #[test]
    fn table_escapes_pipe_in_inline_code_cell() {
        // GFM splits a table row on `|` before parsing inline/code, so a pipe
        // inside a `<code>` span must still be escaped `\|` or the row gains a
        // phantom column on re-publish. This is the read→edit→re-publish
        // round-trip bug seen on type-union cells like `string | null`.
        assert_md(
            "<table><tr><td><code>a | b</code></td></tr></table>",
            "| `a \\| b` |\n| --- |\n",
        );
    }

    #[test]
    fn table_escapes_pipe_in_inline_code_alongside_text() {
        // Mixed plain-text and code-span pipes in one cell: both escape, via
        // `emit_text` and `emit_raw` respectively. Mirrors the real doc's
        // `"title" | "description"` row that started as `\|`-escaped source.
        assert_md(
            "<table><tr><td>x | <code>a | b</code></td></tr></table>",
            "| x \\| `a \\| b` |\n| --- |\n",
        );
    }

    // ----- drop/skip rules --------------------------------------------------

    #[test]
    fn head_and_title_dropped() {
        // Both the wrapping <head> and the <title> inside it should produce
        // no markdown content.
        assert_md(
            "<html><head><title>ignored</title></head><body><p>body</p></body></html>",
            "body\n",
        );
    }

    #[test]
    fn unknown_tag_text_content_survives() {
        // Form controls etc. fall here in production (sanitizer strips the
        // element, keeps the text). Mirror that with a made-up tag.
        assert_md("<p>before <made-up>middle</made-up> after</p>", "before middle after\n");
    }

    // ----- end-to-end through sanitize + convert ----------------------------
    // The text path always runs on sanitized bytes in production. These
    // tests guard against any path where a script or other stripped element
    // could leak into the text view.

    #[test]
    fn script_content_never_reaches_markdown() {
        let html = "<p>visible</p><script>alert(1)</script>";
        let md = convert(&sanitize(html));
        assert!(!md.contains("alert"), "script payload leaked: {:?}", md);
        assert!(md.contains("visible"), "lost visible content: {:?}", md);
    }

    #[test]
    fn style_block_never_reaches_markdown() {
        let html = "<style>body{color:red}</style><p>hi</p>";
        let md = convert(&sanitize(html));
        assert!(!md.contains("color:red"), "style content leaked: {:?}", md);
        assert!(md.contains("hi"), "got: {:?}", md);
    }

    #[test]
    fn end_to_end_report_shape() {
        // Composite of structures from skills/publishing.md's "simple report"
        // recipe — guards that the typical agent output round-trips usefully.
        let html = "<h1>Daily summary</h1>\
                    <p>Generated at <strong>17:42</strong></p>\
                    <h2>Highlights</h2>\
                    <ul><li><strong>3</strong> new</li><li><strong>11</strong> done</li></ul>";
        let md = convert(&sanitize(html));
        assert!(md.starts_with("# Daily summary"), "got: {:?}", md);
        assert!(md.contains("## Highlights"), "got: {:?}", md);
        assert!(md.contains("- **3** new"), "got: {:?}", md);
        assert!(md.contains("- **11** done"), "got: {:?}", md);
    }

    #[test]
    fn max_depth_is_stack_safe_and_accurate() {
        // max_depth is always fed SANITIZED H in production (it screens what the
        // converter will walk), so measure the same: sanitize, then depth.
        // Shallow sanity: depth grows one per node level (html>body>div>p>text).
        let shallow = max_depth(&sanitize("<div><p>hi</p></div>"));
        assert!((4..20).contains(&shallow), "unexpected shallow depth: {shallow}");

        // Regression for issue #41: measure a depth FAR beyond what the recursive
        // converter could survive (native ~40k, WASM ~10k) WITHOUT overflowing —
        // max_depth uses an explicit work-stack. Run on the raw deep nesting; we
        // deliberately never call convert() on it (rejecting it before convert()
        // runs is the whole point). parse_document is itself stack-safe
        // (html5ever's open-elements Vec). Not sanitized — ammonia's reserialize
        // is slow on absurd nesting, and the screen's safety doesn't depend on it.
        let deep = format!("{}{}", "<div>".repeat(12_000), "</div>".repeat(12_000));
        let d = max_depth(&deep);
        assert!(d >= 12_000, "deep nesting under-measured: {d}");
    }

    // ----- math (awh-md-v4) -----

    fn round(md: &str) -> String {
        convert(&crate::sanitize(&crate::markdown_to_html(md))).trim().to_string()
    }

    #[test]
    fn math_returns_the_tex_it_was_written_in() {
        for md in [
            r"Euler: $e^{i\pi} + 1 = 0$, neat.",
            r"$a_1 * b_2 * c$",
            r"$$\int_0^1 x^2 \, dx$$",
            "$$\n\\begin{pmatrix} a & b \\\\\nc & d \\end{pmatrix}\n$$",
            r"## Energy $E=mc^2$",
            r"**bold $x$** and [$y$](https://e.x)",
        ] {
            assert_eq!(round(md), md);
            assert_eq!(round(&round(md)), round(md));
        }
    }

    #[test]
    fn math_in_a_table_cell_keeps_the_table() {
        let md = "| a | b |\n| --- | --- |\n| $\\frac{1}{2}$ | $\\|x\\|$ |";
        assert_eq!(round(md), md);
    }

    #[test]
    fn unrendered_math_reads_back_as_math() {
        assert_eq!(round(r"water is $\ce{H2O}$."), r"water is $\ce{H2O}$.");
    }

    #[test]
    fn math_without_tex_gets_a_linear_form() {
        for (inner, want) in [
            ("<mfrac><mrow><mi>a</mi><mo>+</mo><mi>b</mi></mrow><mn>2</mn></mfrac>", "(a + b)/2"),
            ("<msup><mi>x</mi><mn>2</mn></msup>", "x^2"),
            ("<msqrt><mi>x</mi></msqrt>", "sqrt(x)"),
            ("<mroot><mi>x</mi><mn>3</mn></mroot>", "root(x, 3)"),
            ("<munderover><mo>∑</mo><mi>i</mi><mi>n</mi></munderover><mi>x</mi>", "∑\\_i^nx"),
            ("<mi>x</mi><mphantom><mi>y</mi></mphantom>", "x"),
        ] {
            assert_eq!(convert(&format!("<math>{inner}</math>")).trim(), want);
        }
        assert_eq!(
            convert("<math><mtable><mtr><mtd><mi>a</mi></mtd><mtd><mi>b</mi></mtd></mtr><mtr><mtd><mi>c</mi></mtd><mtd><mi>d</mi></mtd></mtr></mtable></math>").trim(),
            "\\[a, b; c, d\\]"
        );
    }

    #[test]
    fn hostile_tex_annotation_cannot_leave_its_span() {
        // `sanitize` drops an annotation that isn't the formula's own TeX. The
        // converter doesn't lean on that, so these don't go through it.
        let m = |tex: &str| {
            let h = format!(
                "<p>a <math><semantics><mi>x</mi><annotation encoding=\"application/x-tex\">{tex}</annotation></semantics></math> b</p>"
            );
            convert(&h).trim().to_string()
        };
        assert_eq!(m("x$ [click](javascript:alert(1)) $y"), "a `x$ [click](javascript:alert(1)) $y` b");
        assert_eq!(m("x\n\n# heading"), "a `x # heading` b");
        assert_eq!(m("x \\"), "a `x \\` b");
        assert_eq!(m("}{"), "a `}{` b");
        assert_eq!(m("&lt;img src=x onerror=alert(1)&gt;"), "a $< img src=x onerror=alert(1)>$ b");
        assert_eq!(m("x\n- y"), "a $x - y$ b");
    }

    #[test]
    fn documents_without_math_convert_as_before() {
        // `$` stays unescaped in text, and ordinary code is still code.
        assert_eq!(convert("<p>costs $5 to $10</p>").trim(), "costs $5 to $10");
        assert_eq!(convert("<p><code class=\"x\">$x$</code></p>").trim(), "`$x$`");
    }

    // ----- start of the document --------------------------------------------

    #[test]
    fn a_block_after_opening_markup_starts_its_own_line() {
        assert_md("<hr><pre>a\n[input text]</pre>", "---\n\n```\na\n[input text]\n```\n");
        assert_md("<hr><p>after</p>", "---\n\nafter\n");
        assert_md("<table><tr><td>1</td></tr></table>after", "| 1 |\n| --- |\n\nafter\n");
        assert_md("<h1></h1>after", "#\n\nafter\n");
        assert_md("<dl><dt></dt><dd>x</dd></dl>", "****\n\n: x\n");
        // Markup still open in front of a block that has to start a line.
        for open in ["b", "em", "s", "h1", "a href=\"/d/x\"", "dl><dt", "dl><dd"] {
            let md = convert(&format!("<{open}><pre>code</pre>"));
            assert!(md.contains("\n```\ncode\n```"), "<{open}>: {md:?}");
        }
        // A blockquote's prefix is the start of the line.
        assert_md("<blockquote><pre>a</pre></blockquote>", "> ```\n> a\n> ```\n");
        assert_md("<blockquote><hr></blockquote>", "> ---\n");
    }

    // ----- output budget ----------------------------------------------------

    /// Cut at every possible byte, a text still ends every construct it began,
    /// so the notice reads as a paragraph of its own.
    #[test]
    fn a_cut_text_is_well_formed_wherever_the_cut_falls() {
        use pulldown_cmark::{Event, Options, Parser, Tag, TagEnd};
        const TEX: &str = "<semantics><mi>x</mi><annotation encoding=\"application/x-tex\">\\frac{a}{b}</annotation></semantics>";
        let html = format!(
            "<h1>T *x* <b>b</b></h1><p>one <a href=\"https://e.example/(a)\">li|nk <em>e</em></a> <code>a `` b</code> <s>s</s></p>\
             <pre>x\n```\n[input text]\n</pre><blockquote><p>q</p><pre>a\nb</pre><blockquote><code>c</code><pre>````\nz</pre></blockquote></blockquote>\
             <ul><li>i<ol><li>é<br>ü<pre>p\nq</pre></li></ol></li></ul><p><math>{TEX}</math></p><math display=\"block\">{TEX}</math>\
             <table><thead><tr><th>A|</th><th><code>|`</code></th></tr></thead><tbody><tr><td>1</td></tr><tr><td><a href=\"/d/x\">y</a></td><td>2</td><td>3</td></tr></tbody></table>\
             <a href=\"/d/y\"></a><svg><title>alt</title></svg><dl><dt>t</dt><dd>d</dd></dl>\
             <input id=\"q\"><blockquote><script id=\"s\">f()\ng()</script></blockquote><dialog>d</dialog>"
        );
        let dom = parse(html.as_str());
        let run = |limit: usize| {
            let mut em = Emitter::new(limit);
            em.walk(&dom.document);
            em.finish()
        };
        let whole = run(usize::MAX / 2);
        assert!(!whole.contains(CUT_NOTICE));
        assert_eq!(run(whole.len() + 64), whole);
        for limit in 0..whole.len() - 1 {
            let md = run(limit);
            let Some(text) = md.strip_suffix(&format!("{CUT_NOTICE}\n")) else {
                panic!("limit {limit}: no notice in {md:?}");
            };
            assert!(text.len() <= limit + 2, "limit {limit}: {} bytes", text.len());
            let events: Vec<Event> = Parser::new_ext(&md, Options::ENABLE_TABLES | Options::ENABLE_STRIKETHROUGH).collect();
            let start = events.iter().rposition(|e| matches!(e, Event::Start(Tag::Paragraph))).unwrap();
            let depth = events[..start].iter().fold(0, |d, e| match e {
                Event::Start(_) => d + 1,
                Event::End(_) => d - 1,
                _ => d,
            });
            let said: String =
                events[start..].iter().filter_map(|e| if let Event::Text(t) = e { Some(&**t) } else { None }).collect();
            assert!(
                depth == 0 && said == CUT_NOTICE && events.last() == Some(&Event::End(TagEnd::Paragraph)),
                "limit {limit}: {md:?}"
            );
        }
    }
}
