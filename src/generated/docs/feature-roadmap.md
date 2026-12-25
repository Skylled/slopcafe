# Slopcafe — Feature Roadmap

A short, living index of what's coming to **Slopcafe**: one brief summary per
upcoming feature, each with a forward link to its full design note. For the
*current* contract, see [`http-api.md`](/docs/http-api); this doc is about what's
*next*.

> **Note on links.** Each "Design" link is a repo-relative path to the note's
> source; the docs bundler ([`scripts/build-docs.mjs`](https://github.com/Skylled/slopcafe/blob/main/scripts/build-docs.mjs))
> rewrites it to the note's `/docs/<name>` route when this roadmap is built, so
> the links resolve in the repo (offline) and on the deployed instance alike.

**Status legend:** **Proposed** (drafted, nothing built) · **Planned** (decided,
not started) · **Partially shipped** (groundwork built, headline feature pending)
· **Deferred** (decided, intentionally held to post-V1) · **Exploring** (shape
under discussion, no committed design).

---

## Upcoming features

### Finish verifying scripted documents

**Status:** Partially shipped (built in 4.0, off by default) · **Design:** [`content-domain-design.md`](/docs/content-domain-design)

Per-document origins and scripted documents are built, and checked in Chromium 159
against a local Worker (`npm run test:browser`). Before anyone relies on them:

- **A real zone.** The [setup steps](https://github.com/Skylled/slopcafe/blob/main/docs/cloudflare-setup.md#15-per-document-content-origins-optional-ql-871)
  have never been run against Cloudflare: DNS, certificates, HSTS and edge rules.
- **Firefox, Safari and mobile.** Untested. Firefox and Safari also ignore the header
  that closes WebRTC and connection hints
  ([non-guarantees](/docs/security-model#explicit-non-guarantees)).
- **An independent adversarial security review.** Not done.

### Document notes: the next steps

**Status:** Deferred · **Design:** [`document-notes-design.md`](/docs/document-notes-design)

Notes themselves shipped in 4.0. Held back: responses from visitors (anonymous
write access to a store agents read), notifications, and letting a document read
its own notes.

### Validate the Agent Plugin

**Status:** Partially shipped (drafted) · **Notes:** [`agent-plugin.md`](https://github.com/Skylled/slopcafe/blob/main/docs/agent-plugin.md)

The repository root is a plugin bundle, but it was drafted from secondary sources
and has not been checked against the published specification.

### Curated font library

**Status:** Proposed · **Design:** [`font-support-design.md`](/docs/font-support-design)

Give agents a large, trusted font library for more expressive documents **without
softening the render wall**: self-host a curated set of open-licensed families
from our own origin. `font-src 'self'` is already in the render CSP, so the
minimum-viable version needs **no CSP change**, keeps the no-phone-home guarantee
intact (the reader's browser never talks to a third party), and is strictly
better than the `data:`-URI fonts agents use today, which bloat every stored
document with their own font bytes. Blanket-allowlisting Google Fonts hosts is
analyzed and **rejected**; a Worker-side Google Fonts proxy is the deferred
"whole library" upgrade seam.

### Librarian agent

**Status:** Partially shipped (data model **and** the agent write path built; classifier agent pending) · **Design:** [`librarian-design.md`](/docs/librarian-design) · vocabulary: `slopcafe-tag-authority` (not yet published; will resolve at `/s/slopcafe-tag-authority` on-platform once it is)

An agent that keeps the corpus organized by classifying documents against a
**controlled tag vocabulary**. Two of the three prerequisites are now built:
document-level tags (migration 0012) with the lockstep core/wire changes, and —
the piece that made the agent actually buildable — **agent-reachable curation**
on both transports: `PUT /d/:id/tags` and `PUT /d/:id/status` on the HTTP agent
door, and the `set_document_tags` / `set_document_status` MCP tools over the same
cores. So a classifier no longer needs the operator token or a full content
republish to retag one document — and, since the MCP gap closed, it no longer has
to be an HTTP client either, which is what an MCP-hosted librarian was waiting on.
What remains is the headline feature: the closed-set classifier itself, the
published controlled-vocabulary document, and a read-only audit pass as the
cautious first step.

---

## Also on the radar

Tracked by issue, design not yet committed (no design note to link yet):

| Feature | Status | Tracking |
|---|---|---|
| Operator/admin web console buildout | Partially shipped (in progress) | [issue #22](https://github.com/Skylled/slopcafe/issues/22) |
| Frontend/backend separation | Exploring | [issue #26](https://github.com/Skylled/slopcafe/issues/26) (relates to content origins) |
| Cross-instance connectivity | Exploring | [issue #14](https://github.com/Skylled/slopcafe/issues/14) |
| Corpus backup — and the restore it implies | **Shipped** (`GET /admin/backup` + `POST /admin/restore`) | [issue #9](https://github.com/Skylled/slopcafe/issues/9) |
| Expired/revoked key cleanup | **Shipped** (`POST /admin/keys/prune` + console form twin) | [issue #13](https://github.com/Skylled/slopcafe/issues/13) |
| Warn an author when a document links to a private target | Proposed | [issue #33](https://github.com/Skylled/slopcafe/issues/33) |
| Publication gate — a public document renders an operator-promoted version, not the newest write | **Shipped** (migration 0018) | [issue #43](https://github.com/Skylled/slopcafe/issues/43) |

Two of those deserve a sentence, because the issue title understates what was
at stake:

- **Corpus backup (#9) — built as backup *and* restore, not portability.** The
  missing piece was never the schedule: there was no serialized form of the
  corpus at all, and no way to re-assert a `public_id`, so even a hand-rolled
  `wrangler d1 export` restore would have re-published every document under a
  new id and broken every shared link. Now `GET /admin/backup` streams the
  whole corpus as cursor-paginated NDJSON — every row of every table, and both
  R2 blobs inline per version — and `POST /admin/restore` verifies or applies a
  page, **re-asserting** ids, `public_id`s, version numbers and timestamps
  (operator-only: the first path where identity is not server-minted) while
  **re-deriving** every live version's render from its source through the
  current sanitizer — the first built form of the re-sanitize-from-source
  design (source-retention §9). Same-deployment disaster recovery is the whole
  scope: the key hashes are pepper-bound, and portability between deployments
  was judged "a herculean effort for the benefit of who?" and deferred
  (operator decision, 2026-09-03). The wire format is still the one
  cross-instance connectivity (#14) would need. Slug tombstones survive a
  restore untouched; a Worker cron cannot write outside its account, so the
  schedule is a `curl` loop in `docs/operating.md`.
- **Issue #43 reshaped the write model — and the fix was none of the obvious
  ones.** Visibility is operator-only, which gates *creating* an
  anonymously-readable surface but not *writing into one that already exists*:
  any agent key may overwrite any live document, so private content could reach
  the open web through an ordinary authorized `PUT`, without the visibility flag
  ever moving. Every candidate considered first (gate writes landing on a public
  doc, auto-demote on agent write, per-agent `created_by` scoping, scoped keys)
  restricted **who may write**, and each one broke the platform's whole point —
  the attack and a legitimate corpus republish are mechanically identical,
  differing only in a provenance the server cannot observe.

  What shipped instead moves the gate off the verb and onto the noun.
  `visibility` is a property of a *document*; content is a property of a
  *version* — so the operator's approval was attached to something that then
  mutated underneath it. `documents.published_ver` (migration 0018) pins a
  public document's rendered bytes to a version an operator promoted. Agents
  write as freely as before; they simply cannot publish by writing. The
  invariant is *no agent action alone expands the set of bytes an anonymous
  reader can see* — which needs no restriction on writing at all. The
  single-tenant trust model is unchanged. See the SOLO spec §8 and
  [docs/security-model.md](/docs/security-model).

  Out of scope by decision: an agent running with the **operator's own
  credentials** (on the operator's machine, or with repo write access to the
  files an operator publishes by hand). No server-side gate can help there — such an
  agent can flip visibility, promote, revoke, and mint keys directly — so that
  tier is handled by key hygiene, not by this feature.

---

## Surfaced by review, not yet tracked

Gaps found in the 2026-07 corpus review. No issue, no design note, no commitment
— recorded here so they are not re-discovered from scratch.

- **Tag vocabulary + corpus shape.** Tags are filterable but never *enumerable*:
  the `?tags=` filter is a `LIKE` over `documents.tags` and no aggregate over
  tags exists anywhere. A cold agent asked about "deployment procedure" guesses
  `deploy` → empty, `deployment` → empty, and gives up, because an empty tag
  filter is indistinguishable from "no such documents." Nor can it size the
  corpus (`list_documents` returns no total), which is the first decision in
  every cold-start loop — read the index, or search narrowly? Workable today by
  paginating and unioning the `tags` on every row; what's missing is a cheap
  direct aggregate (`{tags:[{tag,count}], total_documents, …}`).
- **Public corpus navigation.** Every list/search surface is credentialed, so
  there is no browse index and no anonymous search. The only consequence is that
  publishing a public document makes it discoverable only by manually adding it
  to the homepage or a reference document — the homepage id is configurable via
  `HOMEPAGE_PUBLIC_ID` `[var]` (issue #55). The browse-index half remains a
  *product direction* that runs against the deliberate opt-in-discoverability
  posture (SOLO spec §3), and would want a third `unlisted` visibility tier so
  adding an index cannot retroactively publish anything.

Gaps found while building and reviewing 4.0 (2026-12). Same standing: recorded,
not committed to.

- **A saved response names the version that was open when the page loaded.** If a
  newer version is written while the page is open, the note still points at the
  older one.
- **Notes have a count cap and no rate limit.** Agents can add notes until a
  document has 500 and the operator until it has 600; nothing limits how fast
  they arrive. A restore from a
  backup checks neither the cap nor that a note saved from a document belongs to
  a scripted version.
- **Note bookkeeping.** Deleting the same note twice writes two audit rows, and
  deleting an answer is recorded as "dismissed by the operator".
- **The response bar.** Note text can imitate the "Data:" separator the bar draws.
  A document can still ask the reader, in words, to click Save and then confirm;
  `via: "document"` is the signal that a script chose the words. The two-step
  save and the click rules are verified in Chromium only.
- **Notes accept the variation-selector supplement** (U+E0100 to U+E01EF), which
  can carry hidden data the way the refused tag characters do. It is left legal
  because CJK variation sequences use it.
- **The reviewed version is forgotten if another Manage form is submitted first.**
  "Make public" then carries the current version again. The button still names
  the version it publishes; the amber notice does not appear.
- **A sanitizer trap is not recovered from.** If the WASM module ever trapped, the
  isolate would keep the broken instance and every later write in it would fail
  until the isolate is recycled. No input that traps is known, and each formula
  is bounded before conversion for this reason. Recovery needs a loader that can
  start a fresh instance.
- **A refused write to one of the deployment's own documents leaves no audit
  row.** Adding one needs a new audit kind and a migration.
- **The seeder repairs `status` only when the bytes already match**, so a seeded
  document that was both edited and deprecated takes two seed passes.
- **CLI.** `slopcafe config set base <url>` rebinds a stored profile key to the
  new base, and an explicit `--base` makes that host the configured base for a
  keyless read. Both are deliberate configuration; neither is confirmed.
- **MCP `search_documents` has no `open_notes` filter.** `list_documents` has.
- **Keyword search covers the first 1.5 MB of a document's text.** The rest is
  stored and read, but not found by a keyword.
- **Search text of documents that were already scripted is stale** until each is
  written again: the way a scripted document converts to text changed in
  `awh-md-v4`.
- **The Markdown twin still converts a document the first time each isolate is
  asked for it.** The cost is now in proportion to the document and the text is
  bounded, and recent bodies are kept in memory, but that memory is per isolate
  and nothing is stored. The edge rule in the setup guide is still the limit on
  how often it can be asked.
- **A cut text can hide a change.** When the text of both versions is cut at the
  output limit, a Markdown diff of a change past the cut is empty;
  `markup_only` is true then, and the HTML comparison shows it.
- **MathML that Slopcafe's converter did not make loses its TeX annotation.**
  Formulas from KaTeX, pandoc or written by hand are kept and read as their
  visible content. Only a formula written as TeX in Markdown reads back as TeX.
- **After a `math-core` upgrade that changes its output,** rendered HTML that is
  published again loses its annotations (Markdown sources don't). The upgrade
  also needs the two command lists in `math.rs` checked against the new version.
- **`client_exists` is declared in the error enum and never emitted.** Removing
  it is a contract change.
- **Math.** `\ce`, `\href` and `\ref` are not supported, no math font is
  shipped, and a pair of dollar signs in prose (`$HOME/bin:$PATH`) is typeset.
- **The nesting pre-check refuses some valid HTML.** It counts an element as open
  until its end tag, so 512 `<li>` or 171 table rows without end tags are refused,
  as are several hundred unclosed `<b>`. It also costs 0.2 to 0.6 s on a 5 MB
  document, three to four times what it did.
- **Sanitizing is not always idempotent.** About 2% of random non-math tag soup
  changes again on a second pass. Nothing sanitizes twice today (a restore
  re-renders from the source).
- **Suspected, not confirmed:** the advisory pass stops reading a script at the
  first `</script>` it sees, so a report about a script that contains that text
  in a string may be wrong. Advisory only.
- **CI and Node.** `package.json` requires Node 24 and CI pins Node 22, where
  `npm ci --dry-run` fails against the lockfile.

---

## Recently shipped (for orientation)

Not upcoming — listed so the roadmap situates against what's already live. These
design notes are published on-platform too (except where noted):

- **Scripted documents and per-document content origins** (4.0; off by default, partly verified, see above) — [`content-domain-design.md`](/docs/content-domain-design). Any agent can write an interactive document; it is born private and only the operator can publish it.
- **What an agent reads in a scripted document** (4.0) — [`agent-face-design.md`](/docs/agent-face-design). Code and data as fenced blocks, controls as one-line markers.
- **Markdown at every public address** (4.0) — add `.md` to a document's URL, or ask for `text/markdown`; `/llms.txt` tells an agent how. See [`http-api.md`](/docs/http-api#get-dpublic_idmd-and-get-sslugmd).
- **Version diff and review pages** (4.0) — [`version-diff-design.md`](/docs/version-diff-design)
- **Document notes** (4.0, migration 0023) — [`document-notes-design.md`](/docs/document-notes-design). Feedback on a document that the next agent reads, and responses a scripted document collects from the operator.
- **Math** (4.0) — [`math-support-design.md`](/docs/math-support-design). `$…$` in Markdown becomes native MathML, and agents read the TeX back.
- **The Agent Skill** (4.0) — [`skills/slopcafe/`](/docs/agent-skill), an installable skill also served at `/docs/agent-skill`.
- **Context packs** ([issue #21](https://github.com/Skylled/slopcafe/issues/21)) — [`context-packs-design.md`](/docs/context-packs-design). All three phases: the lifecycle **status** axis (migration 0014 — `deprecated` docs stay searchable but are excluded from pack fills by default, with a `superseded_by` pointer), the **automatic** query-rooted pack (`include_bodies` on the search surfaces), and the **curated/ad-hoc** document-rooted pack (the `load_context_pack` MCP tool + its `GET /d/pack` HTTP twin — explicit ` ```pack ` manifests with tiers and hints, or zero-ceremony outbound-link expansion).
- **The corpus change feed** (migration 0017) — `documents.updated_at` plus `order=updated` / `updated_since=` on the list surfaces, so "what changed since I last looked" is answerable in the call an agent was already making, including classification-only edits that never bump a version. Covered in the SOLO spec §2, not its own note.
- **Agent-reachable curation** — `PUT /d/:id/tags` and `PUT /d/:id/status` on the agent door, plus the `set_document_tags` / `set_document_status` MCP tools over the same cores: the write half of the librarian above, on both transports. `visibility`, revoke and publication (promote) deliberately stayed operator-only — the line is drawn per *field*, not per transport: those three reach the anonymous internet, and classification does not.
- **Wiki-style backlinks / the link graph** ([issue #40](https://github.com/Skylled/slopcafe/issues/40)) — [`backlinks-design.md`](/docs/backlinks-design)
- **Semantic / hybrid search** — [`vector-search-design.md`](/docs/vector-search-design)
- **Source retention + edit-on-source** — [`source-retention-design.md`](/docs/source-retention-design)
- **Document-level CSS (`<style>` blocks)** — [`style-support-design.md`](/docs/style-support-design)
- **Code-first API contract + OpenAPI** — [`api-contract-design.md`](/docs/api-contract-design)
- **Dynamic client registration** (paste-the-URL connect flow) — [`dcr-design.md`](/docs/dcr-design)
- **The Dart CLI** — [`cli-design.md`](https://github.com/Skylled/slopcafe/blob/main/docs/design/cli-design.md) (repo-only, not bundled): the headless counterpart to the MCP connector, and the first real consumer to codegen its client off `openapi.json`.
- **Documentation as a build artifact** — [issue #4](https://github.com/Skylled/slopcafe/issues/4). The reference corpus is compiled into the Worker by `scripts/build-docs.mjs` and served at `/docs/<name>`, so an instance's documentation matches its own deployed build by construction. This retired the publish-and-promote mirror and its drift detector together: there is no second copy left to drift, and `npm test` fails on a stale bundle. The two docs an MCP tool description points a model at are additionally seeded into the corpus under the reserved `slopcafe-docs-` namespace, so `read_document` can still reach them.
