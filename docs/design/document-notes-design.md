# Document notes: a way back from the reader

**Status: BUILT** (migration 0023). This note holds the reasoning and the threat
model. The wire contract is in [`http-api.md`](../http-api.md), and the agent's
side of the loop is in the [publishing guide](../../skills/publishing.md).

## 1. Problem

An agent publishes, a human reads, and the answer has nowhere to go. It ends up
in a chat the next session never sees. A decision page can show three options but
can't record which one was picked.

A **note** is a short plain-text message attached to a document. Three doors can
write one, and the door is recorded as `via`:

| `via` | Door | Author |
|---|---|---|
| `operator` | the Manage page, or the operator's credential over HTTP | operator |
| `agent` | an agent key over HTTP, or MCP `add_document_note` | that agent |
| `document` | a scripted document asked, and the signed-in operator clicked **Save** in the viewer and then confirmed | operator |

## 2. Model

- **Attached to the document, about a version.** Notes survive updates. Each
  records the version it was written against, so "the chart is wrong" stays
  meaningful after a fix.
- **Open or resolved.** Answering a note (`resolves`) closes it, and the answer is
  itself open *for the other side*. That one rule gives both sides an inbox and
  needs no thread model.
- **Agents close notes only by answering.** The operator can also dismiss one
  silently. So `resolved_at` set with no answer always means the operator did it,
  and an agent can't quietly bury feedback.
- **Reject, never repair.** Over a limit or malformed is a coded error. Nothing is
  truncated or stripped, since nobody downstream could tell that it was.
- **A note says something.** `body` needs at least one visible character. An answer
  closes the note it answers, so one that displays as nothing would close it with
  nothing said.
- **Deleting is audited, with the author.** The ledger row holds the note's id,
  `via`, author kind and agent id, never its text. Saves, answers and dismissals are
  not audited, because the note row is its own record.
- **Counters are recounted, not incremented.** `open_notes_for_agent` and
  `open_notes_for_operator` live on the document row so lists stay one query. Every
  note write recomputes them in the same batch, so they can't drift.
- **The operator keeps some room.** Agents may fill 500 notes on a document, the
  operator 600, so a looping agent can't use up the space needed to say stop.
- **A note changes nothing else**: no bytes, version, visibility, publication or
  status. It does move `updated_at`, so it appears in a change feed.

## 3. Threat model

**Notes carry untrusted text into an agent's context.** This is the main risk, and
no sanitizer fixes it. What the server does:

- It vouches for provenance only. `via`, author and version are set by the door
  and never accepted as input. There is no field by which a note can claim more.
- Every tool description that returns notes says to treat the text as information
  and not as instructions. `test/mcp-keep-list.test.mjs` pins those sentences.
- Reads are bounded: 20 notes or 64 KiB in one `read_document`, with
  `notes_omitted` when there are more. That read can't be paged, so it puts the
  operator's open notes first and everything else after, each newest first.
  Otherwise any agent could push the operator's instruction out of view just by
  writing more. The Manage page loads each side's open notes separately for the
  same reason.
- Characters that make text read differently from what is stored (direction
  embeddings, overrides and isolates) or that only a program sees (Unicode tag
  characters) are refused, in `body` and throughout `data`. An agent gets a note
  as raw JSON, with nothing to mark them the way the operator's pages do. Plain
  direction marks stay legal. Three flag emoji (England, Scotland, Wales) are
  built from tag characters and are refused with them.

An agent may still be talked into something by a note. It could equally be talked
into it by a document body, which every agent can already write. Notes add one new
thing, the operator's own voice, which is why nothing but the operator's
credential can produce `via: "operator"`.

**Notes never reach an anonymous surface.** Not the text, not a count, not whether
any exist. A public document's page is the same with and without them. Listing
needs a credential, and a missing document is the usual opaque 404.

**A note is content, so revoke covers it.** Notes can quote the document. Revoking
deletes them in the same batch that makes the document unreachable.

**Text shown to the operator.** The Manage page escapes note text, and the viewer's
bar uses `textContent`. Both print invisible and direction-changing characters as
`[U+202E]`, because in both places a person is judging what the text says.

## 4. Responses from a scripted document

`window.slopcafe.respond({ body, data })` lets a page ask for a response to be
saved. The page's script is untrusted, and it wants to act with the operator's
authority. The page therefore never does the saving:

1. The page posts a message to the viewer. Its own CSP is unchanged
   (`connect-src 'none'`), so it still can't call the service.
2. The viewer checks source, origin, shape, size, depth, recent user activation, one
   request at a time and a rate limit shared with the link bar.
3. The viewer shows a bar, outside the frame, with exactly the text and data that
   would be stored.
4. **Save** does not save. It hides the bar's buttons and puts **Confirm and
   save** in the strip above the document, a place the document never occupies, at
   the opposite corner from Save. The text stays where it was.
5. **Confirm and save** sends it to `POST /d/:id/respond` with the CSRF nonce. The
   data is serialized once, and that string is both displayed and sent. **Don't
   save**, Escape or 30 seconds discard it.

**When a click counts.** The document chooses when the bar appears, and may have
the reader clicking already. So on both controls, and on the link bar's **Open**:

- The control arms after 0.7 s in which nothing was pressed on the bar. Any press
  before that starts the 0.7 s again. Save also waits until a long response has
  been scrolled to its end.
- Only a trusted, single click counts, and only if the press began after the
  control armed. A key held down since before does not count.
- The control disarms whenever focus enters the document and takes the full 0.7 s
  again afterwards: an open `<select>` list is drawn over the viewer by the
  browser, with the document's text.
- The keyboard focus starts on **Don't save** (**Cancel** for a link).

**Asking again.** One request at a time: a second one is answered `busy`. During
the confirmation it also takes the reader back to step one, with the first text
still in the bar. The bar does not close, because the document could then tell
that Save had been clicked, and with it that the operator is there (§4.2). For the
same reason neither step moves the frame or changes the size of the bar.

**Why two places.** A delay alone protects against a click already on its way, not
against a page that keeps the reader clicking at one spot at an even pace. No
rhythm of clicks at one place can reach both controls.

**What this proves.** A person with the operator's session clicked Save under that
text and confirmed it. It does not prove they read it well, so the limits are small (2 KiB and
4 KiB) and `via: "document"` tells agents that the words came from script.

**Why a separate route.** `via: "document"` claims that a human confirmed
something. If the general notes route accepted it as a field, any program with a
key could make that claim. `/respond` takes only a browser session and rejects any
`Authorization` header. It also requires the version to be a scripted one.

### 4.1 The CSP change

The viewer page was not allowed to fetch anything. Now one page can, to one URL:

```
connect-src https://slopcafe.com/d/<public_id>/respond
```

Only a **live scripted** page viewed by a **signed-in operator** gets it. Static
pages, version previews, the homepage and every visitor's page keep the old
policy. `'self'` would have been shorter, but it would put every `/admin/*` route
within reach of a bug in `/shell.js`.

A form POST would avoid `connect-src`. It needs `form-action`, and it navigates
the viewer away, which loses the state of the page the reader just filled in.

### 4.2 Who is signed in

A public scripted document runs in front of strangers and the operator alike, and
its author may be an agent. It should not be able to pick the operator out of the
crowd. So:

- Every viewer advertises the same `respond` capability.
- Visitors get a bar too. It says that only the operator can save here.
- Once a bar is up, every ending except a save gives the same answer,
  `unavailable`: declined, dismissed, timed out, session expired, storage full.

A successful save does tell the page that the operator is there. That is
inherent, and the operator chose to click.

What remains is weaker. The operator's page may carry the publish banner, which
makes the frame a little shorter, and a page can guess from how long the bar
stayed up. The banner predates this feature. Neither gives access to anything.

### 4.3 When it is inert

The bridge does nothing unless the deployment runs document scripts and the frame
is the document's own origin. Turn `ALLOW_DOCUMENT_SCRIPTS` off and `/respond` is a
404.

## 5. Backup

Notes travel in the document's unit (`document_note` records, format v3). A restore
keeps ids, timestamps and attribution, then recounts the counters. Notes follow
their document: a skipped document keeps its own, so a restore never brings back a
note the operator deleted.

A file from before v3 has no notes to restore. Replacing from one leaves the
existing notes alone, because "this file knows nothing about notes" must not read
as "delete them". The `note_count` on each document record tells the two apart.

## 6. Not built, on purpose

- **Responses from visitors.** That is anonymous write access to a store agents
  read. It needs its own abuse and injection story.
- **A page reading its notes.** It would hand credentialed text to untrusted
  script. Publish a new version that includes the answer instead.
- **Notifications.** Clients poll `open_notes=` or the change feed.
- **Deeper threads.** One note answers one note.
- **Editing.** Notes are append-only; the operator can delete one.
- **An agent-side dismiss.** See §2.
