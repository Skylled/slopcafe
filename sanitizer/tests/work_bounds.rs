// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

//! The text channel's cost per input byte. `GET /d/<id>.md` converts a whole
//! stored document for anyone who asks, so neither its time nor its output may
//! outgrow the document. The time limits are generous (this also runs
//! unoptimized): they tell linear from quadratic, not fast from slow.

use std::time::{Duration, Instant};

use sanitizer::{html_to_markdown, markdown_to_html, max_dom_depth, sanitize, sanitize_scripted};

const NOTICE: &str = "[document text elided: ";

/// Convert already sanitized `html`; panic if that took too long or too much.
/// `sanitize` first where the input isn't in the serializer's own spelling.
#[track_caller]
fn bounded(html: &str) -> String {
    let start = Instant::now();
    let md = html_to_markdown(html);
    let took = start.elapsed();
    assert!(took < Duration::from_secs(4), "{} bytes took {took:?}", html.len());
    assert!(md.len() <= 2 * html.len() + 64 * 1024 + 256, "{} bytes became {}", html.len(), md.len());
    md
}

/// The recursive converter's unoptimized frames need more than a test thread's
/// 2 MiB at the write path's depth limit; the shipped build is checked in
/// `test/sanitizer-conformance.test.mjs`.
fn with_stack(f: fn()) {
    std::thread::Builder::new().stack_size(64 << 20).spawn(f).unwrap().join().unwrap();
}

fn nest(open: &str, times: usize, inner: &str) -> String {
    let name = open.split(' ').next().unwrap();
    format!("{}{inner}{}", format!("<{open}>").repeat(times), format!("</{name}>").repeat(times))
}

#[test]
fn a_formula_full_of_brackets_is_scanned_once() {
    for unit in ["[", "[ ", "[js ", "[js  \n "] {
        let tex = unit.repeat(100_000 / unit.len());
        let md = bounded(&format!(
            "<math><semantics><mi>x</mi><annotation encoding=\"application/x-tex\">{tex}</annotation></semantics></math>"
        ));
        assert!(!md.contains(NOTICE) && md.starts_with('$'), "{}", &md[..40]);
    }
}

#[test]
fn a_wide_row_does_not_widen_the_others() {
    let wide = format!("<tr>{}</tr>", "<td>a</td>".repeat(3_000));
    let rows = "<tr><td>b</td></tr>".repeat(3_000);
    let md = bounded(&sanitize(&format!("<table>{wide}{rows}</table>")));
    assert!(!md.contains(NOTICE));
    assert_eq!(md.lines().filter(|l| *l == "| b |").count(), 3_000);
    // A narrow header still declares every column, which GFM requires.
    let md = html_to_markdown("<table><tr><td>h</td></tr><tr><td>1</td><td>2</td><td>3</td></tr><tr><td>4</td></tr></table>");
    assert_eq!(md, "| h |  |  |\n| --- | --- | --- |\n| 1 | 2 | 3 |\n| 4 |\n");
    let back = markdown_to_html(&md);
    assert_eq!((back.matches("<tr>").count(), back.matches("<td>").count()), (3, 6), "{back}");
}

#[test]
fn repeated_line_prefixes_stop_at_the_budget() {
    with_stack(|| {
        let lines = format!("<pre>{}</pre>", "\n".repeat(100_000));
        for html in [nest("blockquote", 480, &lines), nest("ul", 240, &nest("li", 240, &lines))] {
            let md = bounded(&html);
            assert!(md.trim_end().ends_with(']') && md.contains(NOTICE));
        }
        // Three deep is ordinary, and complete.
        let md = bounded(&nest("blockquote", 3, &format!("<pre>{}</pre>", "let x = 1;\n".repeat(10_000))));
        assert!(!md.contains(NOTICE));
        assert_eq!(md.matches("> > > let x = 1;\n").count() + md.matches("let x = 1;\n").count(), 20_000);
    });
}

#[test]
fn other_growing_shapes_stay_bounded() {
    with_stack(|| {
        let n = 100_000;
        for html in [
            format!("<pre>{}</pre>", "`".repeat(n)),
            format!("<code>{}</code>", "`".repeat(n)),
            nest("pre", 480, &"a".repeat(n)),
            nest("code", 480, &"a`".repeat(n / 2)),
            format!("<a href=\"{}\"></a>", "(`".repeat(n / 2)),
            nest("table><tbody><tr><td", 1, &"|".repeat(n)),
            "<table><tbody><tr><td>".repeat(120) + &"a ".repeat(n / 2) + &"</td></tr></tbody></table>".repeat(120),
            format!("<math>{}<mi>{}</mi>{}</math>", "<msub>".repeat(480), "a".repeat(n), "<mi>b</mi></msub>".repeat(480)),
            "<script>x</script>".repeat(n / 6),
        ] {
            bounded(&html);
        }
        // Every option used to carry its own copy of the group's label.
        let options = "<option>a</option>".repeat(1_000);
        bounded(&sanitize_scripted(&format!("<select><optgroup label=\"{}\">{options}</optgroup></select>", "l".repeat(n))));
    });
}

/// Real documents never see the limit. The nearest of these uses under half.
#[test]
fn the_repositorys_own_documents_are_far_from_the_budget() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
    let mut seen = 0;
    for dir in ["docs", "docs/design", "skills", "src/generated/docs", "sanitizer/tests/golden"] {
        for entry in std::fs::read_dir(root.join(dir)).unwrap() {
            let path = entry.unwrap().path();
            let text = match path.extension().and_then(|e| e.to_str()) {
                Some("md") => markdown_to_html(&std::fs::read_to_string(&path).unwrap()),
                Some("html") => std::fs::read_to_string(&path).unwrap(),
                _ => continue,
            };
            for html in [sanitize(&text), sanitize_scripted(&text)] {
                let md = html_to_markdown(&html);
                assert!(!md.lines().last().unwrap_or("").starts_with(NOTICE), "{path:?}");
                assert!(md.len() < html.len() + 1024, "{path:?}: {} from {}", md.len(), html.len());
                seen += 1;
            }
        }
    }
    assert!(seen > 40, "only {seen} conversions");
}

/// Openers left alone in table cells count against the formula they are in.
#[test]
fn unmatched_brackets_in_cells_do_not_multiply_the_work() {
    for unit in [
        r"(\begin{matrix})\end{matrix}",
        r"(\begin{matrix}a&)\end{matrix}",
        r"\lfloor\begin{matrix}a\\ \rfloor\end{matrix}",
        r"\begin{matrix}(&)\end{matrix}",
        r"\pmod\hat",
        r"\bra{\hat}",
    ] {
        let start = Instant::now();
        markdown_to_html(&format!("$${}$$", unit.repeat(28)));
        let took = start.elapsed();
        assert!(took < Duration::from_secs(2), "{unit} took {took:?}");
    }
    // Brackets closed where they were opened cost nothing extra.
    let row = ["(a+b)"; 6].join(" & ");
    let matrix = format!(r"$$\begin{{pmatrix}} {} \end{{pmatrix}}$$", [row.as_str(); 6].join(r" \\ "));
    assert_eq!(markdown_to_html(&matrix).matches("<mtd").count(), 36);
}

#[test]
fn a_long_list_of_options_is_read_once() {
    // With its end tags, the way the serializer writes them. One option more
    // must not cost a look at all the others, in the text or in the depth check.
    let n = 40_000;
    let html = sanitize_scripted(&format!("<p>Pick</p><select>{}</select><p>after</p>", "<option>ab</option>".repeat(n)));
    assert_eq!(html.matches("</option>").count(), n);
    let md = bounded(&html);
    assert!(md.contains("Pick") && md.contains("[select") && md.ends_with("after\n"), "{md}");
    let start = Instant::now();
    assert!(max_dom_depth(&html) < 10);
    assert!(start.elapsed() < Duration::from_secs(4), "{:?}", start.elapsed());
    // Whatever asks for a copy of the chosen option gets the option, once.
    let md = html_to_markdown("<select><button><selectedcontent></selectedcontent></button><option selected>one</option><option>two</option></select>");
    assert_eq!(md.matches("one").count(), 1, "{md}");
}
