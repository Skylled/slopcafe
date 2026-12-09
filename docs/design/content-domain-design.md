# Separate content domain (+ scripted documents) — design note

**Status:** **deferred — post-V1 (refreshed 2026-12 for pickup).** Not built yet;
this is the plan of record for when it ships. The motivating feature is
**scripted (JS) documents**, and the separate content domain is the security
prerequisite for them (§1). Within the Interoperable Context initiative,
scripted documents close the gap against the labs' native artifact and site
features.

The whole matter — domain split *and* JS support — ships as one coherent
capability: the split buys nothing a user notices until scripts turn on, though
it can be landed incrementally behind the `CONTENT_ORIGIN` /
`ALLOW_DOCUMENT_SCRIPTS` config ladder (§5). Two constraints are **locked** and
shape the whole design:

1. **Single-domain must stay a supported deployment.** A deployer who wants one
   origin changes nothing; two-domain is opt-in and is *required only* for JS
   (§5). Static-only single-domain is the safe default and stays byte-identical
   to today.
2. **Scripted documents must NOT be forced-public.** Private docs are scriptable
   from day one of this feature. This is the constraint that pulls the
   **content-origin capability token** (§6) into the core design rather than a
   follow-up — without it, the cookie boundary would make "private + scripted"
   impossible and JS would be a public-only tier, which we explicitly reject.
   *(Whether to relax or stage this constraint for v1 is flagged under open
   decisions below.)*

This note follows the shape of [`vector-search-design.md`](vector-search-design.md):
problem → decisions → mechanics → threat model → deferred. It builds on the
three-plane reframing in **GitHub issue #26** and promotes the "single separate
content domain … the planned next layer" already named in
[`agent-knowledge-host-spec-SOLO-v1.md`](agent-knowledge-host-spec-SOLO-v1.md) §5.

Throughout, the worked example uses `slopcafe.com` as the **app origin** and the
registered `slopcafe.tech` as the **content origin**.

---

## Status 2026-12

Audited against `main` (`99b87e2`, 21 migrations, sanitizer `ammonia-v1.8`) as
Kyle picks this back up with the newly registered `slopcafe.tech` content
origin.

### What is still accurate

- **One Worker, two custom domains** — origin isolation comes from the browser
  hostname (`slopcafe.tech` ≠ `slopcafe.com`), sharing D1 (`META`) and R2
  (`DOCS`) (§4).
- **`.tech` fits all domain/DNS/cookie assumptions** — `.tech` is an ICANN gTLD
  on the Public Suffix List, so `slopcafe.tech` and `slopcafe.com` are distinct
  registrable domains (cross-site; host-only `SameSite=Lax` cookies cannot
  cross), and flat apex hosting works via Cloudflare Custom Domains with no
  wildcard DNS or per-doc subdomains (§10–§11).
- **Config ladder & capability token** — `CONTENT_ORIGIN` unset keeps
  single-domain mode byte-identical; `ALLOW_DOCUMENT_SCRIPTS` stays inert
  without `CONTENT_ORIGIN`; short-lived HMAC tokens (`HMAC_PEPPER` +
  `CAP_EPOCH`) authorize reads on `slopcafe.tech` after D1 revoke checks (§5–§6).
- **Plane-2-only scope** — only browser-framed `/raw` bytes move to
  `slopcafe.tech`; plane 1 (API/MCP) and plane 3/4 (chrome/auth/console) stay
  on `slopcafe.com` (§2).

### What had drifted

- **Domain & `.tech` TLS:** replaced the placeholder domain with `slopcafe.tech`
  throughout; `.tech` is not HSTS-preloaded, so **Always Use HTTPS** must be
  enabled on the `slopcafe.tech` Cloudflare zone independently (§11).
- **Worker wrapper stack (`src/index.ts`):** now
  `withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler))))`. Hostname
  dispatch must sit **outside `wrapWithOAuth` and `withCors`** (sharing
  `withHeadSupport`) so `slopcafe.tech` never serves `/mcp`, `/token`,
  `/register`, `/.well-known/oauth-*`, or CORS preflights (§4).
- **Module layout (#72):** `src/serve.ts` split into `src/serve-policy.ts`,
  `src/serve-shell.ts`, `src/serve.ts`, and `src/serve-retired-slug.ts`, plus
  `src/served-version.ts` (#43); `wrangler.toml` is gitignored
  (`wrangler.toml.example` is tracked); MCP split into `src/mcp.ts`,
  `src/mcp-apps.ts`, `src/mcp-toolset.ts`, `src/mcp-tools/*.ts`, and
  `src/mcp-app-template.html` (§12).
- **Sandbox & CSP (`src/serve-policy.ts`):** `SANDBOX` is now
  `"allow-popups allow-popups-to-escape-sandbox"` (justified by no
  `allow-scripts` ⇒ no programmatic `window.open`); `SHELL_CSP` already sets
  `script-src 'self'` (`/shell.js`) and `frame-src 'self'`; `RAW_CSP` gained
  `<style>` support (v1.4), inherits `connect-src 'none'` from `default-src
  'none'`, and needs an explicit `script-src` on scripted docs (§8–§9).
- **Routes, #43 pinning & relative links:** four shells embed `/raw` (`/` via
  `HOMEPAGE_PUBLIC_ID`, `/d/:id`, `/s/:slug`, `/d/:id/v/:n`), while bundled
  `/docs/*` (`src/platform-docs.ts`) stays static on `slopcafe.com`; public
  `/raw` serves `published_ver` (`SERVED_VER_SQL`); `/d/:id/v/:n/raw` is
  operator-only for *both* public and private docs (so tokens need `"live" |
  "version"` scope); and sanitizer v1.6/v1.7 relative `/d/`, `/s/`, `/docs/`
  links require syntactic `302` redirects on `slopcafe.tech` → `APP_ORIGIN`
  (§4, §6–§7).
- **Bearer/CORS, MCP Apps, backup & search:** app-origin Bearer API reads
  (including `CORS_ALLOWED_ORIGINS` web clients) stay on `slopcafe.com` while
  blocking uncredentialed/cookie browser `/raw` renders (§3, §10); MCP Apps
  (`docs/design/mcp-apps-design.md`, `view_document`) relies on script-free `H`
  for its shadow-root fallback and needs a guardrail (§10); `markdown.rs`
  already strips `<script>` subtrees; `src/backup.ts` (#9), `src/advisories.ts`,
  and `src/audit.ts` (#62) need per-doc script flag support (§10, §12).

### Open decisions for Kyle

1. **JS & interactive HTML scope:** inline `<script>` only (`script-src
   'unsafe-inline'`) vs `<script type="module">` / CDN imports /
   `wasm-unsafe-eval`? Admit `<button>`, `<input>`, `<select>`, `<textarea>`,
   `<canvas>`, `<dialog>` and/or `on*=` attributes alongside `<script>`?
2. **Network & popup policy:** keep `connect-src 'none'` (strictly offline
   artifacts, zero exfiltration) vs host allowlist vs `connect-src https:`? Keep
   `allow-popups allow-popups-to-escape-sandbox` on scripted frames (allows
   user-gesture `window.open`) or drop popups when `allow-scripts` is set?
3. **Public vs private & opt-in authority:** enable scripted docs for both
   private and public documents from day one (locked constraint #2) or stage
   private-only first? Make enabling scripts **operator-only** (like
   `visibility`/`promote`) or **agent-declarable** on private docs (with `#43`
   `promote` still gating public exposure)?
4. **MCP Apps (`view_document`) handling:** degrade scripted docs to a metadata
   card ("Open on the web") or serve a static-sanitized fallback preview (never
   injecting scripted HTML into `#doc-fallback`)?
5. **Relative on-platform links on `slopcafe.tech`:** confirm syntactic `302`
   redirects for `/s/*`, `/d/<id>`, `/docs*` → `APP_ORIGIN` (recommended; keeps
   R2 bytes origin-agnostic).

### Proposed implementation plan (PR-sized slices)

1. **PR 1 — Config readers & pure capability-token core** (`src/content-origin.ts`,
   `src/content-cap.ts`, `src/env.ts`, `wrangler.toml.example`): fail-safe
   config ladder helpers + pure scoped `mintContentCap` / `verifyContentCap`
   (`pv: 1`, `s: "live" | "version"`, `HMAC_PEPPER` + `CAP_EPOCH`, fail-closed
   if pepper unset).
   *Tests:* `test/content-cap.test.mjs` (round-trip, expiry, tamper, scope/doc/
   version mismatch, epoch/pepper rotation, empty pepper, config ladder).
2. **PR 2 — Outermost hostname dispatch & two-domain static serving**
   (`src/index.ts`, `src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`):
   `withContentOrigin` outside `wrapWithOAuth` + `withCors` (with
   `withHeadSupport`); content routes + syntactic `302` link redirects + opaque
   `404` catch-all; all four shells wired to `CONTENT_ORIGIN` + dynamic CSP;
   app-origin `/raw` restricted to Bearer-only in two-domain mode; `/healthz`
   status block.
   *Tests:* unit tests for CSP builders, host-dispatch isolation (no OAuth/MCP/
   CORS on content host), and redirect safety; `test/e2e/content-domain.sh`
   (single-domain byte-identity, public/private/historical renders, `#43`
   `published_ver` pinning, instant revoke kill, opaque `404` parity,
   `If-None-Match` `304` after gate, `/mcp` + `/register` + `/token` 404 on
   content host).
3. **PR 3 — Schema, scripted sanitizer profile, advisories & backup/restore**
   (`migrations/0022_…sql`, `sanitizer/src/lib.rs`, `src/sanitizer.ts`,
   `src/advisories.ts`, `src/document-write.ts`, `src/backup.ts`,
   `src/contract.ts`, `src/audit.ts`, `openapi.json`): per-doc script flag,
   separate `sanitize_scripted` profile (keeping static `sanitize()`
   byte-identical, bumping `sanitizer_version()`), advisories, backup/restore
   preservation, contract/OpenAPI, and audit event.
   *Tests:* `cargo test` + `bypass_corpus.rs` (static unchanged, scripted
   allowlist enforced, `markdown.rs` drops `<script>`), `test/advisories.test.mjs`,
   `test/contract.test.mjs`, `test/backup-format.test.mjs`, `test/audit.test.mjs`,
   `test/openapi.test.mjs`.
4. **PR 4 — Scripted render gate, CSP/sandbox activation & MCP Apps guardrail**
   (`src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`,
   `src/admin-documents.ts`, `src/manage.ts`, `src/mcp-tools/*`,
   `src/mcp-app-template.html`): rung-3 scripted `RAW_CSP` + `SANDBOX`,
   opt-in controls per decision #3, and `view_document` guardrail keeping
   scripted HTML out of `#doc-fallback`.
   *Tests:* `test/mcp-errors.test.mjs`, `test/e2e/scripted-docs.sh` (rung-3
   refusal in single-domain mode, static docs unchanged in two-domain mode,
   scripted headers/sandbox, `view_document` safe degradation), plus manual
   staging verification on `slopcafe.com` + `slopcafe.tech` with Always Use
   HTTPS enabled on both zones.
5. **PR 5 — Docs, runbooks & status flip** (`docs/security-model.md`,
   `docs/http-api.md`, `docs/cloudflare-setup.md`, `docs/agent-setup-runbook.md`,
   `docs/feature-roadmap.md`, `skills/publishing.md`, SOLO spec §5/§7,
   `CLAUDE.md`, `README.md`, this note, `npm run build:docs`).
   *Tests:* `npm run typecheck && npm test` (`test:docs-bundle`, `test:openapi`,
   `test:lockstep`) and `npm run test:e2e`.

---

## 1. Problem & goal

Documents render today under `<iframe sandbox="allow-popups
allow-popups-to-escape-sandbox">` (`SANDBOX` in `src/serve-policy.ts`) with
**no** `allow-scripts` and **no** `allow-same-origin`, behind a strict CSP
(`RAW_CSP` in `src/serve-policy.ts`). *(Note: since the original draft, `SANDBOX`
gained `allow-popups allow-popups-to-escape-sandbox` so clicked `target="_blank"`
links open tabs — safe because script execution stays off; see §9.)* That static
tier is safe *same-origin* only because there is no script: the sandbox gives
the frame an opaque origin, so even though the bytes come from `slopcafe.com`,
there is no script to reach `slopcafe.com`'s cookies, session, or DOM.

The moment we want **scripted documents** (issue #3, "Consider supporting
JavaScript"), same-origin stops being safe. A doc with `allow-scripts` served
from `slopcafe.com` could script the app origin if the sandbox were ever
misconfigured or navigated directly at `/d/:id/raw` — reading the operator
session cookie surface, calling same-origin admin endpoints, or scraping CSRF
nonces from `/admin/console/*`. CSP narrows this, but the **origin** is the real
boundary, and same-origin throws it away.

The fix is the long-named **separate content domain**: serve document bytes from
a *different registrable domain* (`slopcafe.tech`) so a scripted doc runs on an
origin with **no relationship** to the app — no app cookies, no app DOM, and
(under `default-src 'none'` / `connect-src 'none'`) no network back. Then
`allow-scripts` grants the doc interactivity over *its own* inert DOM and
nothing else.

**Goal:** make scripted documents possible *without* forcing them public,
*without* breaking single-domain deployments, *without* weakening the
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
  bytes* relocate to the content origin (`slopcafe.tech`). It stays
  **authoritative and non-optional** — this is not "frontend a deployer can
  swap," it is security infrastructure that now lives on a second origin. The
  *shells* (the outer chrome at `/`, `/d/:id`, `/s/:slug`, `/d/:id/v/:n`) stay
  on the app origin and point *at* the content origin. Bundled platform
  documentation (`/docs`, `/docs/:name`, `/docs/:name/raw` in
  `src/platform-docs.ts`) is build-time static Markdown with no user scripting
  and stays on the app origin.
- **Plane 3 / plane-4 chrome** (consent `/authorize`, `/login`, `/logout`,
  `/admin/console/*`, `/d/:id/manage`, `/shell.js`, homepage branding). Stays on
  the app origin. Untouched.

The single most important non-goal: **the content origin must never become a
swappable/forkable surface.** It is the same authoritative Worker code, reached
via a second hostname. Issue #26's "let people roll a custom frontend" applies
to plane 4 only — never to plane 2's byte path.

## 3. Decisions (locked for when this ships)

1. **One Worker, two custom domains** — not two Workers (§4). Origin isolation
   comes from the *hostname the browser sees*, not from separate compute.
2. **`CONTENT_ORIGIN` is the master switch.** Unset → single-domain, static-only,
   byte-identical to today. Set → two-domain, JS-eligible (§5).
3. **In two-domain mode, the app origin emits NO browser-rendered document bytes.**
   The content origin (`slopcafe.tech`) becomes the *sole* browser iframe byte
   surface for both public and private docs (and historical versions). On
   `slopcafe.com`, uncredentialed and cookie-authenticated requests to
   `/d/:id/raw` and `/d/:id/v/:n/raw` return opaque `404` so a browser can never
   navigate directly to executable document HTML on the app origin. Programmatic
   **Bearer-authenticated** byte/API surfaces (`/text`, `/source`, `/links`,
   MCP, and `Authorization: Bearer` reads of `/d/:id`, `/s/:slug`, `/d/:id/raw`,
   `/d/:id/v/:n/raw` used by headless scripts and `CORS_ALLOWED_ORIGINS` web
   clients) stay on the app origin — Bearer headers are never ambient in a
   browser navigation, and those responses keep non-executable headers (never
   relaxing `RAW_CSP` on `slopcafe.com`).
4. **Private docs and historical versions render on the content origin via a
   short-lived capability token** minted by the app-origin shell after its
   authorization check passes (§6). This keeps "private + scripted" possible
   across the cookie boundary and preserves operator-only historical versions
   even for public documents.
5. **`allow-scripts` is per-document opt-in**, never `allow-same-origin` (§9).
   Static docs keep the maximal sandbox and scriptless `RAW_CSP` even in
   two-domain mode.
6. **The token substitutes for the principal/visibility check only** — never for
   the existence/revoked gate or the publication boundary, which the content
   branch still enforces against D1 (§6, §13). A leaked token cannot outlive a
   revoke, and a live-doc token cannot reach an unpromoted version.

## 4. Topology — one Worker, two custom domains

A Cloudflare Worker can bind to multiple custom domains. Bind the same Worker to
both `slopcafe.com` and `slopcafe.tech`.

**Wrapper-stack placement (corrected from the original note):** `src/index.ts`
now exports a four-wrapper stack around `innerHandler`:

```ts
export default withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler))));
```

Because `wrapWithOAuth` (`@cloudflare/workers-oauth-provider`) intercepts
`/mcp`, `/token`, `/register`, `/.well-known/oauth-authorization-server`, and
`/.well-known/oauth-protected-resource` **before** `innerHandler` ever runs —
and `withCors` answers `OPTIONS` preflights inside it — hostname dispatch
**cannot** live inside `innerHandler`. Placing it there would leave
`slopcafe.tech` serving OAuth discovery, DCR registration, token exchange, MCP,
and CORS headers.

Instead, content-origin dispatch sits **outside `wrapWithOAuth` and `withCors`**
(e.g., `withContentOrigin(withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler)))))`),
with `withHeadSupport` also wrapping the content branch so `HEAD /d/:id/raw`
continues to work:

```
   slopcafe.com  ───────► ┌─ one Worker, one set of bindings ──────────────────┐
   (app origin)           │  withContentOrigin (outermost)                     │
                          │    host != content origin                          │
                          │      → withAudit → wrapWithOAuth → withCors →      │
                          │        withHeadSupport → innerHandler              │
                          │        (planes 1, 3, 4 + plane-2 shells pointing   │
                          │         at slopcafe.tech + Bearer-only API reads)  │
                          │                                                    │
   slopcafe.tech ───────► │    host == content origin                          │
   (content origin)       │      → withHeadSupport → contentHandler            │
                          │        ONLY:                                       │
                          │          GET/HEAD /d/:id/raw                       │
                          │          GET/HEAD /d/:id/v/:n/raw                  │
                          │          GET /s/*, /d/<id>, /docs* → 302 APP_ORIGIN│
                          │        anonymous, no cookies, no OAuth, no CORS,   │
                          │        opaque 404 for everything else              │
                          └────────────────────────────────────────────────────┘
                                      │                    │
                                 D1 (META)             R2 (DOCS)
```

*(When `CONTENT_ORIGIN` is unset, `withContentOrigin` is a zero-cost pass-through
to the existing stack.)*

**Why syntactic redirects on `slopcafe.tech` for `/s/*`, `/d/<id>`, `/docs*`:**
Sanitizer v1.6/v1.7 injects `target="_blank" rel="noopener noreferrer"` on
relative on-platform links (`href="/s/…"`, `href="/d/…"`, `href="/docs…"`).
When document bytes are served from `https://slopcafe.tech/d/:id/raw`, the
browser resolves those relative hrefs against `https://slopcafe.tech`. Without
routing them back to `APP_ORIGIN`, every cross-document link in the corpus
would 404. A purely syntactic `302` redirect on `slopcafe.tech` for
`/s/<rest>`, `/d/<public_id>` (exact single segment — never `/raw` or `/v/`),
and `/docs` / `/docs/<rest>` → `${APP_ORIGIN}${pathname}${search}` touches no
DB, creates no existence oracle, preserves `Referrer-Policy: no-referrer`, and
keeps stored R2 bytes completely origin-agnostic (preserving single-domain mode
and backup portability).

**Why one Worker, not two.** Serving a `/raw` requires a D1 lookup (resolve
`public_id` → `revoked_at` / `visibility` / `published_ver` / `current_ver` →
R2 key + `source_format`) and an R2 GET. A "thin proxy" content Worker would
still need both bindings — it is not thin. A second Worker buys *code*
blast-radius isolation (a minimal content codebase an admin/MCP bug can't reach)
but **zero** extra *origin* isolation — that is already won by the second
hostname. Start with one Worker; revisit only if the threat model later demands
code isolation. The two-Worker variant, if ever taken, shares this note's seams
verbatim — only the deploy unit changes.

## 5. Configuration — the switch and the ladder

Four `[vars]`, following the `DEFAULT_DOCUMENT_VISIBILITY` / `SESSION_EPOCH` /
`CORS_ALLOWED_ORIGINS` / `HOMEPAGE_PUBLIC_ID` single-reader discipline
(non-secret config in gitignored `wrangler.toml`, documented in tracked
`wrangler.toml.example`, declared in `src/env.ts`, and read exclusively through
normalizing helpers in `src/content-origin.ts`):

```toml
[vars]
APP_ORIGIN             = "https://slopcafe.com"   # exact app origin for frame-ancestors & link redirects
CONTENT_ORIGIN         = "https://slopcafe.tech"  # UNSET = single-domain mode (master switch)
ALLOW_DOCUMENT_SCRIPTS = "false"                  # JS opt-in; only honorable when CONTENT_ORIGIN is set
CAP_EPOCH              = "1"                      # rotation counter for content capability tokens (default "1")
```

Origins are parsed through the same strict canonicalization rules as
`normalizeOrigin` in `src/cors.ts` (scheme + host + optional port; no path,
query, fragment, userinfo, or wildcard). In addition:

- `CONTENT_ORIGIN` and `APP_ORIGIN` must be **distinct origins** (and for
  production non-loopback hosts, distinct registrable domains over `https:`). If
  `CONTENT_ORIGIN` is set without a valid `APP_ORIGIN`, or matches `APP_ORIGIN`,
  fail closed and log (same discipline as `cors.bad_origin` /
  `HOMEPAGE_PUBLIC_ID`).
- Never allow `http:` for non-loopback `CONTENT_ORIGIN` or `APP_ORIGIN` (plain
  `http://localhost:…` / `http://127.0.0.1:…` stays permitted for `wrangler dev`).

The config **ladder** — each rung gated on the one below, so misconfiguration
fails safe:

1. **`CONTENT_ORIGIN` unset → single-domain, static-only.** Byte-serving is
   same-origin `/d/:id/raw`, shell CSP `frame-src 'self'`, raw CSP
   `frame-ancestors 'self'`, scripts off. Unchanged from today.
   `ALLOW_DOCUMENT_SCRIPTS` is **inert** here — a single-domain deploy *cannot*
   enable scripts (there is no isolated origin to run them on), and the code
   must refuse to honor it.
2. **`CONTENT_ORIGIN` set (with valid, distinct `APP_ORIGIN`) → two-domain,
   isolated rendering.** All browser-framed doc bytes serve from `slopcafe.tech`;
   private docs and historical versions carry a capability token. Still static
   unless rung 3.
3. **`ALLOW_DOCUMENT_SCRIPTS=true` (requires rung 2) → scripts eligible.**
   Per-doc opt-in then decides which docs actually get `allow-scripts` and the
   scripted `RAW_CSP` (§8–§9).

`APP_ORIGIN` is explicit (not derived from the request) because the content
branch must name it *exactly* in `frame-ancestors` (§8) and in syntactic
redirects (§4), while the content request's own `Host` is `slopcafe.tech`, not
`slopcafe.com`.

## 6. The content-origin capability token (the private & history bridge)

This is the mechanism that makes constraint #2 (no forced-public) and operator
version-history viewing hold across the domain split. `slopcafe.tech` is a
different registrable domain from `slopcafe.com`, so the operator's host-only
`SameSite=Lax` `awh_session` cookie **structurally cannot reach it** — the
content origin's principal is *always anonymous by construction*. For live
public docs that is exactly right. For **private docs** and for **operator
historical-version views** (`/d/:id/v/:n/raw`, which `src/serve.ts` gates as
operator-only for *both* public and private documents), we need to authorize a
read without the cookie following. A **short-lived signed capability token**
does it.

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
  `hmacSha256Hex("awh-content-cap/v" + CAP_EPOCH, HMAC_PEPPER)`. The token is a
  doc-read grant available to any `canRead`-passing principal (or an operator
  shell), not the operator *principal*, so it must not ride the session-rotation
  key. `CAP_EPOCH` (default `"1"`) is the cheap "invalidate all outstanding
  caps" knob; rotating `HMAC_PEPPER` also invalidates them. Same Worker serves
  both origins, so the key is in scope on the content branch with no extra
  plumbing. Never log the token in application logs or `audit_events` (same
  discipline as OAuth tokens / minted keys / session signing keys).
- **TTL** short (~5 min). The iframe loads once on shell render, so a short life
  is ample; a stale token just means reloading the top-level shell, which
  re-mints. Bounds the capability-URL exposure window (§13).
- **Explicit scope (`s`) + doc + version (`d`, `v`).** Separating `"live"` from
  `"version"` guarantees a live-doc token cannot be replayed against
  `/d/:id/v/:n/raw` and a historical-version token cannot be replayed against
  `/d/:id/raw`.

**Verified** on the content branch, in strict no-oracle order:

- **`GET /d/:id/raw` (live document):**
  1. Validate `PUBLIC_ID_RE` and run the D1 lookup using `SERVED_VER_SQL`
     (`src/served-version.ts`, issue #43). Missing row or `revoked_at` set →
     opaque `404`. *(The token never bypasses this — revoke kills a leaked token
     instantly.)*
  2. `visibility === "public"` → serve the promoted `published_ver` bytes
     resolved by `SERVED_VER_SQL`, **no token required** (public docs stay
     directly shareable on the content origin; any `?t=` is ignored, so a token
     can never override the publication boundary on a public doc).
  3. `visibility === "private"` → require `?t=`. Constant-time-verify the HMAC,
     check `pv === 1`, `s === "live"`, `exp > now`, `d === public_id`, and
     resolve version `v`'s R2 key (if `v` matches a live version of `d`). Any
     failure → the **same opaque `404`** a missing/private-to-anonymous doc
     gives. **Never `401`, no existence oracle.**
  4. **After** the gate passes, check `If-None-Match` (`ifNoneMatchSatisfied` in
     `src/conditional.ts`) → `304` if matched (preserving the no-oracle
     ordering), then stream from R2 (prepending `READER_THEME_PREFIX` for
     `source_format === "markdown"`). Never emit `x-doc-current-version` on the
     content branch (it is a credentialed writer preflight header only).

- **`GET /d/:id/v/:n/raw` (operator historical version — public OR private):**
  1. Validate `PUBLIC_ID_RE` and positive integer `n`.
  2. Require `?t=`. Verify HMAC, `pv === 1`, `s === "version"`, `exp > now`,
     `d === public_id`, and `v === n`. Any failure → opaque `404`. *(Always
     required — even when `doc.visibility === "public"` — because historical and
     unpromoted versions of public documents are operator-only under issue #43.)*
  3. D1 lookup for `(public_id, version_no = n)` with `d.revoked_at IS NULL`.
     Missing or revoked → opaque `404`.
  4. `If-None-Match` → `304` check, then stream from R2 (with Markdown theme
     prefix if `source_format === "markdown"`).

What the token does **not** grant: no write, no operator authority, no bypass of
existence/`revoked_at`, and no bypass of `published_ver` on public docs. It is
strictly a time-boxed read capability for one doc-version's bytes on the content
origin — a capability URL, matching the model
[`agent-knowledge-host-spec-SOLO-v1.md`](agent-knowledge-host-spec-SOLO-v1.md)
§4 already uses for `public_id`/`slug`.

## 7. Render flow, end to end

Two-domain mode, operator viewing a **private** scripted doc:

1. Browser → `GET https://slopcafe.com/d/:id` (top-level shell, app origin).
   Operator's `awh_session` cookie present → `authenticateOperatorRequest` →
   operator.
2. `canRead(operator, doc)` → true. Shell handler mints a `"live"` capability
   token (§6) because `doc.visibility === "private"`, pinned to
   `servedVersion(row)`.
3. Shell HTML returned with
   `<iframe sandbox="…" src="https://slopcafe.tech/d/:id/raw?t=<token>" referrerpolicy="no-referrer">`
   and `SHELL_CSP` allowing `frame-src https://slopcafe.tech` (§8). Sandbox
   flags include `allow-scripts` iff rung 3 is on and this doc opted in (§9).
4. Browser loads the iframe → `GET https://slopcafe.tech/d/:id/raw?t=…`
   (content origin; **no cookie** flows here). `withContentOrigin` dispatches
   to `contentHandler` (bypassing OAuth/CORS). Handler verifies revoke + token
   (§6), serves the bytes with `frame-ancestors https://slopcafe.com`,
   `COMMON_HEADERS`, and the matching `RAW_CSP` (scripted or static).
5. The scripted doc runs in an opaque-origin frame on `slopcafe.tech`: no app
   cookies, no app DOM, `connect-src` per policy (default `'none'`), sandboxed
   so no break-out.
6. If the user clicks a cross-document link `<a href="/s/other-doc">` (which
   sanitizer v1.6 tagged `target="_blank" rel="noopener noreferrer"`), the new
   tab hits `https://slopcafe.tech/s/other-doc`, receives a syntactic `302` to
   `https://slopcafe.com/s/other-doc`, and opens normally on the app origin.

The other three app-origin shells behave symmetrically:

- **Public `/d/:id` and `/s/:slug`:** identical minus step 2's mint and `?t=`
  (tokenless `https://slopcafe.tech/d/:id/raw`, serving `published_ver`).
- **Homepage `/` (`serveHomepage`, `HOMEPAGE_PUBLIC_ID`):** always public,
  embeds tokenless `https://slopcafe.tech/d/${homepageId}/raw` under two-domain
  `SHELL_CSP`.
- **Historical version `/d/:id/v/:n` (`serveVersionShell`):** operator-only;
  always mints a `"version"` token (for both public and private docs) and embeds
  `https://slopcafe.tech/d/:id/v/:n/raw?t=<token>`.

Single-domain mode collapses all four shells back to today's same-origin `/raw`.

## 8. The two-sided CSP handshake (and scripted `RAW_CSP`)

Cross-origin embedding requires *both* origins to opt in, so two CSP edits move
together and only in two-domain mode (parameterized builders in
`src/serve-policy.ts`, replacing bare static strings when `CONTENT_ORIGIN` is
set):

- **Shell page (app origin, `SHELL_CSP`):**
  Today's verbatim policy is:
  ```
  default-src 'none'; script-src 'self'; style-src 'unsafe-inline';
  frame-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'
  ```
  In two-domain mode, `frame-src 'self'` becomes
  `frame-src https://slopcafe.tech` (built from `CONTENT_ORIGIN`). `script-src
  'self'` (for `/shell.js`) and every other directive stay untouched.
- **Content `/raw` (content origin, `RAW_CSP`):**
  Today's verbatim static policy is:
  ```
  default-src 'none'; img-src 'self' data:; style-src 'unsafe-inline' data:;
  font-src 'self' data:; frame-ancestors 'self'; base-uri 'none'; form-action 'none'
  ```
  In two-domain mode, `frame-ancestors 'self'` becomes
  `frame-ancestors https://slopcafe.com` (built from `APP_ORIGIN`, exact, no
  wildcard).
- **Scripted `RAW_CSP` (correction from original note):**
  Under `default-src 'none'` with no `script-src`, browsers block all script
  execution even when the iframe carries `allow-scripts`. For **opted-in
  scripted docs only** (when rung 3 is on), `RAW_CSP` adds:
  - `script-src` matching Kyle's decision on inline/module/eval scripts (the
    baseline self-contained choice is `script-src 'unsafe-inline'`, keeping
    external script hosts blocked; `'unsafe-eval'` / `wasm-unsafe-eval` /
    external CDNs stay off unless explicitly chosen);
  - explicit `connect-src 'none'` (or Kyle's chosen network policy — currently
    inherited from `default-src 'none'`, worth naming explicitly on scripted
    docs so the network boundary is self-documenting);
  - `worker-src 'none'`, `child-src 'none'`, `object-src 'none'` remain denied
    by `default-src 'none'`.
  Static docs **never** receive `script-src` even in two-domain mode.
- **Subresource `'self'` note:** `img-src 'self' data:` and
  `font-src 'self' data:` already carry `data:` (and `style-src 'unsafe-inline'
  data:` supports `<style>` blocks since sanitizer v1.4,
  [`style-support-design.md`](style-support-design.md)). In a sandboxed iframe
  without `allow-same-origin` (opaque origin), `data:` works unconditionally;
  if the proposed curated font library ([`font-support-design.md`](font-support-design.md))
  later ships `/fonts/*`, those static font routes would either also be exposed
  on `slopcafe.tech` or explicitly allowlisted in `font-src`.

`COMMON_HEADERS` (`Cache-Control: no-store`, `Referrer-Policy: no-referrer`,
`X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`) remain on every
`/raw` response so `?t=` tokens never leak via `Referer` and revocations take
effect immediately. In single-domain mode both framing directives collapse back
to `'self'` and nothing changes.

## 9. The JS-support gate (sandbox flags)

Today's static `SANDBOX` (`src/serve-policy.ts`) is **not** empty:

```ts
export const SANDBOX = "allow-popups allow-popups-to-escape-sandbox";
```

The two most dangerous flags stay off: no `allow-scripts`, no
`allow-same-origin`, and no `allow-top-navigation*`.

When scripts are enabled for a document:

- **Add `allow-scripts`; NEVER add `allow-same-origin`.** Keeping
  `allow-same-origin` off forces the frame into an **opaque origin** (`null`):
  no cookies, no `localStorage`/`IndexedDB` sharing with any other document on
  `slopcafe.tech`, and no DOM access to the parent shell. We never combine
  `allow-scripts` with `allow-same-origin` (which lets a frame strip its own
  sandbox attribute).
- **Popup-flag interaction (new since original note):** `src/serve-policy.ts`
  justifies `allow-popups allow-popups-to-escape-sandbox` on the ground that
  *"no `allow-scripts` ⇒ no programmatic `window.open`; the ONLY way to spawn a
  popup is a real user click on an anchor."* Once `allow-scripts` is added,
  keeping `allow-popups allow-popups-to-escape-sandbox` lets a script call
  `window.open()` on user activation (the new tab still gets no `opener` across
  the opaque origin and no `slopcafe.com` cookies, and `no-referrer` holds,
  though click-hijacking into a phishing tab becomes possible). Kyle's decision
  #2 picks between keeping those two popup flags on scripted frames (so links
  inside scripted docs still open tabs) or dropping them on scripted frames
  (`sandbox="allow-scripts"` alone).
- **Per-document opt-in (recommended).** Rather than a fleet-wide flip, a
  document opts in — a `documents.allow_scripts` boolean (new migration, `0022+`)
  or a richer `kind` enum. Least privilege: the static majority keep static
  `SANDBOX` and scriptless `RAW_CSP` even with the feature on, and a doc only
  gets `allow-scripts` when (rung 3 on) **and** (this doc opted in). Who may
  flip that opt-in (operator-only vs agent-declarable on private docs) is an
  open decision (see Status 2026-12).
- **Authoring/sanitizer layer (issue #3):** widening the Rust/WASM sanitizer
  allowlist for scripted docs — `<script>`, interactive elements like
  `<button>`/`<input>`/`<select>`/`<textarea>`/`<canvas>`, and whether `on*=`
  attributes stay stripped — must be a separate profile (`sanitize_scripted`)
  so the static profile (`sanitize()`) stays byte-identical and
  `sanitizer_version()` stays honest.

## 10. Boundaries & surface interactions (cookies, REST/CORS, MCP, MCP Apps)

### Cookie & principal boundary

`slopcafe.tech` is **anonymous by construction**: a different registrable domain
from `slopcafe.com`, so neither `awh_session` nor `awh_csrf` (both host-only,
`SameSite=Lax`, set by `src/session.ts`) can reach it. The content origin cannot
authorize a private or historical read on its own; the only thing that
authorizes one is a capability token minted after an app-origin `canRead` or
`authenticateOperatorRequest` pass. The two facts compose: there is no path by
which `slopcafe.tech` over-discloses relative to `slopcafe.com`.

### Agent & programmatic REST/CORS surfaces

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
  intercept `/d/…` and `/s/…` links on the app domain, never `slopcafe.tech`).
- **Text derivation, FTS5, and Vectorize:** `sanitizer/src/markdown.rs` already
  skips `<script>`, `<style>`, and `<noscript>` subtrees (`"script" | "style" |
  "noscript" => {}`), so `/text`, `read_document format:"markdown"`, FTS5
  search, and Vectorize chunk embeddings will not ingest raw JavaScript source.
- **Backup & restore (`src/backup.ts`, issue #9):** `POST /admin/restore`
  re-renders every live version's `H` from retained source `S`. Once scripted
  documents exist, `BackupRecordSchema` (`src/contract.ts`) and `src/backup.ts`
  must serialize and replay each document's script opt-in flag so restore
  re-sanitizes through the matching profile rather than silently stripping
  scripts.
- **Advisories & audit (`src/advisories.ts`, `src/audit.ts`):** `advisories.ts`
  currently reports `<script>` and form/button elements as stripped; scripted
  writes need matching advisory rules. Any operator-gated script opt-in toggle
  should emit an `audit_events` row (never logging capability tokens).

### MCP & MCP Apps (`docs/design/mcp-apps-design.md`)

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

If a scripted document's stored `H` contains `<script>` or event handlers:
- In the nested `srcdoc` iframe (`sandbox="allow-same-origin"`, scripts off),
  scripts will not run anyway, leaving interactive docs broken inline.
- In the shadow-root fallback (`#doc-fallback`), script-bearing HTML could run
  inside the template's own context and reach the authenticated `postMessage`
  bridge (`ui/open-link`, proxied `tools/call`).

Therefore, **script-bearing HTML must never reach `#doc-fallback`** (nor rely on
MCP Apps to execute document JS). When scripted documents ship, `view_document`
must either (a) return a metadata-only/degraded state telling the template to
render a card with "Open on the web" (`https://slopcafe.com/d/:id`), or (b)
pass the document through the static sanitizer before emitting it to
`view_document` with a banner noting scripts run on the web.

## 11. wrangler / DNS / TLS (`slopcafe.tech`)

In gitignored `wrangler.toml` (modeled in `wrangler.toml.example`):

```toml
workers_dev = false

routes = [
  { pattern = "slopcafe.com",  custom_domain = true },
  { pattern = "slopcafe.tech", custom_domain = true },
]
```

Checks verified for `slopcafe.tech` (`.tech` gTLD on Cloudflare):

- **Zone & DNS:** Onboard `slopcafe.tech` into the same Cloudflare account
  (nameservers pointed at Cloudflare). **Apex record only, no wildcard DNS** —
  SOLO deliberately drops PLATFORM's per-document subdomains
  ([`agent-knowledge-host-spec-PLATFORM-v2.md`](agent-knowledge-host-spec-PLATFORM-v2.md)
  §7.1). `custom_domain = true` auto-provisions the Worker apex DNS record (no
  manual A/AAAA/CNAME) and auto-issues the Universal SSL edge certificate for
  `slopcafe.tech` (no Advanced Certificate Manager needed).
- **TLS & Always Use HTTPS (important for `.tech`):** Unlike `.dev` or `.app`,
  `.tech` is **not** on the browser HSTS preload list, and a Cloudflare custom
  domain answers plain `http://` by default until switched off (see
  [`../cloudflare-setup.md`](../cloudflare-setup.md)). Because `?t=` capability
  tokens travel in the `slopcafe.tech` iframe URL, **SSL/TLS → Edge Certificates
  → Always Use HTTPS** (and optionally HSTS) **must** be enabled on the
  `slopcafe.tech` zone independently of `slopcafe.com`.
- **Single canonical app origin (`www`):** `frame-ancestors https://slopcafe.com`
  matches one exact origin. If `www.slopcafe.com` is also hosted, redirect it
  to `https://slopcafe.com` at Cloudflare's edge rather than serving shells on
  `www`, or `frame-ancestors` will refuse to embed `slopcafe.tech` inside
  `www.slopcafe.com`.
- **Separate Cloudflare zone controls:** `slopcafe.tech` is its own zone, so
  WAF/rate-limiting/TLS settings do not inherit from `slopcafe.com`. Retiring
  `workers_dev = false` prevents `*.workers.dev` from acting as an unprotected
  third host.
- **Local dev & staging:** `wrangler dev` cannot bind two real domains; exercise
  two-domain mode locally using two distinct loopback hosts (e.g.,
  `http://localhost:8787` and `http://127.0.0.1:8787` — distinct origins in
  browsers, though note cookies on `localhost` vs `127.0.0.1` differ by browser
  and `wrangler dev` can also be tested via `Host` headers in E2E scripts) and
  verify real cross-site cookie isolation on a staging custom-domain pair before
  enabling rung 3 in production.

## 12. Seams summary (files this touches when built)

- `src/env.ts` + `wrangler.toml.example` (and local `wrangler.toml`) —
  `APP_ORIGIN`, `CONTENT_ORIGIN`, `ALLOW_DOCUMENT_SCRIPTS`, `CAP_EPOCH` vars.
- `src/content-origin.ts` (new, pure leaf) — single-reader config helpers
  (`appOrigin`, `contentOrigin`, `allowDocumentScripts`, `capEpoch`), config
  ladder enforcement, and URL builders (`rawSrc`, `versionRawSrc`).
- `src/content-cap.ts` (new, pure leaf) — `mintContentCap` / `verifyContentCap`
  reusing `hmacSha256Hex` + `timingSafeEqual` from `src/auth.ts`, unit-tested
  like `src/conditional.ts` and `src/session.ts`.
- `src/index.ts` — outermost `withContentOrigin` wrapper outside `wrapWithOAuth`
  and `withCors` (sharing `withHeadSupport` on the content branch), plus
  non-secret content-origin diagnostics in `/healthz`.
- `src/serve-policy.ts` — parameterized CSP/sandbox builders (`shellCsp(env)`,
  `rawCsp(env, { scripted })`, `iframeSandbox({ scripted })`), keeping static
  defaults byte-identical when `CONTENT_ORIGIN` is unset.
- `src/serve-shell.ts` — update all shells (`serveHomepage`, `serveShell`,
  `serveVersionShell`, `renderShell`) to emit dynamic `SHELL_CSP`, content-origin
  iframe `src` (with minted capability token for private docs and all historical
  versions), and per-doc `sandbox` attribute.
- `src/serve.ts` — update `serveBySlug` shell iframe `src`; add content-branch
  `serveContentRaw` / `serveContentVersionRaw` (enforcing `SERVED_VER_SQL`,
  capability-token verification, `If-None-Match` after gate, and Markdown theme
  prefix); restrict app-origin `/raw` in two-domain mode to Bearer-authenticated
  API reads only.
- `migrations/0022_…sql`, `sanitizer/src/lib.rs`, `src/sanitizer.ts`,
  `src/advisories.ts`, `src/document-write.ts`, `src/contract.ts`,
  `src/backup.ts`, `src/audit.ts`, `openapi.json` — per-doc script opt-in,
  scripted sanitizer profile (`sanitize_scripted`), advisories, backup/restore
  preservation, and audit events.
- `src/admin-documents.ts`, `src/manage.ts`, `src/mcp-tools/*`,
  `src/mcp-app-template.html` — script opt-in controls (per Kyle's authority
  decision) and the MCP Apps `view_document` safety guardrail.
- Docs sync at build time: `docs/http-api.md`, `docs/security-model.md`,
  `docs/cloudflare-setup.md`, `docs/agent-setup-runbook.md`,
  `docs/feature-roadmap.md`, `skills/publishing.md`, SOLO spec §5/§7,
  `CLAUDE.md`, `README.md`, this note's status flip, and `npm run build:docs`.

## 13. Threat model

- **Capability-URL exposure.** The `?t=` token is a bearer capability for its
  TTL — anyone who obtains it reads that doc-version until it expires. Bounded
  by the short TTL (~5 min), `Referrer-Policy: no-referrer` (no referer leak),
  `Always Use HTTPS` on `slopcafe.tech` (no cleartext transit), and the token
  living in an iframe `src` (not the address-bar top-level URL).
  *Operational caveat:* if Cloudflare Workers Logs (`[observability]`,
  `wrangler.toml.example`) are enabled, Cloudflare automatically logs the
  request line including query strings (`?t=…`). Those logs stay inside the
  operator's own Cloudflare account, and the short TTL bounds exposure; never
  add application-level `console.log` calls that echo request URLs or tokens.
- **Revocation still gates.** Both `/d/:id/raw` and `/d/:id/v/:n/raw` on the
  content branch check D1 existence + `revoked_at IS NULL` before serving bytes
  (§6), so a revoke kills a leaked token immediately — the token authorizes
  *visibility/history*, never *existence*.
- **Publication boundary (#43) still holds.** Public `/d/:id/raw` on
  `slopcafe.tech` resolves through `SERVED_VER_SQL` (`published_ver`) and
  ignores `?t=`; `/d/:id/v/:n/raw` always requires an operator-minted
  `"version"` token even for public documents. An agent write to a public
  document still cannot reach anonymous readers without operator promotion.
- **No existence oracle.** Every failure on the content origin (missing doc,
  revoked doc, no token, bad/expired/wrong-doc/wrong-scope token) returns the
  same opaque `404`. `If-None-Match` → `304` runs strictly *after* the gate.
- **No OAuth/API/CORS surface on `slopcafe.tech`.** Because `withContentOrigin`
  sits outside `wrapWithOAuth` and `withCors`, the content domain exposes zero
  OAuth endpoints, zero MCP routes, and zero CORS preflights.
- **MCP Apps bridge isolation.** Script-bearing HTML is never injected into
  `src/mcp-app-template.html`'s shadow-root fallback (`#doc-fallback`), so a
  scripted document cannot reach the authenticated MCP `postMessage` bridge.
- **What the isolation buys.** A scripted doc on `slopcafe.tech` has an opaque
  origin on a distinct registrable domain, no app cookies, no app DOM, no
  network under `connect-src 'none'`, and no sandbox break-out. The worst a
  malicious scripted doc can do is misbehave inside its own inert frame (plus
  user-gesture-gated `window.open` if `allow-popups*` is retained — see §9).
- **What it does not buy.** Browser 0-days in the sandbox/CSP implementation
  remain out of scope (same non-guarantee as [`../security-model.md`](../security-model.md)).
  The content domain is defense-in-depth on top of the sandbox, not a
  replacement.

## 14. Single-domain degradation (the default)

With `CONTENT_ORIGIN` unset every branch above collapses: `withContentOrigin` is
a pass-through, `rawSrc` returns the same-origin path, both CSP framing
directives stay `'self'`, `SANDBOX` and `RAW_CSP` stay byte-identical to today,
no token is ever minted or checked, and `ALLOW_DOCUMENT_SCRIPTS` is refused. A
deployer who never wants JS never touches any of this — that is the §3
constraint #1 guarantee.

## 15. Relationship to issue #26 and the specs

- **Issue #26 (FE/BE split).** Complementary, not the same work. #26 makes
  **plane 4** (operator/brand UI) optional/forkable; this note relocates
  **plane 2**'s browser bytes to `slopcafe.tech` and keeps them authoritative.
  The shared discipline is the three-plane taxonomy: never let "frontend" leak
  into the content byte path.
- **SOLO spec §5/§7.** Promotes the already-named "single separate content
  domain … the planned next layer" from aspirational to as-built *when this
  ships*. Until then the spec's current-build sentences stay accurate
  (same-origin under sandbox+CSP is the load-bearing wall).
- **PLATFORM spec §7.** This deliberately does **not** adopt PLATFORM's
  per-document origins — flat `slopcafe.tech` apex, doc-vs-doc storage isolation
  is already handled by opaque iframe origins (no `allow-same-origin`), and
  wildcard subdomains are unnecessary in SOLO. The isolation that matters is
  document-bytes-from-the-app-origin.

## 16. Deferred / open questions

*(See also "Open decisions for Kyle before implementation" in Status 2026-12 for
the decisions required before Slice 3–4 begin.)*

- **Sanitizer/authoring layer for scripts (issue #3).** This note is the
  *origin/serving* half. Defining the scripted sanitizer profile
  (`sanitize_scripted` — `<script>` rules, interactive form/canvas tags,
  `on*=` policy) is the companion design that this one unblocks.
- **Per-doc opt-in shape & authority.** `documents.allow_scripts` boolean vs a
  richer `kind` enum (§9), and operator-only vs agent-declarable on private docs
  — decide alongside the authoring design.
- **Token TTL / re-mint UX.** If long-lived open shells with stale iframes prove
  annoying, a tiny same-origin re-mint endpoint (app origin, cookie-gated) could
  refresh the token without a full shell reload. Not needed for v1 of the
  feature.
- **Curated font library interaction (`font-support-design.md`).** If self-hosted
  `/fonts/*` ships alongside two-domain mode, expose those static font routes on
  `slopcafe.tech` (or explicitly allowlist their origin in `font-src`) so
  sandboxed opaque-origin frames can load them.
- **Two-Worker split.** Only if code blast-radius isolation on `slopcafe.tech`
  is later judged worth the duplicated bindings + deploy coordination (§4).
