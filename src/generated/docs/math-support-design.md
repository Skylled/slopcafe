# Math support: native MathML, no script

**Status: built.** `$…$` and `$$…$$` in Markdown render as typeset math. The
conversion happens once, when the document is written; the browser receives
MathML and nothing else. Code: [`sanitizer/src/math.rs`](https://github.com/Skylled/slopcafe/blob/main/sanitizer/src/math.rs).

## Decision

| Question | Choice | Why |
|---|---|---|
| How is math drawn? | Native MathML Core | Every current browser engine draws it. KaTeX and MathJax need script or a font stylesheet, and the render wall allows neither. |
| Where does TeX become MathML? | In the sanitizer WASM, at write time, **before** `sanitize()` | The converter's output is ordinary untrusted input to the one sanitization pass. Trust in the converter is not required. |
| What does an agent read? | The original TeX | Kept in `<annotation encoding="application/x-tex">`, which browsers hide and the text channel turns back into `$…$`. |
| What if it can't be converted? | The TeX, in `<code class="math-unrendered">`, plus a `will_not_render[]` entry | A typo in a formula must not fail a publish. |

Existing versions keep the bytes they have. A document picks math up when it is
next written, or when a restore re-renders it from source.

## The converter

`math-core` 0.9.1 (MIT, pure Rust, `no_std`), pinned exactly. It was compared
with the alternatives on 68 formulas typical of model output:

| Crate | Converted | Notes |
|---|---|---|
| **`math-core` 0.9.1** | 58 | Targets MathML Core. Self-contained output. |
| `pulldown-latex` 0.8.0 | 57 | Smaller, but its output needs a companion stylesheet. |
| `latex2mathml`, `tex2math`, `katex-rs` | not measured | Unmaintained since 2020; LGPL; far larger than needed. |

A short macro and rename table (`\substack`, `\widetilde`, `\mbox`, `split`,
`alignat`, …) covers common gaps. Its few constructs outside MathML Core are
rewritten: `\boxed` and `\cancel` become a styled `<mrow>`.

It adds 221 KB to the WASM, or 84 KB gzipped (1,102 → 1,323 KB raw, 379 → 463 KB
gzipped), including our own code.

## Which dollars are math

The parser's rule: a `$` opens math if no space follows it and closes math if no
space precedes it, within one paragraph. That already leaves `costs $5 to $10`
alone. We add three exclusions, applied by escaping the dollars and re-parsing:

- the closing `$` is followed by a digit: `$5–$10`
- the opening `$` follows an ASCII capital: `US$`, `A$`
- the span is an all-capitals name plus punctuation, followed by a letter:
  `$HOME/$PATH`

What still misfires is prose such as `$5,000/yr or 400$/mo`, where a trailing
dollar sign looks like a closer. `\$` fixes it.

A multi-line `$$` block is joined onto one line when one of its lines would
otherwise start a list, quote or heading (`+ b`). This is not done inside a
blockquote.

## Threat analysis

The render wall (sandbox and `default-src 'none'`) would still hold if all of
this failed. The sanitizer is meant to be clean on its own, so MathML had to
earn its place.

**Mutation XSS.** The known attacks need a parser to disagree with itself about
whether some raw-text element (`<style>`, `<title>`) is HTML or foreign. MathML
offers two routes: integration points that switch into HTML (`<annotation-xml>`,
and the text elements `<mi>`, `<mo>`, `<mn>`, `<ms>`, `<mtext>`), and
`<mglyph>`/`<malignmark>`, which switch back. We refuse `<annotation-xml>`,
`<mglyph>` and `<malignmark>`. The text elements are needed, so instead nothing
but text may be inside them.

**The closed-island check** enforces that. ammonia allows any allowlisted HTML
inside `<mtext>`, so `islands_are_closed` reads ammonia's *output* and requires
every `<math>` to hold only `MATHML_TAGS`, with text only in token elements, no
nested `<math>`, and every tag closed. On failure the original input is cleaned
again with MathML off. That costs the document all its math, which is severe but
simple to reason about: there is no partially trusted state. The only edits to
sanitized HTML are the `target` splice and the removal of whole `<annotation>`
elements (below), which hold text alone. The scan is exact because html5ever escapes `<` and `>` in text
and attribute values, and it skips raw-text elements by their closing tag.

**Attributes.** Only layout keywords and lengths. No `href`, `xlink:href`,
`src`, `altimg`, `definitionURL` or `actiontype`. `encoding` accepts one value.

**Excluded elements:** `annotation-xml`, `maction`, `mglyph`, `malignmark`,
`menclose`, `none`, and all of Content MathML.

**What was tried.** 63 original vectors in the bypass corpus
([`awh-mathml-surface`](https://github.com/Skylled/slopcafe/blob/main/sanitizer/tests/corpus/SOURCES.md)) and inline
tests for both profiles. Separately, during development, about 520,000 randomly
assembled namespace-confusion documents (both profiles) were sanitized with the
shipped WASM and parsed in Chromium: as a document, and by assigning
`innerHTML` three times over. None produced a script, handler, dangerous URL,
non-MathML element inside `<math>`, or a `<math>` that changed between parses.
The same harness flagged thousands of failures when the sanitizer was bypassed,
so it does detect them. Firefox and Safari were not tested.

**The agent face.** Agents, search and titles read a formula's TeX annotation;
people see the MathML and never the annotation. Hand-written MathML could
therefore show a human one formula and tell an agent another. Whether two
notations mean the same can't be judged, but this can: `sanitize()` runs our own
converter on the annotation and keeps it only if that yields the same island,
byte for byte. Everything written as `$…$` passes, also when the stored HTML is
published again. An annotation by hand or from another tool is dropped (with a
`stripped[]` line), and readers get the linear form of what is shown. After a
`math-core` upgrade that changes its output, *republished* HTML from before it
loses its annotations; Markdown sources don't.

The text channel doesn't rely on that. Whatever the annotation says, it can't
escape its delimiters or imitate the channel's own notation:

- TeX with a bare `$`, unbalanced braces, a blank line, a backtick, or something
  that reads as a control marker (`[input …]`) is emitted as a code span.
- When a line of it would start a fence, heading, list or quote, or the formula
  sits in a heading, link or table cell, its lines are joined. If a `%` comment
  makes that impossible, it is emitted as a code span.
- `<` before a letter gets a space after it so that it can't read as a tag.

A dollar sign in prose is *not* escaped, so `$…$` in the text channel is a
reading aid and no proof that the page shows a formula.

## Limits, and why they exist

`math-core` is recursive and unbounded. In WASM a stack overflow is a trap, and
a trapped module fails **every** later call in that isolate, so one bad formula
could take down writes and reads for everyone. All limits are therefore checked
before it runs.

| Limit | Value | What it prevents |
|---|---|---|
| Formula length | 4 KB | Quadratic cost |
| Brace nesting | 50 | Stack overflow (first seen near 390) |
| Structural commands | 250 | Stack overflow through `\hat\hat…` (first seen near 770) |
| Work per formula | bytes × 2^(open delimiters) ≤ 2^18 | Exponential time, below |
| Work per document | 2^22 | Many slow formulas |
| Output per formula / document | 128 KB / 2 MB | `$x$` is 3 bytes in, about 110 out |
| Element nesting of the result | 100 | One formula using up the document's 512 |
| `\newcommand`, `\def`, `\let`, … | refused | Macro expansion multiplying all of the above |
| `\mathchoice` | refused | It drops three of its four arguments, so the count below would be of the wrong text |

**The exponential case.** When `math-core` finds an opening delimiter with no
partner it parses everything after it twice, so `\lfloor` repeated 20 times takes
a second and each further one doubles that. `prescan` counts how many
delimiters are open at once. A closing delimiter only counts when it can't be
some command's argument (`\hat)`), so its errors are overestimates, which at
worst show a formula as TeX. A closer also has to be in the same group, and the
same table cell, as its opener: `math-core` parses each cell on its own, so in
`(\begin{matrix})\end{matrix}` neither parenthesis has a partner. What a group or
cell leaves open stays counted for the rest of the formula. Commands that bring
their own pair (`\bra`, `\ket`, `\braket`, `\pod`, `\pmod`, `\set`) count as an
opener, matched only when their argument is self-contained.

The prescan's command lists were read from version 0.9.1. **Upgrading the crate
means re-deriving them** and repeating the stack and timing fuzz (every command,
in several nesting patterns, against the release WASM), as well as bumping both
sanitizer stamps. The last full run was about 279,000 formulas
with no trap, the slowest taking 21 ms. Later ones repeated several million random
short units, looking only for growth; the shapes they turned up are in the tests of
`math.rs`, and `conformance.rs` keeps a small version of the run. A 5 MB document built to be
slow converts in under 2 seconds.

## Known gaps

- `\ce`, `\href`, `$…$` inside `\text`, `\ref`, and automatic equation numbers.
- Brackets and roots only stretch where an OpenType math font is installed.
  macOS, iOS and Windows ship one; some Linux and Android systems don't, and
  show normal-size brackets.
- `$…$` in HTML documents and inside raw HTML blocks in Markdown is not read.
