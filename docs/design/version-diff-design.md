# Version diff and source review

**Status: BUILT.** Design rationale and as-built record for `src/diff.ts`,
`src/document-diff.ts` and the surfaces over them.

## 1. Problem

A public document serves the version the operator promoted; agents keep writing
newer ones. The operator is therefore asked "publish v7?" with no way to see how
v7 differs from what readers have, short of opening both and comparing by eye.
For a scripted version that is worse: its JavaScript is not visible in a render
at all. Agents have a cheaper form of the same problem — after a
`version_conflict`, re-reading a whole document to find one changed paragraph.

## 2. Surfaces

One core, three doors, no new authority: every caller could already read both
versions in full.

| Door | Caller | Form |
|---|---|---|
| `GET /d/:id/diff` | agent key or operator | JSON |
| MCP `read_document` `diff_from` | agent | the read envelope, with `diff` in place of `content` |
| `GET /d/:id/manage/diff`, `/manage/source` | operator browser | escaped HTML, no script, read-only |

Decisions:

- **Never anonymous**, even for a public document. Unpublished versions exist,
  and saying so is itself a disclosure.
- **`diff_from` extends `read_document`** instead of adding a tool. It is the
  same read, answered with less text.
- **The review pages have no Publish button.** Promotion stays where its CSRF
  form and warnings already are, on the manage page, one click away.

## 3. Which two versions

`to` defaults to the current version. `from` defaults to the **published**
version when it is older than `to` — "what would publishing change?" — and
otherwise to the version before `to`. "Before" is looked up, not `to - 1`,
because a restored corpus can have gaps. A version compared with itself is an
empty diff, not an error, so a client need not special-case version 1.

`published_ver` is used only to choose a base. This is not a render path, and the
served-version rule does not apply to it.

## 4. What is compared

The axes are `read_document`'s: `representation` (`rendered` | `source`) and, for
a rendered comparison, `format` (`markdown` | `html`).

- **Markdown** (default) is the readable one, and it is lossy: it carries no
  styling or attributes, and although a scripted version's scripts, data blocks
  and controls do appear in it (the agent face, `agent-face-design.md`), a
  script block over 32 KiB is elided to a one-line notice. An empty Markdown
  diff therefore does not mean an unchanged document. `markup_only: true` reports exactly that
  case, and each side carries its `script_profile`. The operator page goes
  further and opens on the HTML view whenever either version is scripted.
- **HTML** is what readers are served, so it is the view to approve from.
- **Source** is what was submitted, and is marked `unsanitized`. A version with
  no retained source fails `source_unavailable`; there is no fallback to HTML.

## 5. Bounds

A diff must not be a way to burn a Worker's CPU, so `src/diff.ts` caps the
differing region, the edit distance and the total steps, and the callers cap the
output (256 KiB over HTTP, 64 KiB over MCP, 1 MiB on the operator page). Hitting
a cap is never an error and never silent: `truncated` is set and `truncated_by`
says how. Too many edits degrades to one remove-all/add-all block, which is
still a correct patch.

## 6. Showing untrusted text to the person approving it

Escaping stops markup from running, but not text from misleading. A bidi
override can display code in a different order than it executes, and zero-width
characters can hide a change. `reviewText` (`src/review-html.ts`) draws every
such character as a visible code-point marker, using Unicode's own properties
rather than a hand-kept list. This matters most here, because this page is what
the operator approves from. On the source page, text with more than 50,000 of
them gets compact `[U+200B]` markers, so a document made of invisible characters
can't grow into a page too large to build.

## 7. Deferred

- Word-level highlighting inside a changed line.
- Diffing metadata: titles and descriptions are shown side by side; tags and
  slug are document-level and have no per-version history to compare.
