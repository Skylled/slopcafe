Title: QL-871: refresh content-domain-design.md for slopcafe.tech and current main

Refreshes `docs/design/content-domain-design.md` (and regenerates its bundled docs output under `src/generated/` via `npm run build:docs`) against current `main` (`99b87e2`) ahead of picking up scripted documents on the newly registered `slopcafe.tech` content origin. Documentation only — no Worker source code, config, wrangler files, or DNS changed.

### Summary of changes

- **Content origin updated to `slopcafe.tech`:** replaced the placeholder `slopcafecontent.com` throughout while keeping `slopcafe.com` as the app origin. Verified `.tech` registrable-domain/PSL cookie isolation, flat apex Cloudflare Custom Domain DNS + Universal SSL, and added the `.tech`-specific TLS requirement (not HSTS-preloaded, so **Always Use HTTPS** must be enabled independently on the `slopcafe.tech` zone, plus `www.slopcafe.com` edge redirect and `workers_dev = false`).
- **Audited and corrected against current `main`:**
  - **Wrapper stack (`src/index.ts`):** moved hostname dispatch outside `wrapWithOAuth` and `withCors` (sharing `withHeadSupport`) so `slopcafe.tech` never exposes `/mcp`, `/token`, `/register`, `/.well-known/oauth-*`, or CORS preflights.
  - **File paths (GitHub issue #72):** updated seams for `src/serve-policy.ts`, `src/serve-shell.ts`, `src/serve.ts`, `src/serve-retired-slug.ts`, `src/served-version.ts`, `src/platform-docs.ts`, `src/mcp-tools/*`, `src/mcp-apps.ts`, `src/mcp-toolset.ts`, and `wrangler.toml.example`.
  - **Sandbox & CSP (`src/serve-policy.ts`):** corrected `SANDBOX` (now `allow-popups allow-popups-to-escape-sandbox` — flagged the `window.open()` trade-off when adding `allow-scripts`), `SHELL_CSP` (`script-src 'self'` + `frame-src 'self'`), and `RAW_CSP` (`<style>` v1.4, inherited `connect-src 'none'`, and the required explicit `script-src` on scripted docs).
  - **Routes, GitHub issue #43 pinning, and capability tokens:** covered all four browser shells (including `/` via `HOMEPAGE_PUBLIC_ID`), kept bundled `/docs/*` static on `slopcafe.com`, preserved `SERVED_VER_SQL` (`published_ver`) on public `/raw`, scoped capability tokens (`"live" | "version"`) so operator-only `/d/:id/v/:n/raw` stays protected for public docs too, added syntactic `302` redirects on `slopcafe.tech` for relative `/s/*`, `/d/<id>`, and `/docs*` links, and preserved Bearer-only REST/CORS reads on `slopcafe.com`.
  - **MCP Apps (`docs/design/mcp-apps-design.md`), backup, search, and audit:** documented the `view_document` shadow-root fallback (`#doc-fallback`) guardrail so script-bearing HTML cannot reach the authenticated MCP `postMessage` bridge; verified `sanitizer/src/markdown.rs` already strips `<script>` subtrees; noted `src/backup.ts`, `src/advisories.ts`, and `src/audit.ts` touchpoints.
- **Added "Status 2026-12" section near the top:** summarizes what still holds, what drifted, open decisions for Kyle (JS/interactive HTML scope, `connect-src` and popup policy, public vs private & opt-in authority, MCP Apps handling, relative link redirects), and a 5-PR implementation plan with unit/E2E tests per slice.
- **Brief Interoperable Context mention:** noted in one sentence that scripted documents close the gap against the labs' native artifact and site features.

### Validation

- `npm run build:wasm && npm run build:docs` — clean rebuild, zero unresolved link warnings.
- `npm run test:docs-bundle` — all 21 checks passed.
- `npm run test:lockstep` and `git diff --name-only | node scripts/lockstep-check.mjs` — passed with zero warnings.
- Confirmed `0` remaining occurrences of `slopcafecontent` in `docs/design/content-domain-design.md`.
- Note: `docs/feature-roadmap.md` and `CLAUDE.md` still mention `slopcafecontent.com` (left untouched to keep this PR scoped to `content-domain-design.md`).
