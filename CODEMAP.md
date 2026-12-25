# Slopcafe code map

This is the progressive-disclosure entry point for contributors—human or
agent. It answers “where do I start?” without duplicating the repository’s
detailed invariants.

[`CLAUDE.md`](CLAUDE.md) is canonical. Read its relevant topic before changing
behavior, security policy, storage sequencing, or a public contract. This map
routes you to that detail; it does not supersede it.

## Start by task

| If you are changing… | Start here | Contract and verification |
|---|---|---|
| Route dispatch or an HTTP document write | `src/index.ts` | `src/openapi.ts`, `test/openapi.test.mjs`, applicable `test/e2e/*.sh` |
| MCP transport or Apps resources | `src/mcp.ts` | `src/contract.ts`, `test/mcp-errors.test.mjs`, `test/e2e/mcp-*.sh` |
| An MCP tool registration | `src/mcp-tools/<tool>.ts` (one module per tool; `src/mcp.ts` only calls the registrars) | `src/mcp-tool-context.ts`, `src/mcp-tool-fields.ts`, `src/mcp-document-target.ts`, `src/mcp-write-errors.ts`, `src/mcp-apps.ts`, `src/mcp-toolset.ts`, `test/support/mcp-source.mjs`, `test/mcp-*.test.mjs` |
| Short-lived publish credentials | `src/publish-credential.ts` | `src/auth.ts`, migration 0007, `test/auth.test.mjs`, MCP credential-tool tests |
| Document publish/update/edit transaction | `src/document-write.ts` (reads via `src/document-read.ts`, blobs via `src/document-storage.ts`) | `test/e2e/no-op-collapse.sh`, `test/e2e/published-version.sh`, sanitizer tests |
| Slug claims, tombstones, redirects, rename | `src/document-slug.ts` | `src/metadata.ts` (charset + reserved prefix), `test/metadata.test.mjs`, `test/e2e/curation-and-detail.sh` |
| Visibility, promotion, status, tags | `src/document-lifecycle.ts` | `src/access.ts`, `test/e2e/published-version.sh`, `test/e2e/curation-and-detail.sh` |
| Revoke / purge | `src/document-revoke.ts` | `src/document-storage.ts`, `test/e2e/published-version.sh`, `test/e2e/backup-restore.sh` |
| Storage cap or R2 blob keys | `src/document-storage.ts` | `wrangler.toml.example` (`STORAGE_CAP_BYTES`), `test/e2e/backup-restore.sh` |
| Vector sync or backfill | `src/vector-io.ts`, `src/vector-backfill.ts` | `src/vector.ts`, `test/vector.test.mjs`, `docs/design/vector-search-design.md` |
| Audit ledger | `src/audit.ts` | migration 0020, `test/audit.test.mjs`, `test/e2e/audit.sh` |
| Document listing projection or filters | `src/document-listing.ts` | `test/document-listing.test.mjs`, `test/pagination.test.mjs` |
| Search ranking or retrieval | `src/search-core.ts` | `src/search-ranking.ts`, `test/search-ranking.test.mjs`, `test/e2e/curation-and-detail.sh` |
| Context-pack selection or fill | `src/pack-core.ts` | `src/pack.ts`, `test/pack.test.mjs`, `test/e2e/curation-and-detail.sh` |
| Backlinks, outbound links, or link repair | `src/links-core.ts` | write-time sync in `src/document-link-sync.ts`, `test/e2e/curation-and-detail.sh` |
| Public document raw/text/source/links delivery | `src/serve.ts` | `src/served-version.ts`, `docs/security-model.md`, applicable E2E tests |
| Render-wall policy (CSPs, sandbox, opaque 404s, `requireReader`) | `src/serve-policy.ts` | `docs/security-model.md`, `test/cors.test.mjs`, `CLAUDE.md` CSP rules |
| Browser shells, homepage, reading theme | `src/serve-shell.ts` | `src/served-version.ts`, `test/e2e/published-version.sh` |
| Retired-slug 410 / redirect responses | `src/serve-retired-slug.ts` | `src/document-slug.ts`, applicable E2E tests |
| Operator JSON APIs | `src/admin-agents.ts`, `src/admin-documents.ts`, `src/admin-slugs.ts`, `src/admin-maintenance.ts`, `src/admin-oauth.ts` (shared envelope: `src/admin-response.ts`) | `src/openapi.ts`, operator-console callers, applicable E2E tests |
| Operator browser UI | `src/console.ts`, `src/manage.ts` | `src/session.ts`, HTML/CSP rules in `CLAUDE.md` |
| Authentication or authorization | `src/auth.ts`, `src/access.ts`, `src/session.ts`, `src/oauth.ts` | matching unit tests plus `docs/security-model.md` |
| API response shape or error code | `src/contract.ts` | `src/openapi.ts`, `test/contract.test.mjs`, regenerate `openapi.json` when needed |
| Backup/restore | `src/backup-format.ts`, then `src/backup.ts` | `test/backup-format.test.mjs`, `test/e2e/backup-restore.sh` |
| Which host answers what; per-document origins; capability tokens | `src/serve-content.ts`, `src/content-origin.ts`, `src/content-cap.ts` | `docs/design/content-domain-design.md`, `test/content-origin.test.mjs`, `test/content-cap.test.mjs`, `test/serve-content.test.mjs`, `test/e2e/content-domain.sh` |
| Scripted documents in the viewer (link bridge, response bar, runtime prelude; live or preview) | `src/viewer-bridge.ts`, `src/serve-shell.ts`, `src/script-review.ts`; CSPs in `src/serve-policy.ts` | `test/viewer-bridge.test.mjs`, `test/script-review.test.mjs`, `test/e2e/scripted-docs.sh`, `test/e2e/scripted-agents.sh`, `npm run test:browser` |
| The placeholder a credentialed byte read gets for a scripted version | `src/script-withhold.ts` | `test/script-withhold.test.mjs`, `test/e2e/script-profile.sh` |
| The anonymous Markdown twin (`.md`, `Accept: text/markdown`) or `/llms.txt` | `src/serve-markdown.ts`, `src/markdown-twin.ts`, `src/converted-cache.ts`, `src/llms-txt.ts` | `src/served-version.ts`, `test/markdown-twin.test.mjs`, `test/converted-cache.test.mjs`, `test/e2e/markdown-twin.sh` |
| Version diff, or the operator's review pages | `src/document-diff.ts` over `src/diff.ts`; `src/serve-diff.ts`, `src/manage-diff.ts`, `src/review-html.ts` | `docs/design/version-diff-design.md`, `test/diff.test.mjs`, `test/review-html.test.mjs`, `test/review-pages.test.mjs`, `test/e2e/diff.sh` |
| Document notes and saved responses | `src/document-notes.ts`; doors in `src/notes-http.ts`, `src/notes-panel.ts`, `src/mcp-tools/add-document-note.ts` | `src/note-input.ts`, migration 0023, `docs/design/document-notes-design.md`, `test/notes.test.mjs`, `test/e2e/notes.sh` |
| Math | `sanitizer/src/math.rs` | `docs/design/math-support-design.md`, `test/math.test.mjs`, `test/e2e/math.sh` |
| The installable skill or the plugin bundle | `skills/slopcafe/SKILL.md`; `plugin.json`, `mcp.json` | `test/agent-skill.test.mjs`, `test/agent-plugin.test.mjs`, `docs/agent-plugin.md` |
| The command-line client | `cli/lib/src/` | `cli/README.md`, `docs/design/cli-design.md`, `cli/test/` |
| Sanitization or HTML→Markdown conversion | `sanitizer/src/lib.rs`, `sanitizer/src/markdown.rs` | `sanitizer/tests/` (incl. `conformance.rs`), `test/sanitizer-conformance.test.mjs` (release WASM), `skills/publishing.md`, `docs/security-model.md` |

## Runtime flow

When `CONTENT_ORIGIN` is set, `src/serve-content.ts` sees every request first and
answers the content hosts itself; only the app host goes further. Otherwise it
passes everything through.

`src/index.ts` is the Worker entry point. It classifies the request and delegates
to narrowly scoped transport modules. HTTP and MCP writes converge on the same
functions in `src/document-write.ts`; route handlers must not reproduce the
sanitization, storage-cap, R2, D1, link-sync, or vector-sync sequence. The rest
of the former `src/core.ts` is split by concern (issue #72): `document-read.ts`
(H/text/source reads, version history), `document-query.ts` (list, slug lookup),
`document-slug.ts` (claims, tombstones, redirects), `document-lifecycle.ts`
(visibility/promote/status/tags), `document-revoke.ts`, `document-storage.ts`
(cap + blob writer), `document-link-sync.ts` (write-time link rows) and
`vector-backfill.ts`. There is no barrel: import the specific module.

Credentialed read discovery is divided by concern:

- `src/document-listing.ts`: shared projection, row decoding, and filter SQL.
- `src/search-core.ts`: keyword/semantic retrieval and fusion.
- `src/pack-core.ts`: context-pack roots and budgeted body fill.
- `src/links-core.ts`: link-graph reads and repair.

Public HTML delivery is a separate security boundary split by responsibility
(issue #72 phase 4): `src/serve-policy.ts` holds the constants and refusals every
surface must agree on (CSPs, sandbox, opaque 404s, `requireReader`);
`src/serve.ts` delivers bytes/text/source/links; `src/serve-shell.ts` renders the
browser shells; `src/serve-retired-slug.ts` answers retired slugs. All three
import `serve-policy.ts`, never each other's callers. The published/current
pointer decision is centralized in `src/served-version.ts`. The operator JSON
APIs are split the same way — `admin-agents` / `admin-documents` /
`admin-slugs` / `admin-maintenance` over `admin-response.ts`.

## Sources of truth

- Repository behavior and implementation invariants: `CLAUDE.md`.
- Runtime response/data schemas and error codes: `src/contract.ts`.
- HTTP operations: `src/openapi.ts`; `openapi.json` is generated output.
- Which version the anonymous web sees: `src/served-version.ts`.
- MCP tool names and presets: `src/mcp-toolset.ts`.
- Database shape: ordered files under `migrations/`.
- Static authoring/sanitization contract: `skills/publishing.md` plus the Rust
  sanitizer implementation.
- Bundled documentation registry: `scripts/platform-docs.json`.

## Generated files

Do not hand-edit `openapi.json`, `src/generated/platform-docs.ts`, files under
`src/generated/docs/`, or `skills/slopcafe/references/publishing-guide.md`. Use
`npm run build:openapi`, `npm run build:docs` or `npm run build:skill`, then commit the resulting artifacts with their source.

The Dart API client under `cli/lib/api/` is also generated; follow the three-pin
procedure in `CLAUDE.md` when intentionally updating it.

## Verification rule

Run `npm run typecheck` and `npm test` for every structural move. Then run the
specific E2E script named by `CLAUDE.md` whenever the change crosses a D1/R2,
OAuth/MCP, CORS, publication, audit, or backup boundary. A source-only move is
not exempt when tests inspect source placement or generated documentation.

After touching a CSP, a sandbox or the viewer bridge, also run
`npm run test:browser`. It needs Playwright and prints `SKIP` without it, which is
not a pass.
