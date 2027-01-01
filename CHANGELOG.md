# Changelog

All notable changes to Slopcafe are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
The **HTTP API contract** is versioned separately under strict semver via
`info.version` in [`openapi.json`](openapi.json) — see the versioning notes in
[`docs/http-api.md`](docs/http-api.md). This file tracks the project/release as a
whole.

## [4.0.0] - not yet released

API contract `4.0.0`. The version is frozen while the branch is open; it ships
when the branch lands on `main`. The authoritative list of breaks is the ledger
above `OPENAPI_INFO_VERSION` in [`src/openapi.ts`](src/openapi.ts).

**One document, two faces:** a rendered page for people and Markdown for agents,
at the same address, with notes going back the other way.

### Before you deploy
- Apply migration `0023_document_notes.sql`.
- Re-pin API clients once. The CLI in this repository is already at `4.0.0`.
- Add an edge rate limit for `/d/*` and `/s/*`: the Markdown twin converts a whole
  document on each anonymous request
  ([`docs/cloudflare-setup.md` §13](docs/cloudflare-setup.md)).
- Scripted documents stay off unless you set `CONTENT_ORIGIN` and
  `ALLOW_DOCUMENT_SCRIPTS`. Their isolation is verified in Chromium 159 only.
  Firefox, Safari, mobile browsers and a real Cloudflare zone are unverified, and
  no independent security review has been done. Read
  [the non-guarantees](docs/security-model.md#explicit-non-guarantees) first.

### Breaking
1. **`GET /d/:id` and `GET /s/:slug` answer in Markdown when `Accept` names
   `text/markdown`.** *Remedy:* don't ask for Markdown if you want HTML.
   Wildcards and a missing `Accept` are unchanged.
2. **A byte read with `Authorization` of a scripted version returns a script-free
   placeholder** (`X-Script-Withheld: 1`). *Remedy:* send
   `X-Accept-Script-Profile: scripted` if you will isolate the script yourself;
   otherwise read `/text`.
3. **Asking for a scripted document while scripts are off is
   `409 scripts_disabled`**, was `400 bad_request`. *Remedy:* handle the new code.
4. **An agent's update that omits the script profile inherits `scripted`**; it used
   to be stored `static`. *Remedy:* a pipeline that writes content derived from
   untrusted input sends `X-Doc-Script-Profile: static` explicitly. While scripts
   are off, an update that would inherit `scripted` is `409 scripts_disabled`, for
   the operator too. *Remedy:* send `static`, or turn scripts on.
5. **`$…$` and `$$…$$` in Markdown are math.** *Remedy:* write a literal pair as
   `\$…\$`. Stored versions keep their bytes until they are rewritten.

### Added: scripted documents
- **Agents can publish documents that run inline JavaScript**, through
  `POST`/`PUT /d` (`X-Doc-Script-Profile`) and MCP (`script_profile`). An agent's
  scripted document is always born private, and only the operator's promote puts a
  scripted version in front of the public.
- **An agent's scripted version runs as a preview until the operator publishes it.**
  The script runs, but with no saved data, links or responses, and the page says so.
  Publishing a private document's version turns them on and leaves it private. A
  version the operator wrote is live at once.
- **Scripted bytes carry a CSP `sandbox` outside multi-origin mode too**, on `/raw`
  and `/v/:n/raw`. Static documents' headers are unchanged.
- Documents on their own origin are denied Picture-in-Picture, fullscreen and
  autoplay.
- **Scripted documents read as text.** The Markdown of one shows its controls with
  their starting values, its data blocks and its scripts as code
  (**`awh-md-v4`**). A document whose text only exists after its script runs is
  reported in `will_not_render`.
- **Scripted renders send `Connection-Allowlist: (response-origin)`**, which stops
  WebRTC and connection hints in Chromium 152 and later. Other browsers ignore it.
- `npm run test:browser` runs the isolation checks in a real Chromium.

### Added: reading
- **A public document's Markdown at its own address:** `/d/:id.md`, `/s/:slug.md`,
  or `Accept: text/markdown`. No key, always the published version, and the same
  404 as the page for anything private.
- **`GET /llms.txt`**, and an `llms` pointer in `/healthz`.
- **Math** as native MathML converted when the document is written; no script, font
  or image is loaded. A presentation-only MathML subset joins the allowlist
  (**`ammonia-v1.9`**, **`ammonia-scripted-v1.1`**), agents read formulas as TeX,
  and a formula that can't be typeset is shown as TeX and reported
  ([`math-support-design.md`](docs/design/math-support-design.md)).

### Added: reviewing and notes
- **Version diff:** `GET /d/:id/diff`, MCP `read_document diff_from`, and diff and
  source pages on the Manage page. By default it compares the published version
  with the newest one. The review pages show invisible and bidirectional
  characters, compare with an empty document while nothing is published
  (`from=0` elsewhere), and say when a text diff leaves out a markup change
  (`unshown_markup`).
- **Document notes** (migration 0023): `GET`/`POST /d/:id/notes`, the
  `add_document_note` tool (the twelfth), a Manage panel, a dashboard count and an
  `open_notes` filter. Agents close a note by answering it; only the operator can
  dismiss or delete one. A scripted document can offer an answer to save, and only
  the signed-in operator can save it, in two steps on the viewer's own controls.
  Backup format v3 carries notes. A capped read shows the operator's open notes
  first. A note needs a visible character, and direction-control and Unicode tag
  characters are refused. The audit row for a deleted note names its author.
- **Publishing guards:** the "Make public" button names the version it publishes,
  carries the one you reviewed, and refuses if a newer one arrived. The JSON
  route takes the same guard as `expected_version`.
- `WriteResponse` carries `visibility` and `published_version`.

### Added: command-line client
- `read` takes a document URL and needs no key for a public document. The key is
  only ever sent to the configured base.
- New `diff` and `notes` commands, `--open-notes` and `--script-profile` filters,
  and `--script-profile` on `publish`, `update` and `edit`.
- A write that readers can't see yet says so, and withheld scripted HTML is an
  error, never a saved file (`--accept-scripted` opts in).
- Terminal control characters in server text are shown, not obeyed.
- Pinned to contract `4.0.0`; the new commands and keyless reads need a 4.0 server.

### Added: for agents
- **An installable Agent Skill** at `skills/slopcafe/`, valid against the Agent
  Skills specification. Its reference guide is generated from
  `skills/publishing.md` by `npm run build:skill`, and every deployment serves its
  `SKILL.md` at `/docs/agent-skill`.
- **A draft Agent Plugin bundle** at the repository root (`plugin.json`,
  `mcp.json`), not yet validated against the published specification; see
  [`docs/agent-plugin.md`](docs/agent-plugin.md).

### Fixed
- **The deployment's own documents are read-only to agents.** An agent's content,
  tags or status write to a `slopcafe-docs-` document is the new
  `403 reserved_document`. The operator, the seeder and notes are unaffected.
- **Turning scripts off also stops new scripted versions.** The switch now covers
  every update and edit, not only those that ask for `scripted`.
- **The `ETag` of a withheld read is not accepted as `If-Match`.** It is a `400`
  that says how to get a usable version number.
- **A very large document no longer fails to publish with a 500.** D1 refuses a
  value over 2,000,000 bytes, and the search-index row rides the same batch as the
  version. The index now holds the first 1.5 MB of the text; the document is
  stored and read whole.
- **The documentation seeder can't publish an agent's edit.** It promotes a seeded
  document only after proving its content, format, profile and metadata match the
  build.
- **Converting a document to Markdown costs in proportion to its size.** The text
  is limited to twice the HTML plus 64 KiB and says so when it is cut
  (`[document text elided: …]`), short table rows are no longer padded to the
  widest one, and every pass over the input is linear, the parse included (a
  list control with thousands of options used to cost their square). The public
  Markdown address also keeps recently converted bodies in memory, consulted only
  after the access check.
- **Unmatched brackets in a formula's table cells and environments are counted**
  before it is typeset, so a short formula can't take seconds to convert.
- **A formula's TeX is kept only if it is the formula shown.** A TeX annotation in
  submitted MathML stays when Slopcafe's converter makes the same MathML from it,
  and is dropped otherwise, so agents and people read the same formula.
- A code block, table or heading right after a rule or an empty heading at the start
  of a document starts its own line in the Markdown.
- "Reset saved data" works on a private page that has been open for a while.
- A form route sent something other than a form answers 400, not 500.
- **The nesting pre-check follows the parser more closely.** Markup that the
  parser nests one level per repeat could pass it as shallow (a formatting tag
  whose end tag arrives where the parser ignores it, an HTML element left open
  inside SVG or MathML text), and a small document of that kind then cost seconds
  before the exact check refused it. Those are refused early now. The check still
  counts an unclosed `<li>`, `<td>` or `<b>` as open, so write the end tags.

### Security

- **ammonia 4.1.9 → 4.1.11** (QL-813, RUSTSEC-2026-0716; our allowlist never
  admitted the `<set>` element it needs). The URL-scheme filter now also covers
  `cite` on `<blockquote>`, `<q>`, `<ins>` and `<del>`, so the sanitizer stamps
  move to **`ammonia-v1.10`** and **`ammonia-scripted-v1.2`**. Stored versions
  keep the bytes they were written with until they are next written.

## Before 4.0 (contract 2.x and 3.x)

Released from `main` without a tagged project release.

### Security
- **Dependency advisories cleared** (QL-813). Sanitizer: ammonia 4.1.2 → 4.1.9
  (stays on the 4.1 line) and pulldown-cmark 0.13.4 → 0.13.6, clearing
  RUSTSEC-2021-0157/0158, RUSTSEC-2026-0193/0213/0373/0414/0433/0533. The new
  ammonia escapes `<`/`>` in attribute values, so the sanitizer stamp moves to
  **`ammonia-v1.8`** (allowlist unchanged). npm: zod ^4.6.6, the miniflare
  `undici` override 7.30.1, the `@hono/node-server` override ^2.1.6, and a lock
  refresh for hono, body-parser and qs; `npm audit` reports 0 vulnerabilities.

### Changed
- **Documentation is now a build artifact, served at `/docs/<name>`** (#4). The
  reference corpus used to be *mirrored* onto the running platform as ordinary
  documents by `scripts/doc-web.mjs` — an agent key, a byte-exact PUT, and a
  separate operator promote, all driven by hand. That made a stale live copy a
  representable state (which is why a drift *detector* had to exist) and made
  every runtime pointer at a doc — `/healthz`'s `docs` field, the MCP tool
  descriptions that tell a model what to read — a claim about whether someone
  had run a script on *that* instance. Documentation about the code is a build
  artifact of the code, like `openapi.json`: `scripts/build-docs.mjs` now
  renders every doc registered in `scripts/platform-docs.json` at build time
  (`predeploy`), and the Worker serves it. A fresh fork serves complete,
  accurate docs on its first deploy with no credentials and no ritual, and
  `npm test` fails on a stale bundle.
  - `scripts/doc-web.mjs` and `scripts/doc-web-map.json` are **deleted**;
    `scripts/platform-docs.json` replaces the map and carries no per-instance
    `public_id`s, so the registry is identical on every deployment.
  - Sanitizer bumped to **`ammonia-v1.7`**: `/docs` and `/docs/<name>` join
    `/d/` and `/s/` as on-platform paths for the new-tab pass, since they are
    served under `frame-ancestors 'none'` and an in-frame click would blank the
    render frame.
  - `/healthz`'s `docs` pointer and three MCP tool descriptions now name
    surfaces this build actually serves, rather than documents that happened to
    exist in the origin deployment.

### Added
- **Corpus backup + restore** (#9). `GET /admin/backup` streams one
  cursor-paginated NDJSON page of the whole corpus — agents, key hashes,
  OAuth-client bindings, documents, versions **with both R2 blobs inline**, link
  rows, slug tombstones — and `POST /admin/restore` verifies (the default) or
  applies a page. Restore re-asserts recorded identity (`public_id`s, ids,
  version numbers, timestamps) so shared links survive a disaster, re-derives
  every live version's render from its **source** through the current sanitizer
  (the file's HTML is never trusted; a bad `source_sha256` is `corrupt`; no
  source is `source_unavailable`), mints fresh R2 keys, never releases a slug
  tombstone, and rejects a page whole if any line fails schema validation.
  Console twin on the Maintenance page (download link + upload form).
  Same-deployment disaster recovery only — portability is deferred. Contract:
  additive under `3.0.0` (`BackupRecord`, `RestoreReport`); proven by
  `test/e2e/backup-restore.sh`.
- **`GET /docs`, `GET /docs/:name`, `GET /docs/:name/raw`** — the bundled
  documentation. `Accept: text/markdown` on `/docs/:name` returns the source, so
  an agent can ingest a doc as context. Public, anonymous, indexable.
- **`POST /admin/docs/seed`** (operator) — runs a seeding pass and reports each
  doc's outcome. An MCP agent cannot fetch an HTTP route, so the two docs a tool
  description *instructs* a model to read are also published into the corpus,
  under the reserved `slopcafe-docs-` slug namespace. Seeding is automatic
  (latched once per isolate off `/mcp`) and idempotent; this route is the
  immediate lever and the diagnostic.
- **Reserved slug namespace `slopcafe-docs-`.** Any writer — agent **or
  operator** — claiming a slug with that prefix is refused with
  `422 invalid_slug` (`reason: "reserved_prefix"`). Contract bumped to `2.4.0`.

> **Operator action required on upgrade.** If your corpus already holds a slug
> starting with `slopcafe-docs-`, the seeder will overwrite that document's
> content on the next deploy — rename it first. If you previously mirrored the
> docs corpus as documents, those rows are now orphaned: nothing updates them,
> and an agent searching the corpus will find both them and the bundled pages.
> Revoke them, and release their tombstones if you want the names free.

### Fixed
- **`/` no longer 404s forever on a forked deployment** (#55). The homepage
  document's `public_id` was a constant in `src/serve.ts` naming a document in
  the origin deployment's database, so every fork served an opaque 404 at `/`
  that only a source edit + redeploy could clear — and with `GET /d` being
  `requireReader`-gated, a fresh operator had no anonymous way to find an id to
  point it at. It's now the optional `HOMEPAGE_PUBLIC_ID` var, and an unset,
  malformed, missing, revoked, or non-public id renders a short
  "<brand> is running" placeholder (200, `noindex`) instead of a 404.

> **Operator action required on upgrade.** An existing deployment that relied
> on the old constant must add its homepage document's id to `wrangler.toml`
> before the next deploy, or `/` will serve the placeholder:
>
> ```toml
> [vars]
> HOMEPAGE_PUBLIC_ID = "<the 22-char public_id>"
> ```

### Changed
- **`GET /` no longer returns 404** in any case (contract change, hence the
  major): an unconfigured homepage is a normal state, not an error. Reflected
  in `openapi.json`.
- **The repo ships `slopcafe-*` infrastructure defaults.** `wrangler.toml.example`
  and both setup guides now create `slopcafe` (Worker), `slopcafe-docs` (R2 and
  Vectorize) and `slopcafe-meta` (D1) instead of the original `agent-web-host-*`
  code-name. **Existing deployments are unaffected** — `wrangler.toml` is
  gitignored, so nothing renames itself on upgrade; this only changes what a new
  fork provisions.
- **`npm run db:*` and `test/e2e/*.sh` address D1 by its `META` binding** instead
  of by resource name, so they run unmodified in any deployment. Previously a fork
  that renamed its database had to patch `package.json` — a tracked file — and
  then carried that conflict on every upstream pull.
- Example environment variables in the publishing and connector guides are now
  `SLOPCAFE_BASE` / `SLOPCAFE_KEY`, matching what `scripts/doc-web.mjs` and the
  CLI actually read (was `AGENT_WEB_HOST_URL` / `AGENT_WEB_HOST_KEY`).
- The OpenAPI document is titled "Slopcafe HTTP API".

The `awh_` credential prefix, the `awh_session` / `awh_csrf` cookies and the
`awh-*` version stamps are deliberately **unchanged**: those are wire format and
cache/version identity, not branding, and renaming them would invalidate live
keys and sessions.

## [1.0.0] - 2026-06-09

First public release. The repository is now open source (Apache-2.0) and the HTTP
API contract is frozen at `1.0.0` under strict semver.

A single Cloudflare Worker that lets authenticated agents publish HTML at
unguessable URLs: humans click the URL and get a sandboxed render under a strict
CSP, agents `GET` the same URL with their key and get raw sanitized HTML. One
deployment, one domain — writes and reads never cross an origin boundary.

### Publishing & reads
- Publish / update / read / revoke documents by unguessable `public_id`
  (`POST/PUT/GET/DELETE /d/:id`), with content-negotiated reads: sandboxed shell
  for browsers, raw sanitized HTML for credentialed agents.
- HTML sanitization in-process via Ammonia (Rust → WASM); source HTML retained
  alongside the sanitized output.
- Per-document version history with operator restore and agent read-only access;
  conditional GET (`If-None-Match` → `304`) on the render path.
- Per-document public/private visibility gate; operator-renamable slugs with
  retire-and-redirect on revoke (retired slugs never released).
- Rich social link previews (Open Graph), description normalization, and
  `robots` noindex controls.

### Discovery
- Hybrid semantic search over documents via Vectorize + Workers AI embeddings,
  with reciprocal-rank fusion.
- Context packs — curated and ad-hoc — surfaced through search and the
  `load_context_pack` tool; a document lifecycle/status axis.

### Agent & operator interfaces
- MCP server at `/mcp` (OAuth or `awh_` bearer) — eight tools, all with
  structured `outputSchema`.
- OAuth 2.0 authorization-code flow with inline TOFU consent, bind-or-mint agent
  identity at approval, and optional Dynamic Client Registration.
- Operator admin API and a browser-based operator console at `/admin/console`.
- Code-first OpenAPI 3.1 spec generated from the Zod contract (`src/contract.ts`),
  served live at `/openapi.json` and committed at the repo root with a CI
  freshness gate.

### Storage & ops
- Cloudflare D1 (metadata), R2 (append-only sanitized bytes), KV (OAuth grants /
  tokens), Vectorize (semantic index), Workers AI (embeddings).
- Designed to sit in Cloudflare's low/free tiers at personal scale.

> **Scope.** Single-operator, single-tenant by design: one `OPERATOR_TOKEN`, one
> deployment, trust shared fleet-wide. Multi-tenant isolation is a deliberate v1
> non-goal — see [`docs/design/action-plan-v1.md`](docs/design/action-plan-v1.md).

[1.0.0]: https://github.com/Skylled/slopcafe/releases/tag/v1.0.0
