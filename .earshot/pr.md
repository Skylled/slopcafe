Title: QL-871: scripted documents, part 4a: scripted render, viewer link bridge, reset route, promote gate (operator door only)

> **Stacked on PR 88, which is stacked on PR 87.** Merge PR 87, then PR 88, then this. Until those land, this diff also shows their commits. The 4a work is the last two commits: `test(e2e): send MCP-Protocol-Version…` and `QL-871: scripted render…`.

Implementation PR 4a of the QL-871 content-domain plan (`docs/design/content-domain-design.md`, item 4). Scripted documents can now **run**, on their own origin, and only the **operator** can write them. Agent doors stay closed until 4b. With `ALLOW_DOCUMENT_SCRIPTS` unset (the default), nothing changes for anyone.

## What's in it

**Rendering (rung 3 only: `CONTENT_ORIGIN` valid *and* `ALLOW_DOCUMENT_SCRIPTS=true`)**
- Live scripted `/raw` on the document's own origin, served with the scripted CSP: `script-src 'unsafe-inline'` only; `connect-src`, `worker-src`, `child-src`, `frame-src`, `object-src`, `manifest-src` and `media-src` all `'none'`; `img-src`/`font-src data:`; `form-action 'none'`; `base-uri 'none'`; `webrtc 'block'`; `frame-ancestors <APP_ORIGIN>`; `sandbox allow-scripts allow-same-origin`. That means no `eval`, no wasm, no modules, no network.
- `/d/:id/v/:n/raw` of a scripted version runs **opaque** (`sandbox allow-scripts`), isolated from the live version's storage.
- A server-prepended prelude, `<!doctype html>` first so documents never render in quirks mode, then the runtime: a `document.cookie`/`cookieStore` freeze (accident prevention only), a frozen `window.slopcafe` (`openLink`, `setFragment`, `onFragmentChange`, `ready`, `capabilities`), and an automatic `<a>` click forwarder. Markdown's theme `<style>` comes after the prelude.
- Kill switch: with rung 3 off, a stored scripted version renders **static** (static CSP, no prelude). Static documents are byte-identical at every rung, and the unit and e2e tests pin this.

**Viewer bridge (`src/viewer-bridge.ts`, appended to `/shell.js`)**
- It registers nothing unless the iframe carries `data-doc-origin`, which only a live scripted shell at rung 3 emits.
- Every message is checked for exact `event.source` and exact `event.origin`, and `ns`/`v`/shape are validated.
- URL validator: `https:` only, a 512-character cap on external URLs, no credentials, no control/bidi/invisible characters, no IP/`localhost`/single-label hosts, trailing-dot normalization, and a `slopcafe.tech` suffix guard. Only the framing document's own origin is accepted, and only for on-platform paths. App paths go through an anchored allowlist (`/`, `/d/<id>`, `/s/<slug>`, `/docs[/<name>]`; no `%`, no query), and on-platform targets are rebuilt on the app origin.
- Opening a link:
  - pre-filters on recent user activation (`REQUIRE_USER_ACTIVATION`), with a 1 s cooldown plus at most 5 per 60 s, and one bar in flight at a time
  - shows a mandatory **"Leaving Slopcafe for <host>"** bar disclosing the path, query length and fragment
  - opens through a real `<a target=_blank rel="noopener noreferrer">` click that arms after about 700 ms, with initial focus on Cancel, Esc to cancel and a 30 s auto-dismiss
  - builds its UI with `textContent` only and never calls `window.open`
- Fragments: `/^#[A-Za-z0-9._-]{1,127}$/`, mirrored hash-only with `replaceState`, in both directions.

**Shell UI**
- The "Scripted document" strip, outside the iframe, names the **served version's author** (never `created_by`), HTML-escaped. It appears on `/d/:id`, `/s/:slug`, `/` (scripted homepage), `/d/:id/v/:n` (with an isolation note) and on the retired-slug interstitial (when the target is scripted).
- **Reset saved data** menu item → `GET <doc origin>/d/:id/reset`. The route is host-bound, iframe-only (anything else gets a 404, so a top-level link can't wipe a reader's data), sends `Clear-Site-Data: "storage"`, reads no D1, and is matched before the `/d/*` redirect. It targets the named frame, so it works without JS, and `/shell.js` reloads the document afterward.

**Promotion and operator UI**
- `setDocumentVisibilityCore` refuses the private→public coalesce when `published_ver IS NULL` and the current version is scripted: **`409 scripted_version_requires_promote`** (`version` context). It is enforced in the UPDATE's own `WHERE`, so it's race-free, and it applies regardless of the flag.
- Manage page:
  - version history gains a Profile column, and scripted rows get a "Publish scripted" button
  - an amber notice appears when a newer scripted version is unpublished
  - the visibility form is replaced by an explanation when the flip would be refused, and reads "Make public (scripted vN)" when a scripted version is staged
- Console: a per-row `scripted` badge (with pending/published detail) on the document list and review queue, plus a Profile filter.
- `?script_profile=static|scripted` on `GET /d` and `GET /admin/documents`.

**Write doors**
- `POST`/`PUT /admin/documents` accept `script_profile`. Omitted means static on create and inherited on update. An explicit `"scripted"` while rung 3 is off is a `400 bad_request`.
- `WriteOk` echoes `script_profile`.
- Scripted births ignore `DEFAULT_DOCUMENT_VISIBILITY`: they are **private** unless the same request says `"visibility": "public"`. The agent branch (`birthVisibility`: always private) is built but unreachable until 4b.
- **Agents can't author script in 4a.** An agent update to a scripted document (via inheritance) is stored **static**: the scripts are stripped and reported in `stripped[]`, the envelope says `script_profile: "static"`, and history keeps the scripted versions. 4b flips `AGENT_SCRIPTED_WRITES`.

**Contract `3.2.0` → `3.3.0`** (MINOR, additive). `script_profile` on the operator write bodies and on `WriteOk`; new error code `scripted_version_requires_promote`, so any exhaustive `ErrorCode` switch needs a new case; the `?script_profile=` list filter; `/healthz` `content_origin.document_scripts`.
- Docs updated in the same commit: `docs/http-api.md`, `skills/publishing.md` (the scripted section: prelude, `window.slopcafe`, storage `try/catch`, JSON export/import, Safari eviction), SOLO spec §0/§5 (§7 is the storage cap; nothing changes there), the design note's *As built (PR 4a)* paragraph, `docs/viewer-help.md`, CLAUDE.md (149,999 chars), README, `wrangler.toml.example`, `openapi.json`, and the docs bundle.

**Separate commit:** the `mcp-apps.sh` and `mcp-toolset.sh` e2e scripts now send `MCP-Protocol-Version: 2026-07-28` on modern-lane requests (they 400ed on main without it).

## Deviations from the plan (all recorded in the design note's *As built (PR 4a)*)
- **COOP** (`same-origin`) is sent **only at rung 3**, on the shells, the console and the manage/revoke pages. It is **not sent on `/login` or `/authorize`**: an MCP client's OAuth flow can open `/authorize` in a popup and watch `window.opener`, and COOP would break that. Those two pages never frame scripted content.
- **Agent inheritance → static in 4a** (above). Under the plan as written, plain omit-inheritance would have let an agent door write script.
- **Operator scripted births are private by default** (above). The plan only required this for agents. Without it, a public deploy default would publish script at birth.
- **Reset route works at rung 2 too.** Clearing one origin's storage is always harmless.
- **`X-Script-Profile` on content-host responses** carries the stored profile, even when it renders static.
- **The list filter is HTTP-only** (`GET /d`, `GET /admin/documents`, console), not MCP `list_documents`, and search ignores it.
- `/healthz` gains `content_origin.document_scripts`.

## Validation
All run on the final tree, locally, against local D1/R2 only:
- `npx tsc --noEmit`: clean.
- `npm test`: passes, with 0 FAIL lines. Includes cargo (154 + 3 sanitizer tests); new `test:viewer-bridge` (120 checks); `test:serve-content` (420, with new scripted CSP/prelude/kill-switch, reset-route and rung-3 shell cases); `test:access` (`birthVisibility`); contract, openapi, docs-bundle and lockstep.
- `npm run build:wasm`: no diff under `sanitizer/` (static and scripted bytes unchanged). `npm run build:openapi` and `npm run build:docs`: committed.
- `scripts/run-e2e.sh`: **all suites passed** in three phases:
  - single-domain: published-version 31, no-op-collapse 30, **mcp-apps 36, mcp-toolset 34** (the header fix; both 400ed before it), cors 44, curation-and-detail 30, backup-restore 88, script-profile 46, scripted-docs (rung 3 off) 13, audit 36, oauth 34
  - multi-origin: content-domain 73, scripted-docs (rung 3 off) 13
  - **new phase 3, rung 3**: content-domain 73 (static docs unchanged), scripted-docs 68
- `test/e2e/script-profile.sh` (PR 3) was updated for two 4a rules: its identical re-push now goes through the operator door (agent writes no longer inherit `scripted`), and it promotes v3 before flipping public. That step now also asserts the 409.
- **Not verified here**: anything that needs a real browser (script actually running or being blocked, user-activation propagation, the confirm bar, storage behavior, `Clear-Site-Data` taking effect). That's the staging list below.

## What Kyle needs to do (nothing is deployed; no DNS or Cloudflare changes in this PR)
1. Merge PR 87, then PR 88 (which carries migration **0022**: `wrangler d1 migrations apply META --remote` before deploying it), then this.
2. Do PR 2's zone setup and multi-origin rollout first (`docs/cloudflare-setup.md` §15). This PR needs **no additional DNS or zone changes**.
3. Only after that is settled and the staging checks below pass, set the `[var]` `ALLOW_DOCUMENT_SCRIPTS = "true"` and redeploy. Turning it back off is the kill switch: every scripted version immediately renders static.
4. **Staging checks the design requires** (real browsers; the fake DOM in `test/viewer-bridge.test.mjs` can't cover them):
   - **Safari (macOS + iOS): cross-origin iframe → parent `navigator.userActivation.isActive` propagation.** Click a link inside a scripted doc. If Safari refuses (`no_user_activation`), set `REQUIRE_USER_ACTIVATION = false` in `src/viewer-bridge.ts`, for every browser, never by UA sniffing. Rate limits, the single bar, arming and auto-dismiss all stay.
   - The confirm bar's **Open** actually opens a new tab on Safari macOS/iOS, Chrome and Firefox, and Cancel/Esc/timeout free the slot.
   - `document.compatMode === "CSS1Compat"` in an HTML **and** a Markdown scripted document.
   - Inline script runs. `fetch`, XHR, WebSocket, `new Worker`, `navigator.serviceWorker.register`, `eval`, `new Function`, `WebAssembly.instantiate` and `<script type=module>` are all blocked (check the console for CSP reports). Framed self-navigation and `window.open` are blocked.
   - **Preconnect/dns-prefetch escape test** in Chrome, Firefox and Safari: a script-inserted `<link rel=preconnect|dns-prefetch href=https://<unique>.example>`. Record whether any DNS/TCP/TLS request leaves the frame.
   - `localStorage`/`IndexedDB` persist across reloads for one document, are isolated between two documents, and are absent/throwing in the opaque `/v/:n` preview.
   - **Reset saved data** clears that document's storage only and reloads it.
   - Chrome with third-party cookies blocked, and Incognito: `localStorage` throws `SecurityError`, and a well-written doc (try/catch) degrades. Note Safari's framed ephemeral/partitioned storage behavior.
   - Cookie-bomb test on the content zone (from PR 2's list): a `Domain=slopcafe.tech` cookie never reaches `slopcafe.com`, and `Clear-Site-Data: "cookies"` recovers.
   - COOP: the console/manage/shell pages report `same-origin`, and **connecting an MCP client over OAuth still works** (`/authorize` popup/redirect completes).
   - A scripted doc made public via **Publish scripted**, then visibility, shows the strip to a logged-out reader.

## Remaining work
- **PR 4b:** agent HTTP/MCP scripted doors. Flip `AGENT_SCRIPTED_WRITES`, the `X-Doc-Script-Profile` header and MCP input, and agent born-private through `birthVisibility`. This is gated on the Flutter app renderer audit.
- If Safari fails the activation test: the one-line `REQUIRE_USER_ACTIVATION` flip above.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMBRa37johfi1f2cFec
