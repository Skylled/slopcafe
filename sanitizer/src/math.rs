// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

//! Math: the MathML subset the sanitizer admits, and the TeX → MathML step of
//! the Markdown ingress (docs/design/math-support-design.md).
//!
//! Two halves that must not be confused:
//!
//!   - The **allowlist** half (`MATHML_TAGS`, `MATHML_TAG_ATTRS`,
//!     `islands_are_closed`) is part of the trust boundary. `lib.rs` feeds the
//!     lists to ammonia and runs the check on ammonia's output.
//!   - The **converter** half (`TexRenderer`) is NOT. It wraps the `math-core`
//!     crate, and whatever it emits goes through `sanitize()` like any other
//!     input. What it owes the platform is availability, not safety: a panic or
//!     a stack overflow in WASM traps, and a trapped instance is unusable for
//!     the rest of the isolate's life. `prescan` therefore bounds every formula
//!     BEFORE the (recursive) converter sees it.

use std::borrow::Cow;
use std::ops::Range;

use math_core::{LatexToMathML, MathCoreConfig, MathDisplay, TaggingStrategy};
use pulldown_cmark::{Event, Options, Parser};

// ---------------------------------------------------------------------------
// Allowlist (trust boundary)
// ---------------------------------------------------------------------------

/// Presentation-only MathML Core. Every MathML Core element except:
///   - `annotation-xml` — an HTML/SVG integration point, the pivot of most
///     published MathML mutation-XSS. Its CONTENT is dropped too (`lib.rs`).
///   - `maction` — interactive, legacy `actiontype`/`xlink:href` surface.
///
/// and nothing from outside Core: no `mglyph`/`malignmark` (the two names the
/// HTML parser keeps in the MathML namespace inside a text integration point —
/// the other mXSS pivot), no `menclose`, no Content MathML.
pub const MATHML_TAGS: &[&str] = &[
    "math", "mrow", "mi", "mn", "mo", "mtext", "mspace", "ms",
    "mfrac", "msqrt", "mroot", "mstyle", "merror", "mpadded", "mphantom",
    "msub", "msup", "msubsup", "munder", "mover", "munderover",
    "mmultiscripts", "mprescripts", "mtable", "mtr", "mtd",
    "semantics", "annotation",
];

/// Attributes every MathML element takes: the two MathML Core globals that
/// change layout. (`dir`, `display`, `width`, `height`, `id`, `class`, `style`,
/// `aria-*` are already generic in `make_builder()`; `mathcolor`,
/// `mathbackground` and `mathsize` are left out — `style` covers them.)
pub const MATHML_COMMON_ATTRS: &[&str] = &["displaystyle", "scriptlevel"];

/// Per-element attributes. Enumerated keywords, lengths and numbers only: no
/// URL-typed attribute (`href`, `src`, `xlink:href`, `altimg`, `definitionURL`)
/// and no `actiontype`. `annotation@encoding` is not here because it is
/// value-restricted (`TEX_ENCODING`).
pub const MATHML_TAG_ATTRS: &[(&str, &[&str])] = &[
    ("mi", &["mathvariant"]),
    (
        "mo",
        &[
            "form", "fence", "separator", "lspace", "rspace", "stretchy", "symmetric",
            "maxsize", "minsize", "largeop", "movablelimits",
        ],
    ),
    ("mspace", &["depth"]),
    ("mpadded", &["depth", "lspace", "voffset"]),
    ("mfrac", &["linethickness"]),
    ("munder", &["accentunder"]),
    ("mover", &["accent"]),
    ("munderover", &["accent", "accentunder"]),
    ("mtable", &["columnalign", "rowalign"]),
    ("mtr", &["columnalign", "rowalign"]),
    ("mtd", &["columnalign", "rowalign", "columnspan", "rowspan"]),
];

/// The only `annotation@encoding` admitted, and the marker the text channel
/// looks for.
pub const TEX_ENCODING: &str = "application/x-tex";

/// Token elements: the parser's text integration points (plus `annotation`),
/// i.e. the places where HTML could legally sit inside MathML.
const TEXT_ONLY_TAGS: &[&str] = &["mi", "mn", "mo", "ms", "mtext", "annotation"];

/// True when every `<math>` in `cleaned` (ammonia's serialized output) is a
/// CLOSED ISLAND: only `MATHML_TAGS` inside, only text inside token elements,
/// no nested `<math>`, every tag properly closed.
///
/// Why this exists on top of ammonia's own `check_expected_namespace`: MathML
/// mutation-XSS needs HTML *inside* MathML, so that a second parse can disagree
/// about which namespace some raw-text element is in. Ammonia permits allowlisted
/// HTML inside `<mi>`/`<mtext>` and polices each parent/child pair. A closed
/// island removes the ingredient instead: every start tag inside is one the HTML
/// parser keeps in the MathML namespace, no raw-text element occurs, all other
/// `<` are escaped, so any conforming parser rebuilds the tree ammonia approved
/// and leaves foreign content exactly at `</math>`. The check is read-only; the
/// caller fails CLOSED by re-cleaning with MathML off, which costs the document
/// its formulas (content included, as before MathML was allowed) and is reported
/// by the advisory pass.
///
/// The scan is exact, not heuristic: html5ever 0.39 escapes `<` and `>` in text
/// and in attribute values, so outside raw-text elements every `<` opens a tag
/// and the next `>` ends it.
///
/// Inside `<svg>` a `<style>` or `<script>` is markup, so nothing is skipped
/// there. SVG's `<desc>` can hold an HTML one, whose text might say `</svg>`:
/// once either kind has been seen in an SVG, the rest is read without skipping.
/// That can only find more to object to.
pub fn islands_are_closed(cleaned: &str) -> bool {
    closed_islands(cleaned).is_some()
}

/// The byte range of every `<math>…</math>`, or `None` if any isn't closed.
fn closed_islands(cleaned: &str) -> Option<Vec<Range<usize>>> {
    // Elements the serializer writes UNescaped (html namespace).
    const RAW: &[&str] = &["style", "script", "xmp", "iframe", "noembed", "noframes", "plaintext"];
    let mut rest = cleaned;
    let mut stack: Vec<&str> = Vec::new();
    let mut islands = Vec::new();
    let mut start = 0;
    let (mut svg_depth, mut raw_in_svg) = (0usize, false);
    while let Some(lt) = rest.find('<') {
        let at = cleaned.len() - rest.len() + lt;
        rest = &rest[lt + 1..];
        let Some(gt) = rest.find('>') else { return None };
        let tag = &rest[..gt];
        rest = &rest[gt + 1..];
        let (closing, body) = match tag.strip_prefix('/') {
            Some(b) => (true, b),
            None => (false, tag),
        };
        let name = body
            .split(|c: char| c.is_ascii_whitespace() || c == '/')
            .next()
            .unwrap_or("");
        if stack.is_empty() {
            if name == "svg" {
                svg_depth = if closing { svg_depth.saturating_sub(1) } else { svg_depth + 1 };
            }
            if closing {
                continue;
            }
            if name == "math" {
                stack.push(name);
                start = at;
            } else if RAW.contains(&name) && (raw_in_svg || svg_depth > 0) {
                raw_in_svg = true;
            } else if RAW.contains(&name) {
                let close = format!("</{name}>");
                // Unterminated raw text can't happen in serializer output;
                // treat it as "can't vouch for the rest".
                let end = if name == "script" {
                    crate::script_text_end(rest.as_bytes(), 0)
                } else {
                    rest.find(&close)
                };
                let Some(end) = end else { return None };
                rest = &rest[end + close.len()..];
            }
            continue;
        }
        if closing {
            if stack.pop() != Some(name) {
                return None;
            }
            if stack.is_empty() {
                islands.push(start..cleaned.len() - rest.len());
            }
            continue;
        }
        let parent_is_text_only = stack.last().is_some_and(|p| TEXT_ONLY_TAGS.contains(p));
        if parent_is_text_only || name == "math" || !MATHML_TAGS.contains(&name) {
            return None;
        }
        stack.push(name);
    }
    stack.is_empty().then_some(islands)
}

/// Drop every TeX annotation that doesn't say what its formula shows.
///
/// The text channel, search and derived titles read the annotation; people see
/// the MathML beside it and never the annotation. Whether two notations mean the
/// same can't be judged, but this can: an annotation stays only if OUR converter
/// makes exactly this island out of it. So the output of `markdown_to_html`
/// keeps its TeX, also when it is published again as HTML, and an annotation by
/// hand or by another tool goes, after which readers get the visible content.
///
/// `cleaned` has passed `islands_are_closed`; `clean` is the pass that made it.
/// The renderer brings the per-document budgets, and a formula past them counts
/// as not matching.
pub fn drop_unproven_annotations(cleaned: String, clean: impl Fn(&str) -> String) -> String {
    if !cleaned.contains("<annotation") {
        return cleaned;
    }
    let Some(islands) = closed_islands(&cleaned) else { return cleaned };
    let mut tex = TexRenderer::new();
    let mut rendered = String::new();
    // Per island with a TeX annotation: where, and what the first one renders to.
    let mut claims = Vec::new();
    for island in islands {
        let found = tex_annotations(&cleaned, island.clone());
        let Some((_, source)) = found.first() else { continue };
        let block = cleaned[island.clone()].split('>').next().is_some_and(|tag| tag.contains(" display=\"block\""));
        let html = tex.render(&unescape(source), block);
        let is_math = html.starts_with("<math");
        if is_math {
            rendered.push_str(&html);
        }
        claims.push((island, found, is_math));
    }
    if claims.is_empty() {
        return cleaned;
    }
    let rendered = clean(&rendered);
    let expected = closed_islands(&rendered).unwrap_or_default();
    // One range per formula, in order; if not, nothing can be vouched for.
    let aligned = expected.len() == claims.iter().filter(|c| c.2).count();
    let mut expected = expected.into_iter().map(|range| &rendered[range]);
    let mut out = String::with_capacity(cleaned.len());
    let mut copied = 0;
    for (island, found, is_math) in claims {
        let want = if is_math { expected.next() } else { None };
        if aligned && want == Some(&cleaned[island]) {
            continue;
        }
        for (range, _) in found {
            out.push_str(&cleaned[copied..range.start]);
            copied = range.end;
        }
    }
    out.push_str(&cleaned[copied..]);
    out
}

/// Every non-blank TeX `<annotation>` in a closed island: its element's range,
/// and its text still escaped.
fn tex_annotations(cleaned: &str, island: Range<usize>) -> Vec<(Range<usize>, &str)> {
    const END: &str = "</annotation>";
    let mut found = Vec::new();
    let mut at = island.start;
    while let Some(i) = cleaned[at..island.end].find("<annotation") {
        let start = at + i;
        let element = &cleaned[start..island.end];
        let (Some(gt), Some(close)) = (element.find('>'), element.find(END)) else { break };
        at = start + close + END.len();
        let text = &element[gt + 1..close];
        // Ammonia compares the value without regard to case, so do the same.
        let is_tex = element[..gt].to_ascii_lowercase().contains(&format!(" encoding=\"{TEX_ENCODING}\""));
        if is_tex && !text.trim().is_empty() {
            found.push((start..at, text));
        }
    }
    found
}

/// Undo the serializer's escaping of text.
fn unescape(text: &str) -> String {
    text.replace("&nbsp;", "\u{a0}").replace("&lt;", "<").replace("&gt;", ">").replace("&amp;", "&")
}


// ---------------------------------------------------------------------------
// TeX → MathML (not a trust boundary)
// ---------------------------------------------------------------------------

/// Longest formula converted. Real display math is well under 2 KiB.
const MAX_TEX_BYTES: usize = 4 * 1024;
/// Deepest `{…}` nesting accepted.
const MAX_BRACE_DEPTH: usize = 50;
/// Most structural commands (anything not in `LEAF_COMMANDS`) per formula.
///
/// `math-core` recurses once per nested construct, and nesting does not need
/// braces (`\hat\hat\hat…`, `\frac1\frac1…`, `\color{red}\color{red}…`). Every
/// such level costs one command, so bounding the count bounds the depth. In the
/// shipped WASM (1 MiB stack) the first overflow is at ~390 nested brace groups
/// and ~770 nested commands; these limits together use under half of it.
const MAX_STRUCTURAL_COMMANDS: usize = 250;
/// Most converter work one formula, and one document, may ask for, in units of
/// `bytes × 2^(delimiters open at once)`, with at least `MIN_WORK_SHIFT` charged.
///
/// `math-core` re-parses everything after an opening delimiter when it finds no
/// partner for it, so each unmatched `(` DOUBLES the time: `\lfloor` repeated 20
/// times takes a second, 40 times would take a week. Ordinary math nests two or
/// three deep and costs a few hundred units, so a document can hold thousands. A
/// formula at the limit takes some tens of milliseconds.
const MAX_FORMULA_WORK: usize = 1 << 18;
const MAX_DOCUMENT_WORK: usize = 1 << 22;
const MIN_WORK_SHIFT: usize = 3;
/// Deepest element nesting accepted in one converted formula. Keeps one formula
/// from spending the document's `MAX_DOM_DEPTH` (512) and getting the whole
/// write refused.
const MAX_FORMULA_DEPTH: usize = 100;
/// Largest MathML accepted for one formula, and for all formulas in a document.
/// `$x$` is 3 bytes in and ~110 out, so without the second bound a 5 MiB input
/// could ask for well over 100 MiB of output.
const MAX_FORMULA_OUTPUT: usize = 128 * 1024;
const MAX_DOCUMENT_OUTPUT: usize = 2 * 1024 * 1024;

const TOO_MUCH_MATH: &str = "the document has too much math";

/// Class on the `<code>` shown when a formula can't be typeset. The advisory
/// pass (`src/advisories.ts`) and the text channel (`markdown.rs`) key on it.
pub const FALLBACK_CLASS: &str = "math-unrendered";

/// Commands that produce one symbol and take no argument, so they can't nest.
/// Everything else counts toward `MAX_STRUCTURAL_COMMANDS`; a symbol missing
/// from this list is merely counted, which is the safe direction.
const LEAF_COMMANDS: &[&str] = &[
    "alpha", "beta", "gamma", "delta", "epsilon", "varepsilon", "zeta", "eta", "theta", "vartheta",
    "iota", "kappa", "lambda", "mu", "nu", "xi", "pi", "rho", "varrho", "sigma", "tau", "upsilon",
    "phi", "varphi", "chi", "psi", "omega", "Gamma", "Delta", "Theta", "Lambda", "Xi", "Pi",
    "Sigma", "Phi", "Psi", "Omega", "infty", "partial", "nabla", "hbar", "ell", "forall", "exists",
    "emptyset", "varnothing", "in", "notin", "ni", "subset", "subseteq", "supset", "supseteq",
    "cup", "cap", "setminus", "times", "cdot", "div", "pm", "mp", "ast", "star", "circ", "bullet",
    "oplus", "otimes", "wedge", "vee", "land", "lor", "neg", "leq", "geq", "le", "ge", "ne", "neq",
    "equiv", "approx", "sim", "simeq", "cong", "propto", "ll", "gg", "mid", "parallel", "perp",
    "to", "rightarrow", "leftarrow", "leftrightarrow", "Rightarrow", "Leftarrow", "Leftrightarrow",
    "mapsto", "ldots", "cdots", "vdots", "ddots", "quad", "qquad", "prime", "top", "bot", "dagger",
];

/// Commands with no argument that are not plain symbols.
const ARITY_0: &[&str] = &[
    "sum", "prod", "int", "iint", "iiint", "oint", "bigcup", "bigcap", "lim", "sin", "cos", "tan",
    "log", "ln", "exp", "max", "min", "sup", "inf", "det", "dim", "gcd", "limits", "nolimits",
    "displaystyle", "textstyle",
];
const ARITY_1: &[&str] = &[
    "sqrt", "hat", "bar", "vec", "dot", "ddot", "tilde", "widehat", "widetilde", "overline",
    "underline", "overbrace", "underbrace", "text", "mathrm", "mathbf", "mathbb", "mathcal",
    "mathfrak", "mathsf", "mathit", "boldsymbol", "bm", "operatorname", "boxed", "cancel", "textbf",
    "textit",
];
const ARITY_2: &[&str] = &["frac", "dfrac", "tfrac", "binom", "overset", "underset", "stackrel"];
/// More arguments than any command takes: assumed for one not listed above.
const ARITY_UNKNOWN: usize = 6;

/// Everything `math-core` 0.9.1 gives the "opening delimiter" role.
const OPENING_COMMANDS: &[&str] = &[
    "lAngle", "lBrace", "lVert", "lang", "langle", "lbrace", "lbrack", "lceil", "lfloor", "lgroup",
    "llangle", "llbracket", "llcorner", "llparenthesis", "lmoustache", "lparen", "lvert",
    "ulcorner", "mathopen",
];
const OPENING_CHARS: &str = "⌈⌊⌜⌞⎰❲⟅⟦⟨⟪⟬⟮⦃⦅⦇⦉⦋⦍⦏⦑⦓⦕⦗⧘⧚⧼";
/// The closing commands worth recognising. Missing one only overestimates.
const CLOSING_COMMANDS: &[&str] = &[
    "rVert", "rangle", "rbrace", "rbrack", "rceil", "rfloor", "rparen", "rvert",
];

/// Commands that `math-core` expands to their argument between two delimiters.
/// The expansion adds no group: `\pmod{\hat}` is `(\hat)`, whose hat takes the
/// closing parenthesis.
const BRACKETING_COMMANDS: &[&str] = &["pod", "pmod", "bra", "ket", "braket", "set"];

/// Commands refused outright. Most define commands: a definition's body can be expanded many
/// times, which would let a short formula nest far past the count above, so
/// they are refused rather than supported per formula. `\mathchoice` keeps one
/// of its four arguments and drops the rest unread, `\end` or `)` included, so
/// `prescan` couldn't tell what the converter will see.
const REFUSED_COMMANDS: &[&str] = &[
    "newcommand", "renewcommand", "providecommand", "def", "gdef", "let", "global", "mathchoice",
];

/// Common commands `math-core` lacks, defined in terms of ones it has.
const MACROS: &[(&str, &str)] = &[
    ("mbox", r"\text{#1}"),
    ("widetilde", r"\tilde{#1}"),
    ("substack", r"\begin{subarray}{c}#1\end{subarray}"),
    ("centerdot", r"\cdot"),
    ("abs", r"\left\lvert #1 \right\rvert"),
    ("norm", r"\left\lVert #1 \right\rVert"),
];

/// Converts the formulas of ONE document; carries that document's budgets.
pub struct TexRenderer {
    converter: Option<LatexToMathML>,
    output_left: usize,
    work_left: usize,
}

impl TexRenderer {
    pub fn new() -> Self {
        let config = MathCoreConfig {
            // Each formula is converted on its own, so automatic numbers would
            // restart at (1) every time. `\tag{…}` still works.
            tags: TaggingStrategy::None,
            ..Default::default()
        };
        let macros = MACROS
            .iter()
            .map(|(n, d)| (n.to_string(), d.to_string()))
            .collect();
        Self {
            // `None` (a bad macro table) degrades to the TeX-as-code fallback;
            // `macros_are_accepted` keeps it from happening.
            converter: LatexToMathML::new(config, macros).ok(),
            output_left: MAX_DOCUMENT_OUTPUT,
            work_left: MAX_DOCUMENT_WORK,
        }
    }

    /// HTML for one formula: `<math>` with the TeX kept as an annotation, or —
    /// when it can't be typeset — the TeX itself in a `<code>` naming why.
    pub fn render(&mut self, tex: &str, display: bool) -> String {
        let tex = tex.trim();
        if tex.is_empty() {
            return "$$$$".into(); // just four dollars; an inline span can't be empty
        }
        if self.output_left == 0 {
            // Budget spent, and already said so once: plain text from here on,
            // or a few bytes of source could still ask for a hundred of output.
            let fence = if display { "$$" } else { "$" };
            return format!("{fence}{}{fence}", escape(tex));
        }
        let mut html = match self.convert(tex, display) {
            Ok(mathml) => mathml,
            Err(reason) => fallback(tex, display, &reason),
        };
        if html.len() >= self.output_left {
            self.output_left = 0;
            html = fallback(tex, display, TOO_MUCH_MATH);
        } else {
            self.output_left -= html.len();
        }
        html
    }

    fn convert(&mut self, tex: &str, display: bool) -> Result<String, String> {
        let work = prescan(tex)?;
        self.work_left = self.work_left.checked_sub(work).ok_or(TOO_MUCH_MATH)?;
        let converter = self.converter.as_ref().ok_or("converter unavailable")?;
        let mode = if display { MathDisplay::Block } else { MathDisplay::Inline };
        let raw = converter
            .convert_with_local_state(&normalize_environments(tex), mode)
            .map_err(|e| e.error_message())?
            .mathml;
        if raw.len() > MAX_FORMULA_OUTPUT {
            return Err("formula is too large".into());
        }
        let inner = raw
            .split_once('>')
            .and_then(|(_, r)| r.strip_suffix("</math>"))
            .ok_or("converter produced no output")?;
        let (inner, depth) = to_subset(inner);
        if depth > MAX_FORMULA_DEPTH {
            return Err("nested too deeply".into());
        }
        if inner.is_empty() {
            return Err("empty formula".into());
        }
        let open = if display { "<math display=\"block\">" } else { "<math>" };
        let out = format!(
            "{open}<semantics><mrow>{inner}</mrow><annotation encoding=\"{TEX_ENCODING}\">{}</annotation></semantics></math>",
            escape(tex)
        );
        Ok(out)
    }
}

/// Refuse a formula that could exhaust the converter's stack or time (see the
/// limits), and return the work it may cost.
///
/// The interesting part is `open`, how many delimiters are open at once. An
/// opener always counts. A closer only counts when it is certainly a delimiter
/// of the same group, i.e. not something a command or a script could be taking
/// as its argument (`\hat)`, `x^)`, `\text{)}`). So every mistake here is an
/// overestimate, and overestimating merely shows the TeX instead.
///
/// Every cell of an environment is such a group too: `math-core` pairs up the
/// delimiters of each cell on its own, so a closer in a cell leaves an opener
/// outside it (or in the cell before) as unmatched as it was.
fn prescan(tex: &str) -> Result<usize, String> {
    if tex.len() > MAX_TEX_BYTES {
        return Err(format!("longer than {MAX_TEX_BYTES} bytes"));
    }
    let mut scan = Scan { groups: Vec::new(), top: Group::default(), open: 0, peak: 0 };
    let mut structural = 0usize;
    let mut rest = tex;
    // Is the next token the unbraced argument of a `BRACKETING_COMMANDS` command?
    let mut bracketed = false;
    loop {
        rest = skip_blank(rest);
        let Some(c) = rest.chars().next() else { break };
        rest = &rest[c.len_utf8()..];
        // `\bra\middle(` is `\langle\middle|(`: the delimiter such a command
        // takes is the one the expansion adds, not the one after it in the source.
        let was_bracketed = std::mem::take(&mut bracketed);
        let skip_delimiter = |rest| if was_bracketed { rest } else { skip_delimiter(rest) };
        match c {
            '^' | '_' => scan.top.owed += 1,
            '{' => scan.enter('{'),
            '}' if scan.top.kind == 'm' => scan.leave_bracketed(),
            '}' => scan.leave('}', '{'),
            // Perhaps `\sqrt[3]{x}`, perhaps an ordinary bracket: count it, and
            // keep the argument owed.
            '[' if scan.top.owed > 0 => {
                scan.opener();
                scan.enter('[');
            }
            ']' if scan.top.kind == '[' => scan.leave(']', '['),
            '(' | '[' => scan.atom(Role::Open),
            ')' | ']' => scan.atom(Role::Close),
            '\\' => {
                let end = rest.find(|c: char| !c.is_ascii_alphabetic()).unwrap_or(rest.len());
                let name = &rest[..end];
                if name.is_empty() {
                    let symbol = rest.chars().next();
                    rest = &rest[symbol.map_or(0, char::len_utf8)..];
                    match symbol {
                        Some('{') => scan.atom(Role::Open),
                        Some('}') => scan.atom(Role::Close),
                        Some('\\') => scan.next_cell(),
                        _ => {} // `\,`: maybe an argument, so don't say it was
                    }
                    continue;
                }
                rest = &rest[end..];
                if REFUSED_COMMANDS.contains(&name) {
                    return Err(format!("\\{name} is not supported (write the expansion out)"));
                }
                if LEAF_COMMANDS.contains(&name) {
                    scan.atom(Role::Plain);
                    continue;
                }
                structural += 1;
                if structural > MAX_STRUCTURAL_COMMANDS {
                    return Err(format!("more than {MAX_STRUCTURAL_COMMANDS} structural commands"));
                }
                match name {
                    // These take the delimiter after them.
                    "left" => {
                        rest = skip_delimiter(rest);
                        scan.enter('l');
                    }
                    "right" => {
                        rest = skip_delimiter(rest);
                        scan.leave('r', 'l');
                    }
                    "begin" => {
                        rest = skip_environment_name(rest);
                        scan.enter('e');
                    }
                    "end" => {
                        rest = skip_environment_name(rest);
                        scan.leave('e', 'e');
                    }
                    "newline" => scan.next_cell(),
                    "middle" | "big" | "Big" | "bigg" | "Bigg" => {
                        rest = skip_delimiter(rest);
                        scan.owe_delimiter(rest);
                    }
                    "bigl" | "Bigl" | "biggl" | "Biggl" => {
                        rest = skip_delimiter(rest);
                        scan.atom(Role::Open);
                        scan.owe_delimiter(rest);
                    }
                    "bigr" | "Bigr" | "biggr" | "Biggr" => {
                        rest = skip_delimiter(rest);
                        scan.atom(Role::Close);
                        scan.owe_delimiter(rest);
                    }
                    // The opener counts at once; only a braced argument that
                    // turns out to be self-contained brings the closer.
                    _ if BRACKETING_COMMANDS.contains(&name) => {
                        let was_argument = scan.top.owed > 0;
                        scan.atom(Role::Open);
                        match skip_blank(rest).strip_prefix('{') {
                            Some(arg) if !was_argument => {
                                rest = arg;
                                scan.enter('m');
                            }
                            _ => {
                                scan.top.owed += 1;
                                bracketed = true;
                            }
                        }
                    }
                    _ if OPENING_COMMANDS.contains(&name) => scan.atom(Role::Open),
                    _ if CLOSING_COMMANDS.contains(&name) => scan.atom(Role::Close),
                    _ if ARITY_0.contains(&name) => {}
                    _ if ARITY_1.contains(&name) => scan.top.owed += 1,
                    _ if ARITY_2.contains(&name) => scan.top.owed += 2,
                    _ => scan.top.owed += ARITY_UNKNOWN,
                }
            }
            // Modifiers and separators, never somebody's whole argument.
            '&' => scan.next_cell(),
            '*' | '\'' | '~' => {}
            _ if OPENING_CHARS.contains(c) => scan.atom(Role::Open),
            _ => scan.atom(Role::Plain),
        }
        if scan.groups.len() > MAX_BRACE_DEPTH {
            return Err("nested too deeply".into());
        }
    }
    u32::try_from(scan.peak.max(MIN_WORK_SHIFT))
        .ok()
        .and_then(|peak| tex.len().checked_mul(1usize.checked_shl(peak)?))
        .filter(|&work| work <= MAX_FORMULA_WORK)
        .ok_or_else(|| "too many nested or unclosed delimiters".to_string())
}

#[derive(PartialEq)]
enum Role {
    Open,
    Close,
    Plain,
}

/// One `{…}`, `[…]`, `\left…\right`, environment, or `BRACKETING_COMMANDS`
/// argument.
#[derive(Default)]
struct Group {
    kind: char,
    /// `Scan::open` on entry, and again at each cell: a closer in here can't
    /// close an opener out there.
    floor: usize,
    /// Arguments still owed to the commands and scripts seen so far.
    owed: usize,
    /// Has a cell ended in here?
    split: bool,
}

struct Scan {
    /// The groups around `top`, outermost first.
    groups: Vec<Group>,
    top: Group,
    open: usize,
    peak: usize,
}

impl Scan {
    fn opener(&mut self) {
        self.open += 1;
        self.peak = self.peak.max(self.open);
    }

    fn enter(&mut self, kind: char) {
        let inner = Group { kind, floor: self.open, owed: 0, split: false };
        self.groups.push(std::mem::replace(&mut self.top, inner));
    }

    /// End the innermost group if `closer` matches it. Openers left over inside
    /// stay counted: `{(}` puts its parenthesis in the surrounding sequence.
    fn leave(&mut self, closer: char, kind: char) {
        if self.top.kind != kind {
            return;
        }
        if let Some(outer) = self.groups.pop() {
            self.top = outer;
            if closer != ']' {
                self.top.owed = self.top.owed.saturating_sub(1);
            }
        }
    }

    /// `&` or `\\`: what is still open stays open for the rest of the formula.
    /// Applied in every group, because `\substack{…}` holds rows too; outside
    /// all of them `math-core` ignores a line break.
    fn next_cell(&mut self) {
        if !self.groups.is_empty() {
            self.top.floor = self.open;
            self.top.split = true;
        }
    }

    /// End the argument of a `BRACKETING_COMMANDS` command. Its closer pairs up
    /// unless something in the argument takes it, or it is in another cell; that
    /// cell boundary is then one of the surrounding group as well.
    fn leave_bracketed(&mut self) {
        let (owed, split) = (self.top.owed, self.top.split);
        self.leave('}', 'm');
        // The closer is the first of the arguments wanted; the rest come from
        // what follows the group.
        self.top.owed += owed.saturating_sub(1);
        if split {
            self.next_cell();
        } else if owed == 0 && self.open > self.top.floor {
            self.open -= 1;
        }
    }

    /// In `\bra{\middle}` the delimiter wanted is the closer the command adds.
    fn owe_delimiter(&mut self, rest: &str) {
        if self.top.kind == 'm' && skip_blank(rest).starts_with('}') {
            self.top.owed += 1;
        }
    }

    fn atom(&mut self, role: Role) {
        if role == Role::Open {
            self.opener();
        }
        if self.top.owed > 0 {
            self.top.owed -= 1; // it was an argument, not a delimiter
        } else if role == Role::Close && self.open > self.top.floor {
            self.open -= 1;
        }
    }
}

/// `rest` after any white space and `%` comments.
fn skip_blank(mut rest: &str) -> &str {
    loop {
        rest = rest.trim_start();
        let Some(comment) = rest.strip_prefix('%') else { return rest };
        rest = comment.split_once('\n').map_or("", |(_, r)| r);
    }
}

/// `rest` after the delimiter that follows `\left`, `\bigl`, ….
fn skip_delimiter(rest: &str) -> &str {
    let rest = skip_blank(rest);
    let Some(name) = rest.strip_prefix('\\') else {
        return rest.chars().next().map_or("", |c| match c {
            // Not a delimiter: leave it to be counted.
            '{' | '}' | '^' | '_' => rest,
            _ => &rest[c.len_utf8()..],
        });
    };
    let end = name.find(|c: char| !c.is_ascii_alphabetic()).unwrap_or(name.len());
    if BRACKETING_COMMANDS.contains(&&name[..end]) {
        return rest; // only the first delimiter it expands to is taken
    }
    if end > 0 {
        &name[end..]
    } else {
        &name[name.chars().next().map_or(0, char::len_utf8)..]
    }
}

/// `rest` after the `{name}` that follows `\begin` or `\end`.
fn skip_environment_name(rest: &str) -> &str {
    let after = skip_blank(rest).strip_prefix('{').and_then(|r| r.split_once('}'));
    after.map_or(rest, |(_, r)| r)
}

/// Map the AMS environments `math-core` doesn't know onto ones it does.
fn normalize_environments(tex: &str) -> String {
    let mut out = tex.to_string();
    for edge in ["\\begin", "\\end"] {
        for (from, to) in [
            ("{split}", "{aligned}"),
            ("{alignat}", "{aligned}"),
            ("{alignat*}", "{aligned}"),
            ("{alignedat}", "{aligned}"),
        ] {
            let needle = format!("{edge}{from}");
            let Some(first) = out.find(&needle) else { continue };
            let mut next = out[..first].to_string();
            let mut rest = &out[first..];
            while let Some(at) = rest.find(&needle) {
                next.push_str(&rest[..at]);
                next.push_str(edge);
                next.push_str(to);
                rest = &rest[at + needle.len()..];
                // `alignat` takes a column-pair count that `aligned` doesn't.
                if edge == "\\begin" && from.starts_with("{align") {
                    if let Some(end) = rest.starts_with('{').then(|| rest.find('}')).flatten() {
                        if rest[1..end].bytes().all(|c| c.is_ascii_digit()) {
                            rest = &rest[end + 1..];
                        }
                    }
                }
            }
            next.push_str(rest);
            out = next;
        }
    }
    out
}

/// Rewrite the converter's output into `MATHML_TAGS`, returning it with its
/// element depth. Three things it emits fall outside: `<menclose>` (not in
/// MathML Core, so browsers ignore it) becomes a styled `<mrow>`, HTML text
/// styling inside `<mtext>` becomes a style on the `<mtext>`, and any other
/// foreign tag (`\href`'s `<a>`) is unwrapped.
///
/// Presentation only. If this mis-reads something, `islands_are_closed` is what
/// decides, on the sanitizer's output.
fn to_subset(mathml: &str) -> (String, usize) {
    let mut out = String::with_capacity(mathml.len());
    let mut rest = mathml;
    let (mut depth, mut max_depth) = (0usize, 0usize);
    while let Some(lt) = rest.find('<') {
        out.push_str(&rest[..lt]);
        rest = &rest[lt..];
        let Some(gt) = rest.find('>') else { break };
        let tag = &rest[1..gt];
        rest = &rest[gt + 1..];
        let closing = tag.starts_with('/');
        let name = tag
            .trim_start_matches('/')
            .split(|c: char| c == ' ' || c == '/')
            .next()
            .unwrap_or("");
        let known = MATHML_TAGS.contains(&name);
        if !known && name != "menclose" {
            continue; // unwrap
        }
        if closing {
            depth = depth.saturating_sub(1);
        } else if !tag.ends_with('/') {
            depth += 1;
            max_depth = max_depth.max(depth);
        }
        if name == "menclose" {
            if closing {
                out.push_str("</mrow>");
            } else {
                out.push_str("<mrow style=\"");
                out.push_str(&enclosure_style(tag));
                out.push_str("\">");
            }
        } else if tag == "mtext" {
            let style = leading_text_style(rest);
            if style.is_empty() {
                out.push_str("<mtext>");
            } else {
                out.push_str(&format!("<mtext style=\"{style}\">"));
            }
        } else if let Some(empty) = tag.strip_suffix('/') {
            // `<mspace/>` → `<mspace></mspace>`, the serializer's own spelling.
            out.push_str(&format!("<{empty}></{name}>"));
        } else {
            out.push('<');
            out.push_str(tag);
            out.push('>');
        }
    }
    out.push_str(rest);
    (out, max_depth)
}

/// CSS standing in for `<menclose notation="…">` (`\boxed`, `\cancel`, …).
fn enclosure_style(tag: &str) -> String {
    if tag.contains("box") {
        return "border:.06em solid;padding:.25em .35em".into();
    }
    let line = |dir: &str| {
        format!("linear-gradient(to {dir},transparent calc(50% - .04em),currentcolor calc(50% - .04em),currentcolor calc(50% + .04em),transparent calc(50% + .04em))")
    };
    let mut layers = Vec::new();
    // `updiagonal` runs bottom-left → top-right, so the gradient that crosses
    // it points at the bottom-right corner.
    if tag.contains("updiagonalstrike") {
        layers.push(line("bottom right"));
    }
    if tag.contains("downdiagonalstrike") {
        layers.push(line("bottom left"));
    }
    if tag.contains("horizontalstrike") {
        layers.push(line("bottom"));
    }
    if layers.is_empty() {
        String::new()
    } else {
        format!("background:{}", layers.join(","))
    }
}

/// Styles of the HTML elements that open immediately inside an `<mtext>`.
fn leading_text_style(mut rest: &str) -> String {
    let mut css: Vec<&str> = Vec::new();
    while let Some(tag) = rest.strip_prefix('<').and_then(|r| r.split('>').next()) {
        match tag {
            "b" => css.push("font-weight:bold"),
            "i" | "em" => css.push("font-style:italic"),
            "code" => css.push("font-family:monospace"),
            t if t.contains("sans-serif") => css.push("font-family:sans-serif"),
            t if t.contains("serif") => css.push("font-family:serif"),
            _ => break,
        }
        rest = &rest[tag.len() + 2..];
    }
    css.join(";")
}

fn fallback(tex: &str, display: bool, reason: &str) -> String {
    let fence = if display { "$$" } else { "$" };
    // The reason can quote the formula (`unknown command \foo`): bound it.
    let reason: String = reason.chars().take(120).collect();
    format!(
        "<code class=\"{FALLBACK_CLASS}\" title=\"math not typeset: {}\">{fence}{}{fence}</code>",
        escape(&reason),
        escape(tex)
    )
}

fn escape(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '"' => out.push_str("&quot;"),
            _ => out.push(c),
        }
    }
    out
}

// ---------------------------------------------------------------------------
// Dollar delimiters
// ---------------------------------------------------------------------------

/// Ready `md` for `ENABLE_MATH`. pulldown-cmark's rule is: the opening `$` is
/// not followed by whitespace, the closing one is not preceded by it, braces
/// balance, and a span never leaves its paragraph. Two gaps matter in practice:
///
///   - `$5–$10` and `US$-denominated … A$-denominated` satisfy that rule.
///     Pandoc adds "the closing `$` is not followed by a digit"; so do we, plus
///     two narrower tests (`reads_as_prose`).
///   - A `$$` block is ordinary paragraph text to a CommonMark parser, so a
///     line starting `+ c` ends it and begins a list (`join_display_blocks`).
///
/// `None` means the dollars could not be settled: render the document without
/// math, i.e. exactly as before math existed.
pub fn prepare_dollars(md: &str, opts: Options) -> Option<Cow<'_, str>> {
    match join_display_blocks(md) {
        Cow::Borrowed(s) => escape_non_math_dollars(s, opts),
        Cow::Owned(s) => Some(Cow::Owned(escape_non_math_dollars(&s, opts)?.into_owned())),
    }
}

/// Backslash-escape both dollars of any inline span that is really prose.
///
/// Escaping can expose a new pairing (the dollars around it become adjacent),
/// so repeat until nothing changes. A span that swallowed an earlier escape was
/// only possible because of that escape, and is refused too. Each pass is a
/// linear parse and the pass count is bounded; `None` when it runs out.
fn escape_non_math_dollars(md: &str, opts: Options) -> Option<Cow<'_, str>> {
    const MAX_PASSES: usize = 8;
    let mut text = Cow::Borrowed(md);
    // Positions (in `text`) of the backslashes inserted so far, ascending.
    let mut inserted: Vec<usize> = Vec::new();
    for _ in 0..MAX_PASSES {
        let mut dollars: Vec<usize> = Vec::new();
        for (event, range) in Parser::new_ext(&text, opts).into_offset_iter() {
            let (body, display) = match &event {
                Event::InlineMath(b) => (b, false),
                Event::DisplayMath(b) => (b, true),
                _ => continue,
            };
            let bytes = text.as_bytes();
            let prev = range.start.checked_sub(1).map(|i| bytes[i]);
            let next = bytes.get(range.end).copied();
            let from = inserted.partition_point(|&p| p < range.start);
            let swallowed = inserted.get(from).is_some_and(|&p| p < range.end);
            if swallowed || (!display && reads_as_prose(prev, body, next)) {
                dollars.push(range.start);
                dollars.push(range.end - 1);
            }
        }
        if dollars.is_empty() {
            return Some(text);
        }
        (text, inserted) = insert_backslashes(&text, &dollars, &inserted);
    }
    None
}

/// Money (`$5–$10`, `US$…`) or shell variables (`$HOME/$USER`), judged by the
/// span's body and the bytes either side of its dollars.
fn reads_as_prose(prev: Option<u8>, body: &str, next: Option<u8>) -> bool {
    if prev.is_some_and(|b| b.is_ascii_uppercase()) {
        return true;
    }
    let Some(next) = next else { return false };
    if next.is_ascii_digit() {
        return true;
    }
    if !(next.is_ascii_alphabetic() || next == b'_') {
        return false;
    }
    let name = body
        .bytes()
        .take_while(|b| b.is_ascii_uppercase() || b.is_ascii_digit() || *b == b'_')
        .count();
    let tail = &body.as_bytes()[name..];
    name >= 2 && !tail.is_empty() && tail.iter().all(|b| b"/:.,-".contains(b))
}

/// Insert a backslash before each byte offset in `at` (ascending), returning
/// the new text and every inserted offset, old and new, in its coordinates.
fn insert_backslashes<'a>(text: &str, at: &[usize], old: &[usize]) -> (Cow<'a, str>, Vec<usize>) {
    let mut out = String::with_capacity(text.len() + at.len());
    let mut marks: Vec<usize> = Vec::with_capacity(at.len() + old.len());
    let mut old = old.iter().copied().peekable();
    let mut copied = 0;
    for &p in at {
        while let Some(o) = old.next_if(|&o| o < p) {
            marks.push(o - copied + out.len());
        }
        out.push_str(&text[copied..p]);
        marks.push(out.len());
        out.push('\\');
        copied = p;
    }
    for o in old {
        marks.push(o - copied + out.len());
    }
    out.push_str(&text[copied..]);
    (Cow::Owned(out), marks)
}

/// Put a multi-line `$$` block on one line when a line inside it would
/// otherwise start another Markdown block. TeX treats a newline as a space, so
/// only a `%` comment needs care. Blocks without such a line are left alone.
fn join_display_blocks(md: &str) -> Cow<'_, str> {
    const MAX_LINES: usize = 200;
    if !md.contains("$$") {
        return Cow::Borrowed(md);
    }
    let lines: Vec<&str> = md.split_inclusive('\n').collect();
    let mut out = String::new();
    let mut changed = false;
    let mut fence: Option<(u8, usize)> = None;
    let mut i = 0;
    while i < lines.len() {
        let line = lines[i];
        let trimmed = line.trim();
        let indent = line.len() - line.trim_start().len();
        let ticks = fence_run(trimmed);
        if let Some((c, n)) = fence {
            if ticks.is_some_and(|(tc, tn)| tc == c && tn >= n && trimmed.len() == tn) {
                fence = None;
            }
        } else if indent <= 3 && ticks.is_some() {
            fence = ticks;
        } else if indent <= 3 && trimmed.starts_with("$$") && !trimmed[2..].contains("$$") {
            let limit = lines.len().min(i + 1 + MAX_LINES);
            let close = (i + 1..limit).find(|&j| lines[j].contains("$$"));
            if let Some(j) = close {
                let last = lines[j].trim();
                let inner = &lines[i + 1..j];
                let ends_cleanly = last.ends_with("$$") && last.matches("$$").count() == 1;
                let hazard = inner.iter().any(|l| starts_a_block(l.trim()))
                    || (last != "$$" && starts_a_block(last));
                let has_fence = inner.iter().any(|l| fence_run(l.trim()).is_some());
                if ends_cleanly && hazard && !has_fence {
                    out.push_str(&line[..indent]);
                    let body = std::iter::once(&trimmed[2..])
                        .chain(inner.iter().map(|l| l.trim()))
                        .chain(std::iter::once(&last[..last.len() - 2]))
                        .map(|l| strip_tex_comment(l).trim())
                        .filter(|l| !l.is_empty())
                        .collect::<Vec<_>>()
                        .join(" ");
                    out.push_str("$$");
                    out.push_str(&body);
                    out.push_str("$$");
                    if lines[j].ends_with('\n') {
                        out.push('\n');
                    }
                    changed = true;
                    i = j + 1;
                    continue;
                }
                // Copy the block whole, so its closing `$$` isn't read as an opener.
                for l in &lines[i..=j] {
                    out.push_str(l);
                }
                i = j + 1;
                continue;
            }
        }
        out.push_str(line);
        i += 1;
    }
    if changed {
        Cow::Owned(out)
    } else {
        Cow::Borrowed(md)
    }
}

/// The leading run of a code fence (three or more backticks or tildes).
fn fence_run(trimmed: &str) -> Option<(u8, usize)> {
    let c = *trimmed.as_bytes().first()?;
    let n = trimmed.bytes().take_while(|&b| b == c).count();
    ((c == b'`' || c == b'~') && n >= 3).then_some((c, n))
}

/// Would this line interrupt a paragraph (or end it)?
pub(crate) fn starts_a_block(trimmed: &str) -> bool {
    let b = trimmed.as_bytes();
    let Some(&first) = b.first() else { return true };
    match first {
        b'#' | b'>' | b'|' | b'<' => true,
        b'-' | b'+' | b'*' => true,
        b'=' => b.iter().all(|&c| c == b'='),
        b'0'..=b'9' => {
            let n = b.iter().take_while(|c| c.is_ascii_digit()).count();
            matches!(b.get(n), Some(b'.' | b')'))
        }
        _ => false,
    }
}

/// `line` up to its first unescaped `%`.
pub(crate) fn strip_tex_comment(line: &str) -> &str {
    let b = line.as_bytes();
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'\\' => i += 1,
            b'%' => return &line[..i],
            _ => {}
        }
        i += 1;
    }
    line
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{markdown_to_html, sanitize};

    /// `Ok(tex list)` of the formulas a Markdown source yields after sanitizing.
    fn formulas(md: &str) -> Vec<String> {
        let h = sanitize(&markdown_to_html(md));
        h.match_indices("<annotation encoding=\"application/x-tex\">")
            .map(|(i, m)| {
                let rest = &h[i + m.len()..];
                rest[..rest.find("</annotation>").unwrap()].replace("&amp;", "&").replace("&lt;", "<")
            })
            .collect()
    }

    /// Unoptimized converter frames are many times larger than the shipped
    /// ones, so the nesting tests get a roomy stack. The limits themselves were
    /// measured on the release WASM (docs/design/math-support-design.md).
    fn with_stack(f: fn()) {
        std::thread::Builder::new().stack_size(64 << 20).spawn(f).unwrap().join().unwrap();
    }

    /// In SVG a `<style>` holds markup, not raw text, so formulas in it count.
    #[test]
    fn a_formula_inside_an_svg_style_is_checked() {
        let html = "<svg><style><desc><math><mtext><b>x</b></mtext></math></desc></style></svg>";
        for out in [crate::sanitize(html), crate::sanitize_scripted(html)] {
            assert!(!out.contains("<math"), "{out}");
        }
        assert!(!islands_are_closed(html));
        // An HTML `<style>` in `<desc>` is raw text again. What it says about
        // `</svg>` doesn't end the SVG.
        assert!(!islands_are_closed(&html.replace("<svg>", "<svg><desc><style></svg></style></desc>")));
        // Outside SVG raw text stays skipped, and a formula beside it is fine.
        for ok in [
            "<style>/* <math> */</style><math><mi>x</mi></math>",
            "<svg></svg><style>/* <math> */</style>",
            "<svg><style>a{}</style></svg><math><mi>x</mi></math><style>b{}</style>",
        ] {
            assert!(islands_are_closed(ok), "{ok}");
        }
    }

    #[test]
    fn macros_are_accepted() {
        assert!(TexRenderer::new().converter.is_some());
        for (name, _) in MACROS {
            let h = TexRenderer::new().render(&format!("\\{name}{{x}}"), false);
            assert!(h.starts_with("<math>"), "{name}: {h}");
        }
    }

    #[test]
    fn dollars_in_prose_are_not_math() {
        for md in [
            "costs $5 to $10",
            "$5–$10, $5-$10, $5/$10",
            "US$5 and US$6",
            "US$-denominated and A$-denominated",
            "Between $5M and $10M; a $5 bill, $20.",
            "Pay $5 now and $10 later, total $15.",
            "**$5** and **$10**",
            "set $HOME/$PATH and $HOME:$USER_DIR",
            "echo $HOME $PATH",
            "tickers $AAPL and $MSFT",
            "\\$x\\$ is escaped",
            "$ 5 $ and $ x$",
            "code `$x$` and `$$y$$`",
            "```sh\necho $HOME$PATH\n$$\n+ x\n$$\n```",
            "    echo $a$",
            "| a | b |\n|---|---|\n| $5 | $10 |",
            "one $5\n\nparagraph $6",
            "just one $",
            "$$",
            "$$$$",
        ] {
            let with = markdown_to_html(md);
            assert!(!with.contains("<math") && !with.contains(FALLBACK_CLASS), "{md:?} → {with}");
        }
    }

    #[test]
    fn prose_with_dollars_renders_exactly_as_without_math() {
        // The escapes `prepare_dollars` adds must leave no trace.
        let opts = Options::ENABLE_TABLES;
        for md in ["*a* $5–$10 **b $6-$7** c", "[$5/$6](https://e.x) `$7-$8`", "US$-a and A$-b $CC/$DD"] {
            let mut plain = String::new();
            pulldown_cmark::html::push_html(&mut plain, Parser::new_ext(md, opts));
            assert_eq!(markdown_to_html(md), plain);
        }
    }

    #[test]
    fn math_is_recognised() {
        for (md, want) in [
            ("$x$", vec!["x"]),
            ("I have $100, you have $x$ dollars", vec!["x"]),
            ("$5–$10 but $x$", vec!["x"]),
            ("the $n$th, $x$-axis, ($y$), \"$z$\"", vec!["n", "x", "y", "z"]),
            ("$a_1 * b_2 * c$", vec!["a_1 * b_2 * c"]),
            ("$a<b$", vec!["a<b"]),
            ("$$x$$", vec!["x"]),
            ("$$\nx\n$$", vec!["x"]),
            ("**$x$** and [$y$](https://e.x)", vec!["x", "y"]),
            ("## Energy $E=mc^2$", vec!["E=mc^2"]),
            ("| a |\n|---|\n| $\\frac{a}{b}$ |", vec!["\\frac{a}{b}"]),
            // Lines that would otherwise start a list, quote or heading.
            ("$$\nx = a\n+ b\n- c\n> d\n# e % note\n$$\nafter", vec!["x = a + b - c > d # e"]),
            ("- item\n\n  $$\n  x\n  - y\n  $$", vec!["x - y"]),
        ] {
            let got = formulas(md);
            // `#` is a TeX parameter character: that one falls back, text intact.
            if md.contains("# e") {
                let h = markdown_to_html(md);
                assert!(h.contains("x = a + b - c &gt; d # e") && !h.contains("<ul>"), "{h}");
                continue;
            }
            assert_eq!(got, want, "{md:?}");
        }
    }

    #[test]
    fn math_in_image_alt_stays_tex() {
        let h = sanitize(&markdown_to_html("![plot of $x^2$](https://e.x/a.png)"));
        assert!(h.contains("alt=\"plot of $x^2$\""), "{h}");
    }

    #[test]
    fn output_is_native_mathml_that_survives_byte_for_byte() {
        // What the converter emits is inside the allowlist: `modified` must not
        // be raised by math alone.
        for tex in [
            r"\frac{a}{b}", r"\sqrt[3]{x}", r"\sum_{i=1}^{n} x_i", r"\int_0^\infty e^{-x}\,dx",
            r"\begin{pmatrix} a & b \\ c & d \end{pmatrix}", r"\begin{cases} 1 & x>0 \\ 0 \end{cases}",
            r"\begin{aligned} a &= b \\ &= c \end{aligned}", r"\begin{split} a &= b \end{split}",
            r"\begin{alignat}{2} a &= b \end{alignat}", r"\hat{x} \vec{v} \overline{ab} \widetilde{xy}",
            r"\mathbb{R} \mathcal{L} \mathbf{x} \mathrm{d}x", r"\boxed{x} \cancel{x} \xcancel{y}",
            r"\text{if } \textbf{b} \textit{i} \texttt{t} \text{\url{https://e.x}}",
            r"\binom{n}{k} \lim_{x\to0} \underbrace{a+b}_{c}", r"\color{red}{x}", r"\sum_{\substack{i\\j}} x",
            r"{}^{14}_{6}\mathrm{C} \xrightarrow{f} \operatorname{Var}(X)",
        ] {
            let html = TexRenderer::new().render(tex, true);
            assert!(html.starts_with("<math display=\"block\">"), "{tex}: {html}");
            assert_eq!(normal(&sanitize(&html)), normal(&html), "{tex}");
        }
        // Entity spelling is the serializer's business.
        fn normal(s: &str) -> String {
            s.replace("&ApplyFunction;", "\u{2061}").replace('\u{a0}', "&nbsp;").replace("&quot;", "\"")
        }
    }

    #[test]
    fn unsupported_tex_falls_back_to_source_with_a_reason() {
        for (tex, why) in [
            (r"\ce{H2O}", "ce"),
            (r"\frac{a", ""),
            (r"\newcommand{\a}{b} \a", "newcommand"),
            (r"\def\a{b}", "def"),
        ] {
            let h = sanitize(&TexRenderer::new().render(tex, false));
            assert!(h.starts_with("<code class=\"math-unrendered\" title=\"math not typeset: "), "{h}");
            assert!(h.contains(why) && h.contains(&format!(">${tex}$</code>")), "{h}");
        }
        // Hostile TeX is escaped in every slot, reason included.
        let h = TexRenderer::new().render("\\\"><script>alert(1)</script>", false);
        assert!(!h.contains("<script"), "{h}");
        let h = TexRenderer::new().render("x \\text{</annotation></math><img src=x onerror=alert(1)>}", false);
        assert!(!h.contains("<img"), "{h}");
    }

    #[test]
    fn heavy_formula_converts_and_pathological_ones_are_refused() {
        with_stack(heavy);
    }

    fn heavy() {
        // A real 12×12 matrix of fractions with sub/superscripts.
        let row = vec![r"\frac{\partial f_{1}^{2}}{\partial x_{3}}"; 12].join(" & ");
        let rows = vec![row; 6].join(r" \\ ");
        let h = TexRenderer::new().render(&format!(r"\begin{{bmatrix}} {rows} \end{{bmatrix}}"), true);
        assert!(h.starts_with("<math"), "{}", &h[..200]);

        let n = 100_000;
        for tex in [
            "{".repeat(n) + "x" + &"}".repeat(n),
            r"\hat".repeat(n) + " x",
            r"\frac1".repeat(1000),
            r"\sqrt{".repeat(60) + "x" + &"}".repeat(60),
            r"\left(".repeat(1000) + &r"\right)".repeat(1000),
        ] {
            let h = TexRenderer::new().render(&tex, false);
            assert!(h.starts_with("<code class=\"math-unrendered\""), "{}", &h[..80]);
        }
    }

    #[test]
    fn unclosed_delimiters_cannot_buy_exponential_time() {
        // Each of these doubled the converter's work per repetition. They must
        // be refused, or be cheap: this test would hang otherwise.
        for unit in [
            r"\lfloor ", "(", "[", r"\{", "⟨", r"\bigl( ", r"\mathopen(", "{(}", r"\left.(\right.",
            // A closer that is really an argument closes nothing.
            r"(\hat)", "(x^)", r"(\text{)}", r"(\frac{a})", r"(\sqrt[3])", r"(\operatorname*)",
            r"(\middle)", r"(\big)", "(%)\n", r"(\unknown{a}{b})",
            // Nor is one in another cell.
            r"(\begin{matrix})\end{matrix}", r"(\begin{matrix}a&)\end{matrix}",
            r"(\begin{matrix}a\\)\end{matrix}", r"(\begin{array}{c})\end{array}",
            r"\begin{matrix}(&)\end{matrix}", r"\begin{matrix}(\\)\end{matrix}", r"\substack{(\\)}",
            // Commands that bring delimiters of their own.
            r"\pmod\hat", r"\bra\middle ", r"\bra\middle(", r"\pod\bigl(", r"\middle\ket x", r"\bra{\middle}", r"\pmod{\big }", r"\pmod{\frac}\rangle x", "\\bra%\n\\middle(", "\\Bigl%\n]\\middle[",
            r"\bra{\hat}", r"\hat\ket{x}", r"\begin{matrix}\braket{&}\end{matrix}", r"\set{(}",
            r"\mathchoice\mathchoice\mathchoice\begin{aligned}[t]\end{matrix}",
        ] {
            let h = TexRenderer::new().render(&unit.repeat(40), true);
            assert!(h.starts_with("<code"), "{unit}: {}", &h[..80]);
        }
        // Balanced delimiters stay cheap however many there are.
        for tex in [
            "f(x) + ".repeat(200) + "1",
            r"\bigl( \sqrt{x} \bigr) \cdot \lfloor \frac{a}{b} \rfloor + ".repeat(20) + "1",
            r"\braket{\psi_{1}|\hat{H}|\phi} + \bra{x} \ket{y} + \set{x | f(x)} \pmod{n+1} + ".repeat(20) + "1",
            r"(\mathbf{x}^{2} + \hat{y}_{i}) + \{ z \mid [0,1] \} + ".repeat(20) + "1",
        ] {
            assert!(prescan(&tex).is_ok(), "{tex}");
            assert!(TexRenderer::new().render(&tex, true).starts_with("<math"));
        }
    }

    /// The refusals above, timed on formulas short enough to finish either way:
    /// what the scan lets through has to be quick to convert.
    #[test]
    fn accepted_formulas_convert_quickly() {
        for unit in [r"(\begin{matrix})\end{matrix}", r"(\begin{matrix}a&)\end{matrix}", r"(\substack{)}"] {
            for n in [8, 12, 16, 20, 22] {
                let start = std::time::Instant::now();
                TexRenderer::new().render(&unit.repeat(n), true);
                let took = start.elapsed();
                assert!(took.as_secs() < 2, "{unit} x{n} took {took:?}");
            }
        }
    }

    #[test]
    fn matrices_of_bracketed_entries_still_convert() {
        with_stack(bracketed_matrices);
    }

    fn bracketed_matrices() {
        for entry in ["(a+b)", r"\left(\frac{a}{b}\right)", "f(x) [0,1]", r"\hat{x}(t)", r"\lfloor x \rfloor"] {
            for env in ["matrix", "pmatrix", "bmatrix", "aligned"] {
                let rows = vec![vec![entry; 6].join(" & "); 6].join(r" \\ ");
                let tex = format!(r"(A) = 2 \cdot (\begin{{{env}}} {rows} \end{{{env}}}) + (B)");
                let h = TexRenderer::new().render(&tex, true);
                assert!(h.starts_with("<math"), "{tex}: {h}");
            }
        }
        // A bracket left open in a cell or two is ordinary (`cases`, `aligned`).
        let tex = r"\begin{aligned} y &= \bigl( a + b \\ &\quad + c \bigr) \end{aligned}";
        assert!(TexRenderer::new().render(tex, true).starts_with("<math"));
    }

    #[test]
    fn one_formula_cannot_spend_the_document_depth() {
        with_stack(depth_budget);
    }

    fn depth_budget() {
        let tex = r"\sqrt{".repeat(49) + "x" + &"}".repeat(49);
        let h = TexRenderer::new().render(&tex, false);
        let mut depth = 0i32;
        let mut max = 0;
        for t in h.split('<').skip(1) {
            depth += if t.starts_with('/') { -1 } else { 1 };
            max = max.max(depth);
        }
        assert!(max <= MAX_FORMULA_DEPTH as i32 + 4, "{max}");
    }

    #[test]
    fn document_output_is_bounded() {
        let md = "$x$ ".repeat(100_000);
        let h = markdown_to_html(&md);
        assert_eq!(h.matches("too much math").count(), 1);
        assert!(h.len() < MAX_DOCUMENT_OUTPUT + md.len() + 1024, "{}", h.len());
        // The fallback spends the same budget.
        let md = "$\\ce{x}$ ".repeat(100_000);
        assert!(markdown_to_html(&md).len() < MAX_DOCUMENT_OUTPUT + md.len() + 1024);
    }

    #[test]
    fn dollar_settling_is_bounded() {
        // Adversarial pairings: must finish, and either way stay well formed.
        for unit in ["$5", "$a$1", "$A/$b", "$$1$", "{$1}", "$x$ $5-", "\\$a$1"] {
            let h = markdown_to_html(&unit.repeat(5_000));
            assert!(!sanitize(&h).contains("<script"));
        }
    }

    #[test]
    fn closed_island_check() {
        for ok in [
            "", "<p>x</p>", "<math><mi>x</mi></math>", "a &lt;math <b>x</b>",
            "<style>a>b{content:'<math><b>'}</style><math><mi>x</mi></math>",
            "<math><mspace width=\"1em\"></mspace><mtext>a &lt;b&gt;</mtext></math>",
        ] {
            assert!(islands_are_closed(ok), "{ok}");
        }
        let long_style = format!("<style title=\"{}\">x</style><math><mi><b>x</b></mi></math>", "a".repeat(20_000));
        for bad in [
            "<math><mtext><b>x</b></mtext></math>",
            "<math><style>x</style></math>",
            "<math><mi><mglyph></mglyph></mi></math>",
            "<math><mi><mrow></mrow></mi></math>",
            "<math><math></math></math>",
            "<math><annotation-xml></annotation-xml></math>",
            "<math><svg></svg></math>",
            "<math><mi>x</math>",
            "<math>",
            "<style>x",
            long_style.as_str(),
        ] {
            assert!(!islands_are_closed(bad), "{bad}");
        }
    }
}
