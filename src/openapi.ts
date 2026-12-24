// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * src/openapi.ts — Phase 2 of docs/design/api-contract-design.md.
 *
 * Turns the Zod source of truth (src/contract.ts) into an OpenAPI 3.1 document.
 * Two halves:
 *
 *   1. A schema REGISTRY — every wire shape from contract.ts registered with a
 *      stable id, so `z.toJSONSchema()` emits one named `#/components/schemas/X`
 *      per shape (and `$ref`s between them) instead of inlining copies. That is
 *      what makes a generated client get one `DocumentListing` class, not four
 *      anonymous ones (design §2.3).
 *
 *   2. A route REGISTRY — one entry per HTTP route in the verified route table
 *      (docs/design/api-contract-phase2-routes.md), carrying method/path/auth/request/
 *      responses. `buildOpenApiDocument()` walks it and assembles `paths`.
 *
 * Deliberately a thin, standalone-ish module: its only heavy dep is the
 * contract schemas + zod. It does NOT import D1/R2/WASM, so the build script
 * (`scripts/build-openapi.mjs`) and `test/openapi.test.mjs` run it under the
 * Node strip-types runner.
 *
 * We use a DEDICATED `z.registry()` rather than `z.globalRegistry` so emitting
 * the spec has no global side effects (nothing else in the Worker calls
 * `z.toJSONSchema(globalRegistry)`, but a private registry keeps it that way and
 * makes the component set explicit + ordered here).
 *
 * The OpenAPI doc can only PARTLY model some routes — content-negotiated reads
 * (`GET /d/{id}`, `/s/{slug}`), the HTML/UI surfaces, the JSON-RPC `/mcp`, and
 * the OAuth-library endpoints. Those get minimal entries + a prose `description`;
 * the behavioral contract stays in docs/http-api.md (design §6).
 */
import { z } from "zod";
import {
  AddNoteResponseSchema,
  AndroidAssetLinksResponseSchema,
  AppleAppSiteAssociationResponseSchema,
  BackfillResponseSchema,
  BackupRecordSchema,
  ClearSlugRedirectResponseSchema,
  CreateOAuthClientResponseSchema,
  CreateUnboundOAuthClientResponseSchema,
  DeleteNoteResponseSchema,
  DeleteOAuthClientResponseSchema,
  ListOAuthClientsResponseSchema,
  OAuthClientSummarySchema,
  PruneOAuthClientsResponseSchema,
  DiffSideSchema,
  DocumentDiffResponseSchema,
  DocumentLinksResponseSchema,
  DocumentNoteSchema,
  DocumentListingSchema,
  DocumentStatusSchema,
  ErrorBodySchema,
  HealthzResponseSchema,
  ListAgentKeysResponseSchema,
  ListAgentsResponseSchema,
  LinksBackfillResponseSchema,
  SeedPlatformDocsResponseSchema,
  ListDocumentsResponseSchema,
  ListNotesResponseSchema,
  ListVersionsResponseSchema,
  MintAgentKeyResponseSchema,
  OrphanDocumentsResponseSchema,
  OutboundLinkSchema,
  PackDocumentSchema,
  PackInfoSchema,
  PackOmittedSchema,
  PackResponseSchema,
  PackRootSchema,
  PromoteResponseSchema,
  PruneKeysResponseSchema,
  AuditEventSchema,
  AuditKindSchema,
  ListAuditResponseSchema,
  ReadSourceResponseSchema,
  ReadTextResponseSchema,
  RedirectTargetSchema,
  ReleaseSlugTombstoneResponseSchema,
  ResolveNoteResponseSchema,
  RestoreReportSchema,
  RestoreResponseSchema,
  RevokeAgentResponseSchema,
  RevokeKeyResponseSchema,
  RevokeResponseSchema,
  SearchDocumentsResponseSchema,
  SearchHitSchema,
  SetDocumentSlugResponseSchema,
  SetDocumentStatusResponseSchema,
  SetDocumentTagsResponseSchema,
  SetDocumentVisibilityResponseSchema,
  SetSlugRedirectResponseSchema,
  SlugRejectSchema,
  SourceFormatSchema,
  VersionListingSchema,
  VisibilitySchema,
  WriteResponseSchema,
} from "./contract.js";

// ============================================================================
// Component registry — the named #/components/schemas the doc exposes
// ============================================================================

/**
 * The canonical version of the published contract (semver — see design §14).
 * Stable as of `1.0.0` (cut at the public launch): strict semver applies —
 * PATCH for doc/clarification-only edits, MINOR for additive/backward-compatible
 * shape changes, MAJOR for any break (removed/retyped field, changed code/status).
 *
 * `3.0.0` — SHIPPED. The window opened 2026-09-03 on branch `mcp-2026-07-28`
 * and CLOSED 2026-09-05 when that branch merged to `main` AS the v3.0.0 release.
 * Strict per-change semver is back in force: the next break is `4.0.0` (and
 * opens its own window, run the same way), additive changes bump MINOR,
 * doc-only edits bump PATCH. While the window was open, breaks accumulated
 * under the single frozen `3.0.0` (applying the per-change rule literally
 * mid-window produced a wrong `3.0.0` cut in 2026-07 that had to be walked back
 * across seven files) — that reasoning expired at the merge, exactly as it did
 * for `2.0.0` below. Consumers re-pinned ONCE at the landing: the in-repo CLI
 * is on `3.0.0` (`cli/tool/CONTRACT_VERSION`); `slopcafe_ui` re-pins from
 * `main`'s `openapi.json`. Migrate the remote D1 (through 0020) BEFORE the
 * first v3 deploy.
 *
 * THE `3.0` LEDGER — what `3.0.0` means to a consumer moving up from `2.x`.
 * Breaks, in the order they were made:
 *
 *   (none — the HTTP contract carried no break; `3.0.0` was spent on the MCP
 *   surface, which is outside this document: the 2026-07-28 protocol line,
 *   MCP Apps, and STRICT input objects on `update_document`/`edit_document`
 *   (a stale `document_slug` is now rejected rather than silently stripped).
 *   The HTTP wire moving from `2.4.0` to `3.0.0` is therefore additive-only.)
 *
 * Additive since `2.4.0` (no ledger entry needed):
 *   `GET /admin/audit` + its console page `GET /admin/console/audit` (issue #62,
 *   migration 0020) — the append-only operator audit ledger. Two new routes and
 *   two new components (`AuditEvent`, `ListAuditResponse`); no existing shape,
 *   status or error code moved, and nothing agent-reachable changed. Every
 *   recorded event is a side effect of an act the API already performed.
 *
 *   `POST /admin/keys/prune` + its console form twin `POST /admin/console/
 *   keys/prune` (issue #13) — a new route, no existing shape moved. Operator
 *   housekeeping only: hard-deletes `agent_keys` rows already rejected by
 *   `authenticateAgent` (expired ephemeral publish credentials past their
 *   TTL, or long-revoked keys past an operator-supplied `older_than_days`).
 *   New `PruneKeysResponse` component; new `bad_request` shapes are already
 *   members of the existing `ErrorBody` union (no new error code).
 *   `current_author_kind` / `current_author_id` / `current_author_name` on
 *   `DocumentListing` (hence `SearchHit` and `PackDocument`) and on the MCP
 *   `read_document` default envelope (issue #58) — the CURRENT VERSION's
 *   writer (migration 0013's `versions.author_kind`/`author_agent_id`),
 *   distinct from the existing birth-time `created_by_*` trio, which
 *   single-tenant trust (any active agent key can overwrite any document)
 *   makes an increasingly stale trust signal the longer a document survives.
 *   Lets a bulk list/search/pack caller weight trust — operator-written vs.
 *   an unfamiliar agent id — without a per-document `include_history` round
 *   trip. All three are REQUIRED-but-nullable on `DocumentListing` (same
 *   "not omittable" rule as `current_version_at`): null together on a
 *   revoked document (the version join misses); `current_author_id`/
 *   `current_author_name` are additionally null for an operator-written
 *   version. No field removed or retyped, no status/code moved.
 *   `current_author_client_id` on `DocumentListing` (hence `SearchHit` and
 *   `PackDocument`) and on the MCP `read_document` envelope, plus
 *   `author_client_id` on `VersionListing` (hence `ListVersionsResponse`,
 *   i.e. `GET /admin/documents/{public_id}/versions`) and on the MCP
 *   `read_document` `include_history` entry — issue #63, migration 0019's
 *   `versions.author_client_id`. Which OAuth CLIENT authorized a write, a
 *   grain the `current_author_id` agent id cannot reach once one agent is
 *   bound to more than one client (the reason issue #37 was closed wontfix:
 *   `UNIQUE(oauth_clients.agent_id)` was the only per-client provenance
 *   there was). Stamped from the provider-validated authorization request at
 *   consent, carried on `AwhProps` and the write-path `Author`. Nullable and
 *   REQUIRED on both listing shapes (the "not omittable" rule again); null
 *   for an operator write, a static `awh_`-bearer write, a revoked document
 *   (the version join misses), and every version predating the column, which
 *   is deliberately not backfilled. Additive: no field removed or retyped,
 *   no status or code moved, and no access decision touched — the column is
 *   attribution, and nothing reads it to authorize anything.
 *   `GET /admin/backup` + `POST /admin/restore` + the console upload twin
 *   `POST /admin/console/restore` (issue #9) — the corpus backup (streamed
 *   NDJSON, cursor-paginated, both R2 blobs inline per version) and the
 *   operator-only raw-row restore that re-asserts recorded identity and
 *   re-renders every live version from its source. Two new components,
 *   `BackupRecord` (the file's per-line union) and `RestoreReport`; no
 *   existing shape moved, no new error code (`bad_limit`/`bad_cursor`/
 *   `bad_request`/`too_large` are all existing members of `ErrorBody`).
 *   Two new routes, `GET /.well-known/assetlinks.json` (Android App Links)
 *   and `GET /.well-known/apple-app-site-association` (iOS Universal Links,
 *   issue #50) — both anonymous, both OFF unless the matching `APP_LINKS_*`
 *   [var]s are configured on this deployment, in which case they 404 exactly
 *   like an unmatched route. No existing route, field, or code touched; the
 *   triage note on the issue itself ("`/.well-known/*` is intercepted by the
 *   OAuth provider") was wrong — only its own two `oauth-*` paths are.
 *
 * ---------------------------------------------------------------------------
 * FROZEN HISTORY BELOW — the `2.x` line. `2.0.0` was the previous breaking
 * window (merged to `main` 2026-07-25, `b94c49a`); `2.1.0`–`2.4.0` were the
 * additive releases on top of it. Leave it; a `4.0.0` window opens its own.
 * ---------------------------------------------------------------------------
 *
 * SINCE `2.0.0`:
 *   `2.3.0` — additive, and mostly TRANSPORT rather than shape: cross-origin
 *     (CORS) support for a browser client on a separate origin, off unless the
 *     `CORS_ALLOWED_ORIGINS` [var] is set (src/cors.ts). No route, status code,
 *     error code or request/response body changed; what moved is which response
 *     HEADERS a cross-origin caller may read, and the fact that eligible routes
 *     now answer an `OPTIONS` preflight. The preflight is deliberately NOT
 *     modelled as per-route `OPTIONS` operations below: it is answered by a
 *     wrapper before dispatch, is identical for every eligible route, and
 *     spelling it out would double the operation count of this document to
 *     describe one uniform transport rule — the prose in `info.description` and
 *     docs/http-api.md carries it instead. Credentials are never allowed
 *     cross-origin (no `Access-Control-Allow-Credentials`), so the cookie
 *     session stays same-origin-only and bearer auth is the only cross-origin
 *     door. One genuine shape addition rides along: `HealthzResponse` gains a
 *     `cors` diagnostic block AND finally declares the `openapi`/`docs`/`mcp`
 *     discovery pointers it has emitted, undeclared, since the discovery block
 *     shipped — the schema said `additionalProperties: false` while the handler
 *     sent three more fields, so this corrects a spec that was wrong rather than
 *     merely incomplete.
 *   `2.2.0` — additive: the `visibility` and `publication` query filters on the
 *     two document LIST surfaces (`GET /d`, `GET /admin/documents`), the two
 *     SEARCH surfaces (`GET /d/search`, `GET /admin/documents/search`), and MCP
 *     `list_documents`. No response shape moved. `?visibility=public&
 *     publication=pending` is the review queue — the public documents whose
 *     newest version has not been promoted — which previously required paging
 *     the whole corpus and comparing `published_ver` to `current_ver` client-
 *     side. An unknown value for either is `400 bad_request` (the migration-0017
 *     precedent for enum-valued params, not a new error code), so nothing in the
 *     `ErrorBody` union changed. Note `publication` EXCLUDES revoked rows in both
 *     directions — the one filter on this surface that does, because revoke nulls
 *     both pointers and a dead row has no publication state to report.
 *   `2.1.0` — additive: `unchanged` on the write/edit responses (hence on the
 *     MCP write/edit envelopes). It carries a BEHAVIORAL change that is worth
 *     more attention than its MINOR classification suggests: `PUT /d/:id` — and
 *     every door that delegates to the same core (MCP `update_document` /
 *     `edit_document`, `PUT /admin/documents/:id`, restore) — now COLLAPSES a
 *     write whose source bytes, title, description, tags and slug all match what
 *     the document already holds. Such a call returns `200` with
 *     `unchanged: true` and `version` naming the version that was already there,
 *     having stored nothing. A successful write is therefore no longer a
 *     guarantee that the version number advanced. This is additive rather than
 *     breaking because no field changed type, no status or code moved, and the
 *     collapsed response describes the document's true state — but a consumer
 *     that counted versions to detect change, or asserted `v+1` after a write,
 *     must read `unchanged` instead. Publish is never collapsed.
 *
 * THE LEDGER — what `2.0.0` means to a consumer moving up from `1.x`. Breaks,
 * in the order they were made:
 *
 *   1. `DELETE /d/:id` is idempotent on an already-revoked document: `200` and a
 *      re-run purge where it used to `404`. Re-issuing the revoke is the
 *      documented recovery from a partial R2 purge, so telling the operator a
 *      retry was pointless left unsanitized `.src` bytes resident forever.
 *   2. `GET /d/:id/revoke` narrowed to operator-only — it read D1 up front and
 *      branched 200-vs-404 on existence, an oracle for exactly the private
 *      documents `/d/:id` hides.
 *   3. `GET /s/:slug` answers `410` where it answered `200`, for a retired slug.
 *   4. `/d/:id/text`, `/source` and `/links` answer their `404` as a JSON error
 *      body instead of `text/plain`, making the most common failure the one a
 *      JSON client could not parse.
 *   5. `GET /d/:id/raw` — and the shell, slug and homepage surfaces rendering the
 *      same bytes — serves a PUBLIC document's `published_ver`, not its
 *      `current_ver` (issue #43 / migration 0018). Same URL, same credential,
 *      DIFFERENT BYTES and a different `ETag` the moment an agent has written a
 *      version the operator has not promoted. A client that cached v3 re-reads
 *      v2, and the `ETag` it would have replayed as `If-Match` on the next
 *      `PUT /d/:id` now names the published version and earns a `412`. The
 *      replacement preflight is the `x-doc-current-version` response header on
 *      `/raw` (credentialed callers only). A deliberate security change, not a
 *      regression — see src/served-version.ts.
 *   6. `PUT /d/:id` answers `403 slug_locked` where it answered `200`, for an
 *      agent-authored slug change or clear on a PUBLIC document. A public slug is
 *      ~60 characters of agent-chosen text on an anonymous surface, so it moved
 *      into the operator-only class `visibility` already occupied.
 *   7. `POST /admin/documents/:id/restore` and `POST /admin/documents/:id/promote`
 *      answer `404 version_not_found` where they answered `404 not_found`, and
 *      the `version` context field moves off `ErrorBody`'s `not_found` member
 *      onto the new one, where it is REQUIRED. Same status class; the break is
 *      the discriminant. Folding "no such document" and "no such version of it"
 *      onto one code made the difference a field's PRESENCE — invisible to a
 *      client switching on `error` — and forced `not_found` to declare an
 *      optional `version` no other emitter ever set. A consumer switching on
 *      `error` adds one arm; one reading `not_found.version` must move to
 *      `version_not_found.version`. Safe to distinguish because both routes are
 *      behind `requireOperator`, and the agent door has surfaced this exact
 *      token through MCP `read_document` all along — see contract.ts.
 *
 * Everything else in the window is additive and needs no ledger entry — most
 * recently `POST /admin/documents/:id/promote` (+ the `PromoteResponse`
 * component), `published_ver` + `published_source_sha256` on `DocumentListing`
 * (hence on `SearchHit` and `PackDocument`), `is_published` + `source_sha256` on
 * `VersionListing`, the `slug_locked` member of `ErrorBody`, the declared
 * `version` context on `source_unavailable` (restore has emitted it, undeclared,
 * since before contract.ts existed), `GET /admin/documents/{public_id}`, and the
 * `set_document_tags` / `set_document_status` MCP tools.
 *
 * CONSUMERS RE-PIN ONCE, AT THIS LANDING. The in-repo CLI has done so
 * (`cli/tool/CONTRACT_VERSION` = `2.0.0`); out-of-repo consumers (the Flutter
 * app `slopcafe_ui`) re-pin from here: `cp openapi.json <consumer>/openapi.json`
 * + its contract-version marker, then regenerate (see the cli/ bullet in
 * CLAUDE.md for the three-pin procedure).
 *
 * A consumer doing optimistic concurrency MUST move its preflight to
 * `x-doc-current-version`, falling back to the `ETag` when that header is absent
 * (correct for a private document, and for any server predating this contract).
 * Re-pinning alone does NOT do this — it is hand-written client code, and a
 * client that keeps preflighting from the `ETag` will `412` on every public
 * document with unpublished work.
 */
/**
 * 3.0.1 (2026-09-06) — PATCH, documentation only. The MCP surface withdrew the
 * post-publish inline preview (the three content-write tools no longer link the
 * MCP Apps viewer template) and moved `view_document` out of the default
 * toolset, opt-in via `?toolset=full`. Neither is represented in this spec — no
 * route, schema, status code or content type moved — so the bump records the
 * prose change and nothing more.
 */
/**
 * 3.0.2 (2026-11-21) — PATCH, representation only (QL-813). The zod 4.4 -> 4.6
 * security upgrade changed how the Zod -> JSON Schema emitter spells a union of
 * primitive types: `{"anyOf":[{"type":"string"},{"type":"null"}]}` is now
 * `{"type":["string","null"]}` (same for the scalar-union `detail` values on
 * `AuditEvent`). The two spellings validate exactly the same instances, so no
 * route, field, status code or content type moved; a code generator may emit
 * different-looking (equivalent) code, so a consumer re-pin is optional.
 */
/**
 * 3.1.0 (2026-12-10) — MINOR, additive (QL-871 implementation PR 2). The
 * `HealthzResponse` gains a required `content_origin` block reporting the
 * per-document content-origin config ladder (mode, misconfiguration code, the
 * two public origins). Behavior is
 * config-gated and OFF by default: with `CONTENT_ORIGIN` unset nothing else on
 * the wire moves. With it set, `GET /d/:id/raw` and `GET /d/:id/v/:n/raw` on the
 * app origin become Bearer-only and gain a bare CSP `sandbox` — described in the
 * route prose, since a deployment-config switch is not a schema change. (The
 * design note's PR plan assigned 3.1.0 to PR 3; strict per-change semver gives
 * it to the first additive change, so PR 3 takes the next minor.)
 */
/**
 * 3.2.0 (2026-12-10) — MINOR, additive (QL-871 implementation PR 3). Every
 * version gains a per-version `script_profile` (`"static" | "scripted"`,
 * migration 0022), surfaced as new REQUIRED response fields:
 * `DocumentListing.current_script_profile` / `published_script_profile` (hence
 * `SearchHit`, `PackDocument`, backlinks), `VersionListing.script_profile`,
 * and `script_profile` on the `/text` JSON and `/source` envelopes. New
 * response headers `X-Script-Profile` (the served version's profile, on `/raw`,
 * `/v/:n/raw`, the Bearer `/d/:id` and `/s/:slug` byte paths and `/source`) and
 * credentialed-only `X-Doc-Current-Script-Profile` (current_ver's, beside
 * `X-Doc-Current-Version`), both CORS-exposed. Backup format v2 (per-version
 * `script_profile`; v1 files still restore, as static). One new audit kind,
 * `script_profile_written` — an exhaustive `AuditKind` switch adds a case.
 * Nothing can SELECT `scripted` yet (operator door: 4a; agent doors: 4b) and no
 * surface runs script, so every existing document reads `"static"`. (The
 * design plan's numbering shifts by one: it assigned 3.1.0 to this PR, and 4a
 * now takes 3.3.0, 4b 3.4.0.)
 */
/**
 * 3.3.0 (2026-12-10) — MINOR, additive (QL-871 implementation PR 4a). Scripted
 * documents become RENDERABLE and the OPERATOR door can write them:
 *   - `POST /admin/documents` and `PUT /admin/documents/:id` accept an optional
 *     `script_profile` (`"static" | "scripted"`; omitted → static on create,
 *     inherited from the current version on update). `"scripted"` is a 400
 *     `bad_request` unless rung 3 (`ALLOW_DOCUMENT_SCRIPTS`) is on.
 *   - `WriteOk` (hence every write envelope, HTTP and MCP) gains a REQUIRED
 *     `script_profile` echo.
 *   - New error code `scripted_version_requires_promote` (409, context
 *     `version`) on `POST /admin/documents/:id/visibility` — an exhaustive
 *     `ErrorCode` switch adds a case.
 *   - `GET /d` and `GET /admin/documents` take `?script_profile=static|scripted`.
 *   - `HealthzResponse.content_origin` gains a REQUIRED `document_scripts`.
 * Content-origin behavior (the scripted CSP + sandbox, the runtime prelude,
 * `GET <doc origin>/d/:id/reset`) is config-gated and described in prose. The
 * agent doors stay closed until 4b (3.4.0).
 */
/**
 * 4.0.0 — THE `4.0` BREAKING WINDOW IS OPEN (opened 2026-12-24 on the
 * scripted-documents integration branch; NOT yet shipped). Run exactly like the
 * `3.0` window: the version is FROZEN at `4.0.0` until the branch lands on
 * `main`, every BREAK is a numbered ledger entry below (in the order made), and
 * every additive change goes on the "Additive since 3.3.0" list. Nobody bumps
 * the constant per change while the window is open. Consumers re-pin ONCE, at
 * the landing (the cli/ three-pin procedure in CLAUDE.md).
 *
 * THE LEDGER — what `4.0.0` means to a consumer moving up from `3.x`. Breaks,
 * in the order they were made:
 *
 *   1. `GET /d/{public_id}` and `GET /s/{slug}` negotiate on `Accept`. A request
 *      that NAMES `text/markdown` (or `text/x-markdown`) at a quality no lower
 *      than HTML's now gets `text/markdown` (the Markdown twin, see below),
 *      where it used to get the `text/html` shell or, with a credential, the
 *      `text/html` bytes; that request's 404/410 is the JSON envelope instead
 *      of an HTML card or plain text. Wildcards, `text/html` and an absent
 *      `Accept` are unchanged. Remedy: don't ask for Markdown if you want HTML.
 *
 *   2. A credentialed byte read of a SCRIPTED version returns a static
 *      placeholder by default (QL-871 fail-safe). `GET /d/{public_id}`,
 *      `GET /s/{slug}`, `GET /d/{public_id}/raw` and
 *      `GET /d/{public_id}/v/{n}/raw`, sent with `Authorization`, used to return
 *      the stored HTML, `<script>` included. They now do so only when the
 *      request sends `X-Accept-Script-Profile: scripted`; otherwise the 200 is a
 *      small script-free page naming the viewer URL, marked
 *      `X-Script-Withheld: 1`, under its own `ETag: "v<n>-withheld"`. Static
 *      versions, `/text`, `/source` and MCP reads are unchanged.
 *
 *   3. Asking for `"script_profile": "scripted"` on `POST /admin/documents` or
 *     `PUT /admin/documents/{public_id}` while the deployment has document
 *     scripts off is now `409 scripts_disabled`, was `400 bad_request`. An
 *     unknown `script_profile` value is still `400 bad_request`.
 *
 *   4. An AGENT write that omits the profile now INHERITS `scripted` (`PUT
 *     /d/{public_id}`, MCP `update_document` / `edit_document`). In 3.3.0 it was
 *     silently stored `static`, with the scripts stripped. A pipeline that
 *     writes content derived from untrusted input should send
 *     `X-Doc-Script-Profile: static` explicitly. Inheritance holds only while
 *     the deployment runs scripts: with them off, an update or edit whose
 *     profile RESOLVES to `scripted`, sent or inherited, is `409
 *     scripts_disabled`, on the agent and the operator doors alike (3.3.0
 *     accepted an inherited one from the operator). Remedy: send `static`, or
 *     have the operator turn scripts on. Restoring an old version still works.
 *
 *   5. `$…$` / `$$…$$` IN MARKDOWN IS MATH. No route, field or status changes,
 *      but the meaning of a `text/markdown` body does: a dollar-delimited span
 *      that used to publish as literal text now publishes as MathML, on
 *      `POST /d`, `PUT /d/:id`, the operator write doors, restore, and the MCP
 *      write tools. Dollar amounts and shell variables stay text by rule
 *      (docs/http-api.md, "Math in Markdown"); a literal pair that does match
 *      is written `\$…\$`. Stored versions keep their bytes until rewritten.
 *
 * ADDITIVE SINCE 3.3.0 (no ledger entry needed):
 *
 *   - `GET /d/{public_id}.md` and `GET /s/{slug}.md`: the anonymous-readable
 *     Markdown twin of the document page. Same access rule and same SERVED
 *     version as `/raw`, its own ETag space, YAML front matter on top.
 *   - `GET /d/{public_id}` and `GET /s/{slug}` non-404 responses send
 *     `Vary: Accept, Authorization, Cookie`; the shells (and `GET /`, when a
 *     homepage document is configured) send `Link: <….md>; rel="alternate";
 *     type="text/markdown"`.
 *   - Scripted renders on a document's own origin send
 *     `Connection-Allowlist: (response-origin)` (not an app-origin response, and
 *     nothing in the generated document changes).
 *   - `GET /llms.txt`: static plain-text orientation for agents; and a REQUIRED
 *     `llms` pointer to it in `HealthzResponse`.
 *   - Request header `X-Accept-Script-Profile` and response header
 *     `X-Script-Withheld` on the byte reads in ledger entry 2 (both in the CORS
 *     lists). The placeholder's `ETag` is not a base for a write: `If-Match:
 *     "v<n>-withheld"` is the `400 bad_request` it always was, with a message
 *     naming the way out.
 *   - Agents can write scripted documents: request header `X-Doc-Script-Profile`
 *     on `POST /d` and `PUT /d/{public_id}` (in the CORS request list), and an
 *     optional `script_profile` input on MCP `publish_document` and
 *     `update_document`. An agent's scripted document is always born private.
 *   - New error code `scripts_disabled` (409, no context fields) on every write
 *     door. An exhaustive `ErrorCode` switch adds a case.
 *   - New error code `reserved_document` (403, no context fields; an exhaustive
 *     `ErrorCode` switch adds a case). A document whose live slug is in the
 *     reserved `slopcafe-docs-` namespace is maintained by the deployment, so it
 *     is read-only to AGENTS: `PUT /d/{public_id}`, `PUT /d/{public_id}/tags`,
 *     `PUT /d/{public_id}/status`, and MCP `update_document`, `edit_document`,
 *     `set_document_tags`, `set_document_status`. Notes on it, and every
 *     operator door, are unaffected.
 *   - `WriteResponse` gains REQUIRED `visibility` and `published_version`
 *     (nullable), hence so does every HTTP write and restore envelope. The MCP
 *     write envelopes already had both.
 *   - The Markdown of a SCRIPTED version (`/d/:id/text`, `/s/:slug/text`, packs,
 *     MCP `read_document`) now carries its scripts and data blocks as fenced
 *     code and its controls as `[input …]` markers, where it used to omit them
 *     (`converter_v` / `X-Converter-Version`: `awh-md-v3` → `awh-md-v4`). No
 *     schema change, and an ordinary static version's text is byte-identical (the
 *     exceptions are listed at `converter_version()`, sanitizer/src/lib.rs). The
 *     `will_not_render` entry for sparse scripted text is reworded and now
 *     starts `body built by script`; entries are prose, never a discriminant.
 *   - Version diff. New credentialed route `GET /d/{public_id}/diff` (`from`,
 *     `to`, `representation`, `format`) returning the new component
 *     `DocumentDiffResponse` (member `DiffSide`): a bounded unified diff between
 *     two versions of one document. Its errors are existing codes with existing
 *     context (`bad_request`, `not_found`, `version_not_found`,
 *     `source_unavailable`). New operator HTML pages
 *     `GET /d/{public_id}/manage/diff` and `GET /d/{public_id}/manage/source`.
 *     MCP `read_document` gains the optional input `diff_from` and the optional
 *     output object `diff`, which replaces `content` when asked for. The `412`
 *     message of `PUT /d/{public_id}` names the diff URL. No existing field,
 *     status or code moved.
 *     Version `0` on the `from` side (`?from=0`, MCP `diff_from: 0`) is an empty
 *     document, so the whole text shows as added; the operator page compares
 *     with it by default while nothing is published. The REQUIRED boolean
 *     `unshown_markup` (on the response and on MCP `diff`) says that a Markdown
 *     diff leaves out a change to styling, attributes or structure.
 *   - `POST /admin/documents/{public_id}/visibility` accepts an optional
 *     `expected_version`: when going public would publish the current version
 *     (nothing published yet), it publishes that version or answers `412
 *     precondition_failed`. The manage form sends the same guard as
 *     `reviewed_version`. Omitting it keeps the previous behaviour.
 *   - Document notes (migration 0023), a credentialed return path from a
 *     document's readers. New routes `GET`/`POST /d/{public_id}/notes`,
 *     `POST /d/{public_id}/respond` (operator browser session only),
 *     `POST /admin/documents/{public_id}/notes/{note_id}/resolve` and
 *     `DELETE /admin/documents/{public_id}/notes/{note_id}`. New REQUIRED
 *     `DocumentListing` fields `open_notes_for_agent`, `open_notes_for_operator`
 *     and `last_note_at` (hence `SearchHit`, `PackDocument`, backlinks). New
 *     filter `?open_notes=for_agent|for_operator` on both list and both search
 *     routes. New error codes `invalid_note`, `note_already_resolved`,
 *     `note_not_found`, `notes_full` (context `limit`) and new audit kind
 *     `document_note_deleted`: an exhaustive `ErrorCode` or `AuditKind` switch
 *     adds cases. No anonymous response mentions notes. Backup format v3
 *     (`document_note` records, `BackupDocumentRecord.note_count`, footer
 *     `document_notes`, `RestoreOutcome.kind` `document_note`); v1 and v2 files
 *     still restore. Every list of notes carries `notes_untrusted: true`
 *     (`ListNotesResponse`; MCP `read_document` under `include_notes`). A
 *     `replace` restore keeps a live document's existing notes when the page's
 *     notes for it are incomplete (`notes_kept` on the document outcome). The
 *     Manage page's form twin is `POST /d/{public_id}/manage/notes`. On MCP: the
 *     tool `add_document_note` (in the default, `author` and `full` toolsets),
 *     `read_document`'s optional `include_notes`, and `list_documents`' optional
 *     `open_notes`. `include_notes` returns the operator's open notes first, then
 *     the rest, each newest first; the HTTP list is newest first throughout.
 *     `invalid_note` covers a body with no visible character, and
 *     direction-control or Unicode tag characters in `body` or `data`. The
 *     `document_note_deleted` event's `detail` is `note_id`, `via`, `author_kind`
 *     and, for an agent's note, `author_agent_id`.
 *   - Keyword search indexes the first 1.5 MB of a document's text. A larger
 *     document used to fail to publish (`500`); it now stores and reads whole.
 *   - Every Markdown conversion is limited to twice the HTML plus 64 KiB. A text
 *     that reaches it ends with a `[document text elided: …]` line, still `200`.
 *   - Math output (the input half is ledger entry 5). Rendered HTML may contain
 *     MathML (`<math>` and the presentation subset in sanitizer/src/math.rs);
 *     every Markdown read returns a formula as its TeX, `$…$` or `$$…$$`; a
 *     document without math converts byte-identically. `will_not_render[]`
 *     reports formulas that could not be typeset, `stripped[]` a removed
 *     `<math>`, `<annotation-xml>`, or a TeX `<annotation>` that isn't the
 *     formula's own. Stamps: `sanitizer_v` `ammonia-v1.9` /
 *     `ammonia-scripted-v1.1`, `converter_v` `awh-md-v4`.
 *   - Which scripted versions render live (page behaviour; no schema, status or
 *     code moved). A scripted version an agent wrote and the operator has not
 *     published renders as a preview: opaque sandbox, no saved data, no viewer
 *     bridge (src/script-review.ts). Outside multi-origin mode the byte reads of
 *     a SCRIPTED version add the viewer's flags as a CSP `sandbox`; a static
 *     version's headers are unchanged. Content-origin responses also deny
 *     `picture-in-picture`, `fullscreen` and `autoplay`.
 */
export const OPENAPI_INFO_VERSION = "4.0.0";

/** The server URL baked into the committed openapi.json (overridable per-request). */
export const DEFAULT_SERVER_URL = "https://slopcafe.com";

const registry = z.registry<{ id: string }>();
const idOf = new Map<z.ZodType, string>();

/** Register a schema as a named component and remember its id for `$ref`s. */
function named<T extends z.ZodType>(id: string, schema: T): T {
  registry.add(schema, { id });
  idOf.set(schema, id);
  return schema;
}

// Order here is cosmetic only — components are sorted alphabetically on emit.
// Enums first (small, shared), then models, then wire-response shapes.
named("Visibility", VisibilitySchema);
named("SourceFormat", SourceFormatSchema);
named("SlugReject", SlugRejectSchema);
named("DocumentStatus", DocumentStatusSchema);
named("RedirectTarget", RedirectTargetSchema);
named("OutboundLink", OutboundLinkSchema);
named("DocumentListing", DocumentListingSchema);
named("SearchHit", SearchHitSchema);
named("VersionListing", VersionListingSchema);
named("PackInfo", PackInfoSchema);
named("PackRoot", PackRootSchema);
named("PackDocument", PackDocumentSchema);
named("PackOmitted", PackOmittedSchema);
named("PackResponse", PackResponseSchema);
named("WriteResponse", WriteResponseSchema);
named("RevokeResponse", RevokeResponseSchema);
named("ReadSourceResponse", ReadSourceResponseSchema);
// These three were contract.ts's "MCP-only" envelopes until the operator/agent
// HTTP twins landed: `ReadTextResponse` is now the `Accept: application/json`
// branch of GET /d/:id/text (+ the /s/:slug/text twin), and ListVersions/Restore
// back GET /admin/documents/:id/versions + POST .../restore. Registering them
// here is what makes a generated client share ONE VersionListing class with the
// manage-page shape instead of re-deriving it.
named("ReadTextResponse", ReadTextResponseSchema);
named("ListVersionsResponse", ListVersionsResponseSchema);
named("RestoreResponse", RestoreResponseSchema);
named("DocumentLinksResponse", DocumentLinksResponseSchema);
named("DiffSide", DiffSideSchema);
named("DocumentDiffResponse", DocumentDiffResponseSchema);
named("OrphanDocumentsResponse", OrphanDocumentsResponseSchema);
named("LinksBackfillResponse", LinksBackfillResponseSchema);
named("SeedPlatformDocsResponse", SeedPlatformDocsResponseSchema);
named("ListDocumentsResponse", ListDocumentsResponseSchema);
named("SearchDocumentsResponse", SearchDocumentsResponseSchema);
named("HealthzResponse", HealthzResponseSchema);
named("AndroidAssetLinksResponse", AndroidAssetLinksResponseSchema);
named("AppleAppSiteAssociationResponse", AppleAppSiteAssociationResponseSchema);
named("ListAgentsResponse", ListAgentsResponseSchema);
named("ListAgentKeysResponse", ListAgentKeysResponseSchema);
named("MintAgentKeyResponse", MintAgentKeyResponseSchema);
named("RevokeAgentResponse", RevokeAgentResponseSchema);
named("RevokeKeyResponse", RevokeKeyResponseSchema);
named("PruneKeysResponse", PruneKeysResponseSchema);
// The audit ledger (migration 0020 / issue #62). `AuditEvent` is registered in
// its own right, not inlined into the list wrapper, so a generated client gets
// ONE row class it can hold in a list.
named("AuditEvent", AuditEventSchema);
named("ListAuditResponse", ListAuditResponseSchema);
named("SetDocumentVisibilityResponse", SetDocumentVisibilityResponseSchema);
named("SetDocumentSlugResponse", SetDocumentSlugResponseSchema);
named("SetDocumentStatusResponse", SetDocumentStatusResponseSchema);
named("SetDocumentTagsResponse", SetDocumentTagsResponseSchema);
// The publication act (migration 0018), and the immediate sibling of
// SetDocumentVisibilityResponse above: visibility opens the door, this picks the
// bytes behind it. A two-field acknowledgement rather than a WriteResponse
// because nothing was written — only which existing version faces outward.
named("PromoteResponse", PromoteResponseSchema);
named("BackfillResponse", BackfillResponseSchema);
// The corpus backup (issue #9): BackupRecord is the NDJSON file's per-line
// union (the export streams it, the restore validates every line against it);
// RestoreReport is POST /admin/restore's 200/207 body.
named("BackupRecord", BackupRecordSchema);
named("RestoreReport", RestoreReportSchema);
named("SetSlugRedirectResponse", SetSlugRedirectResponseSchema);
named("ClearSlugRedirectResponse", ClearSlugRedirectResponseSchema);
named("ReleaseSlugTombstoneResponse", ReleaseSlugTombstoneResponseSchema);
named("CreateOAuthClientResponse", CreateOAuthClientResponseSchema);
named("CreateUnboundOAuthClientResponse", CreateUnboundOAuthClientResponseSchema);
named("OAuthClientSummary", OAuthClientSummarySchema);
named("ListOAuthClientsResponse", ListOAuthClientsResponseSchema);
named("PruneOAuthClientsResponse", PruneOAuthClientsResponseSchema);
named("DeleteOAuthClientResponse", DeleteOAuthClientResponseSchema);
named("DocumentNote", DocumentNoteSchema);
named("ListNotesResponse", ListNotesResponseSchema);
named("AddNoteResponse", AddNoteResponseSchema);
named("ResolveNoteResponse", ResolveNoteResponseSchema);
named("DeleteNoteResponse", DeleteNoteResponseSchema);
named("ErrorBody", ErrorBodySchema);

// The search 200 is shape-switched by ?include_bodies: the plain hit list, or
// the context-pack envelope. Registered as a named union so the route's 200
// $refs one component whose members $ref the two real shapes.
const SearchOrPackResponseSchema = z.union([SearchDocumentsResponseSchema, PackResponseSchema]);
named("SearchOrPackResponse", SearchOrPackResponseSchema);

function refFor(schema: z.ZodType): { $ref: string } {
  const id = idOf.get(schema);
  if (!id) throw new Error("openapi: schema not registered as a component");
  return { $ref: `#/components/schemas/${id}` };
}

/** Emit `components.schemas` from the registry, stripped of JSON-Schema noise. */
function buildComponentSchemas(): Record<string, unknown> {
  const { schemas } = z.toJSONSchema(registry, {
    uri: (id) => `#/components/schemas/${id}`,
  }) as { schemas: Record<string, Record<string, unknown>> };
  const out: Record<string, unknown> = {};
  // Sort alphabetically so the committed file is stable regardless of
  // registration order, and drop the per-schema `$schema`/`$id` keys (OpenAPI
  // components don't carry them; `$ref`s resolve by the components map key).
  for (const id of Object.keys(schemas).sort()) {
    const { $schema, $id, ...rest } = schemas[id]!;
    void $schema;
    void $id;
    out[id] = rest;
  }
  return out;
}

// ============================================================================
// Security schemes (3) — the credential mechanisms a client wires up
// ============================================================================

const SECURITY_SCHEMES = {
  // `Authorization: Bearer <token>` — covers the agent `awh_` key (Door B) AND
  // the operator token (admin/revoke). Same header mechanism; which token a
  // route accepts is in its `security` + summary.
  ApiKeyBearer: {
    type: "apiKey",
    in: "header",
    name: "Authorization",
    description:
      "Bearer token in the Authorization header: `Authorization: Bearer awh_<key>` " +
      "for an agent key, or `Authorization: Bearer <OPERATOR_TOKEN>` for operator-only " +
      "routes. (OpenAPI models the header mechanism; the two token kinds differ only " +
      "in which routes accept them.)",
  },
  // The `/mcp` connector path (Door A) — OAuth 2.1 authorization-code + PKCE.
  OAuthBearer: {
    type: "oauth2",
    description: "OAuth 2.1 authorization-code + PKCE flow used by the /mcp connector door (Door A).",
    flows: {
      authorizationCode: {
        authorizationUrl: "/authorize",
        tokenUrl: "/token",
        scopes: {},
      },
    },
  },
  // The operator browser session — a signed `awh_session` cookie. Mutating
  // (cookie-authed) requests must additionally send `X-CSRF-Token`.
  CookieSession: {
    type: "apiKey",
    in: "cookie",
    name: "awh_session",
    description:
      "Operator browser session: the signed `awh_session` cookie. Cookie-authed " +
      "mutating requests must also send the `X-CSRF-Token` header (value from the " +
      "readable `awh_csrf` cookie).",
  },
} as const;

// Security requirement presets (each array element is an OR alternative; an
// empty object `{}` means "no credential required").
type SecurityRequirement = Record<string, string[]>;
const SEC: Record<string, SecurityRequirement[]> = {
  none: [],
  agent: [{ ApiKeyBearer: [] }],
  agentOptional: [{}, { ApiKeyBearer: [] }],
  // Any authenticated reader — an agent key OR the operator (Bearer token or
  // browser-session cookie); anonymous is refused. The credentialed READ
  // ingestion surfaces (/text, /source, /s/:slug/text) honor operator ≥ agent,
  // so unlike `agent` they also accept the operator cookie. Same value as
  // `operator`, kept distinct in name because the INTENT differs (these are not
  // operator-only — agents are the primary consumer).
  reader: [{ ApiKeyBearer: [] }, { CookieSession: [] }],
  operator: [{ ApiKeyBearer: [] }, { CookieSession: [] }],
  operatorOptional: [{}, { CookieSession: [] }],
  mcp: [{ ApiKeyBearer: [] }, { OAuthBearer: [] }],
  oauthLibrary: [],
};

// ============================================================================
// Route registry — one entry per route in the verified route table
// ============================================================================

type Json = Record<string, unknown>;

/** A single response: status + description + an optional body descriptor. */
type Resp = {
  status: number;
  description: string;
  body?:
    | { json: z.ZodType } // application/json referencing a registered component
    | { error: true } // application/json ErrorBody
    | { html: true }
    // ONE status, TWO content types, chosen by the request's `Accept` — the
    // /text routes' content negotiation. This is exactly what OpenAPI's
    // per-response `content` map is for, so it needs no second status entry.
    | { markdownOrJson: z.ZodType }
    | { markdown: true }
    | { htmlOrMarkdown: true } // the document page and its negotiated Markdown twin
    | { plain: true }
    | { javascript: true }
    // Newline-delimited JSON: a streamed page whose every line is one
    // instance of the named record component (the corpus backup).
    | { ndjson: z.ZodType }
    | { openapi: true }; // the OpenAPI doc itself (this endpoint)
};

type RouteParam = {
  name: string;
  in: "query" | "header";
  required?: boolean;
  description: string;
  schema?: Json;
};

type Route = {
  method: "get" | "post" | "put" | "delete";
  path: string; // OpenAPI path template with {curly} params
  tag: string;
  summary: string;
  security: Array<Record<string, string[]>>;
  params?: RouteParam[];
  requestBody?: Json;
  responses: Resp[];
};

// -- response helpers ---------------------------------------------------------

const ok = (schema: z.ZodType, description: string, status = 200): Resp => ({
  status,
  description,
  body: { json: schema },
});
const created = (schema: z.ZodType, description: string): Resp => ok(schema, description, 201);
const err = (status: number, description: string): Resp => ({
  status,
  description,
  body: { error: true },
});
const html = (status: number, description: string): Resp => ({
  status,
  description,
  body: { html: true },
});
/** A markdown read that also answers JSON when the caller sends `Accept: application/json`. */
const markdownOrJson = (status: number, description: string, schema: z.ZodType): Resp => ({
  status,
  description,
  body: { markdownOrJson: schema },
});
const markdown = (status: number, description: string): Resp => ({
  status,
  description,
  body: { markdown: true },
});
const htmlOrMarkdown = (status: number, description: string): Resp => ({
  status,
  description,
  body: { htmlOrMarkdown: true },
});
const plain = (status: number, description: string): Resp => ({
  status,
  description,
  body: { plain: true },
});
const javascript = (status: number, description: string): Resp => ({
  status,
  description,
  body: { javascript: true },
});
const empty = (status: number, description: string): Resp => ({ status, description });
/** A streamed NDJSON page — one `schema` record per line. */
const ndjson = (status: number, description: string, schema: z.ZodType): Resp => ({
  status,
  description,
  body: { ndjson: schema },
});

// -- request-body helpers -----------------------------------------------------

/** A raw document upload — text/html OR text/markdown, sanitized server-side. */
const rawDocumentBody = (): Json => ({
  required: true,
  description: "Raw document bytes. `text/html` is sanitized; `text/markdown` is parsed then sanitized.",
  content: {
    "text/html": { schema: { type: "string" } },
    "text/markdown": { schema: { type: "string" } },
  },
});

const jsonBody = (schema: Json, required = true): Json => ({
  required,
  content: { "application/json": { schema } },
});

/** An NDJSON upload (the restore body): one BackupRecord per line. */
const ndjsonBody = (description: string): Json => ({
  required: true,
  description,
  content: {
    "application/x-ndjson": {
      schema: { type: "string", description: "Newline-delimited JSON — one `BackupRecord` (components.schemas.BackupRecord) per line." },
    },
  },
});

/** A no-JS file-upload form (multipart), for the console's restore twin. */
const multipartBody = (properties: Json, required: string[] = []): Json => ({
  required: true,
  content: {
    "multipart/form-data": {
      schema: { type: "object", properties, ...(required.length ? { required } : {}) },
    },
  },
});

const formBody = (properties: Json, required: string[] = []): Json => ({
  required: true,
  content: {
    "application/x-www-form-urlencoded": {
      schema: { type: "object", properties, ...(required.length ? { required } : {}) },
    },
  },
});

// -- common parameter fragments ----------------------------------------------

const PAGINATION_PARAMS: RouteParam[] = [
  {
    name: "limit",
    in: "query",
    description: "Page size (default 50, max 200).",
    schema: { type: "integer", minimum: 1, maximum: 200 },
  },
  {
    name: "cursor",
    in: "query",
    description: "Opaque base64url cursor from a prior page's `next_cursor`.",
    schema: { type: "string" },
  },
];

const WRITE_METADATA_HEADERS: RouteParam[] = [
  { name: "X-Doc-Title", in: "header", description: "Document title. Omit to derive from the first <h1>; empty to re-derive.", schema: { type: "string" } },
  { name: "X-Doc-Description", in: "header", description: "Short description. Omit/empty for none.", schema: { type: "string" } },
  { name: "X-Doc-Tags", in: "header", description: "Comma-separated tags ([A-Za-z0-9_-]; invalid chars stripped).", schema: { type: "string" } },
  { name: "X-Doc-Slug", in: "header", description: "Unique slug /^[a-z0-9](?:[a-z0-9_-]{0,62}[a-z0-9])?$/. Invalid→422, in use→409.", schema: { type: "string" } },
  {
    name: "X-Doc-Script-Profile",
    in: "header",
    description:
      "Script profile of the version being written. Omitted: `static` on create, INHERITED from the current " +
      "version on update (send `static` explicitly for content derived from input you don't control). " +
      "`scripted` keeps inline classic <script> + interactive controls; a scripted create is always born " +
      "private. Unknown value → 400; `scripted`, sent or inherited, while the deployment has document scripts off → 409 scripts_disabled.",
    schema: { type: "string", enum: ["static", "scripted"] },
  },
  { name: "X-Content-SHA256", in: "header", description: "Optional byte-exact integrity check (64-hex, optional `sha256:` prefix) over the raw body.", schema: { type: "string" } },
];

/** The scripted-bytes opt-in (src/script-withhold.ts) on the Bearer byte reads. */
const ACCEPT_SCRIPT_PROFILE_PARAM: RouteParam = {
  name: "X-Accept-Script-Profile",
  in: "header",
  description:
    "Send `scripted` to receive a scripted version's stored HTML, `<script>` included. Without it a " +
    "credentialed read of a scripted version returns a static placeholder (`x-script-withheld: 1`). " +
    "Send it only if you never render the bytes outside an isolated origin.",
  schema: { type: "string", enum: ["scripted"] },
};

const STATUS_FILTER_PARAM: RouteParam = {
  name: "status",
  in: "query",
  description:
    "Filter by lifecycle status (migration 0014). Omit to include everything — deprecated docs " +
    "are then included and marked per row. Invalid value → 400 bad_status.",
  schema: { type: "string", enum: ["active", "deprecated", "archived"] },
};

/**
 * The two publication-axis filters (migrations 0011 + 0018), shared by both
 * document LIST surfaces and both SEARCH surfaces. Together they answer the
 * operator's review-queue question — "which public documents are readers seeing
 * stale bytes for?" — in ONE request: `?visibility=public&publication=pending`.
 * Without them a consumer had to page the whole corpus and compare
 * `published_ver` to `current_ver` per row.
 *
 * Neither discloses anything: every caller of these surfaces is credentialed
 * (agent key or operator) and both values already ride every listing row. And
 * neither grants anything — flipping visibility and moving the publication
 * pointer are operator-only writes on entirely different routes.
 */
const VISIBILITY_FILTER_PARAM: RouteParam = {
  name: "visibility",
  in: "query",
  description:
    "Filter by anonymous readability (migration 0011). Omit for both. Invalid value → 400 bad_request.",
  schema: { type: "string", enum: ["public", "private"] },
};

const PUBLICATION_FILTER_PARAM: RouteParam = {
  name: "publication",
  in: "query",
  description:
    "Filter on the publication pointer vs the newest version (migration 0018). `pending` = " +
    "`published_ver IS NOT current_ver` (a public doc owed a promote; on a private doc this also " +
    "covers never-published). `current` = the published version is the newest, so a promote would " +
    "be a no-op. REVOKED DOCS MATCH NEITHER (revoke nulls both pointers). Combine with " +
    "`visibility=public` for the review queue. Invalid value → 400 bad_request.",
  schema: { type: "string", enum: ["pending", "current"] },
};

const OPEN_NOTES_FILTER_PARAM: RouteParam = {
  name: "open_notes",
  in: "query",
  description:
    "Only documents with at least one unresolved note (migration 0023): `for_agent` = a human left " +
    "something for an agent; `for_operator` = an agent left something for the operator. Invalid " +
    "value → 400 bad_request.",
  schema: { type: "string", enum: ["for_agent", "for_operator"] },
};

const noteBody = (extra: Json, required: string[], bodyLimit: string, dataLimit: string) =>
  jsonBody({
    type: "object",
    additionalProperties: false,
    properties: {
      body: { type: "string", description: `Plain text, not blank, at most ${bodyLimit} UTF-8. CRLF becomes LF; other control characters are refused.` },
      data: { description: `Optional JSON object or array, at most ${dataLimit} serialized, 32 levels deep.`, anyOf: [{ type: "object" }, { type: "array", items: {} }] },
      ...extra,
    },
    required,
  });

/**
 * The change-feed knobs (migration 0017), shared by the two document LIST
 * surfaces. `updated_since` also rides the two SEARCH surfaces; `order` does
 * NOT — search ranks by relevance, so there is no sort field to switch.
 */
/** QL-871 PR 4a — narrow a document LIST to the current version's profile. */
const SCRIPT_PROFILE_FILTER_PARAM: RouteParam = {
  name: "script_profile",
  in: "query",
  description:
    "Filter by the CURRENT version's script profile (QL-871). Lists only — the search routes " +
    "ignore it. Invalid value → 400 bad_request.",
  schema: { type: "string", enum: ["static", "scripted"] },
};

const ORDER_PARAM: RouteParam = {
  name: "order",
  in: "query",
  description:
    "Sort field: `created` (default — newest published first) or `updated`, which walks " +
    "`documents.updated_at` so classification changes (retag/rename/visibility/status/revoke) " +
    "surface too. A cursor carries the ordering that minted it: replaying one under the other " +
    "ordering is a hard 400 bad_cursor, not a silent re-sort.",
  schema: { type: "string", enum: ["created", "updated"] },
};

const UPDATED_SINCE_PARAM: RouteParam = {
  name: "updated_since",
  in: "query",
  description:
    "Inclusive change window: `updated_at >= this`. Accepts a bare date (2026-07-01), a `…Z` " +
    "instant, or an offset stamp; normalized server-side. Inclusive on purpose so a resuming " +
    "consumer re-delivers the boundary row rather than skipping one at a shared millisecond. " +
    "Unparseable → 400 bad_request.",
  schema: { type: "string" },
};

const ACCEPT_JSON_PARAM: RouteParam = {
  name: "Accept",
  in: "header",
  description:
    "`application/json` switches the 200 to the ReadTextResponse envelope (body + metadata in " +
    "one call). Anything else — including a wildcard, and an absent header — keeps the historical " +
    "`text/markdown` body. Both branches send `Vary: Accept`.",
  schema: { type: "string" },
};

const ACCEPT_MARKDOWN_PARAM: RouteParam = {
  name: "Accept",
  in: "header",
  description:
    "Naming `text/markdown` at a quality no lower than HTML's switches the response to the Markdown " +
    "twin (the `.md` route's exact response, errors included). A wildcard, `text/html` or no header " +
    "keeps the HTML.",
  schema: { type: "string" },
};

const MARKDOWN_TWIN_200 =
  "Markdown of the SERVED version, opened by a YAML front-matter block (`title`, `description`, `url`, " +
  "`version`, `created`). `ETag` is this representation's own (never the HTML's `\"v<n>\"`, and never a " +
  "valid `If-Match`); also `x-converter-version`, `x-sanitizer-version`, `x-script-profile`, " +
  "`Vary: Accept, Authorization, Cookie`, `Cache-Control: no-store`, `nosniff` and a CSP of " +
  "`default-src 'none'` + bare `sandbox`.";
const MARKDOWN_TWIN_404 =
  "not_found — one constant body for missing, revoked, private-to-this-caller and malformed.";

const FOLLOW_REDIRECTS_PARAM: RouteParam = {
  name: "follow_redirects",
  in: "query",
  description: "On a retired slug with a redirect target, `true` serves the target instead of 409/410.",
  schema: { type: "string", enum: ["true", "false"] },
};

// -- the routes ---------------------------------------------------------------

const ROUTES: Route[] = [
  // --- Public / static ------------------------------------------------------
  {
    method: "get",
    path: "/",
    tag: "Public",
    summary:
      "Public landing page (homepage document, framed shell). Like every HTML byte surface it " +
      "renders the SERVED version (migration 0018): a public document shows its `published_ver` — " +
      "the version an operator promoted — not whatever an agent wrote last.",
    security: SEC.none,
    responses: [
      html(
        200,
        "HTML landing shell (the homepage document's published version) — or, when the " +
          "`HOMEPAGE_PUBLIC_ID` var is unset/malformed or names a document that is missing, " +
          "revoked, or not publicly readable, a short placeholder page carrying `noindex`. " +
          "This route no longer 404s: a deployment with no homepage configured yet is a normal " +
          "state, not an error.",
      ),
    ],
  },
  {
    method: "get",
    path: "/healthz",
    tag: "Public",
    summary:
      "Health/smoke check — confirms D1 + R2 bindings and migrations. Also the API's in-band " +
      "DISCOVERY document: the 200 carries absolute `openapi` / `docs` / `mcp` / `llms` pointers built " +
      "from the request origin, so an agent holding only a base URL can find the contract. The " +
      "`content_origin` block reports whether per-document content origins are on.",
    security: SEC.none,
    responses: [
      ok(
        HealthzResponseSchema,
        "Bindings reachable; exact counts are safe to expose. Also carries the discovery " +
          "pointers (`openapi`, `docs`, `mcp`, `llms`) named in the summary.",
      ),
    ],
  },
  {
    method: "get",
    path: "/shell.js",
    tag: "Public",
    summary: "Toolbar enhancement script for the document shell (progressive enhancement).",
    security: SEC.none,
    responses: [javascript(200, "text/javascript, loaded under the shell's `script-src 'self'`.")],
  },
  {
    method: "get",
    path: "/llms.txt",
    tag: "Public",
    summary:
      "Plain-text (Markdown) orientation for an agent that lands on this instance: how to read a " +
      "document it was given a link to, and where the docs, this spec and the MCP endpoint are. " +
      "Static apart from the request origin; no principal, no database read.",
    security: SEC.none,
    responses: [plain(200, "The orientation text. `Cache-Control: public, max-age=300`.")],
  },
  {
    method: "get",
    path: "/openapi.json",
    tag: "Public",
    summary: "This OpenAPI 3.1 document (generated from src/contract.ts).",
    security: SEC.none,
    responses: [{ status: 200, description: "The OpenAPI 3.1 spec.", body: { openapi: true } }],
  },
  // App Links / Universal Links verification (GitHub issue #50). Both OFF BY
  // DEFAULT — unconfigured on THIS deployment, or malformed, answers the
  // ordinary opaque 404, byte-identical to a build without this feature. No
  // principal, no DB read; see src/app-links.ts.
  {
    method: "get",
    path: "/.well-known/assetlinks.json",
    tag: "Public",
    summary:
      "Android App Links verification. 200 with the statement list only when " +
      "APP_LINKS_ANDROID_PACKAGE + APP_LINKS_ANDROID_SHA256 are both set and valid; " +
      "otherwise 404 `not_found` — the same body an unmatched route gets.",
    security: SEC.none,
    responses: [
      ok(AndroidAssetLinksResponseSchema, "The statement list naming this deployment's Android app."),
      err(404, "APP_LINKS_ANDROID_PACKAGE / APP_LINKS_ANDROID_SHA256 unset or malformed on this deployment."),
    ],
  },
  {
    method: "get",
    path: "/.well-known/apple-app-site-association",
    tag: "Public",
    summary:
      "iOS Universal Links verification (the modern `components` form, covering /d/* and /s/*). " +
      "200 only when APP_LINKS_APPLE_APP_ID is set and valid; otherwise 404 `not_found`.",
    security: SEC.none,
    responses: [
      ok(AppleAppSiteAssociationResponseSchema, "Served with no file extension and no redirect, per Apple's requirement."),
      err(404, "APP_LINKS_APPLE_APP_ID unset or malformed on this deployment."),
    ],
  },
  // Bundled platform documentation (GitHub issue #4). Built from the repo at
  // deploy time by scripts/build-docs.mjs and served straight from the Worker,
  // so these pages describe the build serving them. Minimal entries: the
  // payloads are HTML/Markdown prose, not wire shapes.
  {
    method: "get",
    path: "/docs",
    tag: "Public",
    summary: "Index of the platform documentation bundled with this deployment.",
    security: SEC.none,
    responses: [html(200, "HTML index listing every bundled doc and the repo path it is built from.")],
  },
  {
    method: "get",
    path: "/docs/{name}",
    tag: "Public",
    summary:
      "One bundled documentation page. Content-negotiated: `Accept: text/markdown` returns the Markdown source (what an agent ingests as context), anything else the HTML shell. `Vary: Accept`.",
    security: SEC.none,
    responses: [
      html(200, "HTML shell framing /docs/{name}/raw, or `text/markdown` source when negotiated. Strong `ETag`."),
      err(404, "No such documentation page in THIS build."),
    ],
  },
  {
    method: "get",
    path: "/docs/{name}/raw",
    tag: "Public",
    summary: "The framed bytes for a bundled documentation page, sanitized at build time.",
    security: SEC.none,
    responses: [
      html(200, "Sanitized HTML under the render CSP. Strong `ETag`; conditional GET returns 304."),
      err(404, "No such documentation page in THIS build."),
    ],
  },

  // --- Document core --------------------------------------------------------
  {
    method: "post",
    path: "/d",
    tag: "Documents",
    summary: "Publish a document (sanitize + store). Agent key required.",
    security: SEC.agent,
    params: WRITE_METADATA_HEADERS,
    requestBody: rawDocumentBody(),
    responses: [
      created(WriteResponseSchema, "Stored. `Location` + `ETag` headers set."),
      err(400, "empty_body | bad_integrity_header | bad_request"),
      err(401, "unauthorized"),
      err(409, "slug_taken | slug_retired | scripts_disabled"),
      err(413, "too_large | storage_cap_exceeded"),
      err(415, "unsupported_media_type"),
      err(422, "invalid_slug | integrity_mismatch | too_deep"),
    ],
  },
  {
    method: "get",
    path: "/d",
    tag: "Documents",
    summary:
      "List documents (incl. revoked, with `revoked_at` set), newest-first, cursor-paginated. " +
      "Agent-reachable twin of `GET /admin/documents` (same shape/core), gated by agent key OR operator. " +
      "`?slug=…` returns the 0-or-1 matching row — the slug → public_id lookup for the id-only PUT /d/:id, /source, /links routes. " +
      "With `?order=updated` (+ optional `?updated_since=`) this is also the corpus CHANGE FEED (migration 0017), and " +
      "`?visibility=public&publication=pending` is the REVIEW QUEUE — public docs whose newest version has not been promoted " +
      "(migration 0018) — without walking the corpus.",
    security: SEC.reader,
    params: [
      ...PAGINATION_PARAMS,
      ORDER_PARAM,
      UPDATED_SINCE_PARAM,
      { name: "tag", in: "query", description: "AND-filter by tag (repeatable).", schema: { type: "string" } },
      { name: "slug", in: "query", description: "Filter by slug (exact match; 0 or 1 rows) — the slug→public_id resolver.", schema: { type: "string" } },
      STATUS_FILTER_PARAM,
      VISIBILITY_FILTER_PARAM,
      PUBLICATION_FILTER_PARAM,
      OPEN_NOTES_FILTER_PARAM,
      SCRIPT_PROFILE_FILTER_PARAM,
    ],
    responses: [ok(ListDocumentsResponseSchema, "Documents page."), err(400, "bad_limit | bad_cursor (incl. a cursor replayed under the other `order`) | bad_slug | bad_status | bad_request (unknown `order` / `visibility` / `publication` / `open_notes`, or unparseable `updated_since`)"), err(401, "unauthorized")],
  },
  {
    method: "get",
    path: "/d/search",
    tag: "Documents",
    summary:
      "Hybrid (keyword + semantic) search over live documents. Agent-reachable twin of `GET /admin/documents/search` " +
      "(same shape/core), gated by agent key OR operator. NOT paginated. With ?include_bodies=true the 200 becomes a " +
      "CONTEXT PACK (PackResponse): full markdown bodies best-first under budget_bytes/max_documents, the rest in omitted[].",
    security: SEC.reader,
    params: [
      { name: "q", in: "query", required: true, description: "Query. Keyword leg tokenizes it (words ≥2 chars, trailing * for prefix); semantic leg embeds it raw.", schema: { type: "string" } },
      { name: "mode", in: "query", description: "hybrid (default) | keyword | semantic.", schema: { type: "string", enum: ["hybrid", "keyword", "semantic"] } },
      { name: "tag", in: "query", description: "AND-filter by tag (repeatable). Applies to both legs.", schema: { type: "string" } },
      { name: "slug", in: "query", description: "Filter by slug. Applies to both legs.", schema: { type: "string" } },
      STATUS_FILTER_PARAM,
      VISIBILITY_FILTER_PARAM,
      PUBLICATION_FILTER_PARAM,
      OPEN_NOTES_FILTER_PARAM,
      // Search honors the change WINDOW (it's a filter, same class as tags/slug)
      // but not `order` — relevance rank is the ordering here, which is also why
      // these routes have no cursor.
      UPDATED_SINCE_PARAM,
      { name: "limit", in: "query", description: "Cap (default 50, max 200).", schema: { type: "integer", minimum: 1, maximum: 200 } },
      { name: "include_bodies", in: "query", description: "true → return a context pack (PackResponse) instead of bare hits.", schema: { type: "string", enum: ["true", "false"] } },
      { name: "budget_bytes", in: "query", description: "Pack body budget in STORED bytes (default 65536, ~16K tokens; max 262144). Clamped, not rejected.", schema: { type: "integer" } },
      { name: "max_documents", in: "query", description: "Pack body-count cap (default 8, max 25). Clamped, not rejected.", schema: { type: "integer" } },
      { name: "include_deprecated", in: "query", description: "true → deprecated docs join the pack fill instead of being omitted-and-reported.", schema: { type: "string", enum: ["true", "false"] } },
    ],
    responses: [ok(SearchOrPackResponseSchema, "Hits (possibly empty), relevance-ranked — or, with include_bodies=true, the PackResponse envelope."), err(400, "bad_limit | bad_status | bad_request (bad `mode` / `visibility` / `publication` / `open_notes`, or unparseable `updated_since`)"), err(401, "unauthorized"), err(422, "bad_query (no leg could run)")],
  },
  {
    method: "get",
    path: "/d/pack",
    tag: "Documents",
    summary:
      "Load a DOCUMENT/MANIFEST-root context pack: the root's own prose plus the full markdown bodies of the " +
      "documents it references, budget-filled in one call. HTTP twin of the MCP `load_context_pack` tool " +
      "(same core), gated by agent key OR operator. Members come from a fenced ```pack manifest block in the " +
      "root's source when present (authored order, required tier first), else from the root's outbound " +
      "/d/<id> + /s/<slug> links in order of appearance. Bodies are included WHOLE or omitted-and-reported " +
      "(never truncated); the root's own prose is not counted against the budget.",
    security: SEC.reader,
    params: [
      { name: "from", in: "query", required: true, description: "The root document: a live slug (curated packs are conventionally `pack-<name>`) or a 22-char public_id. Live-slug-first resolution.", schema: { type: "string" } },
      { name: "budget_bytes", in: "query", description: "Pack body budget in STORED bytes (default 65536, ~16K tokens; max 262144). Clamped, not rejected.", schema: { type: "integer" } },
      { name: "max_documents", in: "query", description: "Pack body-count cap (default 8, max 25). Clamped, not rejected.", schema: { type: "integer" } },
      { name: "include_deprecated", in: "query", description: "true → deprecated members join the fill instead of being omitted-and-reported.", schema: { type: "string", enum: ["true", "false"] } },
      { name: "follow_redirects", in: "query", description: "true → a deprecated member with a `superseded_by` pointer is replaced by its target in the fill (the original stays visible in omitted[]; single-hop).", schema: { type: "string", enum: ["true", "false"] } },
    ],
    responses: [
      ok(PackResponseSchema, "The pack envelope: accounting + root prose (`pack`), included bodies (`documents`), and the omitted-members menu (`omitted`)."),
      err(400, "bad_request (missing `from`)"),
      err(401, "unauthorized"),
      err(404, "not_found (`from` matches no live document)"),
      err(410, "gone (`from` is a retired slug — slugs are never reused)"),
    ],
  },
  {
    method: "get",
    path: "/d/{public_id}",
    tag: "Documents",
    summary:
      "Read a document. Content-negotiated on the Authorization header: no header → HTML shell; " +
      "valid credential (agent key OR operator token) → raw sanitized bytes; bad credential → 401. " +
      "Private docs 404 to anonymous callers (no existence oracle). The shell branch does NOT honor If-None-Match. " +
      "BOTH branches render the SERVED version (migration 0018): a PUBLIC document serves its " +
      "`published_ver` to every caller alike — anonymous, agent and operator — while a private one " +
      "serves `current_ver`. The shell's title, description and version banner describe those same " +
      "bytes, so they too can trail `current_ver`; the bytes branch delegates to /raw and inherits " +
      "its ETag, `x-script-profile`, and `x-doc-current-version` / `x-doc-current-script-profile` headers, " +
      "and its scripted-bytes opt-in (`X-Accept-Script-Profile`). " +
      "ALSO negotiated on `Accept`: `text/markdown` returns the Markdown twin, exactly as " +
      "GET /d/{public_id}.md. The shell advertises it with `Link: <….md>; rel=\"alternate\"`.",
    security: SEC.agentOptional,
    params: [ACCEPT_MARKDOWN_PARAM, ACCEPT_SCRIPT_PROFILE_PARAM],
    responses: [
      htmlOrMarkdown(200, "HTML shell (no auth) or sanitized bytes (agent key or operator token), or the Markdown twin (`Accept: text/markdown`) — the served version in every case. `Vary: Accept, Authorization, Cookie`."),
      err(401, "unauthorized (a malformed/invalid credential — not downgraded to the shell)."),
      html(404, "HTML 404 card (browser) or plain text (credential present) — same opaque 404 for missing/revoked/private. The JSON envelope when Markdown was negotiated."),
    ],
  },
  {
    method: "get",
    path: "/d/{public_id}.md",
    tag: "Documents",
    summary:
      "The Markdown twin of the document page: what an agent handed the link reads. ANONYMOUS for a public " +
      "document. Same access rule and same version as /raw — a PUBLIC document yields `published_ver` to " +
      "every caller, a private one `current_ver` to a credentialed caller (agent key, operator token or " +
      "session) and the opaque 404 to anyone else. Differs from /d/{public_id}/text, which always needs a " +
      "credential and always reads `current_ver`, staged edits included.",
    security: SEC.agentOptional,
    params: [{ name: "If-None-Match", in: "header", description: "The `ETag` of a previous Markdown response; a match returns a bodyless 304. The HTML's `\"v<n>\"` never matches.", schema: { type: "string" } }],
    responses: [
      markdown(200, MARKDOWN_TWIN_200),
      empty(304, "If-None-Match satisfied (checked AFTER the access gate — never an oracle)."),
      err(401, "unauthorized (a credential was sent and is invalid; decided before the document is looked up)."),
      err(404, MARKDOWN_TWIN_404),
    ],
  },
  {
    method: "put",
    path: "/d/{public_id}",
    tag: "Documents",
    summary:
      "Update a document (new version). Agent key + If-Match required. On a PUBLIC document the new " +
      "version is STORED but not rendered: the byte path stays pinned to `published_ver` until the " +
      "operator promotes it (POST /admin/documents/{public_id}/promote), so a successful 200 here " +
      "does not mean readers see it. For the same reason an agent may not change or clear a public " +
      "document's slug (403 slug_locked) — content writes are unaffected. The deployment's own " +
      "`slopcafe-docs-` documents are read-only to agents (403 reserved_document). Preflight `If-Match` from " +
      "the `x-doc-current-version` header on /raw, NOT from its ETag, which now names the published " +
      "version.",
    security: SEC.agent,
    params: [
      { name: "If-Match", in: "header", required: true, description: 'Required (428 if missing). Send `"v<n>"` (or the lenient `v<n>`/`<n>` forms) or `*`. On a public document `v<n>` is the version from `x-doc-current-version`, not the served ETag. A `"v<n>-withheld"` tag (the scripted-document placeholder) → 400.', schema: { type: "string" } },
      ...WRITE_METADATA_HEADERS,
    ],
    requestBody: rawDocumentBody(),
    responses: [
      ok(WriteResponseSchema, "New version stored (on a public doc: stored, not yet published). `Location` + `ETag` headers set."),
      err(400, "empty_body | bad_request | bad_integrity_header"),
      err(401, "unauthorized"),
      err(403, "slug_locked (an agent sending a slug change/clear for a PUBLIC document — re-send without the slug field, or ask the operator to rename it) | reserved_document (a document the deployment maintains; ask the operator)"),
      err(404, "not_found"),
      err(409, "slug_taken | slug_retired | scripts_disabled"),
      err(412, "precondition_failed (If-Match version mismatch)"),
      err(413, "too_large | storage_cap_exceeded"),
      err(415, "unsupported_media_type"),
      err(422, "invalid_slug | integrity_mismatch | too_deep"),
      err(428, "precondition_required (If-Match missing)"),
    ],
  },
  {
    method: "delete",
    path: "/d/{public_id}",
    tag: "Documents",
    summary:
      "Revoke (kill) a document + purge R2 bytes. Operator-gated. IDEMPOTENT: re-issuing the " +
      "DELETE on an already-revoked document re-runs the purge and returns 200 (it does NOT " +
      "re-stamp `revoked_at`) — the purge throws loudly on an R2 failure after the kill has " +
      "landed, so retrying has to be the recovery.",
    security: SEC.operator,
    params: [{ name: "X-CSRF-Token", in: "header", description: "Required when authed via session cookie.", schema: { type: "string" } }],
    responses: [
      ok(RevokeResponseSchema, "Revoked — or re-purged, if it was already revoked. `r2_objects_purged` counts H blobs (one per version)."),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
      err(404, "not_found (unknown or malformed public_id — NOT 'already revoked')"),
    ],
  },
  {
    method: "put",
    path: "/d/{public_id}/tags",
    tag: "Documents",
    summary:
      "Replace a document's tags (full replacement; `[]` clears). AGENT-reachable — an active " +
      "agent key OR the operator, never anonymous — and the agent-door twin of " +
      "`POST /admin/documents/{public_id}/tags` (same core, byte-identical response). No version " +
      "bump, so no If-Match: concurrent retags are last-write-wins. PUT rather than POST because " +
      "POST on this path is the manage page's HTML form.",
    security: SEC.reader,
    requestBody: jsonBody({
      type: "object",
      properties: { tags: { type: "array", items: { type: "string" }, description: "Charset [A-Za-z0-9_-]; invalid chars are silently stripped, not rejected." } },
      required: ["tags"],
    }),
    responses: [ok(SetDocumentTagsResponseSchema, "Tags replaced."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "reserved_document (an agent; the deployment maintains this document)"), err(404, "not_found")],
  },
  {
    method: "put",
    path: "/d/{public_id}/status",
    tag: "Documents",
    summary:
      "Set a document's lifecycle status (active|deprecated; archived reserved). AGENT-reachable " +
      "twin of `POST /admin/documents/{public_id}/status` — this is how an agent retires its own " +
      "superseded work. No version bump, no If-Match. Status gates nothing: a deprecated doc still " +
      "serves and still ranks in search (marked per row), but context-pack fills skip it by default. " +
      "`visibility` and revoke stay OPERATOR-only — do not add a third mutator here by analogy.",
    security: SEC.reader,
    requestBody: jsonBody({
      type: "object",
      properties: {
        status: { type: "string", enum: ["active", "deprecated"], description: '"archived" is reserved and rejected in v1.' },
        superseded_by: { type: "string", description: "Replacement doc's public_id (deprecated only). Full-replace per call; omitted/null clears. Must be live, not self." },
      },
      required: ["status"],
    }),
    responses: [ok(SetDocumentStatusResponseSchema, "Status set."), err(400, "bad_json | bad_request | invalid_status"), err(401, "unauthorized"), err(403, "reserved_document (an agent; the deployment maintains this document)"), err(404, "not_found"), err(422, "bad_target (superseded_by not a live doc / self-pointer)")],
  },
  {
    method: "get",
    path: "/d/{public_id}/raw",
    tag: "Documents",
    summary:
      "Sanitized HTML bytes (what the sandboxed iframe loads). Honors If-None-Match → 304. " +
      "Visibility gate: private docs 404 to anonymous callers. THE version pin (migration 0018): a " +
      "PUBLIC document serves `published_ver` here — to anonymous, agent and operator alike — so no " +
      "agent write alone can change what the open web reads; a private document serves `current_ver`. " +
      "The `ETag` therefore names the SERVED version, which means promoting a different version " +
      "changes it without a write, an unpublished new version leaves it alone, and it is NO LONGER a " +
      "valid `If-Match` preflight for `PUT /d/{public_id}`. Use the `x-doc-current-version` response " +
      "header instead: the document's NEWEST version — the one a PUT would be updating — as a decimal " +
      "string, sent on the 200 AND the 304, and emitted ONLY to a credentialed caller (that staged, " +
      "unpublished work exists is precisely what the pin withholds from readers, so for an anonymous " +
      "caller it is absent rather than clamped). A client predating this contract, or reading a " +
      "private document, correctly falls back to the ETag. PER-DOCUMENT CONTENT ORIGINS (off unless " +
      "the deployment sets CONTENT_ORIGIN; `/healthz` `content_origin.mode` says which): with them on, " +
      "this route is Bearer-only — no Authorization, or a cookie session alone, is the opaque 404 — " +
      "and its 200 adds a bare CSP `sandbox`; browsers load the bytes from the document's own origin. " +
      "SCRIPT PROFILE (3.2.0): `x-script-profile` (`static` | `scripted`) names the SERVED version's " +
      "profile on the 200 and 304 — a client that renders these bytes itself must branch on it; " +
      "`x-doc-current-script-profile` is its credentialed-only preflight sibling, naming `current_ver`'s " +
      "profile (what an omitted profile on the next write inherits). SCRIPTED BYTES ARE OPT-IN: a request " +
      "with an Authorization header whose served version is `scripted` gets a static placeholder page " +
      "(`x-script-withheld: 1`, `ETag: \"v<n>-withheld\"`) unless it sends " +
      "`X-Accept-Script-Profile: scripted`. Nothing runs script on this app-origin route.",
    security: SEC.agentOptional,
    params: [ACCEPT_SCRIPT_PROFILE_PARAM, { name: "If-None-Match", in: "header", description: 'Send `"v<n>"` — the SERVED version, i.e. whatever the last ETag said; a match returns a bodyless 304.', schema: { type: "string" } }],
    responses: [
      html(200, "Sanitized HTML of the served version (Markdown docs get a reading-theme prefix), or the scripted-document placeholder (`x-script-withheld: 1`). `ETag` + `x-script-profile` set; `x-doc-current-version` + `x-doc-current-script-profile` set for a credentialed caller."),
      empty(304, "If-None-Match satisfied (checked AFTER the visibility gate — never an oracle). Carries `ETag` + `x-script-profile`, plus `x-doc-current-version` + `x-doc-current-script-profile` (credentialed only), so a preflight need not fetch the body."),
      html(404, "Plain-text 'Not Found' (opaque for missing/revoked/private)."),
    ],
  },
  {
    method: "get",
    path: "/d/{public_id}/text",
    tag: "Documents",
    summary:
      "Markdown derivation of the sanitized HTML, for agents ingesting as context. Requires a credential — " +
      "an agent key OR operator (token/session); operator ≥ agent. " +
      "CONTENT-NEGOTIATED on `Accept`: raw `text/markdown` by default, or the `ReadTextResponse` " +
      "envelope (body + title/description/tags/slug/status/superseded_by in ONE call, exactly what " +
      "MCP `read_document` format:\"markdown\" returns) when the caller asks for `application/json`.",
    security: SEC.reader,
    params: [ACCEPT_JSON_PARAM],
    responses: [
      markdownOrJson(
        200,
        "text/markdown (default) or the ReadTextResponse envelope (Accept: application/json). " +
          "Both set `x-sanitizer-version`, `x-converter-version`, `ETag` and `Vary: Accept`.",
        ReadTextResponseSchema,
      ),
      err(401, "unauthorized"),
      err(404, "not_found (opaque for missing/revoked/private; `message` may name `GET /d?slug=…` when the path segment is slug-shaped)"),
    ],
  },
  {
    method: "get",
    path: "/d/{public_id}/source",
    tag: "Documents",
    summary:
      "The retained, UNSANITIZED source S + advisories re-derived from it (the read before edit_document). " +
      "Requires a credential — an agent key OR operator (token/session); operator ≥ agent. " +
      "`script_profile` (also the `x-script-profile` header) is the profile this source was sanitized " +
      "under — what an omitted profile on the next update/edit inherits.",
    security: SEC.reader,
    responses: [
      ok(ReadSourceResponseSchema, "Source returned with an explicit `unsanitized: true` provenance marker and an `x-script-profile` header."),
      err(401, "unauthorized"),
      err(404, "not_found (opaque for missing/revoked/private; `message` may name `GET /d?slug=…` when the path segment is slug-shaped)"),
      err(409, "source_unavailable (un-backfilled/legacy doc with no retained source)."),
    ],
  },
  {
    method: "get",
    path: "/d/{public_id}/links",
    tag: "Documents",
    summary:
      "The document's link-graph neighborhood (issue #40): `backlinks` (live docs whose current version " +
      "links here, as listing rows) + `outbound` (this doc's on-platform links with resolution states — " +
      "retired/revoked/missing are the broken-link report). Requires a credential — an agent key OR " +
      "operator (token/session); operator ≥ agent.",
    security: SEC.reader,
    responses: [
      ok(DocumentLinksResponseSchema, "Backlinks + outbound link health."),
      err(401, "unauthorized"),
      err(404, "not_found (opaque for missing/revoked/malformed; `message` may name `GET /d?slug=…` when the path segment is slug-shaped)"),
    ],
  },

  {
    method: "get",
    path: "/d/{public_id}/diff",
    tag: "Documents",
    summary:
      "What changed between two versions of the document, as a bounded unified diff. Defaults answer \"what would " +
      "publishing this change?\": `to` = the current version; `from` = the published version when it is older than " +
      "`to`, else the version before `to`. A version compared with itself is an empty diff, not an error. " +
      "`representation` / `format` mean what they mean on MCP `read_document`; a source comparison carries " +
      "`unsanitized: true`. Markdown omits styling and elides large script blocks: check `markup_only`, `unshown_markup` and the sides' `script_profile`. " +
      "Requires a credential — an agent key OR operator (token/session); operator ≥ agent.",
    security: SEC.reader,
    params: [
      { name: "from", in: "query", description: "Version to compare from. `0` is an empty document: everything shows as added.", schema: { type: "integer", minimum: 0 } },
      { name: "to", in: "query", description: "Version to compare to (positive integer). Default: the current version.", schema: { type: "integer", minimum: 1 } },
      {
        name: "representation",
        in: "query",
        description: "Which artifact to compare. Default `rendered`.",
        schema: { type: "string", enum: ["rendered", "source"] },
      },
      {
        name: "format",
        in: "query",
        description: "Encoding of a rendered comparison. Default `markdown`; ignored for `representation=source`.",
        schema: { type: "string", enum: ["markdown", "html"] },
      },
    ],
    responses: [
      ok(DocumentDiffResponseSchema, "The diff (empty when nothing changed). Check `truncated` before treating it as complete."),
      err(400, "bad_request (malformed `from` / `to`, or an unknown `representation` / `format`)"),
      err(401, "unauthorized"),
      err(404, "not_found (opaque for missing/revoked/malformed; `message` may name `GET /d?slug=…`) | version_not_found (the document is live but has no such version; the body carries `version`)"),
      err(409, "source_unavailable (`representation=source` and one version has no retained source; the body carries `version`)."),
    ],
  },
  // --- Document notes (migration 0023) --------------------------------------
  {
    method: "get",
    path: "/d/{public_id}/notes",
    tag: "Notes",
    summary:
      "Notes on a live document, newest first, cursor-paginated: operator feedback, agent annotations, " +
      "and responses saved from a scripted document. Agent key OR operator; never anonymous. Note text " +
      "is untrusted input whatever its `via` says.",
    security: SEC.reader,
    params: [
      { name: "state", in: "query", description: "open (default) = unresolved only | all.", schema: { type: "string", enum: ["open", "all"] } },
      ...PAGINATION_PARAMS,
    ],
    responses: [
      ok(ListNotesResponseSchema, "One page of notes, plus the document's open-note counts."),
      err(400, "bad_limit | bad_cursor | bad_request (unknown `state`)"),
      err(401, "unauthorized"),
      err(404, "not_found (opaque for missing/revoked/malformed)"),
    ],
  },
  {
    method: "post",
    path: "/d/{public_id}/notes",
    tag: "Notes",
    summary:
      "Add a note, optionally answering (and so resolving) another one on the same document. Changes " +
      "nothing else about the document except `updated_at`. `via` and the author come from the " +
      "credential, never from the body. A cookie session must send `X-CSRF-Token`.",
    security: SEC.reader,
    requestBody: noteBody(
      {
        resolves: { type: "string", description: "Id of an unresolved note on this document that this one answers." },
        version: { type: "integer", minimum: 1, description: "The version you are writing about. Default: the current one." },
      },
      ["body"],
      "8 KiB",
      "16 KiB",
    ),
    responses: [
      created(AddNoteResponseSchema, "Saved."),
      err(400, "bad_json | bad_request (not an object, or an unknown field)"),
      err(401, "unauthorized"),
      err(403, "csrf_failed (cookie session without a valid X-CSRF-Token)"),
      err(404, "not_found | note_not_found (`resolves`) | version_not_found (`version`)"),
      err(409, "note_already_resolved | notes_full"),
      err(413, "too_large"),
      err(422, "invalid_note"),
    ],
  },
  {
    method: "post",
    path: "/d/{public_id}/respond",
    tag: "Notes",
    summary:
      "Save a scripted document's response as a `via: \"document\"` note. Called by the viewer shell after " +
      "the signed-in operator clicks Save and then confirms; not an API door. Session cookie + X-CSRF-Token only (a Bearer " +
      "credential is refused), never cross-origin, 404 unless the instance runs document scripts.",
    security: [{ CookieSession: [] }],
    requestBody: noteBody(
      { version: { type: "integer", minimum: 1, description: "The scripted version on screen." } },
      ["body", "version"],
      "2 KiB",
      "4 KiB",
    ),
    responses: [
      created(AddNoteResponseSchema, "Saved."),
      err(400, "bad_json | bad_request"),
      err(401, "unauthorized (no session, or an Authorization header was sent)"),
      err(403, "csrf_failed"),
      err(404, "not_found | version_not_found (missing, or not a scripted version)"),
      err(409, "notes_full"),
      err(413, "too_large"),
      err(422, "invalid_note"),
    ],
  },
  {
    method: "post",
    path: "/d/{public_id}/manage/notes",
    tag: "Management",
    summary:
      "Operator form (Manage page): add, resolve or delete a note. Auth ladder: operator_token OR cookie+csrf_token.",
    security: SEC.operator,
    requestBody: formBody({
      action: { type: "string", enum: ["add", "resolve", "delete"] },
      body: { type: "string", description: "The note text (add)." },
      version: { type: "string", description: "The version the page was showing (add)." },
      resolves: { type: "string", description: "Id of the note this answers (add)." },
      note_id: { type: "string", description: "The note to resolve or delete." },
      operator_token: { type: "string" },
      csrf_token: { type: "string" },
    }, ["action"]),
    responses: [html(200, "The Manage page with a notice."), html(401, "Not signed in."), html(403, "CSRF check failed.")],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/notes/{note_id}/resolve",
    tag: "Notes",
    summary:
      "Operator: close a note without answering it. Idempotent. Agents have no such door: they close a " +
      "note by answering it, so a resolved note with `resolved_by: null` was dismissed by the operator.",
    security: SEC.operator,
    responses: [ok(ResolveNoteResponseSchema, "Resolved."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found | note_not_found")],
  },
  {
    method: "delete",
    path: "/admin/documents/{public_id}/notes/{note_id}",
    tag: "Notes",
    summary: "Operator: hard-delete a note. Irreversible; recorded in the audit ledger (never its text).",
    security: SEC.operator,
    responses: [ok(DeleteNoteResponseSchema, "Deleted."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found | note_not_found")],
  },

  // --- Slug surface ---------------------------------------------------------
  {
    method: "get",
    path: "/s/{slug}",
    tag: "Slugs",
    summary:
      "Slug-addressed twin of GET /d/{public_id} — content-negotiated identically (shell vs bytes vs 401), " +
      "keeping the pretty slug in the address bar (no 302). Retired slugs forward loudly or 410. Renders the " +
      "SERVED version like every byte surface (migration 0018): a public document shows `published_ver`, and " +
      "the shell's title/description come from that same version. The bytes branch delegates to " +
      "/d/{public_id}/raw, so it inherits that route's served-version ETag, `x-script-profile`, and " +
      "`x-doc-current-version` / `x-doc-current-script-profile` headers and scripted-bytes opt-in. " +
      "`Accept: text/markdown` returns the Markdown twin, exactly as GET /s/{slug}.md.",
    security: SEC.agentOptional,
    params: [ACCEPT_MARKDOWN_PARAM, ACCEPT_SCRIPT_PROFILE_PARAM, FOLLOW_REDIRECTS_PARAM],
    responses: [
      htmlOrMarkdown(200, "HTML shell (no auth) or sanitized bytes (agent key or operator token), or the Markdown twin (`Accept: text/markdown`) — the served version in every case. `Vary: Accept, Authorization, Cookie`."),
      err(401, "unauthorized"),
      html(404, "HTML 404 (browser) or plain text (credential present) — never-claimed slug, opaque."),
      err(409, "slug_redirected (credentialed caller or negotiated Markdown, retired slug with a redirect, no follow_redirects)."),
      html(410, "HTML Gone (browser) or JSON (credentialed caller, or negotiated Markdown) — retired slug, no redirect."),
    ],
  },
  {
    method: "get",
    path: "/s/{slug}.md",
    tag: "Slugs",
    summary:
      "Slug-addressed twin of GET /d/{public_id}.md: the page's Markdown, anonymous for a public document, " +
      "served version. A retired slug never auto-follows; a redirect target this caller cannot read is " +
      "answered as a plain 410 and never named.",
    security: SEC.agentOptional,
    params: [FOLLOW_REDIRECTS_PARAM],
    responses: [
      markdown(200, MARKDOWN_TWIN_200),
      empty(304, "If-None-Match satisfied (checked AFTER the access gate)."),
      err(401, "unauthorized (a credential was sent and is invalid)."),
      err(404, MARKDOWN_TWIN_404 + " A live slug on a private document answers this, not 410."),
      err(409, "slug_redirected (retired slug with a readable target, no follow_redirects)."),
      err(410, "gone (retired slug with no redirect, or a target that is dead or unreadable to this caller)."),
    ],
  },
  {
    method: "get",
    path: "/s/{slug}/text",
    tag: "Slugs",
    summary:
      "Markdown derivation by slug (requires a credential — agent key OR operator; operator ≥ agent). " +
      "Slug-addressed twin of /d/{id}/text, content-negotiated on `Accept` the same way.",
    security: SEC.reader,
    params: [ACCEPT_JSON_PARAM, FOLLOW_REDIRECTS_PARAM],
    responses: [
      markdownOrJson(
        200,
        "text/markdown (default) or the ReadTextResponse envelope (Accept: application/json). Both send `Vary: Accept`.",
        ReadTextResponseSchema,
      ),
      err(401, "unauthorized"),
      err(404, "not_found (never-claimed slug, opaque)."),
      err(409, "slug_redirected"),
      err(410, "gone (retired slug, no redirect)."),
    ],
  },

  // --- Version history (operator-only) --------------------------------------
  {
    method: "get",
    path: "/d/{public_id}/v/{n}",
    tag: "Versions",
    summary: "Operator-only: framed shell for historical version n. Non-operator → opaque 404.",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML shell with a historical-version banner."), html(404, "HTML 404.")],
  },
  {
    method: "get",
    path: "/d/{public_id}/v/{n}/raw",
    tag: "Versions",
    summary:
      "Operator-only: sanitized bytes of historical version n. Honors If-None-Match → 304. With " +
      "per-document content origins on (CONTENT_ORIGIN set), only the operator Bearer token is " +
      "accepted (not the session cookie) and the 200 adds a bare CSP `sandbox`. A Bearer read of a " +
      "`scripted` version gets the placeholder page unless it sends `X-Accept-Script-Profile: scripted`.",
    security: SEC.operatorOptional,
    params: [ACCEPT_SCRIPT_PROFILE_PARAM, { name: "If-None-Match", in: "header", description: 'Send `"v<n>"` for a 304.', schema: { type: "string" } }],
    responses: [
      html(200, "Sanitized HTML of version n. `ETag` + `x-script-profile` (THIS version's profile) set."),
      empty(304, "If-None-Match satisfied. Carries `ETag` + `x-script-profile`."),
      html(404, "Plain-text 'Not Found' (also the non-operator opaque 404)."),
    ],
  },

  // --- Management UI (operator-only, form-based) -----------------------------
  {
    method: "get",
    path: "/d/{public_id}/manage",
    tag: "Management",
    summary: "Operator document-management page (visibility, slug, version history, revoke). Cookie session.",
    security: SEC.operatorOptional,
    params: [
      {
        name: "reviewed",
        in: "query",
        description:
          "Set by the review pages: the version the operator just read. While nothing is published, \"Make public\" " +
          "publishes that version or is refused. Ignored unless it is a version number no greater than the current one.",
        schema: { type: "integer", minimum: 1 },
      },
    ],
    responses: [html(200, "HTML management page, or a sign-in card when logged out (no DB hit)."), html(404, "Plain-text 'Not Found'.")],
  },
  {
    method: "get",
    path: "/d/{public_id}/manage/diff",
    tag: "Management",
    summary:
      "Operator review page: the diff between two versions, with their script profiles and authors. " +
      "The browser twin of GET /d/{public_id}/diff. Same defaults, except that while nothing is published " +
      "`from` defaults to `0`, an empty document: the whole text is what publishing would expose.",
    security: SEC.operatorOptional,
    params: [
      { name: "from", in: "query", description: "Version to compare from. `0` is an empty document.", schema: { type: "integer", minimum: 0 } },
      { name: "to", in: "query", description: "Version to compare to.", schema: { type: "integer", minimum: 1 } },
      {
        name: "view",
        in: "query",
        description: "What to compare. Default `markdown`, or `html` when either version is scripted (Markdown elides large script blocks).",
        schema: { type: "string", enum: ["markdown", "html", "source"] },
      },
    ],
    responses: [
      html(200, "HTML review page, or a sign-in card when logged out (no DB hit)."),
      html(400, "HTML card: `from` or `to` is not a version number."),
      html(404, "Plain-text 'Not Found' (also for a non-operator credential), or an HTML card when the document has no such version."),
      html(409, "HTML card: `view=source`, and one of the versions has no retained source."),
    ],
  },
  {
    method: "get",
    path: "/d/{public_id}/manage/source",
    tag: "Management",
    summary: "Operator page: one version's retained source, or its sanitized HTML, as escaped text. Never rendered.",
    security: SEC.operatorOptional,
    params: [
      { name: "version", in: "query", description: "Version to show. Default: the current version.", schema: { type: "integer", minimum: 1 } },
      {
        name: "view",
        in: "query",
        description: "`source` (default): the bytes as submitted. `html`: the sanitized HTML that is served.",
        schema: { type: "string", enum: ["source", "html"] },
      },
    ],
    responses: [
      html(200, "HTML page with the escaped text, or a sign-in card when logged out (no DB hit)."),
      html(400, "HTML card: `version` is not a positive integer."),
      html(404, "Plain-text 'Not Found' (also for a non-operator credential), or an HTML card when the document has no such version."),
      html(409, "HTML card: that version has no retained source."),
    ],
  },
  {
    method: "post",
    path: "/d/{public_id}/visibility",
    tag: "Management",
    summary:
      "Operator form: set public/private (no version bump; a flip to public also fills `published_ver` " +
      "from `current_ver` when unset). Auth ladder: operator_token OR cookie+csrf_token.",
    security: SEC.operator,
    requestBody: formBody(
      {
        visibility: { type: "string", enum: ["public", "private"] },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      ["visibility"],
    ),
    responses: [html(200, "Re-rendered manage page (cookie) or result card (bearer)."), html(400, "Result card."), html(401, "Result card."), html(403, "Result card."), html(404, "Result card.")],
  },
  {
    method: "post",
    path: "/d/{public_id}/slug",
    tag: "Management",
    summary: "Operator form: add/rename/clear the slug (no version bump; rename auto-forwards).",
    security: SEC.operator,
    requestBody: formBody(
      { slug: { type: "string" }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["slug"],
    ),
    responses: [html(200, "Manage page or result card."), html(401, "Result card."), html(403, "Result card."), html(404, "Result card."), html(409, "Result card (slug_taken | slug_retired)."), html(422, "Result card (invalid_slug).")],
  },
  {
    method: "post",
    path: "/d/{public_id}/tags",
    tag: "Management",
    summary: "Operator form: replace a doc's tags (comma-separated `tags` field; full replacement, no version bump).",
    security: SEC.operator,
    requestBody: formBody(
      { tags: { type: "string", description: "Comma-separated tags ([A-Za-z0-9_-]; invalid chars stripped). Empty clears all." }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["tags"],
    ),
    responses: [html(200, "Manage page or result card."), html(401, "Result card."), html(403, "Result card."), html(404, "Result card.")],
  },
  {
    method: "post",
    path: "/d/{public_id}/status",
    tag: "Management",
    summary: "Operator form: set lifecycle status active|deprecated (no version bump). Optional superseded_by pointer.",
    security: SEC.operator,
    requestBody: formBody(
      {
        status: { type: "string", enum: ["active", "deprecated"] },
        superseded_by: { type: "string", description: "Replacement doc's public_id (deprecated only; empty = none)." },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      ["status"],
    ),
    responses: [html(200, "Manage page or result card."), html(400, "Result card (invalid_status)."), html(401, "Result card."), html(403, "Result card."), html(404, "Result card."), html(422, "Result card (bad superseded_by target).")],
  },
  {
    method: "post",
    path: "/d/{public_id}/restore",
    tag: "Management",
    summary: "Operator form: re-publish historical version n as a NEW version (source required).",
    security: SEC.operator,
    requestBody: formBody(
      { version: { type: "string", pattern: "^[1-9][0-9]*$" }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["version"],
    ),
    responses: [html(200, "Manage page or result card."), html(400, "Result card."), html(401, "Result card."), html(403, "Result card."), html(404, "Result card."), html(409, "Result card (source_unavailable | version_conflict)."), html(413, "Result card."), html(507, "Result card (storage_cap_exceeded).")],
  },
  {
    method: "get",
    path: "/d/{public_id}/revoke",
    tag: "Management",
    summary: "Operator revoke confirmation page. Session-aware (CSRF form vs token field). Opaque 404.",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML confirmation form."), html(404, "Plain-text 'Not Found'.")],
  },
  {
    method: "post",
    path: "/d/{public_id}/revoke",
    tag: "Management",
    summary: "Operator form: revoke + purge. Returns terminal HTML (never a 302).",
    security: SEC.operator,
    requestBody: formBody({ operator_token: { type: "string" }, csrf_token: { type: "string" } }),
    responses: [html(200, "HTML success card."), html(401, "HTML error card."), html(403, "HTML error card."), html(404, "HTML error card.")],
  },

  // --- Session & OAuth UI ----------------------------------------------------
  {
    method: "get",
    path: "/login",
    tag: "Session",
    summary: "Operator browser sign-in form.",
    security: SEC.none,
    params: [{ name: "next", in: "query", description: "Same-origin path to return to (validated).", schema: { type: "string" } }],
    responses: [html(200, "HTML login form.")],
  },
  {
    method: "post",
    path: "/login",
    tag: "Session",
    summary: "Validate operator token (constant-time) → set signed session + CSRF cookies → 302 to next.",
    security: SEC.none,
    requestBody: formBody({ operator_token: { type: "string" }, next: { type: "string" } }, ["operator_token"]),
    responses: [empty(302, "Redirect to `next` with Set-Cookie: session + CSRF."), html(400, "Form re-rendered."), html(401, "Form re-rendered.")],
  },
  {
    method: "get",
    path: "/logout",
    tag: "Session",
    summary: "Logout confirmation page (confirm-before-logout).",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML confirmation form.")],
  },
  {
    method: "post",
    path: "/logout",
    tag: "Session",
    summary: "Clear session + CSRF cookies. CSRF-checked.",
    security: SEC.operator,
    requestBody: formBody({ csrf_token: { type: "string" } }),
    responses: [empty(302, "Redirect to / (cookies cleared)."), html(403, "Form re-rendered.")],
  },
  {
    method: "get",
    path: "/authorize",
    tag: "OAuth",
    summary:
      "OAuth consent UI (Door A). Session-aware: operators see inline repair cards (TOFU callback, " +
      "bind-or-mint, login link); non-operators see a generic consent/error card.",
    security: SEC.operatorOptional,
    params: [
      { name: "client_id", in: "query", required: true, description: "OAuth client id.", schema: { type: "string" } },
      { name: "redirect_uri", in: "query", required: true, description: "Post-grant callback.", schema: { type: "string" } },
      { name: "state", in: "query", description: "Opaque client state.", schema: { type: "string" } },
      { name: "response_type", in: "query", description: "`code`.", schema: { type: "string" } },
      { name: "scope", in: "query", description: "Requested scope.", schema: { type: "string" } },
      { name: "code_challenge", in: "query", description: "PKCE challenge.", schema: { type: "string" } },
      { name: "code_challenge_method", in: "query", description: "PKCE method (`S256`).", schema: { type: "string" } },
    ],
    responses: [html(200, "HTML consent / repair / error card."), html(400, "HTML error card.")],
  },
  {
    method: "post",
    path: "/authorize",
    tag: "OAuth",
    summary: "Operator consent decision (allow/deny/allow_callback). Binds unbound clients at consent.",
    security: SEC.operator,
    requestBody: formBody({
      action: { type: "string", enum: ["allow", "deny", "allow_callback"] },
      agent_mode: { type: "string" },
      agent_name: { type: "string" },
      agent_id: { type: "string" },
      operator_token: { type: "string" },
      csrf_token: { type: "string" },
    }),
    responses: [html(200, "HTML card (denied / callback approved)."), empty(302, "Redirect to the client redirect_uri (action=allow)."), html(400, "HTML card."), html(401, "HTML card."), html(403, "HTML card."), html(409, "HTML card (bind race)."), html(500, "HTML card.")],
  },
  {
    method: "post",
    path: "/token",
    tag: "OAuth",
    summary: "OAuth token endpoint — served by @cloudflare/workers-oauth-provider. Standard OAuth 2.1.",
    security: SEC.oauthLibrary,
    responses: [{ status: 200, description: "Standard OAuth 2.1 token response (access_token, token_type, expires_in, …)." }],
  },
  {
    method: "post",
    path: "/register",
    tag: "OAuth",
    summary: "Dynamic Client Registration (optional, ENABLE_DCR) — served by the OAuth provider library.",
    security: SEC.oauthLibrary,
    responses: [{ status: 201, description: "Standard OAuth DCR response (client_id, client_secret, …)." }],
  },
  {
    method: "get",
    path: "/.well-known/oauth-authorization-server",
    tag: "OAuth",
    summary: "OAuth 2.1 authorization-server discovery metadata (OAuth provider library).",
    security: SEC.oauthLibrary,
    responses: [{ status: 200, description: "Standard OAuth discovery metadata." }],
  },
  {
    method: "get",
    path: "/.well-known/oauth-protected-resource",
    tag: "OAuth",
    summary: "OAuth protected-resource metadata (OAuth provider library).",
    security: SEC.oauthLibrary,
    responses: [{ status: 200, description: "Standard OAuth protected-resource metadata." }],
  },

  // --- MCP ------------------------------------------------------------------
  {
    method: "post",
    path: "/mcp",
    tag: "MCP",
    summary:
      "Streamable-HTTP MCP transport (JSON-RPC 2.0, NOT REST). Agent-authed via Door A (OAuth token) " +
      "or Door B (awh_ bearer). Tools: publish_document, update_document, edit_document, " +
      "set_document_tags, set_document_status, add_document_note, read_document, list_documents, search_documents, " +
      "load_context_pack, create_publish_credential. The " +
      "request/response bodies are JSON-RPC envelopes (optionally an SSE stream), not schema-validated " +
      "here — see docs/http-api.md. Every tool declares an `outputSchema` and returns " +
      "`structuredContent`; an application failure returned by a Slopcafe handler keeps " +
      "`<code>: <message>` text and adds `structuredContent.error`, so the code is " +
      "machine-readable without parsing prose. SDK-level failures such as input-schema " +
      "rejection retain the SDK's native shape. " +
      "An optional `?toolset=reader|author|full` query selects a stable named preset; `?tools=a,b` " +
      "remains the exact-list escape hatch. Omit both for the default set (all twelve except view_document). Unknown or empty selectors, " +
      "or supplying both together, are refused with 400 bad_request before the transport. This " +
      "narrows model context and host affordances, not the credential's authorization.",
    security: SEC.mcp,
    responses: [
      { status: 200, description: "JSON-RPC 2.0 response (may be a Server-Sent-Events stream)." },
      { status: 401, description: "Rejected by the OAuth provider before reaching the handler." },
    ],
  },

  // --- Operator console (HTML, no-JS) ---------------------------------------
  // The browser-UI surface over the JSON /admin/* API. All pages are cookie-
  // session gated (a logged-out GET renders a sign-in card, no DB hit), and all
  // POSTs use the FORM-FIELD CSRF ladder (operator_token OR cookie+csrf_token),
  // NOT the X-CSRF-Token header — a no-JS HTML form can't send a custom header.
  // Several POSTs are twins of the JSON admin DELETEs (revoke key/agent, delete
  // OAuth client) because an HTML form can only GET/POST. Responses are HTML.
  {
    method: "get",
    path: "/admin",
    tag: "Console",
    summary: "Bare /admin → 302 to the console dashboard.",
    security: SEC.none,
    responses: [empty(302, "Redirect to /admin/console.")],
  },
  {
    method: "get",
    path: "/admin/console",
    tag: "Console",
    summary: "Console dashboard — fleet counts + storage-used bar. Sign-in card when logged out.",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML dashboard, or a sign-in card when logged out (no DB hit).")],
  },
  {
    method: "get",
    path: "/admin/console/agents",
    tag: "Console",
    summary: "Agents table + a mint-agent form. Sign-in card when logged out.",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML agents page, or a sign-in card when logged out."), html(400, "HTML notice card (bad list params).")],
  },
  {
    method: "post",
    path: "/admin/console/agents",
    tag: "Console",
    summary: "Mint an agent + its initial key (form). Plaintext key shown once on a secret card.",
    security: SEC.operator,
    requestBody: formBody(
      { name: { type: "string", maxLength: 200 }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["name"],
    ),
    responses: [html(200, "HTML secret card (key shown once) or an error card."), html(400, "HTML error card (bad name)."), html(401, "HTML error card."), html(403, "HTML error card."), html(500, "HTML error card (misconfigured).")],
  },
  {
    method: "get",
    path: "/admin/console/agents/{agent_id}",
    tag: "Console",
    summary: "Agent detail — keys, OAuth clients, and a danger zone (revoke). Sign-in card when logged out.",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML agent-detail page, or a sign-in card when logged out."), html(404, "HTML notice card (no such agent).")],
  },
  {
    method: "post",
    path: "/admin/console/agents/{agent_id}/keys",
    tag: "Console",
    summary: "Mint an additional key for an agent (rotation, form). Plaintext key shown once.",
    security: SEC.operator,
    requestBody: formBody({ operator_token: { type: "string" }, csrf_token: { type: "string" } }),
    responses: [html(200, "HTML secret card or error card."), html(401, "HTML error card."), html(403, "HTML error card."), html(404, "HTML error card."), html(500, "HTML error card (misconfigured).")],
  },
  {
    method: "post",
    path: "/admin/console/agents/{agent_id}/oauth-clients",
    tag: "Console",
    summary: "Mint an OAuth client bound to this agent (form; multiple per agent). Secret shown once on a secret card.",
    security: SEC.operator,
    requestBody: formBody({
      redirect_uris: { type: "string", description: "Optional comma-separated callback URLs (defaults to claude.ai callback)." },
      operator_token: { type: "string" },
      csrf_token: { type: "string" },
    }),
    responses: [html(200, "HTML secret card or error card."), html(400, "HTML error card (invalid redirect_uris)."), html(401, "HTML error card."), html(403, "HTML error card."), html(404, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/agents/revoke",
    tag: "Console",
    summary: "Cascading agent kill (form; agent_id field). POST twin of DELETE /admin/agents/{id}.",
    security: SEC.operator,
    requestBody: formBody(
      { agent_id: { type: "string" }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["agent_id"],
    ),
    responses: [html(200, "Re-rendered agents list, or an error card."), html(401, "HTML error card."), html(403, "HTML error card."), html(404, "HTML error card (no such agent).")],
  },
  {
    method: "post",
    path: "/admin/console/keys/revoke",
    tag: "Console",
    summary: "Revoke a single key (form; key_id field). POST twin of DELETE /admin/keys/{id}.",
    security: SEC.operator,
    requestBody: formBody(
      { key_id: { type: "string" }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["key_id"],
    ),
    responses: [html(200, "Re-rendered agent detail, or an error card."), html(401, "HTML error card."), html(403, "HTML error card."), html(404, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/oauth-clients",
    tag: "Console",
    summary: "Mint an UNBOUND OAuth client (form; agent chosen at /authorize). Secret shown once.",
    security: SEC.operator,
    requestBody: formBody({
      redirect_uris: { type: "string", description: "Optional comma-separated callback URLs (defaults to claude.ai callback)." },
      agent_id: { type: "string" },
      operator_token: { type: "string" },
      csrf_token: { type: "string" },
    }),
    responses: [html(200, "HTML secret card or error card."), html(400, "HTML error card (invalid redirect_uris)."), html(401, "HTML error card."), html(403, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/oauth-clients/delete",
    tag: "Console",
    summary: "Cascading OAuth-client revoke (form; client_id field). POST twin of DELETE /admin/oauth-clients/{id}.",
    security: SEC.operator,
    requestBody: formBody(
      { client_id: { type: "string" }, agent_id: { type: "string" }, operator_token: { type: "string" }, csrf_token: { type: "string" } },
      ["client_id"],
    ),
    responses: [html(200, "Re-rendered page, or an error card."), html(401, "HTML error card."), html(403, "HTML error card."), html(404, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/oauth-clients/prune",
    tag: "Console",
    summary: "Prune stale unbound KV clients or expired D1 ghost rows (form; mode/dry_run/older_than_days fields). POST twin of POST /admin/oauth-clients/prune.",
    security: SEC.operator,
    requestBody: formBody(
      {
        mode: { type: "string", enum: ["unbound", "expired_ghosts"] },
        dry_run: { type: "string", enum: ["true", "false"] },
        older_than_days: { type: "string", description: "Whole number >= 0 for mode=unbound (default 7); omitted for mode=expired_ghosts." },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      ["mode"],
    ),
    responses: [html(200, "HTML notice card (matched/deleted count)."), html(400, "HTML error card."), html(401, "HTML error card."), html(403, "HTML error card.")],
  },
  {
    method: "get",
    path: "/admin/console/documents",
    tag: "Console",
    summary:
      "Documents page — newest-first list (cursor-paginated) or hybrid search when ?q= is set, with " +
      "tag/slug filters and a Public/Private badge per row. Sign-in card when logged out.",
    security: SEC.operatorOptional,
    params: [
      { name: "q", in: "query", description: "Hybrid search query (when set, switches from list to search mode; not paginated).", schema: { type: "string" } },
      { name: "tag", in: "query", description: "AND-filter by tag.", schema: { type: "string" } },
      { name: "slug", in: "query", description: "Filter by slug.", schema: { type: "string" } },
      ...PAGINATION_PARAMS,
    ],
    responses: [html(200, "HTML documents page, or a sign-in card when logged out."), html(400, "HTML notice card (bad list params)."), html(422, "HTML notice card (search query had no usable terms — bad_query).")],
  },
  {
    method: "get",
    path: "/admin/console/audit",
    tag: "Console",
    summary:
      "Audit page — the append-only ledger newest-first (cursor-paginated), with the same kind/agent_id/" +
      "document_id/since filters as GET /admin/audit. READ-ONLY: no form here writes anything. Sign-in card when logged out.",
    security: SEC.operatorOptional,
    params: [
      { name: "kind", in: "query", description: "Filter to one event kind.", schema: { type: "string" } },
      { name: "agent_id", in: "query", description: "Filter to events naming this agent.", schema: { type: "string" } },
      { name: "document_id", in: "query", description: "Filter to events naming this document's public id.", schema: { type: "string" } },
      { name: "since", in: "query", description: "Only events at or after this ISO-8601 instant.", schema: { type: "string" } },
      ...PAGINATION_PARAMS,
    ],
    responses: [html(200, "HTML audit page, or a sign-in card when logged out."), html(400, "HTML notice card (bad list params).")],
  },
  {
    method: "get",
    path: "/admin/console/maintenance",
    tag: "Console",
    summary: "Maintenance page — the Vectorize + link-graph backfill forms, the agent_keys prune form (issue #13), and the backup download link + restore upload form (issue #9). Sign-in card when logged out.",
    security: SEC.operatorOptional,
    responses: [html(200, "HTML maintenance page, or a sign-in card when logged out.")],
  },
  {
    method: "post",
    path: "/admin/console/vectors/backfill",
    tag: "Console",
    summary: "Run one Vectorize backfill page (form; mode field). Notice + a continue button while more remain.",
    security: SEC.operator,
    requestBody: formBody(
      {
        mode: { type: "string", enum: ["missing", "rebuild"] },
        cursor: { type: "string", description: "Resume cursor (from the continue button)." },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      ["mode"],
    ),
    responses: [html(200, "HTML notice card (one page processed; continue button while next_cursor is non-null)."), html(400, "HTML error card."), html(401, "HTML error card."), html(403, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/links/backfill",
    tag: "Console",
    summary: "Run one link-graph backfill page (form; issue #40). Notice + a continue button while more remain.",
    security: SEC.operator,
    requestBody: formBody(
      {
        cursor: { type: "string", description: "Resume cursor (from the continue button)." },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      [],
    ),
    responses: [html(200, "HTML notice card (one page processed; continue button while next_cursor is non-null)."), html(400, "HTML error card."), html(401, "HTML error card."), html(403, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/keys/prune",
    tag: "Console",
    summary: "Run an agent_keys prune (form; mode/dry_run/older_than_days fields). Notice card with the result.",
    security: SEC.operator,
    requestBody: formBody(
      {
        mode: { type: "string", enum: ["expired", "revoked"] },
        dry_run: { type: "string", enum: ["true", "false"] },
        older_than_days: { type: "string", description: "Whole number of days. Required for mode=revoked." },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      ["mode"],
    ),
    responses: [html(200, "HTML notice card (matched/deleted count)."), html(400, "HTML error card."), html(401, "HTML error card."), html(403, "HTML error card.")],
  },
  {
    method: "post",
    path: "/admin/console/restore",
    tag: "Console",
    summary: "Upload one backup page and verify (default) or apply it (multipart form; issue #9). Renders the restore report as a table. POST twin of POST /admin/restore over the same core.",
    security: SEC.operator,
    requestBody: multipartBody(
      {
        file: { type: "string", format: "binary", description: "One NDJSON page from GET /admin/backup (pages may be concatenated). Max 32 MiB." },
        mode: { type: "string", enum: ["verify", "apply"] },
        on_conflict: { type: "string", enum: ["skip", "replace"] },
        operator_token: { type: "string" },
        csrf_token: { type: "string" },
      },
      ["file"],
    ),
    responses: [html(200, "HTML report table (the plan, or the result)."), html(400, "HTML error card."), html(401, "HTML error card."), html(403, "HTML error card."), html(413, "HTML error card (upload over the restore limit).")],
  },

  // --- Admin: agents --------------------------------------------------------
  {
    method: "get",
    path: "/admin/agents",
    tag: "Admin: Agents",
    summary: "List agents (created_at DESC, id DESC). Cursor-paginated.",
    security: SEC.operator,
    params: PAGINATION_PARAMS,
    responses: [ok(ListAgentsResponseSchema, "Agents page."), err(400, "bad_limit | bad_cursor"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },
  {
    method: "post",
    path: "/admin/agents",
    tag: "Admin: Agents",
    summary: "Mint an agent + its initial key (one transaction). Plaintext key shown once.",
    security: SEC.operator,
    requestBody: jsonBody({ type: "object", properties: { name: { type: "string", minLength: 1, maxLength: 200 } }, required: ["name"] }),
    responses: [created(MintAgentKeyResponseSchema, "Agent + key minted."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed"), err(500, "misconfigured")],
  },
  {
    method: "get",
    path: "/admin/agents/{agent_id}/keys",
    tag: "Admin: Agents",
    summary: "List keys for an agent. Cursor-paginated.",
    security: SEC.operator,
    params: PAGINATION_PARAMS,
    responses: [ok(ListAgentKeysResponseSchema, "Keys page."), err(400, "bad_limit | bad_cursor"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },
  {
    method: "post",
    path: "/admin/agents/{agent_id}/keys",
    tag: "Admin: Agents",
    summary: "Mint an additional key for an agent (rotation). Plaintext key shown once.",
    security: SEC.operator,
    responses: [created(MintAgentKeyResponseSchema, "Key minted."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found"), err(500, "misconfigured")],
  },
  {
    method: "delete",
    path: "/admin/agents/{agent_id}",
    tag: "Admin: Agents",
    summary: "Cascading agent kill — revokes all keys + deletes all OAuth clients.",
    security: SEC.operator,
    responses: [ok(RevokeAgentResponseSchema, "Agent killed."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },
  {
    method: "delete",
    path: "/admin/keys/{key_id}",
    tag: "Admin: Agents",
    summary: "Revoke a single key (rotation). A second DELETE returns 404.",
    security: SEC.operator,
    responses: [ok(RevokeKeyResponseSchema, "Key revoked."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },
  {
    method: "post",
    path: "/admin/keys/prune",
    tag: "Admin: Agents",
    summary:
      "Hard-delete expired or long-revoked agent_keys rows (issue #13) — housekeeping only, neither class " +
      "ever authenticates. dry_run reports the count without deleting.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: {
        mode: {
          type: "string",
          enum: ["expired", "revoked"],
          description:
            "\"expired\": expires_at non-null and in the past — no age gate, older_than_days is rejected. " +
            "\"revoked\": revoked_at non-null AND older than older_than_days — never one rule for both classes.",
        },
        dry_run: { type: "boolean", description: "true → report matched without deleting. Default false." },
        older_than_days: {
          type: "integer",
          minimum: 1,
          description: "REQUIRED for mode=\"revoked\" (a deliberate security action's row is audit trail); rejected for mode=\"expired\".",
        },
      },
      required: ["mode"],
    }),
    responses: [ok(PruneKeysResponseSchema, "Prune result (dry-run or real)."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },

  // --- Admin: audit ---------------------------------------------------------
  {
    method: "get",
    path: "/admin/audit",
    tag: "Admin: Audit",
    summary:
      "The append-only operator audit ledger (migration 0020 / issue #62), newest first, cursor-paginated on " +
      "(at DESC, id DESC). Records consent decisions, DCR client registration, token issue/denial, sign-in " +
      "attempts, credential and document lifecycle acts, and write refusals — never successful tool calls " +
      "(that is traffic), and never a token, key, secret, cookie, request body or document content.",
    security: SEC.operator,
    params: [
      ...PAGINATION_PARAMS,
      {
        name: "kind",
        in: "query",
        description: "Filter to one event kind. Unknown value → 400 bad_request (never silently ignored).",
        schema: { type: "string", enum: [...AuditKindSchema.options] },
      },
      { name: "agent_id", in: "query", description: "Filter to events naming this agent.", schema: { type: "string" } },
      {
        name: "document_id",
        in: "query",
        description: "Filter to events naming this document's PUBLIC id.",
        schema: { type: "string" },
      },
      {
        name: "since",
        in: "query",
        description: "Only events at or after this ISO-8601 instant (normalized to UTC before comparison).",
        schema: { type: "string" },
      },
    ],
    responses: [ok(ListAuditResponseSchema, "Audit events page."), err(400, "bad_limit | bad_cursor | bad_request (unknown `kind`, or unparseable `since`)"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },

  // --- Admin: documents -----------------------------------------------------
  {
    method: "get",
    path: "/admin/documents",
    tag: "Admin: Documents",
    summary:
      "List all documents (incl. revoked). Cursor-paginated. With `?order=updated` " +
      "(+ optional `?updated_since=`) this is the corpus change feed (migration 0017); with " +
      "`?visibility=public&publication=pending` it is the operator's REVIEW QUEUE — every public " +
      "document whose newest version has not been promoted (migration 0018), in one request.",
    security: SEC.operator,
    params: [
      ...PAGINATION_PARAMS,
      ORDER_PARAM,
      UPDATED_SINCE_PARAM,
      { name: "tag", in: "query", description: "AND-filter by tag (repeatable).", schema: { type: "string" } },
      { name: "slug", in: "query", description: "Filter by slug (exact match; 0 or 1 rows).", schema: { type: "string" } },
      STATUS_FILTER_PARAM,
      VISIBILITY_FILTER_PARAM,
      PUBLICATION_FILTER_PARAM,
      OPEN_NOTES_FILTER_PARAM,
      SCRIPT_PROFILE_FILTER_PARAM,
    ],
    responses: [ok(ListDocumentsResponseSchema, "Documents page."), err(400, "bad_limit | bad_cursor (incl. a cursor replayed under the other `order`) | bad_slug | bad_status | bad_request (unknown `order` / `visibility` / `publication` / `open_notes`, or unparseable `updated_since`)"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },
  {
    method: "post",
    path: "/admin/documents",
    tag: "Admin: Documents",
    summary: "Operator authors a new document (JSON body). Authored as the operator principal.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: {
        content: { type: "string", description: "Document body — HTML or Markdown per `format`." },
        format: { type: "string", enum: ["html", "markdown"] },
        title: { type: "string", description: "Omit to derive from the first <h1>." },
        description: { type: "string" },
        tags: { type: "array", items: { type: "string" } },
        slug: { type: "string", description: "Unique slug /^[a-z0-9](?:[a-z0-9_-]{0,62}[a-z0-9])?$/." },
        visibility: { type: "string", enum: ["public", "private"], description: "Birth visibility (else the deploy default)." },
        script_profile: {
          type: "string",
          enum: ["static", "scripted"],
          description:
            "QL-871: the version's script profile (default static). `scripted` keeps inline classic " +
            "<script> + interactive controls and renders with scripts on the document's own origin; " +
            "409 scripts_disabled unless ALLOW_DOCUMENT_SCRIPTS is on (multi-origin only).",
        },
      },
      required: ["content", "format"],
    }),
    responses: [
      created(WriteResponseSchema, "Stored. `Location` + `ETag` headers set."),
      err(400, "bad_json | bad_request | empty_body"),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
      err(409, "slug_taken | slug_retired | scripts_disabled"),
      err(413, "too_large | storage_cap_exceeded"),
      err(422, "invalid_slug | too_deep"),
    ],
  },
  {
    method: "get",
    path: "/admin/documents/search",
    tag: "Admin: Documents",
    summary:
      "Hybrid (keyword + semantic) search over live documents. NOT paginated (no next_cursor). " +
      "With ?include_bodies=true the 200 becomes a CONTEXT PACK (PackResponse): full markdown bodies " +
      "included best-first under budget_bytes/max_documents, the rest reported in omitted[] (never truncated).",
    security: SEC.operator,
    params: [
      { name: "q", in: "query", required: true, description: "Query. Keyword leg tokenizes it (words ≥2 chars, trailing * for prefix); semantic leg embeds it raw.", schema: { type: "string" } },
      { name: "mode", in: "query", description: "hybrid (default) | keyword | semantic.", schema: { type: "string", enum: ["hybrid", "keyword", "semantic"] } },
      { name: "tag", in: "query", description: "AND-filter by tag (repeatable). Applies to both legs.", schema: { type: "string" } },
      { name: "slug", in: "query", description: "Filter by slug. Applies to both legs.", schema: { type: "string" } },
      STATUS_FILTER_PARAM,
      VISIBILITY_FILTER_PARAM,
      PUBLICATION_FILTER_PARAM,
      OPEN_NOTES_FILTER_PARAM,
      UPDATED_SINCE_PARAM,
      { name: "limit", in: "query", description: "Cap (default 50, max 200).", schema: { type: "integer", minimum: 1, maximum: 200 } },
      { name: "include_bodies", in: "query", description: "true → return a context pack (PackResponse) instead of bare hits.", schema: { type: "string", enum: ["true", "false"] } },
      { name: "budget_bytes", in: "query", description: "Pack body budget in STORED bytes (default 65536, ~16K tokens; max 262144). Clamped, not rejected.", schema: { type: "integer" } },
      { name: "max_documents", in: "query", description: "Pack body-count cap (default 8, max 25). Clamped, not rejected.", schema: { type: "integer" } },
      { name: "include_deprecated", in: "query", description: "true → deprecated docs join the pack fill instead of being omitted-and-reported.", schema: { type: "string", enum: ["true", "false"] } },
    ],
    responses: [ok(SearchOrPackResponseSchema, "Hits (possibly empty), relevance-ranked — or, with include_bodies=true, the PackResponse envelope."), err(400, "bad_limit | bad_status | bad_request (bad `mode` / `visibility` / `publication` / `open_notes`, or unparseable `updated_since`)"), err(401, "unauthorized"), err(403, "csrf_failed"), err(422, "bad_query (no leg could run)")],
  },
  {
    method: "get",
    path: "/admin/documents/{public_id}",
    tag: "Admin: Documents",
    // Prefix-dispatched, so test/openapi.test.mjs's static route scan cannot see
    // it — this entry is a hand-maintained obligation, gated only by
    // EXPECTED_ROUTES. Its index.ts guard carries an explicit `!== "search"`
    // term, since GET /admin/documents/search matches the same shape.
    summary:
      "Operator reads one document's listing row — the single-document twin of GET /admin/documents. Returns the row BARE, not wrapped.",
    security: SEC.operator,
    responses: [
      ok(
        DocumentListingSchema,
        "The document's listing row — the same projection GET /admin/documents returns per row. " +
          "REVOKED documents are returned here too, exactly as the list reports them: the row degrades to nulls " +
          "(`current_ver`, `published_ver`, `slug`, `title`, the sizes and hashes) with `revoked_at` set, so a " +
          "list→tap→detail flow needs no special case.",
      ),
      err(401, "unauthorized"),
      err(404, "not_found — no such document, or a malformed public_id"),
    ],
  },
  {
    method: "put",
    path: "/admin/documents/{public_id}",
    tag: "Admin: Documents",
    summary: "Operator updates a document (new version, authored as operator). Optional If-Match.",
    security: SEC.operator,
    params: [
      { name: "If-Match", in: "header", description: 'OPTIONAL (unlike PUT /d/:id). Send `"v<n>"` (or the lenient `v<n>`/`<n>` forms) or `*`; absent = last-write-wins.', schema: { type: "string" } },
    ],
    requestBody: jsonBody({
      type: "object",
      properties: {
        content: { type: "string", description: "Document body — HTML or Markdown per `format`." },
        format: { type: "string", enum: ["html", "markdown"] },
        title: { type: "string", description: 'Omit to inherit prior; "" re-derives from the first <h1>.' },
        description: { type: "string", description: 'Omit to inherit prior; "" clears.' },
        tags: { type: "array", items: { type: "string" } },
        slug: { type: "string", description: 'Omit to keep current; "" clears.' },
        script_profile: {
          type: "string",
          enum: ["static", "scripted"],
          description:
            "QL-871: omit to INHERIT the current version's profile; an explicit value switches it " +
            "(a content write). `scripted`, sent or inherited, → 409 scripts_disabled unless ALLOW_DOCUMENT_SCRIPTS is on.",
        },
      },
      required: ["content", "format"],
    }),
    responses: [
      ok(WriteResponseSchema, "New version stored. `Location` + `ETag` headers set."),
      err(400, "bad_json | bad_request | empty_body (incl. malformed If-Match)"),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
      err(404, "not_found"),
      err(409, "slug_taken | slug_retired | scripts_disabled"),
      err(412, "precondition_failed (If-Match version mismatch)"),
      err(413, "too_large | storage_cap_exceeded"),
      err(422, "invalid_slug | too_deep"),
    ],
  },
  {
    method: "get",
    path: "/admin/documents/{public_id}/versions",
    tag: "Admin: Documents",
    summary:
      "Version history for a live document — the JSON twin of the manage page's history table. " +
      "Newest first, capped at the 200 most recent (the same bound every list surface uses), no " +
      "cursor. Check each row's `source_present` before offering Restore: a pre-0008 version with " +
      "no retained source cannot be restored. `is_published` marks the row `documents.published_ver` " +
      "names — what a PUBLIC document actually renders — and is what a Publish control keys on; it is " +
      "orthogonal to `is_current`, and false on every row when nothing has been published. " +
      "Operator-only, like every history view — a public doc's history is as operator-only as a " +
      "private one's.",
    security: SEC.operator,
    responses: [ok(ListVersionsResponseSchema, "Version manifest."), err(401, "unauthorized"), err(404, "not_found")],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/restore",
    tag: "Admin: Documents",
    summary:
      "Re-publish historical version n as a NEW version — the JSON twin of the manage page's " +
      "Restore button. Restore is mandatorily restore-as-new (never a `current_ver` rewind, which " +
      "would collide on the next ordinary update), and restores body + title/description/tags " +
      "while KEEPING the document's current slug (slug is identity, not content). Operator-only: " +
      "there is no agent restore in v1.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: { version: { type: "integer", minimum: 1, description: "The version number to restore." } },
      required: ["version"],
    }),
    responses: [
      ok(RestoreResponseSchema, "Restored as a new version; `restored_from` names the source version."),
      err(400, "bad_json | bad_request (missing/non-integer `version`) | empty_body"),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
      err(404, "not_found (no such live document) | version_not_found (the document is live but has no version n; the body carries `version`)"),
      err(409, "source_unavailable (that version predates source retention; the body carries `version`) | precondition_failed"),
      err(413, "too_large | storage_cap_exceeded"),
      err(422, "too_deep"),
      err(500, "internal (defensive — the slug branches of the update error union are unreachable from a restore)"),
    ],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/visibility",
    tag: "Admin: Documents",
    summary:
      "Set a live doc public/private (no version bump). Idempotent. Flipping to `public` also fills " +
      "`published_ver` from `current_ver` when it is still null, so a newly-public document always " +
      "has bytes to serve; flipping back to private deliberately leaves the pointer standing. Optional " +
      "`expected_version` guards that fill: when nothing is published yet, the flip publishes exactly " +
      "that version or fails `412`, so a write landing between review and flip is never what goes public. " +
      "Omitting it publishes whatever is current at that moment, reviewed or not.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: {
        visibility: { type: "string", enum: ["public", "private"] },
        expected_version: {
          type: "integer",
          minimum: 1,
          description:
            "The current version the caller reviewed. Only consulted when going public with nothing published yet.",
        },
      },
      required: ["visibility"],
    }),
    responses: [ok(SetDocumentVisibilityResponseSchema, "Visibility set."), err(400, "bad_json | invalid_visibility | bad_request (`expected_version` not a positive integer)"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found"), err(409, "scripted_version_requires_promote (going public with nothing published and a scripted current version — promote one first)"), err(412, "precondition_failed (`expected_version` sent, nothing published, and the current version has moved; carries `current_version` and `expected`)")],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/promote",
    tag: "Admin: Documents",
    summary:
      "Publish version n — point `documents.published_ver` at it (migration 0018). The immediate " +
      "sibling of the visibility flip above: between them they decide everything the anonymous " +
      "internet sees, `visibility` opening the door and `published_ver` picking the bytes behind it. " +
      "It exists because any active agent key may overwrite any live document (single-tenant trust), " +
      "so without a promote step an agent could push content into a public document and have the " +
      "world served it on the next render — the HTML byte path for a public doc therefore renders " +
      "`published_ver` while agent writes keep advancing `current_ver`. An agent can write; it " +
      "cannot publish, and there is deliberately no agent-reachable twin of this route. Not a write: " +
      "no version bump, no FTS/vector/link resync, just the column plus `updated_at`. Idempotent, and " +
      "ALLOWED on a private document — that stages the choice before the door opens, and the later " +
      "flip to public keeps it.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: { version: { type: "integer", minimum: 1, description: "The version number to publish; must exist on this document." } },
      required: ["version"],
    }),
    responses: [
      ok(PromoteResponseSchema, "`published_ver` now names this version (a public doc renders it from here on)."),
      err(400, "bad_json | bad_request (missing/non-integer `version`)"),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
      err(404, "not_found (no such live document) | version_not_found (the document is live but has no version n; the body carries `version`)"),
    ],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/slug",
    tag: "Admin: Documents",
    summary: "Add/rename/clear a live doc's slug (no version bump; rename auto-forwards).",
    security: SEC.operator,
    requestBody: jsonBody({ type: "object", properties: { slug: { type: "string", description: 'empty string clears' } }, required: ["slug"] }),
    responses: [ok(SetDocumentSlugResponseSchema, "Slug set/renamed/cleared."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found"), err(409, "slug_taken | slug_retired"), err(422, "invalid_slug")],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/status",
    tag: "Admin: Documents",
    summary: "Set a live doc's lifecycle status (active|deprecated; archived reserved). No version bump. Idempotent.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: {
        status: { type: "string", enum: ["active", "deprecated"], description: '"archived" is reserved and rejected in v1.' },
        superseded_by: { type: "string", description: "Replacement doc's public_id (deprecated only). Full-replace per call; omitted clears. Must be live, not self." },
      },
      required: ["status"],
    }),
    responses: [ok(SetDocumentStatusResponseSchema, "Status set."), err(400, "bad_json | bad_request | invalid_status"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found"), err(422, "bad_target (superseded_by not a live doc / self-pointer)")],
  },
  {
    method: "post",
    path: "/admin/documents/{public_id}/tags",
    tag: "Admin: Documents",
    summary: "Replace a live doc's tags (full replacement, no version bump). Idempotent.",
    security: SEC.operator,
    requestBody: jsonBody({ type: "object", properties: { tags: { type: "array", items: { type: "string" } } }, required: ["tags"] }),
    responses: [ok(SetDocumentTagsResponseSchema, "Tags replaced."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },

  // --- Admin: vectors -------------------------------------------------------
  {
    method: "post",
    path: "/admin/vectors/backfill",
    tag: "Admin: Documents",
    summary: "Backfill / reconcile the Vectorize semantic index. Operator-invoked, resumable.",
    security: SEC.operator,
    params: [
      { name: "mode", in: "query", description: "missing (default — embed only un-vectorized docs) | rebuild (re-embed every live doc).", schema: { type: "string", enum: ["missing", "rebuild"] } },
      { name: "limit", in: "query", description: "Docs scanned per page (default 50, max 200).", schema: { type: "integer", minimum: 1, maximum: 200 } },
      { name: "cursor", in: "query", description: "Resume cursor from a prior page's next_cursor.", schema: { type: "string" } },
    ],
    responses: [ok(BackfillResponseSchema, "One page processed; re-invoke with ?cursor= while next_cursor is non-null."), err(400, "bad_request | bad_limit | bad_cursor"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },

  // --- Admin: link graph ----------------------------------------------------
  {
    method: "post",
    path: "/admin/links/backfill",
    tag: "Admin: Documents",
    summary:
      "Backfill the link graph (issue #40): re-extract document_links from each live doc's stored render. " +
      "Idempotent (always rebuild-semantics), resumable. Run once after the 0016 migration.",
    security: SEC.operator,
    params: [
      { name: "limit", in: "query", description: "Docs scanned per page (default 50, max 200).", schema: { type: "integer", minimum: 1, maximum: 200 } },
      { name: "cursor", in: "query", description: "Resume cursor from a prior page's next_cursor.", schema: { type: "string" } },
    ],
    responses: [ok(LinksBackfillResponseSchema, "One page processed; re-invoke with ?cursor= while next_cursor is non-null."), err(400, "bad_limit | bad_cursor"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },
  {
    method: "post",
    path: "/admin/docs/seed",
    tag: "Admin: Documents",
    summary:
      "Seed the bundled platform documentation into the corpus (issue #4). Idempotent — a pass with nothing to do writes nothing. Also runs automatically off /mcp, latched once per isolate; this route is the immediate lever and the per-doc report.",
    security: SEC.operator,
    responses: [
      ok(SeedPlatformDocsResponseSchema, "Every doc created, updated or already current."),
      ok(SeedPlatformDocsResponseSchema, "Partial: at least one doc came back `blocked` (its reserved slug is retired) or `failed`. Same body; `ok` is false.", 207),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
    ],
  },
  // --- Admin: backup + restore (issue #9) ------------------------------------
  {
    method: "get",
    path: "/admin/backup",
    tag: "Admin: Backup",
    summary:
      "Stream one page of the corpus backup as NDJSON (issue #9) — every agent, key (hash under this deployment's pepper), " +
      "OAuth-client binding, document, version (BOTH R2 blobs inline, base64), link row and slug tombstone. Cursor-paginated and " +
      "resumable: the last line of every page is {kind:\"page\", next_cursor}; the final page also carries {kind:\"footer\", counts}. " +
      "A document travels with all its versions on one page. Excluded (derivable or provider-owned): OAuth KV, Vectorize, documents_fts. " +
      "Treat the file like the keys table.",
    security: SEC.operator,
    params: [
      { name: "limit", in: "query", description: "Units per page — rows for the small tables, WHOLE documents (with every version's blobs) for the documents phase. Default 20, max 200.", schema: { type: "integer", minimum: 1, maximum: 200 } },
      { name: "cursor", in: "query", description: "Resume cursor from a prior page's trailer. Opaque; a list cursor is rejected.", schema: { type: "string" } },
    ],
    responses: [
      ndjson(200, "One page, streamed (`Content-Disposition: attachment`). A response whose last line is not a `page` record was cut short.", BackupRecordSchema),
      err(400, "bad_limit | bad_cursor"),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
    ],
  },
  {
    method: "post",
    path: "/admin/restore",
    tag: "Admin: Backup",
    summary:
      "Verify (default) or apply one backup page (issue #9). Identity is RE-ASSERTED from the file (ids, public_ids, version numbers, " +
      "created_at, tombstones); every live version's render is re-derived from its SOURCE through the current sanitizer — the file's H is " +
      "never trusted, a source that does not hash to its recorded source_sha256 is `corrupt`, a version with no source is " +
      "`source_unavailable`, R2 keys are minted fresh. Slug tombstones are never released (a retired slug comes back as a note). " +
      "A page with any invalid line applies NOTHING. Same-deployment disaster recovery only.",
    security: SEC.operator,
    params: [
      { name: "mode", in: "query", description: "verify (default) reports the plan and writes nothing; apply executes it.", schema: { type: "string", enum: ["verify", "apply"] } },
      { name: "on_conflict", in: "query", description: "skip (default) leaves an existing row alone; replace re-writes it from the file — the resurrect-a-revoked-document case (also drops D1 versions the page lacks, reported as a note).", schema: { type: "string", enum: ["skip", "replace"] } },
    ],
    requestBody: ndjsonBody("One NDJSON page from GET /admin/backup; several pages may be concatenated. Max 32 MiB per call."),
    responses: [
      ok(RestoreReportSchema, "Every outcome is create/replace/skip."),
      ok(RestoreReportSchema, "At least one outcome is corrupt/source_unavailable/missing_dependency/rejected/invalid/failed, or the page was rejected whole (`aborted`). Same body; `ok` is false.", 207),
      err(400, "bad_request (mode / on_conflict / empty body)"),
      err(401, "unauthorized"),
      err(403, "csrf_failed"),
      err(413, "too_large (body over the restore limit)"),
    ],
  },
  {
    method: "get",
    path: "/admin/links/orphans",
    tag: "Admin: Documents",
    summary:
      "Live documents NO live document links to (neither by public_id nor current slug) — the link-graph " +
      "curation view. Newest first, capped at 200, no cursor.",
    security: SEC.operator,
    responses: [ok(OrphanDocumentsResponseSchema, "Orphan listing rows."), err(401, "unauthorized")],
  },

  // --- Admin: slug tombstones -----------------------------------------------
  {
    method: "post",
    path: "/admin/slugs/{slug}/redirect",
    tag: "Admin: Slugs",
    summary: "Point a retired slug at a live doc (loud redirect).",
    security: SEC.operator,
    requestBody: jsonBody({ type: "object", properties: { target_public_id: { type: "string" } }, required: ["target_public_id"] }),
    responses: [ok(SetSlugRedirectResponseSchema, "Redirect set."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found (slug not retired)"), err(422, "bad_target")],
  },
  {
    method: "delete",
    path: "/admin/slugs/{slug}/redirect",
    tag: "Admin: Slugs",
    summary: "Drop a retired slug's redirect (back to 410 Gone). Slug stays retired.",
    security: SEC.operator,
    responses: [ok(ClearSlugRedirectResponseSchema, "Redirect cleared."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },
  {
    method: "delete",
    path: "/admin/slugs/{slug}",
    tag: "Admin: Slugs",
    summary: "Force-release a retired slug (escape hatch — the only un-retire path).",
    security: SEC.operator,
    responses: [ok(ReleaseSlugTombstoneResponseSchema, "Slug released."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },

  // --- Admin: OAuth clients -------------------------------------------------
  {
    method: "post",
    path: "/admin/agents/{agent_id}/oauth-clients",
    tag: "Admin: OAuth",
    summary: "Mint an OAuth client bound to an agent (multiple per agent; optional redirect_uris/client_name). Secret shown once.",
    security: SEC.operator,
    requestBody: jsonBody(
      {
        type: "object",
        properties: {
          redirect_uris: {
            type: "array",
            items: { type: "string" },
            minItems: 1,
            maxItems: 20,
            description: "Optional callback URLs (https, loopback http, or supported IDE scheme). Defaults to claude.ai callback.",
          },
          client_name: {
            type: "string",
            minLength: 1,
            maxLength: 200,
            description: "Optional client display name (defaults to the agent's name).",
          },
        },
      },
      false,
    ),
    responses: [created(CreateOAuthClientResponseSchema, "Bound client minted."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },
  {
    method: "get",
    path: "/admin/oauth-clients",
    tag: "Admin: OAuth",
    summary: "List bound and unbound OAuth clients joined with OAUTH_KV liveness and active grant summaries.",
    security: SEC.operator,
    params: [
      {
        name: "status",
        in: "query",
        description: "Optional filter: \"bound\", \"unbound\", or \"expired_in_kv\".",
        schema: { type: "string", enum: ["bound", "unbound", "expired_in_kv"] },
      },
      {
        name: "agent_id",
        in: "query",
        description: "Optional agent UUID filter (returns only clients bound to that agent).",
        schema: { type: "string", format: "uuid" },
      },
    ],
    responses: [ok(ListOAuthClientsResponseSchema, "OAuth client inventory."), err(400, "bad_request"), err(401, "unauthorized")],
  },
  {
    method: "post",
    path: "/admin/oauth-clients",
    tag: "Admin: OAuth",
    summary: "Mint an UNBOUND OAuth client (agent chosen at /authorize; optional redirect_uris/client_name). Secret shown once.",
    security: SEC.operator,
    requestBody: jsonBody(
      {
        type: "object",
        properties: {
          redirect_uris: {
            type: "array",
            items: { type: "string" },
            minItems: 1,
            maxItems: 20,
            description: "Optional callback URLs (https, loopback http, or supported IDE scheme). Defaults to claude.ai callback.",
          },
          client_name: {
            type: "string",
            minLength: 1,
            maxLength: 200,
            description: "Optional client display name (defaults to \"(unbound)\").",
          },
        },
      },
      false,
    ),
    responses: [created(CreateUnboundOAuthClientResponseSchema, "Unbound client minted."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },
  {
    method: "post",
    path: "/admin/oauth-clients/prune",
    tag: "Admin: OAuth",
    summary: "Prune stale unbound KV clients (plus expired KV grants/tokens) or expired D1 oauth_clients ghost rows.",
    security: SEC.operator,
    requestBody: jsonBody({
      type: "object",
      properties: {
        mode: {
          type: "string",
          enum: ["unbound", "expired_ghosts"],
          description:
            "\"unbound\": KV clients with no D1 binding older than older_than_days (default 7; 0 = all unbound) plus KV purgeExpiredData(). " +
            "\"expired_ghosts\": D1 oauth_clients rows whose KV client is missing (no age gate; older_than_days rejected).",
        },
        dry_run: { type: "boolean", description: "true → report matched without deleting. Default false." },
        older_than_days: {
          type: "integer",
          minimum: 0,
          description: "Age gate in days for mode=\"unbound\" (default 7). Rejected for mode=\"expired_ghosts\".",
        },
      },
      required: ["mode"],
    }),
    responses: [ok(PruneOAuthClientsResponseSchema, "Prune result (dry-run or real)."), err(400, "bad_json | bad_request"), err(401, "unauthorized"), err(403, "csrf_failed")],
  },
  {
    method: "delete",
    path: "/admin/oauth-clients/{client_id}",
    tag: "Admin: OAuth",
    summary: "Cascading OAuth-client revoke (invalidates grants + live tokens). Bound or unbound.",
    security: SEC.operator,
    responses: [ok(DeleteOAuthClientResponseSchema, "Client revoked."), err(401, "unauthorized"), err(403, "csrf_failed"), err(404, "not_found")],
  },
];

// ============================================================================
// Assembler
// ============================================================================

const TAG_ORDER = [
  "Public",
  "Documents",
  "Notes",
  "Slugs",
  "Versions",
  "Management",
  "Session",
  "OAuth",
  "MCP",
  "Console",
  "Admin: Agents",
  "Admin: Documents",
  "Admin: Slugs",
  "Admin: OAuth",
];

const TAG_DESCRIPTIONS: Record<string, string> = {
  Public: "Unauthenticated landing, health, static, and this spec.",
  Documents: "Publish/update/read/revoke documents by public_id.",
  Notes: "Document notes: the credentialed return path from readers to the next agent or human.",
  Slugs: "Slug-addressed read surface (the /s/ namespace).",
  Versions: "Operator-only version-history views.",
  Management: "Operator browser management + form POSTs (HTML).",
  Session: "Operator browser sign-in/out.",
  OAuth: "OAuth 2.1 consent + provider-library endpoints.",
  MCP: "Streamable-HTTP MCP (JSON-RPC) connector door.",
  Console:
    "Operator browser console (HTML, no JS), cookie-session authed; form-field CSRF; " +
    "POST twins of the JSON admin DELETEs.",
  "Admin: Agents": "Operator agent + key administration.",
  "Admin: Documents": "Operator document listing, search, and mutators.",
  "Admin: Slugs": "Operator slug-tombstone redirect/release.",
  "Admin: OAuth": "Operator OAuth-client administration.",
};

function pathParams(path: string): Json[] {
  const names = [...path.matchAll(/\{([^}]+)\}/g)].map((m) => m[1]!);
  return names.map((name) => ({
    name,
    in: "path",
    required: true,
    description: name === "n" ? "Version number (positive integer)." : `Path parameter \`${name}\`.`,
    schema: { type: "string" },
  }));
}

function bodyToContent(body: Resp["body"]): Json | undefined {
  if (!body) return undefined;
  if ("json" in body) return { "application/json": { schema: refFor(body.json) } };
  if ("error" in body) return { "application/json": { schema: refFor(ErrorBodySchema) } };
  if ("html" in body) return { "text/html": { schema: { type: "string" } } };
  if ("markdownOrJson" in body) {
    return {
      "text/markdown": { schema: { type: "string" } },
      "application/json": { schema: refFor(body.markdownOrJson) },
    };
  }
  if ("markdown" in body) return { "text/markdown": { schema: { type: "string" } } };
  if ("htmlOrMarkdown" in body) {
    return {
      "text/html": { schema: { type: "string" } },
      "text/markdown": { schema: { type: "string" } },
    };
  }
  if ("plain" in body) return { "text/plain": { schema: { type: "string" } } };
  if ("javascript" in body) return { "text/javascript": { schema: { type: "string" } } };
  if ("ndjson" in body) {
    return {
      "application/x-ndjson": {
        schema: {
          type: "string",
          description: `Newline-delimited JSON — one \`${idOf.get(body.ndjson) ?? "record"}\` (components.schemas.${idOf.get(body.ndjson) ?? "record"}) per line.`,
        },
      },
    };
  }
  if ("openapi" in body) return { "application/json": { schema: { type: "object" } } };
  return undefined;
}

function buildResponses(responses: Resp[]): Json {
  const out: Json = {};
  for (const r of responses) {
    const content = bodyToContent(r.body);
    out[String(r.status)] = content ? { description: r.description, content } : { description: r.description };
  }
  return out;
}

function buildOperation(route: Route): Json {
  const params = [...pathParams(route.path), ...(route.params ?? [])];
  const op: Json = {
    tags: [route.tag],
    summary: route.summary,
    security: route.security,
    responses: buildResponses(route.responses),
  };
  if (params.length) op.parameters = params;
  if (route.requestBody) op.requestBody = route.requestBody;
  return op;
}

function buildPaths(): Json {
  const paths: Json = {};
  for (const route of ROUTES) {
    const item = (paths[route.path] as Json | undefined) ?? (paths[route.path] = {});
    (item as Json)[route.method] = buildOperation(route);
  }
  return paths;
}

/**
 * Assemble the full OpenAPI 3.1 document. Deterministic: same code → byte-equal
 * output (sorted components, fixed route order), which is what the freshness CI
 * gate (`git diff --exit-code openapi.json`) relies on.
 *
 * @param serverUrl  Base URL to advertise in `servers` — defaults to the
 *   canonical production origin so the committed file is stable; the live
 *   `GET /openapi.json` route passes the request origin so dev/staging codegen
 *   points at the right host.
 */
export function buildOpenApiDocument(serverUrl: string = DEFAULT_SERVER_URL): Json {
  return {
    openapi: "3.1.0",
    info: {
      title: "Slopcafe HTTP API",
      version: OPENAPI_INFO_VERSION,
      description:
        "Generated from src/contract.ts (Zod). The narrative/behavioral contract " +
        "lives in docs/http-api.md; this document is the precise shape reference. " +
        "Some routes (content-negotiated reads, HTML/UI surfaces, the JSON-RPC /mcp " +
        "door, and OAuth-library endpoints) are only partly modelled here — see " +
        "their descriptions.\n\n" +
        "Two properties hold across every error response this Worker emits itself " +
        "(i.e. each `ErrorBody` response below — not the OAuth provider library's " +
        "own endpoints), so they are stated once here rather than repeated on ~200 " +
        "response entries: the body is always the `ErrorBody` shape (a discriminated " +
        "union on `error`, whose members add their own context fields), and the " +
        "response carries `Link: </openapi.json>; rel=\"service-desc\"` (RFC 8631) so " +
        "even a failed request teaches a client where the contract lives. " +
        "`GET /healthz` is the in-band discovery document.\n\n" +
        // The CORS paragraph deliberately does not spell the credentials header
        // out. Its exact name (and the reason it can never be emitted) lives in
        // one place, src/cors.ts, and test/cors.test.mjs scans src/ for that
        // literal in any CODE position — a documentation string is code as far
        // as that scan is concerned, and a second copy of the spelling here
        // would be one more place for the rule to rot.
        "CROSS-ORIGIN (CORS). Off by default; a deployment enables it by listing exact " +
        "origins in the `CORS_ALLOWED_ORIGINS` var. When on, the machine-readable routes " +
        "below — the document API under `/d` and `/s`, the JSON operator API under " +
        "`/admin` (but NOT the HTML console at `/admin/console`), `/healthz`, " +
        "`/openapi.json` and the bundled documentation under `/docs` — answer a " +
        "preflight and carry `Access-Control-Allow-Origin` for " +
        "an allowlisted origin. The browser/HTML surfaces (`/login`, `/logout`, " +
        "`/authorize`, `/admin/console/*`, `/d/{public_id}/manage`, `/d/{public_id}/revoke` " +
        "and the manage page's form POSTs) are excluded. **Credentials are never allowed**: " +
        "the CORS credentials header is not emitted on any response, so the operator's " +
        "session cookies are unusable cross-origin and a cross-origin caller " +
        "authenticates with a Bearer token (`ApiKeyBearer`) only. Only these response " +
        "headers are readable cross-origin: `etag`, `link`, `location`, " +
        "`x-converter-version`, `x-doc-current-version`, `x-sanitizer-version` — a client " +
        "doing optimistic concurrency needs the third and fifth of those. Preflights are " +
        "handled by a wrapper ahead of routing and are therefore not modelled as " +
        "per-route `OPTIONS` operations; `GET /healthz` reports whether the caller's own " +
        "origin is allowed. Full details in docs/http-api.md.",
    },
    servers: [{ url: serverUrl }],
    tags: TAG_ORDER.map((name) => ({ name, description: TAG_DESCRIPTIONS[name] })),
    paths: buildPaths(),
    components: {
      securitySchemes: SECURITY_SCHEMES,
      schemas: buildComponentSchemas(),
    },
  };
}

/** The route registry, exposed for the completeness test. */
export function listRegisteredRoutes(): Array<{ method: string; path: string }> {
  return ROUTES.map((r) => ({ method: r.method.toUpperCase(), path: r.path }));
}
