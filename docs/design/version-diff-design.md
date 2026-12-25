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
- **The reviewed version travels back with the operator.** The review pages link
  to `/d/:id/manage?reviewed=<n>`. While nothing is published, "Make public"
  publishes the current version, so its form submits the version that was
  reviewed, not the one that is current when Manage renders, and the core refuses
  if they differ. The page says a newer version exists and links the diff from
  the reviewed one. A refused click keeps the reviewed version, so clicking again
  is refused too. The parameter is only a convenience for an honest operator:
  it can narrow what the button publishes, never widen it, and a value that isn't
  a version up to the current one is ignored.

## 3. Which two versions

`to` defaults to the current version. `from` defaults to the **published**
version when it is older than `to` — "what would publishing change?" — and
otherwise to the version before `to`. "Before" is looked up, not `to - 1`,
because a restored corpus can have gaps. A version compared with itself is an
empty diff, not an error, so a client need not special-case version 1.

**When nothing is published**, going public exposes the whole text, including
what an earlier unpublished version added, and a diff against the previous
version doesn't show that. Version `0` therefore names an empty document, valid
only as `from`. The operator page uses it as the default base in that state and
Manage links it for every version ("Full text"); the picker still offers the
earlier versions. The JSON route and `diff_from` accept `0` but keep their
default, because an agent catching up wants the last change, not the whole body.
The empty side repeats the other side's `source_format` and `sanitizer_v`, so
nothing that compares the two sees a difference that isn't there.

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
  case, and each side carries its `script_profile`.
  `unshown_markup` reports the partial case (§4.1). The operator page goes
  further and opens on the HTML view whenever either version is scripted.
- **HTML** is what readers are served, so it is the view to approve from.
- **Source** is what was submitted, and is marked `unsanitized`. A version with
  no retained source fails `source_unavailable`; there is no fallback to HTML.

### 4.1 Saying when Markdown leaves something out

A small text fix can carry a style change that hides a paragraph. The Markdown
diff then shows a real change, just not the important one, so "identical text,
different HTML" is too narrow a test.

`hidesMarkup` compares the two versions' **skeletons** (`markupSkeleton`,
`src/diff.ts`): every tag with its attributes, stylesheets in full, and a marker
where visible text stands. The marker is needed because text can move into a
hidden element without any tag changing. Equal skeletons mean only the wording
changed, which Markdown shows.

Different skeletons are not enough to warn, though: adding a paragraph changes
the skeleton, and a notice on every edit is one nobody reads. So the second step
asks whether Markdown carries all of the markup, by converting each version's
Markdown back to HTML and comparing skeletons. If both match, the markup is a
function of the Markdown and nothing can be hidden. This needs no list of "safe"
elements to maintain. Anything uncertain (a scripted version, more than 256 KiB
of Markdown, a construct that doesn't survive the trip) counts as unshown: the
flag can be raised needlessly, but not missed for a markup change.

## 5. Bounds

A diff must not be a way to burn a Worker's CPU, so `src/diff.ts` caps the
differing region, the edit distance and the total steps, and the callers cap the
output (256 KiB over HTTP, 64 KiB over MCP, 1 MiB on the operator page). Hitting
a cap is never an error and never silent: `truncated` is set and `truncated_by`
says how. Too many edits degrades to one remove-all/add-all block, which is
still a correct patch. The skeleton is one linear pass, and the round trip runs
only below its size limit.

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
