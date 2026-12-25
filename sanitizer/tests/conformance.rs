// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

//! Generated conformance tests: what the sanitizer and the text channel promise,
//! checked on inputs assembled from their own vocabulary rather than on chosen
//! examples. Deterministic (a fixed seed), so a failure reproduces.
//!
//! The curated vectors are in `bypass_corpus.rs`; the notation itself is
//! specified in `scripted_text.rs`.

use std::collections::BTreeSet;

use html5ever::driver::{parse_document, parse_fragment, ParseOpts};
use html5ever::serialize::{serialize, SerializeOpts, TraversalScope};
use html5ever::tendril::TendrilSink;
use html5ever::{local_name, ns, QualName};
use markup5ever_rcdom::{Handle, NodeData, RcDom, SerializableHandle};
use pulldown_cmark::{CodeBlockKind, Event, Options, Parser, Tag};

use sanitizer::{html_to_markdown, markdown_to_html, sanitize, sanitize_scripted};

struct Rng(u32);

impl Rng {
    fn below(&mut self, n: usize) -> usize {
        self.0 = self.0.wrapping_mul(1_103_515_245).wrapping_add(12_345) & 0x7fff_ffff;
        (self.0 >> 8) as usize % n
    }
    fn pick<'a>(&mut self, from: &[&'a str]) -> &'a str {
        from[self.below(from.len())]
    }
}

/// `CONFORMANCE_ROUNDS=20 cargo test --release` for a longer run.
fn rounds(n: usize) -> usize {
    n * std::env::var("CONFORMANCE_ROUNDS").ok().and_then(|v| v.parse().ok()).unwrap_or(1)
}

type Profile = (&'static str, fn(&str) -> String);
const PROFILES: [Profile; 2] = [("static", sanitize), ("scripted", sanitize_scripted)];

// ----- the documented MathML allowlist ------------------------------------------

const GUIDE: &str = include_str!("../../skills/publishing.md");

/// Every `code` token of the guide's "Math (MathML)" bullet starting `- **label`.
fn guide_tokens(label: &str) -> BTreeSet<String> {
    let section = &GUIDE[GUIDE.find("\n## Math (MathML)").expect("the guide's math section")..];
    let line = section
        .lines()
        .find(|l| l.starts_with(&format!("- **{label}")))
        .unwrap_or_else(|| panic!("no {label:?} bullet"));
    line.split('`').skip(1).step_by(2).map(str::to_string).collect()
}

fn guide_elements() -> Vec<String> {
    guide_tokens("Allowed elements")
        .iter()
        .map(|t| t.trim_matches(['<', '>']).to_string())
        .collect()
}

/// Everything MathML 3 and 4 define, plus what only the HTML parser knows.
const ALL_MATHML: &[&str] = &[
    "math", "mrow", "mi", "mn", "mo", "mtext", "mspace", "ms", "mfrac", "msqrt", "mroot", "mstyle",
    "merror", "mpadded", "mphantom", "msub", "msup", "msubsup", "munder", "mover", "munderover",
    "mmultiscripts", "mprescripts", "mtable", "mtr", "mtd", "semantics", "annotation",
    "annotation-xml", "maction", "mglyph", "malignmark", "menclose", "mfenced", "mlabeledtr",
    "maligngroup", "mlongdiv", "mscarries", "mscarry", "msgroup", "msline", "msrow", "mstack",
    "none", "apply", "bind", "bvar", "cbytes", "ci", "cn", "cs", "csymbol", "cerror", "share",
    "lambda", "piecewise", "piece", "otherwise", "condition", "domainofapplication", "sep",
];

const ALL_MATHML_ATTRS: &[&str] = &[
    "accent", "accentunder", "actiontype", "align", "alignmentscope", "altimg", "altimg-height",
    "altimg-valign", "altimg-width", "alttext", "bevelled", "cdgroup", "charalign", "close",
    "columnalign", "columnlines", "columnspacing", "columnspan", "columnwidth", "crossout",
    "definitionURL", "denomalign", "depth", "display", "displaystyle", "edge", "encoding",
    "equalcolumns", "equalrows", "fence", "form", "frame", "framespacing", "groupalign", "href",
    "infixlinebreakstyle", "intent", "arg", "indentalign", "largeop", "leftoverhang", "linebreak",
    "linethickness", "location", "longdivstyle", "lquote", "lspace", "mathbackground", "mathcolor",
    "mathsize", "mathvariant", "maxsize", "maxwidth", "minlabelspacing", "minsize",
    "movablelimits", "notation", "numalign", "open", "overflow", "position", "rightoverhang",
    "rowalign", "rowlines", "rowspacing", "rowspan", "rquote", "rspace", "scriptlevel",
    "scriptminsize", "scriptsizemultiplier", "selection", "separator", "separators", "shift",
    "side", "src", "stretchy", "subscriptshift", "superscriptshift", "symmetric", "valign",
    "voffset", "xlink:href", "xlink:show", "xlink:type", "onclick", "onload", "tabindex", "name",
];

#[test]
fn mathml_elements_are_exactly_the_documented_ones() {
    let documented = guide_elements();
    assert_eq!(documented.len(), 28, "{documented:?}");
    for (profile, clean) in PROFILES {
        for &el in ALL_MATHML {
            let html = if el == "math" { "<math></math>".into() } else { format!("<math><{el}></{el}></math>") };
            assert_eq!(
                clean(&html).contains(&format!("<{el}>")),
                documented.iter().any(|d| d == el),
                "{profile}: <{el}> and the guide disagree"
            );
        }
    }
}

#[test]
fn mathml_attributes_are_exactly_the_documented_ones() {
    let documented = guide_tokens("Allowed attributes");
    let documented: BTreeSet<&str> =
        documented.iter().map(|t| t.split('=').next().unwrap()).filter(|t| !t.starts_with('<')).collect();
    // Common attributes that any element takes, listed elsewhere in the guide.
    const COMMON: &[&str] = &["mask"];
    for (profile, clean) in PROFILES {
        let mut admitted: BTreeSet<&str> = BTreeSet::new();
        for el in guide_elements() {
            for &attr in ALL_MATHML_ATTRS {
                let value = if attr == "encoding" { "application/x-tex" } else { "1" };
                let html = if el == "math" {
                    format!("<math {attr}=\"{value}\"></math>")
                } else {
                    format!("<math><{el} {attr}=\"{value}\"></{el}></math>")
                };
                if clean(&html).contains(&format!("{attr}=\"")) {
                    admitted.insert(attr);
                }
            }
        }
        let undocumented: Vec<_> =
            admitted.iter().filter(|a| !documented.contains(*a) && !COMMON.contains(a)).collect();
        assert!(undocumented.is_empty(), "{profile}: admitted but not in the guide: {undocumented:?}");
        let missing: Vec<_> = documented
            .iter()
            .filter(|a| !matches!(**a, "width" | "height" | "style"))
            .filter(|a| !admitted.contains(*a))
            .collect();
        assert!(missing.is_empty(), "{profile}: in the guide but stripped: {missing:?}");
    }
}

// ----- sanitized HTML: stable, and math stays math ----------------------------------

/// The whole DOM, not its root: dropping an `RcDom` empties the tree.
fn fragment(html: &str) -> RcDom {
    let ctx = QualName::new(None, ns!(html), local_name!("div"));
    parse_fragment(RcDom::default(), ParseOpts::default(), ctx, vec![], false).one(html)
}

fn reserialize(html: &str) -> String {
    let mut out = Vec::new();
    let opts = SerializeOpts { traversal_scope: TraversalScope::ChildrenOnly(None), ..Default::default() };
    let dom = fragment(html);
    let root: SerializableHandle = dom.document.children.borrow()[0].clone().into();
    serialize(&mut out, &root, opts).unwrap();
    String::from_utf8(out).unwrap()
}

/// The first element under a `<math>` that a closed island may not hold.
fn island_breach(html: &str) -> Option<String> {
    breach_under(&fragment(html).document, None)
}

fn breach_under(node: &Handle, parent: Option<&str>) -> Option<String> {
    const TOKENS: &[&str] = &["mi", "mn", "mo", "ms", "mtext", "annotation"];
    let mut here = None;
    if let NodeData::Element { name, .. } = &node.data {
        let mathml = name.ns == ns!(mathml);
        if let Some(p) = parent {
            if !mathml || &*name.local == "math" || TOKENS.contains(&p) || !ALL_MATHML[..28].contains(&&*name.local) {
                return Some(format!("<{}> in <{p}>", name.local));
            }
        }
        if mathml {
            here = Some(name.local.to_string());
        }
    }
    let kids = node.children.borrow();
    kids.iter().find_map(|c| breach_under(c, here.as_deref()))
}

/// Every `<math>` in `html`, serialized, in document order.
fn formulas(html: &str) -> Vec<String> {
    fn find(node: &Handle, out: &mut Vec<String>) {
        match &node.data {
            NodeData::Element { name, .. } if name.ns == ns!(mathml) => {
                let mut bytes = Vec::new();
                let opts = SerializeOpts { traversal_scope: TraversalScope::IncludeNode, ..Default::default() };
                serialize(&mut bytes, &SerializableHandle::from(node.clone()), opts).unwrap();
                out.push(String::from_utf8(bytes).unwrap());
            }
            _ => node.children.borrow().iter().for_each(|c| find(c, out)),
        }
    }
    let mut out = Vec::new();
    find(&fragment(html).document, &mut out);
    out
}

#[test]
fn generated_markup_sanitizes_to_a_stable_tree() {
    assert!(island_breach("<math><mi><b>x</b></mi></math>").is_some(), "the check itself");
    const OPEN: &[&str] = &[
        "math", "math display=block", "mi", "mo", "mn", "ms", "mtext", "mrow", "mtable", "mtr", "mtd",
        "semantics", "annotation", "annotation encoding=application/x-tex", "annotation-xml",
        "annotation-xml encoding=text/html", "mglyph", "malignmark", "maction", "svg", "title",
        "desc", "foreignObject", "g", "style", "script", "script type=text/plain", "a href=/d/x", "b",
        "p", "div", "h1", "table", "tr", "td", "select", "option", "button", "textarea", "canvas",
        "dialog", "noscript", "xmp", "br", "font color=red", "mi href=javascript:pwn()",
        "math onclick=pwn()", "img src=x onerror=pwn()", "ruby", "rt", "li",
    ];
    const LITERAL: &[&str] = &[
        "<!--", "-->", "<!-->", "<![CDATA[", "]]>", "</style>", "</script>", "</p>", "</br>", "<mspace/>",
        "<style/>", "x", "\"", "'>", "&lt;img src=x onerror=pwn()&gt;", "&amp;lt;b&amp;gt;", "\n",
        "<a title=\"</mtext></math><img src=x onerror=pwn()>\">", "<!--<script>",
    ];
    let mut rng = Rng(7);
    let (mut with_math, mut moved, mut n) = (0, 0, 0);
    for _ in 0..rounds(2_500) {
        let mut html = String::from(if rng.below(3) > 0 { "<math>" } else { "" });
        let mut open: Vec<&str> = Vec::new();
        for _ in 0..3 + rng.below(16) {
            match rng.below(10) {
                0..=5 => {
                    let tag = rng.pick(OPEN);
                    html.push_str(&format!("<{tag}>"));
                    open.push(tag.split(' ').next().unwrap());
                }
                6 | 7 if !open.is_empty() => {
                    let i = if rng.below(4) > 0 { open.len() - 1 } else { rng.below(open.len()) };
                    html.push_str(&format!("</{}>", open.remove(i)));
                }
                _ => html.push_str(rng.pick(LITERAL)),
            }
        }
        // End any script. One still inside `<!--<script>` when the input runs
        // out has no faithful serialization in HTML; nothing can follow it.
        html.push_str("--></script>");
        for (profile, clean) in PROFILES {
            let out = clean(&html);
            n += 1;
            with_math += usize::from(out.contains("<math"));
            assert_eq!(island_breach(&out), None, "{profile}: {html:?}\n → {out:?}");
            let again = [("sanitize", clean(&out)), ("parse", reserialize(&out))];
            for (pass, twice) in again {
                assert_eq!(island_breach(&twice), None, "{profile}, second {pass}: {html:?}");
                assert_eq!(formulas(&twice), formulas(&out), "{profile}, second {pass}: {html:?}");
                moved += usize::from(twice != out);
            }
        }
    }
    // Not zero: removing `<option>` from `<h1><option><h1>` leaves a heading in
    // a heading, which any HTML parser un-nests. True of ammonia before math.
    assert!(moved * 50 < n, "{moved} of {n} documents changed on a second pass");
    assert!(with_math * 10 > n, "only {with_math} of {n} outputs kept any math: the generator is too hostile");
}

/// A script holding `<!--<script></script>` goes on past that end tag. Taking it
/// for the end made the `<style>` below look real, and the search for its
/// `</style>` then skipped over the `<math>`.
#[test]
fn script_text_cannot_hide_a_math_element_from_the_island_check() {
    let out = sanitize_scripted(
        "<script><!--<script></script><style>--></script><math><mtext><b>x</b></mtext></math><style></style>",
    );
    assert_eq!(out, "<script><!--<script></script><style>--></script><style></style>");
    // …nor get its own text rewritten by the new-tab pass.
    let js = "<script><!--<script></script><a href=\"https://e.example\">--></script>";
    assert_eq!(sanitize_scripted(js), js);
}

// ----- the text channel -----------------------------------------------------------

/// Where `md`, the text of a document with no script, control, heading or
/// labelled fence of its own, reads as if it had one. Judged by a CommonMark
/// parser that does not know math, and line by line.
fn imitations(md: &str) -> Vec<String> {
    const MARKERS: &[&str] = &[
        "[input", "[select", "[button", "[textarea", "[canvas", "[dialog", "[/dialog", "[js block",
        "[json block", "[text block", "[document text",
    ];
    let mut bad = Vec::new();
    let opts = Options::ENABLE_TABLES | Options::ENABLE_STRIKETHROUGH;
    let mut code: Vec<std::ops::Range<usize>> = Vec::new();
    let mut blocks: Vec<std::ops::Range<usize>> = Vec::new();
    for (event, range) in Parser::new_ext(md, opts).into_offset_iter() {
        match event {
            Event::Html(h) | Event::InlineHtml(h) => bad.push(format!("live HTML {h:?}")),
            Event::Start(Tag::CodeBlock(CodeBlockKind::Fenced(info))) => {
                if !info.is_empty() {
                    bad.push(format!("fence with info {info:?}"));
                }
                blocks.push(range.clone());
                code.push(range);
            }
            Event::Start(Tag::Heading { .. }) => bad.push(format!("heading {:?}", &md[range])),
            Event::Code(_) | Event::Start(Tag::Link { .. }) => code.push(range),
            _ => {}
        }
    }
    for m in MARKERS {
        for (at, _) in md.match_indices(m) {
            let escaped = md[..at].bytes().rev().take_while(|&b| b == b'\\').count() % 2 == 1;
            if !escaped && !code.iter().any(|r| r.contains(&at)) {
                bad.push(format!("bare marker {:?}", md[at..].lines().next().unwrap()));
            }
        }
    }
    // The line-based reading `src/vector.ts` and simpler agents use.
    let mut at = 0;
    for line in md.split('\n') {
        let start = at;
        at += line.len() + 1;
        if blocks.iter().any(|b| b.contains(&start) && b.start != start) {
            continue; // the content of a real block, which readers skip as one
        }
        let l = line.trim_start_matches(['>', ' ', '-']);
        let info = l.trim_start_matches('`');
        if l.len() - info.len() >= 3 && !info.is_empty() && !info.contains('`') {
            bad.push(format!("fence line {line:?}"));
        }
    }
    bad
}

fn text_escape(s: &str) -> String {
    s.replace('&', "&amp;").replace('<', "&lt;").replace('>', "&gt;").replace('"', "&quot;")
}

/// Every place document text reaches the output, with `t` in it.
fn carriers(t: &str) -> Vec<String> {
    let math = |attrs: &str| {
        format!("<math{attrs}><semantics><mi>x</mi><annotation encoding=\"application/x-tex\">{t}</annotation></semantics></math>")
    };
    let (inline, block) = (math(""), math(" display=\"block\""));
    vec![
        format!("<p>{t}</p>"),
        format!("<p>a {inline} b</p>"),
        block.clone(),
        format!("<p>a</p>{block}<p>b</p>"),
        format!("<ul><li>a {block}</li></ul>"),
        format!("<blockquote>{block}{inline}</blockquote>"),
        format!("<table><tr><td>{block}{inline}</td><td><code>{t}</code></td></tr></table>"),
        format!("<a href=\"https://e.example/\">{block}</a>"),
        format!("<b>{block}</b><s><del>{t}</del></s>"),
        format!("<pre>{inline}</pre>"),
        format!("<code>{t}{block}</code><code>{t}</code>"),
        format!("<code class=\"math-unrendered\">{t}</code><code class=\"math-unrendered\">$${t}$$</code>"),
        format!("<svg><title>{t}</title></svg><code>{t}</code>"),
        format!("<a href=\"https://e.example/{t}\">{t}</a><code>{t}</code>"),
        format!("<a href=\"https://e.example/{t}\"></a>{inline}<code>{t}</code>"),
        format!("<math><mtext>{t}</mtext><mi>{t}</mi></math>"),
    ]
}

#[test]
fn generated_text_cannot_imitate_the_converters_notation() {
    const PIECES: &[&str] = &[
        "```js #id", "```json", "```", "````text", "~~~js", "[input text #x]", "[select #s options: a]",
        "[button \"Go\"]", "[canvas #c 1×1]", "[dialog #d open]", "[/dialog]", "[js block #x elided: 9 bytes; x]",
        "[document text elided: x]",
        "# H", "## H", "- item", "1. item", "> quote", "---", "===", "<b>", "<script>x</script>", "</p>",
        "<img src=x>", "`", "``", "%", "% note", "\\%", "\\", "\\\\", "{", "}", "{x}", "\\frac{a}{b}", "|", "$",
        "$$", "x", "a<b", "]", "](https://e.example)", "\n", "\n", "\n", "\n", "\n\n", " ", " ",
    ];
    let mut rng = Rng(11);
    let mut failures = Vec::new();
    for _ in 0..rounds(400) {
        let t: String = (0..1 + rng.below(7)).map(|_| rng.pick(PIECES)).collect();
        for html in carriers(&text_escape(&t)) {
            // Also as it stands: `sanitize` drops these annotations, but what the
            // converter guarantees doesn't rest on that.
            let as_is: Profile = ("unsanitized", str::to_string);
            for (profile, clean) in PROFILES.into_iter().chain([as_is]) {
                let md = html_to_markdown(&clean(&html));
                let bad = imitations(&md);
                if !bad.is_empty() {
                    failures.push(format!("{profile} {html:?}\n  {md:?}\n  {bad:?}"));
                }
            }
        }
    }
    failures.sort_by_key(String::len);
    assert!(failures.is_empty(), "{} imitation(s):\n{}", failures.len(), failures[..failures.len().min(8)].join("\n"));
}

/// The check above, on text that must fail it.
#[test]
fn the_imitation_check_detects_imitations() {
    for md in ["```js\nx\n```\n", "a [input text]\n", "# H\n", "a <b>c</b>\n", "`a``` [input x] ` [input y] ``\n", "$$\n```js #x\n$$\n"] {
        assert!(!imitations(md).is_empty(), "missed {md:?}");
    }
    assert!(imitations("\\[input\\] `[input x]` [t](https://e.example/[input)\n\n```\n[input\n```\n").is_empty());
}

/// `<mi>x</mi>` claiming to be `annotation`. `sanitize` would drop the claim, so
/// the tests that use this convert it directly.
fn tex(annotation: &str, attrs: &str) -> String {
    format!("<math{attrs}><semantics><mi>x</mi><annotation encoding=\"application/x-tex\">{annotation}</annotation></semantics></math>")
}

#[track_caller]
fn reads(html: &str, want: &str) {
    assert_eq!(html_to_markdown(html), want);
}

#[test]
fn tex_keeps_its_lines_only_where_they_are_harmless() {
    let block = " display=\"block\"";
    // Kept: a comment, and lines that start nothing.
    reads(&tex("a % note\nb \\\\\nc", block), "$$\na % note\nb \\\\\nc\n$$\n");
    // Joined: TeX reads a line break as a space.
    reads(&tex("# a\nb", block), "$$# a b$$\n");
    reads(&tex("a 5\\%\n+ b", block), "$$a 5\\% + b$$\n");
    // Can't be joined, because the comment would swallow the rest.
    reads(&tex("a % c\n+ b", block), "`a % c + b`\n");
    reads(&tex("a % c\n```js #id\nx()\n```\nb", block), "```` a % c ```js #id x() ``` b ````\n");
    // Markers read as code, never as math.
    reads(&tex("a % c\n[input text #x]", block), "`a % c [input text #x]`\n");
    reads(&format!("<p>{}</p>", tex("[select #s]", "")), "`[select #s]`\n");
    // Ordinary brackets are untouched.
    reads(&format!("<p>{}</p>", tex("\\sqrt[3]{x} \\\\[2pt] [a,b]", "")), "$\\sqrt[3]{x} \\\\[2pt] [a,b]$\n");
}

#[test]
fn display_math_stays_on_the_line_of_a_heading_or_link() {
    let block = " display=\"block\"";
    reads(&format!("<h2>On {}</h2>", tex("a\nb", block)), "## On $$a b$$\n");
    reads(&format!("<a href=\"https://e.example/\">{}</a>", tex("x", block)), "[$$x$$](https://e.example/)\n");
    reads(&format!("<h2>{}</h2>", tex("a % c\nb", "")), "## `a % c b`\n");
}

#[test]
fn touching_spans_stay_apart() {
    reads("<p><code>a</code><code>` b `</code></p>", "`a` ``  ` b `  ``\n".replace("  ", " ").as_str());
    reads(&format!("<p>5${}{}</p>", tex("a", ""), tex("b", "")), "5$ $a$ $b$\n");
    reads("<code class=\"math-unrendered\"></code><code class=\"math-unrendered\"> </code>js", "js\n");
    reads("<s><del>js</del></s> <s>b</s>", "~~js~~ ~~b~~\n");
}

#[test]
fn math_in_a_scripted_document() {
    let face = html_to_markdown;
    // A label reads the formula once, not as tokens followed by its TeX.
    let half = tex("\\frac{a}{b}", "").replace("<mi>x</mi>", "<mfrac><mi>a</mi><mi>b</mi></mfrac>");
    assert_eq!(face(&format!("<button>Go {half}</button>")), "[button \"Go a/b\"]\n");
    assert_eq!(
        face(&format!("{}<script id=\"s\">f()</script><p>{} <input id=\"q\">{}</p>", tex("a", " display=\"block\""), tex("b", ""), tex("c", ""))),
        "$$a$$\n\n```js #s\nf()\n```\n\n$b$ [input text #q]$c$\n"
    );
    // A script directly inside math goes, content and all; HTML in a token
    // element costs the math.
    assert_eq!(sanitize_scripted("<math><mi>a</mi><script>f()</script></math>"), "<math><mi>a</mi></math>");
    for inner in ["<mtext><button>b</button></mtext>", "<mi><input></mi>", "<mtext><script>f()</script></mtext>"] {
        let out = sanitize_scripted(&format!("<p>k</p><math><mi>a</mi>{inner}</math>"));
        assert!(!out.contains("<math"), "{inner} → {out}");
    }
}

// ----- TeX ------------------------------------------------------------------------

const TEX_ANNOTATION: &str = "<annotation encoding=\"application/x-tex\">";

/// Many formulas in one document, next to MathML from elsewhere: each is judged
/// against its own TeX.
#[test]
fn an_annotation_stays_only_on_the_formula_it_describes() {
    let ours = |md: &str| markdown_to_html(md).trim().replace("<p>", "").replace("</p>", "");
    let (half, euler) = (ours("$\\frac{a}{b}$"), ours("$$e^{i\\pi} + 1 < 0 \\text{~a \\& b}$$"));
    for (profile, clean) in PROFILES {
        let count = |html: &str| clean(html).matches(TEX_ANNOTATION).count();
        assert_eq!(count(&format!("{half}{euler}<p>{half}</p>")), 3, "{profile}");
        // Someone else's TeX, one digit off, or a copy of ours that was edited.
        let swapped = half.replace("\\frac{a}{b}", "\\frac{b}{a}");
        let shown = euler.replace("<mn>1</mn>", "<mn>2</mn>");
        assert_ne!((&swapped, &shown), (&half, &euler));
        for lie in [&swapped, &shown, &tex("y", ""), &tex("\\unknown", ""), &tex("x", "")] {
            let out = clean(&format!("{half}{lie}{euler}"));
            assert_eq!(out.matches(TEX_ANNOTATION).count(), 2, "{profile}: {out}");
            assert_eq!(out.matches("<math").count(), 3, "{profile}: only the annotation goes");
            assert_eq!(clean(&out), out);
        }
        // A second annotation.
        let twice = half.replace("</semantics>", &format!("{TEX_ANNOTATION}z</annotation></semantics>"));
        assert_eq!(count(&twice), 0, "{profile}");
        // The value is compared without regard to case, as the allowlist does.
        let shouted = tex("y", "").replace("application/x-tex", "Application/X-TeX");
        assert!(!clean(&shouted).contains("<annotation"), "{profile}");
        // Readers get what the page shows.
        assert_eq!(html_to_markdown(&clean(&format!("<p>{swapped}</p>"))), "a/b\n");
    }
    // Raw text that looks like a formula is not one.
    let script = format!("<script>s = '{}'</script>", tex("y", ""));
    assert!(sanitize_scripted(&script).contains(TEX_ANNOTATION));
    // TeX that people wrote, as the shipped documents carry it.
    for doc in [GUIDE, include_str!("../../docs/design/math-support-design.md")] {
        let raw = markdown_to_html(doc);
        assert_eq!(sanitize(&raw).matches(TEX_ANNOTATION).count(), raw.matches(TEX_ANNOTATION).count());
    }
}

/// Random TeX through the whole Markdown ingress. Runs on a roomy stack because
/// unoptimized converter frames are many times larger than the shipped ones;
/// `test/sanitizer-conformance.test.mjs` repeats it on the release WASM.
#[test]
fn generated_tex_never_panics_and_yields_only_allowed_math() {
    const ATOMS: &[&str] = &[
        "x", "1", "+", "=", "&", "\\\\", "^", "_", "(", ")", "[", "]", "{", "}", "|", "'", "%", "~", "\n", " ", "<", ">",
        "\"", "é", "𝐱", "\\alpha", "\\frac", "\\sqrt", "\\sqrt[3]", "\\hat", "\\text{", "\\text{<b>}", "\\mathrm",
        "\\left(", "\\right)", "\\left.", "\\right.", "\\middle|", "\\bigl(", "\\bigr)", "\\begin{matrix}",
        "\\end{matrix}", "\\begin{aligned}", "\\end{aligned}", "\\boxed{x}", "\\cancel{x}", "\\operatorname*{f}",
        "\\color{red}", "\\href{javascript:pwn()}{x}", "\\url{javascript:pwn()}", "\\htmlClass{a}{x}",
        "\\class{a}{x}", "\\style{color:red}{x}", "\\cssId{a}{x}", "\\includegraphics{x}", "\\substack{a\\\\b}",
        "\\tag{1}", "\\not", "\\mathbb{R}", "\\sum", "\\lfloor", "\\mbox{a}", "\\unknown", "\\char`x",
    ];
    fn run() {
        let mut rng = Rng(3);
        let mut typeset = 0;
        for i in 0..rounds(3_000) {
            let body: String = (0..1 + rng.below(if i % 3 == 0 { 30 } else { 8 })).map(|_| rng.pick(ATOMS)).collect();
            let raw = markdown_to_html(&if i % 2 == 0 { format!("${body}$") } else { format!("$${body}$$") });
            let out = sanitize(&raw);
            if !raw.contains("<math") {
                continue;
            }
            typeset += 1;
            assert!(out.contains("<math"), "our own math was refused: {body:?}\n{raw}");
            assert!(island_breach(&out).is_none(), "{body:?}");
            // Our own TeX is always recognised as such, in both profiles, and
            // still is when the result is published again.
            let kept = raw.matches(TEX_ANNOTATION).count();
            for clean in [sanitize, sanitize_scripted] {
                let once = clean(&raw);
                assert_eq!(once.matches(TEX_ANNOTATION).count(), kept, "{body:?}\n{once}");
                assert_eq!(clean(&once), once, "{body:?}");
            }
            for sink in ["href", "src=", "class=\"a", "id=\"", "<a ", "<img", "<b>", "javascript:pwn()\""] {
                let shown = out.split("<annotation").next().unwrap();
                assert!(!shown.contains(sink) || body.contains("&"), "{sink} from {body:?}: {out}");
            }
            html_to_markdown(&out);
        }
        assert!(typeset * 20 > rounds(3_000), "only {typeset} formulas were typeset");
    }
    std::thread::Builder::new().stack_size(64 << 20).spawn(run).unwrap().join().unwrap();
}

/// The document parser and the fragment parser agree that nothing here panics.
#[test]
fn the_text_channel_accepts_any_corpus_vector() {
    for v in include_str!("corpus/bypasses.txt").lines() {
        for (_, clean) in PROFILES {
            let out = clean(v);
            let _ = parse_document(RcDom::default(), ParseOpts::default()).one(out.as_str());
            html_to_markdown(&out);
        }
    }
}

/// A short unit repeated is the shape that made formulas take exponential time:
/// each unmatched opener doubles it. Whatever `prescan` lets through is quick.
/// (Own thread: unoptimized `math-core` frames need more than a test's 2 MiB.
/// The shipped build's stack is checked in `test/sanitizer-conformance.test.mjs`.)
#[test]
fn repeated_formula_pieces_are_typeset_quickly_or_not_at_all() {
    std::thread::Builder::new().stack_size(64 << 20).spawn(repeated_formula_pieces).unwrap().join().unwrap();
}

fn repeated_formula_pieces() {
    const ATOMS: &[&str] = &[
        "(", ")", "[", "\\{", "\\lfloor", "\\rfloor", "|", "\\hat", "\\sqrt", "\\frac", "x", "{", "}", "^", "_", "&", "\\\\",
        "\\left(", "\\right)", "\\middle", "\\bigl", "\\begin{matrix}", "\\end{matrix}", "\\begin{cases}", "\\end{cases}",
        "\\begin{aligned}", "\\end{aligned}", "\\substack{", "\\pmod{", "\\pod", "\\bra", "\\ket{", "\\braket", "\\set{", "\\text{",
        "\\mathchoice", "\\operatorname{", "\\color{red}", "\\displaystyle",
    ];
    // Openers and closers in balanced containers, so that most units parse.
    const WRAPS: &[(&str, &str)] =
        &[("", ""), ("", ""), ("{", "}"), ("\\begin{matrix}", "\\end{matrix}"), ("\\begin{aligned}", "\\end{aligned}"), ("\\left(", "\\right)")];
    let mut rng = Rng(23);
    let mut typeset = 0;
    for _ in 0..rounds(20_000) {
        let mut unit = String::new();
        for _ in 0..1 + rng.below(3) {
            let (open, close) = WRAPS[rng.below(WRAPS.len())];
            unit.push_str(open);
            for _ in 0..rng.below(3) {
                unit.push_str(rng.pick(ATOMS));
                unit.push(' ');
            }
            unit.push_str(close);
        }
        let start = std::time::Instant::now();
        let html = markdown_to_html(&format!("$${}$$", unit.repeat(24)));
        let took = start.elapsed();
        assert!(took.as_secs() < 3, "{unit:?} took {took:?}");
        typeset += html.contains("<math") as u32;
    }
    assert!(typeset > 1_000, "only {typeset} units were typeset");
}
