Title: QL-871: per-document content origins, part 2: host dispatch, framed-only content branch, shell wiring (inert until CONTENT_ORIGIN is set)

Implementation PR 2 of QL-871, following `docs/design/content-domain-design.md` ("Proposed implementation plan"). It was planned to stack on PR 86 (PR 1). **PR 86 merged at 14:07Z while this was being built**, so this branch carries a plain merge of `origin/main` and its diff is PR 2 only.

**Production is unchanged on merge.** With `CONTENT_ORIGIN` unset (the shipped default), `withContentOrigin` passes every request straight through. Every shell keeps its relative `/d/:id/raw` iframe and `SHELL_CSP` byte for byte, and app-origin `/raw` keeps today's gate and CSP. The unit tests pin that byte-identity. The whole pre-existing e2e suite also runs in single mode before the new multi-origin phase.

## What's in it

- **`src/serve-content.ts` (new)**: `withContentOrigin`, now the outermost wrapper (`withContentOrigin(withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler)))))`).
  - **single mode:** passes through.
  - **multi mode:** the exact `APP_ORIGIN` host goes to the app. The content apex (GET only) gets a 302 to `APP_ORIGIN/`. A 26-character label host goes to the content branch. Every other host gets 404: `workers.dev`, `www`, deeper names, wrong label length, wrong port.
  - **invalid mode:** only the exact parseable `APP_ORIGIN` host is served, as single-domain. Every content host and every other host gets 404, which is what PR 1's `invalid` contract requires.
- **The content branch:**
  - Accepts GET only. Any `Service-Worker` header gets 404.
  - The host label is bound to the path's `public_id` with `timingSafeEqual` **before D1**.
  - Gated on `Sec-Fetch-Dest`: `iframe` serves; `document` gets a 302 to the viewer (`/d/:id` or `/d/:id/v/:n`) with the query stripped, so `?t=` never sticks in the address bar; anything else gets 404. `Vary: Sec-Fetch-Dest` is on every response.
  - Credentials are ignored. A public doc serves its **promoted** version and ignores `t`. A private doc needs a live capability token and serves exactly `token.v`. `/v/:n/raw` always needs a version token.
  - Revoke kills access instantly. Conditional GET runs only after the gate.
  - Headers: `contentRawCsp(APP_ORIGIN)` (`frame-ancestors` names the app origin exactly, explicit `worker/child/frame/object/manifest-src 'none'`, static CSP `sandbox allow-popups allow-popups-to-escape-sandbox`), plus Permissions-Policy deny-all, `Origin-Agent-Cluster`, CORP `same-origin` and DNS-prefetch off.
  - It never sends `x-doc-current-version` or `Set-Cookie`. Any request carrying a Cookie gets `Clear-Site-Data: "cookies"`.
  - `/s/*`, `/docs*` and `/d/*` get a 302 to the app. These are syntactic redirects; `//` and `\` are refused, and `/raw` never redirects.
  - Unhandled errors return a value-free 500.
- **Iframe URL builders (deferred from PR 1):** `rawSrc` / `versionRawSrc` in `content-origin.ts` return `{src, frameOrigin}`. They return a relative path and `null` unless the config is multi.
- **Shells (`serve-shell.ts`, `serve.ts` `serveBySlug`):** in multi mode the iframe loads from the document's own origin.
  - The shell CSP's `frame-src` names that exact origin (`shellCspFor`).
  - Private shells mint a live token pinned to the served version (`liveCapFor`). The history shell always mints a version token.
  - A "Document not loading?" menu entry links to the new bundled `/docs/viewer-help`.
- **App-origin `/raw` and `/v/:n/raw` in multi mode are Bearer-only** (`resolveBearerPrincipal`, which never uses the cookie), under `BEARER_RAW_CSP` (`RAW_CSP; sandbox`). Anonymous requests and cookie-only requests get 404 before D1.
- **`/healthz`** gains `content_origin: {mode, reason, app_origin, content_origin}` so the operator can see the verdict.
- **`contentOriginConfig` is memoized per isolate**, keyed on the three raw inputs. Without that, the misconfiguration log would fire on every request now that the request path calls it.
- **`wrangler.toml.example`:** the commented wildcard and apex Workers Route examples (deferred from PR 1), plus `workers_dev = false` / `preview_urls = false` guidance and the corrected "active when set" wording.

## Deviations from the plan (followed the code; noted here)

1. **Contract `3.0.2` → `3.1.0` in this PR, not PR 3.** The plan gives the bump to PR 3. This PR adds a required `/healthz` field and changes documented `/raw` behaviour when configured, and under the strict per-change semver in CLAUDE.md that is a MINOR now. The ledger comment in `openapi.ts` records this; PR 3 will need its own bump.
2. **App-origin `/d/:id/v/:n/raw` is also Bearer-only in multi mode**, not just `/raw`. A cookie-authed history `/raw` on the app origin would be the same app-origin byte surface the design is closing.
3. **`document_scripts` is left out of `/healthz`**, because scripts don't exist until PR 4a. Adding it later is additive.
4. **HSTS comes from the zone setting, not the Worker.** The staging checklist verifies the header on both the apex and a document host.
5. **Deferred to PR 3 / 4a as planned, and confirmed absent:** `X-Script-Profile`, `GET /d/:id/reset`, the scripted CSP, COOP, and the postMessage bridge. `ALLOW_DOCUMENT_SCRIPTS` has no effect yet.
6. **`serveBySlug` and app-origin `/raw` aren't unit-tested.** They import the WASM sanitizer through the document cores, which the strip-types runner can't load. `test/e2e/content-domain.sh` covers them over HTTP instead.

## Contract docs (per-PR rule)

- `openapi.json` is regenerated, with `OPENAPI_INFO_VERSION` 3.1.0 and the `HealthzResponse.content_origin` schema.
- `docs/http-api.md` gains a new "Per-document content origins" section, plus `/raw`, `/v/:n` and `/healthz` notes and the 3.1.0 versioning paragraph.
- The version is bumped in the quickstart, README, `package.json` and `api-contract-design`.
- SOLO spec §5 gets an as-built note.
- CLAUDE.md: the stack line and the content-origin entry are updated. I trimmed other text to offset the growth, but the file is still ~153k characters, over the ~150k budget it already exceeded before this PR.
- README project layout.
- `docs/viewer-help.md` is new and bundled.
- New lockstep sections: `docs/cloudflare-setup.md` §15 and `docs/agent-setup-runbook.md` Phase 9d.
- MCP is untouched: no tool reads `/raw`, and `view_document` returns H in-band.
- The in-repo CLI was left at its existing `3.0.1` pin; it re-pins once, at the next landing.

## Validation

- `npx tsc --noEmit`: clean.
- `npm test`: exit 0, 2,224 `ok` lines, 0 FAIL. New: `test/serve-content.test.mjs` (314 checks against a stub D1/R2). Also new: URL-builder and memo checks in `test/content-origin.test.mjs`, and the `content_origin` cases in `test/contract.test.mjs`.
- `npm run build:wasm`: exit 0. `npm run build:docs`: 23 docs, and the bundle-freshness test passes.
- `lockstep-check` over the branch diff: no warnings.
- `npm run test:e2e`: run honestly, with mixed results that **predate this PR**:
  - **New `test/e2e/content-domain.sh` (multi-origin): 73 passed, 0 failed.** It ran against `wrangler dev` with the loopback dev pair (`APP_ORIGIN=http://127.0.0.1:8787`, `CONTENT_ORIGIN=http://localhost:8787`, a random `ORIGIN_LABEL_KEY`). It covers the shells, tokens, the framed-only gate, cross-document binding, publication pinning, history, slugs, Bearer-only app `/raw`, redirects, apex and unknown hosts, and revoke.
  - **Single mode** (the proof that unset changes nothing): `published-version` 31/31, `no-op-collapse` 30/30, `cors` 44/44, `curation-and-detail` 30/30, `backup-restore` 88/88, `audit` 36/36, `oauth` 34/34.
  - **`mcp-apps.sh` (35 FAIL) and `mcp-toolset.sh` (18 FAIL) fail, and fail identically on unmodified `origin/main`.** I ran both on a scratch worktree of `ead1175` and diffed the FAIL lists. Every JSON-RPC `POST /mcp` from those scripts gets `400 Bad Request`, which looks like protocol drift between the scripts and the current `agents`/MCP SDK. It's outside QL-871 and I didn't touch it.
  - Because `scripts/run-e2e.sh` stops at the first failing suite, the new multi-origin phase I added there isn't reached until `mcp-apps.sh` is fixed. I ran that phase, and the suites after `mcp-apps.sh`, separately with the same configuration.

## What Kyle must set up (none of it is done; no DNS, certificate, Cloudflare or deployed config was touched)

Full click paths are in `docs/cloudflare-setup.md` §15; the agent-runnable twin is `docs/agent-setup-runbook.md` Phase 9d. Do these **in order**:

1. **The `slopcafe.tech` zone.** No setting is inherited from `slopcafe.com`.
   - Proxied `AAAA * → 100::` and `AAAA @ → 100::`.
   - Universal SSL active.
   - **Always Use HTTPS On.**
   - **HSTS** `max-age=31536000; includeSubDomains; preload`.
   - Email Address Obfuscation, Rocket Loader, Web Analytics RUM injection and Bot Fight Mode **Off**. **Never** Cloudflare Access.
   - One **WAF custom rule** with action **Block** (never a challenge): GET only; host is the apex, or 40 characters ending `.slopcafe.tech` that don't match `*.*.slopcafe.tech`; path starts with `/d/`, `/s/` or `/docs` (or the host is the apex). The exact expression is in §15.1.
   - One per-IP **rate-limiting rule**, action **Block**.
   - Optional: a Transform Rule stripping `Cookie` on `*.slopcafe.tech`.
   - If `www.slopcafe.com` is hosted, redirect it to the apex at the edge.
2. **`npx wrangler secret put ORIGIN_LABEL_KEY`**: at least 32 characters. **It is permanent; back it up** with your DR secrets, and never reuse `HMAC_PEPPER` or `OPERATOR_TOKEN`.
3. **`wrangler.toml`:**
   - `workers_dev = false` and `preview_urls = false`.
   - Routes `{ pattern = "*.slopcafe.tech/*", zone_name = "slopcafe.tech" }` and `{ pattern = "slopcafe.tech/*", zone_name = "slopcafe.tech" }` alongside the existing custom domain.
   - `APP_ORIGIN = "https://slopcafe.com"`, with `CONTENT_ORIGIN` **still unset**.
   - Deploy. `/healthz` → `content_origin.mode == "single"`.
4. **Then set `CONTENT_ORIGIN = "https://slopcafe.tech"`** and deploy. `/healthz` → `"mode":"multi"`.
   - `"invalid"` names a reason. Rolling back is just unsetting it.
   - ⚠️ With `CONTENT_ORIGIN` set and `APP_ORIGIN` unusable, **every host 404s**. Set `APP_ORIGIN` first.
   - Once on, app-origin `/raw` is Bearer-only. Any external tool that fetched `/d/:id/raw` anonymously must use `/text` or send a key.

## Staging checklist (design §12; required before production)

Run these on a staging pair first, then again in production. The curl versions are in `cloudflare-setup.md` §15.4.

- [ ] Universal SSL issued for the apex and for a `*.slopcafe.tech` label (no ACM needed).
- [ ] `http://<label>.slopcafe.tech/…` → 301/308 to **https on the same host**. The same holds for the apex: same host first, never straight to slopcafe.com.
- [ ] `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload` on **both** the apex response and a document-host response. Then **submit `slopcafe.tech` at hstspreload.org**.
- [ ] Apex `https://slopcafe.tech/` → 302 `https://slopcafe.com/`, never serving documents or APIs.
- [ ] Framed render works (`Sec-Fetch-Dest: iframe` → 200 with `frame-ancestors https://slopcafe.com`). Top-level → 302 to the viewer with no `?t=`. No header → 404.
- [ ] **No `/cdn-cgi/` injection**: zero `cdn-cgi` in a `/raw` body and zero `/cdn-cgi/` requests in DevTools on a render. No `Set-Cookie` from slopcafe.tech.
- [ ] **WAF and rate limit** block garbage hosts (`nope.slopcafe.tech`, `a.b.slopcafe.tech`), non-GET methods and floods with **Block**, never a challenge page.
- [ ] Public doc, private doc (signed in), history version (`/d/:id/v/:n`) and `/s/<slug>` render in **Chrome, Firefox and Safari 16.4+**. Also check Chrome with **third-party cookies blocked**, and an **Incognito** window.
- [ ] A third-party page iframing a content URL is **refused** (`frame-ancestors`).
- [ ] **Cookie-bombing test** (staging only; `*.localhost` passes vacuously): set a >128 KB `Domain=slopcafe.tech` cookie. Record the edge's actual error status and whether a Custom Error Rule can attach `Clear-Site-Data: "cookies"`. Confirm a sub-128 KB cookie heals on the next request.
- [ ] **`<link rel="preconnect">` / `dns-prefetch` escape check**: render a document containing them and confirm in DevTools that no connection goes to another host.
- [ ] "Document not loading?" in the shell menu opens `/docs/viewer-help`.

## Not in this PR

PR 3 onward: the per-version script profile and `X-Script-Profile`, `ALLOW_DOCUMENT_SCRIPTS` behaviour, `/d/:id/reset`, the scripted CSP, COOP, and the link and fragment bridges.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMEX1nFXhLQ2sCLNTEk
