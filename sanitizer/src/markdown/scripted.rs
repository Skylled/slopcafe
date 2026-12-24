// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

//! The agent face of a SCRIPTED document (awh-md-v4): what the text channel
//! shows for `<script>` and for the interactive elements the scripted allowlist
//! admits. A human sees a working tool; this makes the same document's data,
//! logic and inputs legible to a reader that never runs script.
//!
//! Everything here is reached only for elements the STATIC allowlist drops, so
//! no static document's text can change through this file.
//!
//! Notation (documented for authors in `skills/publishing.md`, rationale in
//! `docs/design/agent-face-design.md`):
//!
//!   - `<script>`                         → a fenced block: `js`, `json` or `text`
//!     as the info string, then `#id` when the element has one.
//!   - a block over the size limits       → `[js block #id elided: N bytes; …]`.
//!   - a control                          → `[kind #id "label" key=value flag]`.
//!   - a dialog                           → `[dialog #id closed]` … `[/dialog]`.
//!
//! Two properties make the notation unambiguous, and consumers rely on both:
//!   - literal brackets in document text are always escaped (`\[`), so a bare
//!     `[input …]` outside code and link URLs can only have come from here. TeX
//!     goes out unescaped, so TeX that contains a marker is emitted as code
//!     (`MARKER_KINDS` in the parent: add any new marker there);
//!   - an ordinary `<pre>` emits a fence with NO info string, and no other text
//!     can start a line with a bare fence (`emit_code_span`, `one_line_url` and
//!     `emit_svg` in the parent keep their raw runs on one line, `lay_out` keeps
//!     such lines out of math, and a second `~~` is never nested), so a fence that
//!     has one is always a script or data block. `src/vector.ts` uses this to
//!     keep code out of the embeddings.

use std::cell::RefCell;

use html5ever::interface::Attribute;
use markup5ever_rcdom::{Handle, NodeData};

use super::{collect_text, fence_len, Emitter};

/// A script or data block whose body is larger than this is elided. 32 KiB is
/// roughly 8-10k tokens: far above hand-written logic or a lookup table, far
/// below a bundled library or an embedded dataset.
pub(super) const MAX_CODE_BLOCK_BYTES: usize = 32 * 1024;

/// Total emitted code per document; blocks past it are elided too. Keeps many
/// medium blocks from flooding a context window, and keeps the FTS row (which
/// stores this text) well inside D1's 2 MB row limit.
pub(super) const MAX_CODE_TOTAL_BYTES: usize = 256 * 1024;

/// Longest label/default/option text shown before `…`.
const MAX_VALUE_CHARS: usize = 200;

/// Options listed per `<select>` before `… +N more`.
const MAX_OPTIONS: usize = 50;

type Attrs = RefCell<Vec<Attribute>>;

fn attr(attrs: &Attrs, name: &str) -> Option<String> {
    attrs
        .borrow()
        .iter()
        .find(|a| a.name.local.as_ref() == name)
        .map(|a| a.value.to_string())
}

/// An attribute whose value has visible content.
fn attr_text(attrs: &Attrs, name: &str) -> Option<String> {
    attr(attrs, name).filter(|v| !v.trim().is_empty())
}

fn collapse(s: &str) -> String {
    s.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// Drop leading blank lines and trailing whitespace. The first code line keeps
/// its indentation; nothing inside the body is touched.
fn trim_blank_edges(body: &str) -> &str {
    let body = body.trim_end();
    let first = body.len() - body.trim_start().len();
    let line = body[..first].rfind('\n').map_or(0, |i| i + 1);
    &body[line..]
}

/// Accumulates one `[…]` marker. `raw` = inside a code block or span, where a
/// backslash escape would show up literally.
struct Marker {
    s: String,
    raw: bool,
}

impl Marker {
    fn new(kind: &str, raw: bool) -> Self {
        Self { s: format!("[{kind}"), raw }
    }

    fn word(&mut self, w: &str) {
        self.s.push(' ');
        self.s.push_str(w);
    }

    /// ` #id`, or ` name=…` when there is no id. A name that differs from the
    /// id is shown as well: radio groups are only legible by name.
    fn identity(&mut self, attrs: &Attrs) {
        let id = attr_text(attrs, "id");
        if let Some(id) = &id {
            self.s.push_str(" #");
            self.value(id, false);
        }
        if let Some(name) = attr_text(attrs, "name") {
            if id.as_deref() != Some(name.as_str()) {
                self.pair("name", &name);
            }
        }
    }

    fn label(&mut self, label: Option<String>) {
        if let Some(l) = label {
            self.s.push(' ');
            self.value(&l, true);
        }
    }

    fn pair(&mut self, key: &str, value: &str) {
        self.s.push(' ');
        self.s.push_str(key);
        self.s.push('=');
        self.value(value, false);
    }

    fn pair_attr(&mut self, attrs: &Attrs, name: &str, key: &str) {
        if let Some(v) = attr_text(attrs, name) {
            self.pair(key, &v);
        }
    }

    fn flags(&mut self, attrs: &Attrs, names: &[&str]) {
        for n in names {
            if attr(attrs, n).is_some() {
                self.word(n);
            }
        }
    }

    /// One value: bare when it is a single plain token, otherwise in double
    /// quotes. Whitespace collapses, long values are cut with their full
    /// length noted, and Markdown specials are escaped (except intraword `_`,
    /// which CommonMark leaves alone and which ids are full of).
    fn value(&mut self, v: &str, force_quotes: bool) {
        let v = collapse(v);
        let total = v.chars().count();
        let shown: Vec<char> = v.chars().take(MAX_VALUE_CHARS).collect();
        let plain = !v.is_empty()
            && total <= MAX_VALUE_CHARS
            && v.chars().all(|c| c.is_alphanumeric() || "._:+-/%#@".contains(c));
        let quoted = force_quotes || !plain;
        if quoted {
            self.s.push('"');
        }
        for (i, &c) in shown.iter().enumerate() {
            let escape = match c {
                '"' => true,
                _ if self.raw => false,
                '_' => {
                    let word = |j: Option<usize>| {
                        j.and_then(|j| shown.get(j)).is_some_and(|c| c.is_alphanumeric())
                    };
                    !(word(i.checked_sub(1)) && word(Some(i + 1)))
                }
                '\\' | '`' | '*' | '[' | ']' | '<' | '>' | '|' | '~' => true,
                _ => false,
            };
            if escape {
                self.s.push('\\');
            }
            // A backtick can't be escaped inside a code span, only avoided.
            self.s.push(if self.raw && c == '`' { '\'' } else { c });
        }
        if total > MAX_VALUE_CHARS {
            self.s.push('…');
        }
        if quoted {
            self.s.push('"');
        }
        if total > MAX_VALUE_CHARS {
            self.s.push_str(&format!(" ({total} chars)"));
        }
    }
}

struct Choice {
    group: Option<String>,
    label: String,
    value: Option<String>,
    selected: bool,
    disabled: bool,
}

fn collect_choices(node: &Handle, group: Option<&str>, group_off: bool, out: &mut Vec<Choice>) {
    for child in node.children.borrow().iter() {
        let NodeData::Element { name, attrs, .. } = &child.data else { continue };
        match name.local.as_ref() {
            "optgroup" => {
                let label = attr_text(attrs, "label").unwrap_or_default();
                let off = group_off || attr(attrs, "disabled").is_some();
                collect_choices(child, Some(&label), off, out);
            }
            "option" => {
                let label = collapse(
                    &attr_text(attrs, "label").unwrap_or_else(|| collect_text(child)),
                );
                let value = attr(attrs, "value").filter(|v| collapse(v) != label);
                out.push(Choice {
                    group: group.map(str::to_string),
                    label,
                    value,
                    selected: attr(attrs, "selected").is_some(),
                    disabled: group_off || attr(attrs, "disabled").is_some(),
                });
            }
            _ => collect_choices(child, group, group_off, out),
        }
    }
}

impl Emitter {
    /// `<script>`: hold it while an enclosing construct can't contain a fenced
    /// block (heading, inline wrapper, `<pre>`, table), else emit it in place.
    #[inline(never)]
    pub(super) fn script(&mut self, node: &Handle) {
        if self.hold_scripts > 0 {
            self.held_scripts.push(node.clone());
        } else {
            self.emit_script(node);
        }
    }

    /// Queue every `<script>` under `node`, for containers whose children this
    /// converter does not walk (tables, selects, buttons, SVG).
    #[inline(never)]
    pub(super) fn hold_descendant_scripts(&mut self, node: &Handle) {
        let mut stack: Vec<Handle> = node.children.borrow().iter().rev().cloned().collect();
        while let Some(n) = stack.pop() {
            if matches!(&n.data, NodeData::Element { name, .. } if name.local.as_ref() == "script") {
                self.held_scripts.push(n);
                continue;
            }
            stack.extend(n.children.borrow().iter().rev().cloned());
        }
    }

    #[inline(never)]
    pub(super) fn emit_held_scripts(&mut self) {
        for node in std::mem::take(&mut self.held_scripts) {
            self.emit_script(&node);
        }
    }

    #[inline(never)]
    fn emit_script(&mut self, node: &Handle) {
        let NodeData::Element { attrs, .. } = &node.data else { return };
        let text = collect_script_text(node);
        let body = trim_blank_edges(&text);
        if body.is_empty() {
            return; // e.g. a `<script src>` whose src was dropped
        }
        // The scripted sanitizer leaves exactly three shapes: no type (classic
        // JavaScript), a JSON type, or `text/plain`. The last is either an
        // authored plain-text data block or a neutralized module/import map;
        // the two are indistinguishable in H, so the body is shown as text.
        let lang = match attr(attrs, "type").as_deref() {
            None | Some("") => "js",
            Some("application/json" | "application/ld+json") => "json",
            Some(_) => "text",
        };
        let id = attr_text(attrs, "id");

        self.leave_opening_table();
        self.start_block();
        self.flush_pending();
        self.at_doc_start = false;

        // Emitted size: every line also re-emits the enclosing prefix.
        let lines = body.bytes().filter(|&b| b == b'\n').count() + 1;
        let cost = body.len() + lines * self.line_prefix.len();
        if body.len() > MAX_CODE_BLOCK_BYTES || self.code_bytes + cost > MAX_CODE_TOTAL_BYTES {
            let mut m = Marker::new(&format!("{lang} block"), false);
            if let Some(id) = &id {
                m.s.push_str(" #");
                m.value(id, false);
            }
            m.s.push_str(&format!(
                " elided: {} bytes; full body via format:\"html\" or representation:\"source\"]",
                body.len()
            ));
            self.out.push_str(&m.s);
        } else {
            self.code_bytes += cost;
            let fence = "`".repeat(fence_len(body));
            self.out.push_str(&fence);
            self.out.push_str(lang);
            if let Some(id) = &id {
                // The info string is raw text ending at the newline, and may
                // not contain a backtick.
                let mut m = Marker { s: String::from(" #"), raw: true };
                m.value(id, false);
                self.out.push_str(&m.s);
            }
            self.out.push('\n');
            self.write_indent();
            for c in body.chars() {
                self.out.push(c);
                if c == '\n' {
                    self.write_indent();
                }
            }
            self.out.push('\n');
            self.write_indent();
            self.out.push_str(&fence);
        }
        self.end_block();
    }

    #[inline(never)]
    pub(super) fn control(&mut self, local: &str, node: &Handle, attrs: &Attrs) {
        match local {
            "button" => {
                let text = attr_text(attrs, "aria-label")
                    .or_else(|| Some(collect_text(node)).filter(|t| !t.trim().is_empty()))
                    .or_else(|| attr_text(attrs, "title"));
                self.emit_button(attrs, text, true);
                self.hold_descendant_scripts(node);
            }
            "input" => self.emit_input(attrs),
            "select" => {
                self.emit_select(node, attrs);
                self.hold_descendant_scripts(node);
            }
            "textarea" => {
                let mut m = self.marker("textarea");
                m.identity(attrs);
                m.label(accessible_label(attrs));
                let text = collect_text(node);
                if !text.trim().is_empty() {
                    m.pair("default", &text);
                }
                m.pair_attr(attrs, "placeholder", "placeholder");
                m.flags(attrs, &["readonly", "disabled"]);
                self.emit_marker(m);
            }
            "canvas" => {
                let mut m = self.marker("canvas");
                m.identity(attrs);
                if let (Some(w), Some(h)) = (attr_text(attrs, "width"), attr_text(attrs, "height")) {
                    m.s.push(' ');
                    m.value(&w, false);
                    m.s.push('×');
                    m.value(&h, false);
                }
                m.label(accessible_label(attrs));
                self.emit_marker(m);
                // The fallback content is the author's own text alternative.
                self.walk_children(node);
            }
            "dialog" => {
                self.start_block();
                let mut m = self.marker("dialog");
                m.identity(attrs);
                m.label(accessible_label(attrs));
                m.word(if attr(attrs, "open").is_some() { "open" } else { "closed" });
                self.emit_marker(m);
                self.end_block();
                self.walk_children(node);
                self.start_block();
                let m = self.marker("/dialog");
                self.emit_marker(m);
                self.end_block();
            }
            // An option outside any select: keep its text, as an unknown tag would.
            _ => self.walk_children(node),
        }
    }

    /// A table or `<hr>` that opens the document leaves `at_doc_start` set, so
    /// its closing paragraph break was never scheduled and whatever follows
    /// would be glued to its last line. (Prose after one still is: a static
    /// quirk, left alone because static bytes must not move.)
    fn leave_opening_table(&mut self) {
        if self.at_doc_start && self.out.ends_with(['|', '-']) {
            self.at_doc_start = false;
            self.pending_break = true;
        }
    }

    fn marker(&self, kind: &str) -> Marker {
        Marker::new(kind, self.raw_text)
    }

    /// Close `m` and write it, kept a separate word from whatever precedes it.
    /// (`emit_text` does the same for whatever follows, so a marker can never
    /// become the text half of a `[…](…)` link.)
    fn emit_marker(&mut self, mut m: Marker) {
        m.s.push(']');
        if self.raw_text && self.in_table_cell {
            m.s = m.s.replace('|', "\\|");
        }
        self.leave_opening_table();
        self.flush_pending();
        self.at_doc_start = false;
        if self
            .out
            .ends_with(|c: char| c.is_alphanumeric() || ".,:;!?)]\"'".contains(c))
        {
            self.out.push(' ');
        }
        self.out.push_str(&m.s);
        self.has_markers = true;
    }

    fn emit_button(&mut self, attrs: &Attrs, label: Option<String>, show_value: bool) {
        let mut m = self.marker("button");
        m.identity(attrs);
        m.label(label);
        if show_value {
            m.pair_attr(attrs, "value", "value");
        }
        m.flags(attrs, &["disabled"]);
        self.emit_marker(m);
    }

    fn emit_input(&mut self, attrs: &Attrs) {
        let kind = attr_text(attrs, "type")
            .map_or_else(|| "text".to_string(), |t| t.trim().to_ascii_lowercase());
        if matches!(kind.as_str(), "button" | "submit" | "reset" | "image") {
            let label = attr_text(attrs, "aria-label")
                .or_else(|| attr_text(attrs, "value"))
                .or_else(|| attr_text(attrs, "title"));
            return self.emit_button(attrs, label, false);
        }
        let mut m = self.marker("input ");
        m.value(&kind, false);
        m.identity(attrs);
        m.label(accessible_label(attrs));
        for k in ["min", "max", "step"] {
            m.pair_attr(attrs, k, k);
        }
        // For a checkbox or radio, `value` is what the choice means; for every
        // other type it is the state the control starts in.
        let choice = matches!(kind.as_str(), "checkbox" | "radio");
        m.pair_attr(attrs, "value", if choice { "value" } else { "default" });
        m.pair_attr(attrs, "placeholder", "placeholder");
        m.flags(attrs, &["checked", "multiple", "readonly", "disabled"]);
        self.emit_marker(m);
    }

    fn emit_select(&mut self, node: &Handle, attrs: &Attrs) {
        let mut choices = Vec::new();
        collect_choices(node, None, false, &mut choices);

        let multiple = attr(attrs, "multiple").is_some();
        if !multiple {
            // What a browser starts on: the last `selected` option, else (in a
            // drop-down) the first enabled one.
            let list_box = attr(attrs, "size")
                .and_then(|s| s.trim().parse::<u32>().ok())
                .is_some_and(|n| n > 1);
            let start = choices.iter().rposition(|c| c.selected).or_else(|| {
                if list_box { None } else { choices.iter().position(|c| !c.disabled) }
            });
            for (i, c) in choices.iter_mut().enumerate() {
                c.selected = Some(i) == start;
            }
        }

        let mut m = self.marker("select");
        m.identity(attrs);
        m.label(accessible_label(attrs));
        m.flags(attrs, &["multiple", "disabled"]);
        if !choices.is_empty() {
            m.s.push_str(" options: ");
        }
        // Options run together with commas; `;` starts a new run whenever the
        // optgroup changes, headed `group "…":` when there is one.
        let mut prev: Option<&Choice> = None;
        for c in choices.iter().take(MAX_OPTIONS) {
            let new_run = prev.is_none_or(|p| p.group != c.group);
            if prev.is_some() {
                m.s.push_str(if new_run { "; " } else { ", " });
            }
            if let (true, Some(g)) = (new_run, &c.group) {
                m.s.push_str("group ");
                m.value(g, true);
                m.s.push_str(": ");
            }
            push_choice(&mut m, c);
            prev = Some(c);
        }
        if choices.len() > MAX_OPTIONS {
            m.s.push_str(&format!(", … +{} more", choices.len() - MAX_OPTIONS));
            // The starting value is never lost to the cut.
            for c in choices[MAX_OPTIONS..].iter().filter(|c| c.selected).take(MAX_OPTIONS) {
                m.s.push_str(", ");
                push_choice(&mut m, c);
            }
        }
        self.emit_marker(m);
    }
}

/// `label`, `label=value` when they differ, then its state in parentheses.
fn push_choice(m: &mut Marker, c: &Choice) {
    m.value(&c.label, false);
    if let Some(v) = &c.value {
        m.s.push('=');
        m.value(v, false);
    }
    if c.selected {
        m.s.push_str(" (default)");
    }
    if c.disabled {
        m.s.push_str(" (disabled)");
    }
}

fn accessible_label(attrs: &Attrs) -> Option<String> {
    attr_text(attrs, "aria-label").or_else(|| attr_text(attrs, "title"))
}

/// A `<script>`'s own text. (`collect_text` skips scripts, so it can't be used.)
fn collect_script_text(node: &Handle) -> String {
    let mut out = String::new();
    for c in node.children.borrow().iter() {
        if let NodeData::Text { contents } = &c.data {
            out.push_str(&contents.borrow());
        }
    }
    out
}
