Title: QL-871: per-version script profile, inert scripted sanitizer, view_document guardrail (PR 3)

**Stacked on PR 87; merge it after PR 87.** This branch merges `feat/ql-871/content-pr2-29b4c555` with a normal merge, so until PR 87 lands this diff includes PR 87's commits. Once PR 87 merges, the remaining diff is only the PR 3 commit.

Implementation PR 3 of QL-871 (`docs/design/content-domain-design.md`, "Proposed implementation plan", item 3). Nothing from 4a or 4b is included. **Everything here is inert: no HTTP, MCP or admin door can select `"scripted"`, and no surface runs script, so production behaves exactly as before on merge.** The only visible changes are new response fields and headers, which read `"static"` for every document.

## What's in it

- **Migration `0022_script_profile.sql`:** adds `versions.script_profile TEXT NOT NULL DEFAULT 'static' CHECK (script_profile IN ('static','scripted'))`, so every existing version is static. It also **rebuilds `audit_events`** to add `script_profile_written` to the kind CHECK, copying all rows over (see the deviations).
- **Scripted sanitizer profile:**
  - New: `sanitize_scripted()` with its own stamp **`ammonia-scripted-v1.0`**. It is the static allowlist plus inline `<script>` and `button`, `input`, `select`/`option`/`optgroup`, `textarea`, `canvas`, `dialog`, with value and presentational attributes only.
  - `<script src>` is never admitted, so nothing external loads. A JS-MIME `type` is dropped (classic script), data blocks (`application/json`, `application/ld+json`, `text/plain`) are kept, and every other type (`module`, `importmap`, `speculationrules`, …) is rewritten to `text/plain`.
  - `on*=`, `<form>` and the URL-scheme rules stay as strict as in the static profile.
  - Static `sanitize()` and `ammonia-v1.8` are byte-identical.
  - `markdown.rs` handles the new elements and bumps the converter to **`awh-md-v3`**: `dialog` is a block, `button` keeps its label, and controls and canvas emit nothing.
- **Write path (`document-write.ts`):**
  - The profile is stored per version.
  - Update and edit **inherit** the current version's profile when none is given. Restore carries the restored version's profile.
  - The profile is part of the **identical-write collapse key**.
  - `script_profile_written` is audited when a version is scripted or the profile changes.
  - `publishDocumentCore` and `updateDocumentCore` gained a trailing optional profile parameter, but no caller passes `"scripted"` yet. That's the hook for 4a and 4b.
- **Read surfaces:**
  - Fields: `DocumentListing.current_script_profile` / `published_script_profile` (this covers list, search, packs, backlinks and the admin detail read), `VersionListing.script_profile`, the `/text` JSON envelope, `/source`, MCP `read_document` (rendered and source representations, plus `include_history` rows), and `view_document`.
  - Headers: **`X-Script-Profile`** names the served version's profile, on `/raw`, `/v/:n/raw`, Bearer `/d/:id` and `/s/:slug`, and `/source`, for both 200 and 304. **`X-Doc-Current-Script-Profile`** names the current version's profile and is sent to credentialed callers only, beside `x-doc-current-version`.
  - Both headers are in `CORS_EXPOSED_RESPONSE_HEADERS`.
- **`view_document` guardrail (two independent halves):**
  - The server sends `content: ""` for a scripted version, with `script_profile: "scripted"` and a model-facing note.
  - The template checks `script_profile` *before* rendering, both in `onToolResult` and in the proxied fetch. It then shows a metadata card ("Open on the web") and never injects scripted H into the srcdoc frame or `#doc-fallback`.
- **Advisories:**
  - In the scripted profile, a kept inline `<script>` is no longer reported as stripped.
  - A dropped `src` and a rewritten `type` are reported.
  - Sparse or empty extracted text produces a `will_not_render` advisory (threshold `SPARSE_TEXT_CHARS = 80`).
- **Backup format v2:** each version record carries `script_profile`. Restore re-renders the source under the record's profile, and H is still never trusted from the file. A v1 file still restores, with its versions as static.
- **Contract `3.1.0` → `3.2.0`** (MINOR, additive). The ledger entry is above `OPENAPI_INFO_VERSION`, and `openapi.json` is regenerated.
- **Docs, in lockstep:**
  - `docs/http-api.md`: a new "Script profiles" section, plus fields, headers, the CORS list, backup v2, the audit kind and the 3.2.0 paragraph.
  - `skills/publishing.md`: a new "Script profiles" section, history fields and `view_document`.
  - MCP descriptions (the keep-list stays green).
  - `CLAUDE.md`: Storage model entry for 0022, the migrations count, the PR 3 summary in the QL-871 bullet, and the collapse key. The file was already over its ~150k limit, so I compressed other bullets; it's now 148.9k characters.
  - `README.md`: the migrations count.
  - The SOLO spec: an as-built note in §5.
  - The design note: an as-built paragraph under item 3.
  - `npm run build:docs` regenerated the bundle.

## Where the code and plan differed (I followed the code)

1. **The contract bump is `3.1.0` → `3.2.0`, not `3.0.2` → `3.1.0`.** PR 87 already took `3.1.0`, so 4a and 4b shift to `3.3.0` and `3.4.0`.
2. **The audit kind needed a table rebuild.** SQLite can't alter the 0020 CHECK, so `0022` recreates `audit_events` (all 11 columns copied, then the index re-created). `test/audit.test.mjs` now reads the newest audit-table migration.
3. **ammonia allows only one `attribute_filter`.** A second one panics in `clean()`. So the scripted `<script type>` rule lives in the static builder's filter, where it's inert because `<script>` is a clean-content tag there; the static bytes are unchanged and the tests pin this.
4. **The plan didn't specify `<script type>` handling.** I chose JS types → dropped, data blocks → kept, and everything else → `text/plain`.
5. **The sparse-text advisory goes in `will_not_render`.** No new advisory array was added.
6. **`view_document` keeps a single envelope shape.** `script_profile` is a new required field, and `content` is `""` for scripted versions rather than becoming optional.
7. **Header audience.** `X-Script-Profile` goes to every caller that passes the `/raw` gate, since it describes bytes that caller can already read. Only `X-Doc-Current-Script-Profile` is credentialed.
8. **Backup restore doesn't emit `script_profile_written`.** It bypasses the write cores, as it already does for every other audit-on-write kind. It does re-render under the record's profile.
9. **Content hosts (multi-origin `serve-content.ts`) don't emit `X-Script-Profile` yet.** The plan lists the Bearer app surfaces, and the scripted CSP on content hosts is 4a's work.
10. **The plan's no-op-collapse test lives in a new `test/e2e/script-profile.sh`.** No document door can create a scripted version yet, so that suite makes one through a v2 backup restore.

## Validation

- `npm run build:wasm`: ok.
- `npx tsc --noEmit`: clean.
- **`npm test` (whole suite): passes.** This includes `cargo test` (154 lib tests, among them 12 new `scripted_tests`) and the bypass corpus (3, including a new scripted-profile pass over the whole corpus plus 10 scripted vectors through both ingresses, with a structural predicate that allows only inert-typed `<script>`). It also includes the advisories, contract, listing, backup-format, audit, cors and mcp-errors suites (7 new guardrail and echo pins), the keep-list, openapi freshness, docs-bundle freshness and lockstep checks.
- `npm run build:openapi` and `npm run build:docs`: regenerated and committed.
- **e2e**, run with a scratch copy of `scripts/run-e2e.sh` that continues past a failing suite. The committed runner stops at the first failure.

| Suite | Passed | Failed |
|---|---|---|
| published-version | 31 | 0 |
| no-op-collapse | 30 | 0 |
| cors | 44 | 0 |
| curation-and-detail | 30 | 0 |
| backup-restore | 88 | 0 |
| **script-profile (new)** | **45** | **0** |
| audit | 36 | 0 |
| oauth | 34 | 0 |
| content-domain (multi-origin) | 73 | 0 |
| mcp-apps | 1 | 35 |
| mcp-toolset | 16 | 18 |

  `backup-restore.sh` now expects format v2.

- **`mcp-apps` and `mcp-toolset` fail before this change too, as PR 87 reported.** I traced the cause: their modern-lane requests don't send the `MCP-Protocol-Version` header, which the current MCP SDK requires, so `/mcp` answers `400` with JSON-RPC error `-32020`. The legacy `initialize` lane answers `200`. Fixing those scripts is a one-header change but outside PR 3, so I left them alone.
- **To cover the new MCP behavior on the wire anyway,** I ran a scratch probe that sends the header. A static `view_document` returned `script_profile: "static"` with its body. After a v2 restore made the same document scripted, `view_document` returned `content: ""`, `script_profile: "scripted"`, `sanitizer_v: "ammonia-scripted-v1.0"` and the scripted note. `read_document` (HTML and source) and the history echoes also reported the profile.

## What Kyle needs to do

- **Apply migration 0022 to the remote D1 before or with the deploy:** `npm run db:migrate:remote`. It adds a defaulted column and rebuilds `audit_events` in place by copying every row; existing audit rows are kept.
- No DNS, Cloudflare, `[vars]` or secret changes. Nothing new to configure; the profile is inert.
- Optional follow-ups, not done here:
  - Re-pin the in-repo Dart CLI to `3.2.0` (`cli/tool/CONTRACT_VERSION` is still `3.0.1`; PR 87 didn't re-pin either).
  - Re-pin `slopcafe_ui`.
  - Fix the `MCP-Protocol-Version` header in `test/e2e/mcp-apps.sh` and `test/e2e/mcp-toolset.sh`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMDt62ZXHx9NdqYscgQ
