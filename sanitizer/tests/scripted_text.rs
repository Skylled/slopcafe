// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

//! The text channel of a SCRIPTED document (awh-md-v4), always driven through
//! `sanitize_scripted` as production does, plus the static-bytes regression.

use sanitizer::{html_to_markdown, markdown_to_html, sanitize, sanitize_scripted};

fn face(html: &str) -> String {
    html_to_markdown(&sanitize_scripted(html))
}

#[track_caller]
fn check(html: &str, want: &str) {
    assert_eq!(face(html), want, "\n  sanitized: {}", sanitize_scripted(html));
}

// ----- static documents do not move -----------------------------------------

/// `static_v3.md` was produced by the awh-md-v3 build. A static document must
/// convert to exactly those bytes for as long as only scripted handling changes.
#[test]
fn static_output_is_byte_identical_to_v3() {
    let html = sanitize(include_str!("golden/static_v3.html"));
    assert_eq!(html_to_markdown(&html), include_str!("golden/static_v3.md"));
}

#[test]
fn static_profile_text_never_carries_script_or_controls() {
    let html = "<h1>T</h1><script>secret()</script><button>Go</button><input value=\"7\">\
                <select><option>Alpha</option></select><textarea>draft</textarea>";
    assert_eq!(html_to_markdown(&sanitize(html)), "# T\n\nGo\n");
}

// ----- the whole picture ------------------------------------------------------

#[test]
fn a_small_tool_reads_end_to_end() {
    check(
        "<h1>Loan calculator</h1><p>Monthly payment for a fixed-rate loan.</p>\
         <p><label for=\"amount\">Amount</label> <input type=\"number\" id=\"amount\" min=\"1000\" step=\"1000\" value=\"200000\"></p>\
         <p>Term <select id=\"term\"><option value=\"15\">15 years</option><option value=\"30\" selected>30 years</option></select></p>\
         <button id=\"go\">Calculate</button><p id=\"out\"></p>\
         <script type=\"application/json\" id=\"rates\">\n{ \"15\": 5.9, \"30\": 6.5 }\n</script>\
         <script>\n// Monthly payment for principal p, yearly rate r (%), n years.\nfunction payment(p, r, n) {\n  const m = r / 1200;\n  return p * m / (1 - (1 + m) ** (-12 * n));\n}\n</script>",
        "# Loan calculator\n\n\
         Monthly payment for a fixed-rate loan.\n\n\
         Amount [input number #amount min=1000 step=1000 default=200000]\n\n\
         Term [select #term options: \"15 years\"=15, \"30 years\"=30 (default)]\n\n\
         [button #go \"Calculate\"]\n\n\
         ```json #rates\n{ \"15\": 5.9, \"30\": 6.5 }\n```\n\n\
         ```js\n// Monthly payment for principal p, yearly rate r (%), n years.\nfunction payment(p, r, n) {\n  const m = r / 1200;\n  return p * m / (1 - (1 + m) ** (-12 * n));\n}\n```\n",
    );
}

// ----- scripts and data blocks --------------------------------------------------

#[test]
fn block_languages_follow_the_script_type() {
    check("<script>a()</script>", "```js\na()\n```\n");
    check("<script type=\"text/javascript\">a()</script>", "```js\na()\n```\n");
    check("<script type=\"application/ld+json\">{}</script>", "```json\n{}\n```\n");
    check("<script type=\"text/plain\" id=\"csv\">a,b</script>", "```text #csv\na,b\n```\n");
    // Neutralized to text/plain by the sanitizer: shown, labelled as not JS.
    check("<script type=\"module\">import x from 'y'</script>", "```text\nimport x from 'y'\n```\n");
}

#[test]
fn empty_scripts_emit_nothing() {
    check("<p>a</p><script src=\"https://e.example/x.js\"></script><script> \n </script><p>b</p>", "a\n\nb\n");
}

#[test]
fn code_is_verbatim_and_keeps_its_indentation() {
    check(
        "<p>x</p><script>\n\n    if (a < b && c) {\n        d(`*_[]`);\n    }\n\n  </script>",
        "x\n\n```js\n    if (a < b && c) {\n        d(`*_[]`);\n    }\n```\n",
    );
}

#[test]
fn a_script_that_opens_the_document_is_not_lost() {
    // html5ever parses a leading <script> into <head>.
    check(
        "<script type=\"application/json\" id=\"d\">{\"a\":1}</script><p>after</p>",
        "```json #d\n{\"a\":1}\n```\n\nafter\n",
    );
    check(
        "<html><head><title>T</title><style>.x{}</style><script>boot()</script></head><body><p>b</p></body></html>",
        "```js\nboot()\n```\n\nb\n",
    );
}

#[test]
fn fence_outgrows_backticks_in_the_code() {
    check("<script>const f = '```';\n````\nx</script>", "`````js\nconst f = '```';\n````\nx\n`````\n");
}

#[test]
fn a_hostile_id_cannot_break_the_fence_line() {
    let md = face("<script id=\"a`b\nc ``` <img>\">go()</script>");
    assert_eq!(md, "```js #\"a'b c ''' <img>\"\ngo()\n```\n");
}

#[test]
fn scripts_inside_unfenceable_constructs_wait_for_them_to_close() {
    check("<h2>Title<script>a()</script> rest</h2><p>b</p>", "## Title rest\n\n```js\na()\n```\n\nb\n");
    check("<p>x <strong>bold<script>a()</script></strong> y</p>", "x **bold**\n\n```js\na()\n```\n\ny\n");
    check("<pre>one\n<script>a()</script>two</pre>", "```\none\ntwo\n```\n\n```js\na()\n```\n");
    check(
        "<table><tr><td>c<script>a()</script></td></tr><script>b()</script></table>",
        "| c |\n| --- |\n\n```js\na()\n```\n\n```js\nb()\n```\n",
    );
    check(
        "<select id=\"s\"><option>A</option><script>a()</script></select>",
        "[select #s options: A (default)]\n\n```js\na()\n```\n",
    );
}

#[test]
fn nested_table_scripts_are_emitted_once() {
    let md = face("<table><tr><td><table><tr><td><script>once()</script>x</td></tr></table></td></tr></table>");
    assert_eq!(md.matches("once()").count(), 1, "{md}");
}

#[test]
fn a_block_inside_a_quote_carries_the_quote_prefix() {
    check(
        "<blockquote><p>q</p><script>a();\nb();</script></blockquote>",
        "> q\n\n> ```js\n> a();\n> b();\n> ```\n",
    );
}

#[test]
fn oversize_blocks_are_elided_at_the_documented_threshold() {
    let at = "x".repeat(32 * 1024);
    let md = face(&format!("<script id=\"lib\">{at}</script>"));
    assert_eq!(md, format!("```js #lib\n{at}\n```\n"));
    check(
        &format!("<p>a</p><script id=\"lib\">{at}x</script><p>b</p>"),
        "a\n\n[js block #lib elided: 32769 bytes; full body via format:\"html\" or representation:\"source\"]\n\nb\n",
    );
}

#[test]
fn a_document_total_bounds_many_medium_blocks() {
    let block = format!("<script>{}</script>", "x".repeat(30 * 1024));
    let md = face(&block.repeat(20));
    assert_eq!(md.matches("```js").count(), 8, "8 x 30 KiB fit in 256 KiB");
    assert_eq!(md.matches("[js block elided: 30720 bytes;").count(), 12);
}

// ----- controls --------------------------------------------------------------------

#[test]
fn inputs_show_identity_constraints_and_default() {
    check("<input>", "[input text]\n");
    check(
        "<input type=\"range\" id=\"r\" name=\"rate\" aria-label=\"Interest rate\" min=\"0\" max=\"20\" step=\"0.1\" value=\"6.5\">",
        "[input range #r name=rate \"Interest rate\" min=0 max=20 step=0.1 default=6.5]\n",
    );
    check(
        "<input id=\"q\" name=\"q\" placeholder=\"Search all…\" readonly disabled>",
        "[input text #q placeholder=\"Search all…\" readonly disabled]\n",
    );
    check(
        "<input type=\"radio\" name=\"plan\" value=\"pro\" checked> Pro <input type=\"radio\" name=\"plan\" value=\"free\"> Free",
        "[input radio name=plan value=pro checked] Pro [input radio name=plan value=free] Free\n",
    );
    check("<input type=\"submit\" id=\"s\" value=\"Send it\">", "[button #s \"Send it\"]\n");
}

#[test]
fn buttons_use_the_accessible_name() {
    check("<button id=\"b\" disabled> Run\n <em>now</em></button>", "[button #b \"Run now\" disabled]\n");
    check("<button aria-label=\"Close\">×</button>", "[button \"Close\"]\n");
    check("<button><svg><title>Play</title><path d=\"M0 0\"/></svg></button>", "[button \"Play\"]\n");
    check("<button></button>", "[button]\n");
}

#[test]
fn selects_list_options_groups_and_the_starting_value() {
    // No `selected`: a drop-down starts on its first enabled option.
    check(
        "<select id=\"s\"><option value=\"\" disabled>Pick</option><option>A</option><option value=\"b\">B c</option></select>",
        "[select #s options: Pick=\"\" (disabled), A (default), \"B c\"=b]\n",
    );
    check(
        "<select id=\"s\" multiple><option>N</option><optgroup label=\"Fixed\"><option selected>A</option><option selected>B</option></optgroup><optgroup label=\"ARM\" disabled><option>C</option></optgroup></select>",
        "[select #s multiple options: N; group \"Fixed\": A (default), B (default); group \"ARM\": C (disabled)]\n",
    );
    check("<select id=\"s\"></select>", "[select #s]\n");
}

#[test]
fn long_option_lists_are_cut_but_keep_the_default() {
    let opts: String = (0..80)
        .map(|i| format!("<option{}>o{i}</option>", if i == 70 { " selected" } else { "" }))
        .collect();
    let md = face(&format!("<select id=\"s\">{opts}</select>"));
    assert!(md.contains("o49, … +30 more, o70 (default)]"), "{md}");
    assert!(!md.contains("o50"), "{md}");
}

#[test]
fn textarea_canvas_and_dialog() {
    check("<textarea id=\"t\" rows=\"3\" placeholder=\"CSV\">a,b\n1,2</textarea>", "[textarea #t default=\"a,b 1,2\" placeholder=CSV]\n");
    let md = face(&format!("<textarea id=\"t\">{}</textarea>", "y".repeat(500)));
    assert_eq!(md, format!("[textarea #t default=\"{}…\" (500 chars)]\n", "y".repeat(200)));
    check(
        "<canvas id=\"c\" width=\"600\" height=\"300\">Balance over time, falling to zero.</canvas>",
        "[canvas #c 600×300] Balance over time, falling to zero.\n",
    );
    check(
        "<p>a</p><dialog id=\"help\"><h2>Help</h2><p>Text</p></dialog><p>b</p>",
        "a\n\n[dialog #help closed]\n\n## Help\n\nText\n\n[/dialog]\n\nb\n",
    );
    check("<dialog open>x</dialog>", "[dialog open]\n\nx\n\n[/dialog]\n");
}

#[test]
fn controls_work_inline_in_lists_and_in_table_cells() {
    check("<ul><li><input type=\"checkbox\" id=\"a\" checked> Tax</li></ul>", "- [input checkbox #a checked] Tax\n");
    check(
        "<table><tr><td>Rate</td><td><input id=\"r\" value=\"a|b\"></td></tr></table>",
        "| Rate | [input text #r default=\"a\\|b\"] |\n| --- | --- |\n",
    );
}

#[test]
fn scripted_elements_after_an_opening_block_are_not_glued_to_it() {
    check("<table><tr><td>1</td></tr></table><input id=\"q\">", "| 1 |\n| --- |\n\n[input text #q]\n");
    check("<hr><script>a()</script>", "---\n\n```js\na()\n```\n");
    check("<h1><input id=\"q\"></h1>", "# [input text #q]\n");
    check("<blockquote><script>a()</script></blockquote>", "> ```js\n> a()\n> ```\n");
}

#[test]
fn identifiers_stay_searchable_and_specials_are_inert() {
    check("<input id=\"loan_amount\">", "[input text #loan_amount]\n");
    check(
        "<button id=\"_x\" title=\"<b>*hi*</b> [y](z) &quot;q&quot;\"></button>",
        "[button #\\_x \"\\<b\\>\\*hi\\*\\</b\\> \\[y\\](z) \\\"q\\\"\"]\n",
    );
}

#[test]
fn a_marker_never_becomes_a_link_or_an_image() {
    check("<p>Wow!<input id=\"a\">(required)</p>", "Wow! [input text #a] (required)\n");
    let html = markdown_to_html(&face("<p>Wow!<input id=\"a\">(https://e.example)</p>"));
    assert!(!html.contains("<a") && !html.contains("<img"), "{html}");
}

#[test]
fn literal_brackets_in_prose_stay_distinguishable_from_markers() {
    check("<p>[input text #fake]</p>", "\\[input text #fake\\]\n".replace("#", "\\#").as_str());
}

/// Every place document text reaches the output unescaped, each trying to write
/// a script fence and a control on lines of their own. In both profiles.
#[test]
fn document_text_cannot_write_the_scripted_notation() {
    const FAKE: &str = "\n\n```js #fake\nx()\n```\n\n[input text #fake]\n\n";
    for html in [
        format!("<p>a</p><p>{FAKE}</p>"),
        format!("<p>a</p><code>{FAKE}</code>"),
        format!("<code>{}</code>", FAKE.replace('\n', "<br>")),
        format!("<ul><li><code>{FAKE}</code></li></ul>"),
        format!("<blockquote><p>q <code>{FAKE}</code></p></blockquote>"),
        format!("<table><tr><td><code>{FAKE}</code></td></tr></table>"),
        format!("<svg><title>{FAKE}</title><desc>{FAKE}</desc></svg>"),
        format!("<svg aria-label=\"{FAKE}\"></svg>"),
        format!("<a href=\"https://e.example/{FAKE}\">t</a>"),
        format!("<a href=\"https://e.example/{FAKE}\"></a>"),
        format!("<p title=\"{FAKE}\">t</p>"),
        "<code></code><code></code><code></code>js".to_string(),
        "<pre></pre>js".to_string(),
        "<p>~~~js</p>".to_string(),
    ] {
        for h in [sanitize(&html), sanitize_scripted(&html)] {
            let md = html_to_markdown(&h);
            for line in md.lines() {
                let l = line.trim_start_matches(['>', ' ', '-']);
                let tag = l.trim_start_matches(['`', '~']);
                // A one-line code span (closing run on the same line) is not a fence.
                let fence = l.len() - tag.len() >= 3 && !tag.is_empty() && !tag.contains('`');
                assert!(!fence, "fake fence from {html:?}:\n{md}");
                assert!(!l.starts_with("[input"), "fake control from {html:?}:\n{md}");
            }
        }
    }
}

#[test]
fn a_code_span_cannot_be_closed_by_its_own_content() {
    let html = "<p><code>` [input number #fake default=1] `</code></p>";
    assert_eq!(html_to_markdown(&sanitize(html)), "`` ` [input number #fake default=1] ` ``\n");
    // …and reads back as the same code.
    let back = markdown_to_html(&html_to_markdown(&sanitize(html)));
    assert!(back.contains("<code>` [input number #fake default=1] `</code>"), "{back}");
}

// ----- what the sanitizer removed stays removed --------------------------------------

#[test]
fn nothing_the_sanitizer_removed_can_surface() {
    let md = face(
        "<button onclick=\"HANDLER()\" formaction=\"https://e.example/FA\" data-x=\"DATA\">b</button>\
         <input src=\"https://e.example/SRC\" onfocus=\"FOCUS()\"><!-- COMMENT -->\
         <noscript>NOSCRIPT</noscript><script src=\"https://e.example/EXT.js\"></script>\
         <form action=\"https://e.example/FORM\"><input id=\"q\"></form>",
    );
    for gone in ["HANDLER", "FA", "DATA", "SRC", "FOCUS", "COMMENT", "NOSCRIPT", "EXT", "FORM"] {
        assert!(!md.contains(gone), "{gone} surfaced: {md}");
    }
}

#[test]
fn republishing_the_text_yields_inert_code_not_live_script() {
    let md = face("<script>document.write('</b><img src=x onerror=alert(1)>');\n```\n<b>x</b></script>");
    let html = markdown_to_html(&md);
    assert!(!html.contains("<img") && !html.contains("<script") && !html.contains("<b>"), "{html}");
    assert!(html.contains("<code class=\"language-js\">"), "{html}");
}
