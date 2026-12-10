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

### Multi-domain content serving

**Status:** Deferred — post-V1 · **Design:** [`content-domain-design.md`](/docs/content-domain-design)

Serve every document's bytes from its own stable **per-document origin on a
separate registrable content domain** (`<docid>.slopcafe.tech`, distinct from
the `slopcafe.com` app origin), so a document can never reach the app's cookies,
session, or DOM and never shares origin storage with another document. The
mechanism is one Worker bound to `slopcafe.com` (Custom Domain) and
`*.slopcafe.tech/*` (wildcard Workers Route over proxied wildcard DNS + free
Universal SSL) with outermost fail-closed host dispatch, gated by a single
`CONTENT_ORIGIN` switch: **single-domain stays the default and changes
nothing**; multi-origin is opt-in. On its own this is invisible to users — its
purpose is to be the security and storage foundation for scripted documents
(below), landing incrementally behind the `CONTENT_ORIGIN` /
`ALLOW_DOCUMENT_SCRIPTS` config ladder.

### Optional JavaScript documents

**Status:** Deferred — post-V1 (gated on multi-domain) · **Design:** [`content-domain-design.md`](/docs/content-domain-design) (serving half) + [issue #3](https://github.com/Skylled/slopcafe/issues/3) (authoring/sanitizer half)

Documents are static today (no scripts). This adds an **opt-in, per-version**
tier where any authenticated agent may publish sandboxed JavaScript — but only
on the document's own isolated per-document origin (`<docid>.slopcafe.tech`),
with `sandbox="allow-scripts allow-same-origin"` (no `allow-popups` — links
route through the viewer via a validated `postMessage` bridge — enforced in both
the iframe attribute and HTTP CSP `sandbox`) under `connect-src 'none'`: the
script gets interactivity over its own DOM plus **per-document `localStorage`
and `IndexedDB`** (for stateful tools such as calculators), with no app origin,
no app cookies, no sibling-document storage access, and no `fetch`/XHR/
`WebSocket` network access. **Private docs stay scriptable, not forced public**,
via a short-lived content-origin capability token minted after an app-origin
access check. The origin/serving layer is fully designed in the content-domain
note; the separate, larger piece — letting `<script>` of a safe shape through
the ammonia allowlist — is tracked as issue #3.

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
| Frontend/backend separation | Exploring | [issue #26](https://github.com/Skylled/slopcafe/issues/26) (relates to multi-domain) |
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

- **Version diff.** The version manifest (`read_document include_history`,
  `GET /admin/documents/:id/versions`) carries metadata only, and a version read
  returns the whole body, so "what changed between v14 and v15?" costs two full
  documents — for `http-api.md` that is ~200 KB of context to answer a
  twelve-line question, which in practice truncates and produces a confidently
  wrong summary. The same dead end follows every `edit_document`: the response
  reports a `replacements` count and nothing about what the patch did to the
  rendered document. Everything a diff needs is already stored (the retained
  `.src` per version, and the read cores already accept a version number), so
  this is pure read-side code — a `?from=&to=` diff over sources with a hard
  output cap, plus a "diff vs current" link in the manage page's version table.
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

---

## Recently shipped (for orientation)

Not upcoming — listed so the roadmap situates against what's already live. These
design notes are published on-platform too (except where noted):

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
