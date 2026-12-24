# The agent face of a scripted document

**Status: built (4.0, converter `awh-md-v4`).** The notation itself is documented
for authors in [`skills/publishing.md`](../../skills/publishing.md), "Writing
scripted documents for both readers". This note records why it looks that way.
Code: `sanitizer/src/markdown/scripted.rs`.

## The problem

Slopcafe serves one document to two kinds of reader. For a scripted document the
two had come apart: a person saw a working calculator, while an agent reading
`/text` saw an empty page, because the converter dropped `<script>` and every
form control. [`content-domain-design.md`](content-domain-design.md) chose that
on purpose, to keep code and hidden UI out of the text channel.

That was the wrong default for this product. An agent doesn't benefit from
running a page's script, but it does benefit from *reading* it: the data and the
logic are what the document is about, and reusing a published function beats
rewriting it.

## Decisions

**Code is shown verbatim, in fences.** Scripts become `js` blocks and JSON data
blocks become `json` blocks, with the element's `#id` on the fence line because
the code refers to it. The fence is always longer than any backtick run in the
body. Nothing is reformatted: re-indenting could change a template literal.

**A `text/plain` script gets a `text` fence, not a marker.** The sanitizer
rewrites modules, import maps and unknown types to `text/plain`, but authors also
use `text/plain` for real data such as CSV. The converter sees only sanitized
bytes and can't tell them apart, so a marker would sometimes hide data. The word
`text` already says that it doesn't run.

**Big blocks are elided, and never cut.** Over 32 KiB (about 8-10k tokens) a
block is a bundled library or a dataset, not logic someone will read. Half a
program is worse than none, so the whole body gives way to one line with its size
and how to fetch it. A 256 KiB per-document total does the same for many medium
blocks. That limit also protects writes: the text is stored in the FTS row, and
D1 rejects a row over 2 MB.

**Controls get a one-line marker.** `[input number #rate min=0 max=20 default=5]`
answers what a reader asks: what can be set, within what limits, and where it
starts. `default=` rather than `value=` says that this is a starting state, not
the current one. Layout attributes are left out. It extends the existing
`[Image: …]` convention.

**The notation can't be confused with prose.** The converter already escapes
literal brackets in text, so a bare `[input …]` can only be a control. Static
`<pre>` blocks have never had an info string, so a fence that has one can only be
a script or data block. Consumers may rely on both. The runs that are copied
unescaped (inline `<code>`, link URLs, SVG alt text) are kept on one line, and a
code span's delimiter outgrows any backticks inside it, so none of them can start
a line with a fence or close early and leave a bare `[input …]` behind.

**Static documents don't move.** Every new path starts at an element that the
static allowlist drops. `sanitizer/tests/golden/static_v3.md` holds the bytes the
previous converter produced and fails if they change. The only exceptions are the
shapes that could imitate the notation above: a line break or backtick inside an
inline `<code>`, a line break in SVG alt text, whitespace in an `href`, an empty
`<code>`, and text after an empty `<pre>` that opens the document. Three later
changes moved a few more: a table row shorter than the widest one is no longer
padded, a fence, table, heading or rule starts its own line even when only markup
comes before it at the start of the document (`<hr><pre>` used to give
`` ---``` ``), and the output has a limit.

**The output has a limit: twice the HTML plus 64 KiB.** Prefixes repeat on every
line and a padded table grows with rows times columns, so 100 KB of HTML could ask
for tens of megabytes, on an anonymous route. The converter now stops at the limit
and ends with `[document text elided: …]`, on a line of its own: whatever fence,
code span or link was open is closed or removed first. The bundled documents all
come out below 1x. Within the limit, the converter's own passes are linear in the
input.

**The text is still a pure function of the sanitized bytes.** Handlers, external
script URLs and comments are gone before the converter runs, so they can't
reappear. The bypass corpus runs through the text channel too, and checks that
hostile ids, labels and code can't break out of their fence or marker.

## Downstream

| Consumer | Decision |
|---|---|
| Keyword search (FTS) | Indexes the full text, code included. Someone looking for `payment()` or a rate in the table should find the tool. Titles and descriptions weigh 20 and 5 times as much as the body, so a code word rarely outranks a document about the topic. Query parsing is unchanged. |
| Embeddings | Code and data blocks are dropped before chunking. They embed as "some JavaScript" whatever the tool does, and would use up the 24-chunk budget. Prose and control labels stay. |
| Context packs | No change. The budget counts stored HTML bytes, which already included the scripts. |
| Derived titles | A scripted document with no static `<h1>` could take its title from its source code. Script bodies are now ignored. |
| Existing scripted rows | `/text`, MCP and packs convert at read time and changed at once. The FTS row and the vectors hold what was written, and catch up on the next content change. |

## The "body built by script" advisory

It used to measure the length of the extracted text. Now that the text includes
the code, that says nothing about the page. It measures the text outside
`<script>` instead, and fires only when all of these hold: fewer than 80
characters of static text, at least one script that runs, and no static control.
The last condition exists for the small honest tool, a counter with a heading and
a button, which is complete as it stands. Missing some script-built pages is
acceptable for an advisory; false alarms are not.

## Not done

- **`<label>` is not in the scripted allowlist.** Its text survives beside the
  control, which reads well enough in Markdown. Allowing `<label for>` would let
  the marker name its own label, and would help people using screen readers.
- **Runtime output.** Showing what a script *draws* would mean running it on the
  server. The authoring rule (put a sensible starting result in the markup)
  covers most of the need.
