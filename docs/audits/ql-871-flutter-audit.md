# QL-871: Flutter/Dart client audit (the PR 4b gate)

*Audited 2026-12-10 against `main` at `54f5fcc` (PRs 86–89 merged, contract
`3.3.0`). Docs-only; no code was changed. Session: slopcafe-claude-yeats.*

## Verdict

**PR 4b is BLOCKED as gated, and can proceed after ONE of two fixes:**

- **Path A (recommended).** Land **Fix PR 1**, a server-side fail-safe that
  withholds scripted HTML from Bearer byte reads unless the client opts in.
  This makes every profile-unaware client safe by construction: the Flutter
  app, the CLI's `-o file.html`, and any client written later. It also removes
  the dependency on auditing a repository outside this fleet.
- **Path B.** Audit `slopcafe_ui`'s renderer against the checklist in §5 and
  confirm it never renders Bearer `H` outside a header-honouring WebView load.

The design note's hard gate (§11.2, plan item 5) asks for an audit of the
**Flutter app's HTML renderer**. **That audit could not be done here.**
`slopcafe_ui` is not on this machine, and GitHub reads are refused from this
guest (F1). Everything reachable was audited. The Dart CLI is **safe**: it
never renders, launches or caches HTML, and it cannot escalate a document's
profile. It does need a re-pin, and the re-pin is itself broken by a generator
bug (F4), which `slopcafe_ui` very probably shares.

The finding that decides the verdict is server-side (F2). Bearer `GET /d/:id`,
`/s/:slug`, `/d/:id/raw` and `/d/:id/v/:n/raw` return a scripted version's
stored HTML **verbatim, live `<script>` included**. They do this whatever the
kill switch says. The only protections are two response headers
(`X-Script-Profile` and `content-security-policy: …; sandbox`), and neither
follows the bytes into an in-app renderer. Once 4b opens, any agent key or
consented OAuth client can write that HTML. The app that fetches it is the
operator app, which holds the operator's credential.

| Severity | Count | Blocks 4b |
|---|---|---|
| Blocker (process) | 1 (F1) | yes, unless Path A |
| High | 1 (F2) | yes, until Fix PR 1 or Path B |
| Medium | 2 (F4, F5) | no (fix with the re-pin) |
| Low | 3 (F6, F7, F9) | no |
| Info / OK | 4 (F3, F8, F10, F11) | no |

## 1. What the gate requires

From `docs/design/content-domain-design.md`:

- §11.2, "Mobile app": before 4b, *"audit the Flutter app's HTML renderer to
  verify how it handles `<script>`-bearing `H` (confirming JS does not execute
  inside an unisolated/credentialed WebView, and checking `X-Script-Profile:
  scripted` to either degrade safely or hand off to the system browser / Chrome
  Custom Tabs / `SFSafariViewController`)."*
- Plan item 5 (PR 4b): *"Hard pre-PR-4b gate: audit the Flutter mobile app's
  HTML renderer — which claims `/d/*` and `/s/*` via App Links / Universal Links
  and fetches `H` via Bearer `/s/:slug` & `/d/:id`."*
- The QL-871 thread (PR 88 comment) adds: *"re-pin the CLI and `slopcafe_ui`
  to 3.2.0"*. The brief adds: find **every** Dart client and anything else that
  renders, previews, caches, shares or re-publishes document HTML.

What changes at 4b: today only the **operator** can create a scripted version
(rung 3, `POST`/`PUT /admin/documents`), or a v2 backup restore can. 4a stores
agent writes static (`AGENT_SCRIPTED_WRITES = false`,
`src/document-write.ts:667`, `:777-779`). 4b lets **any agent key, and any
DCR-registered OAuth client the operator has bound**, author scripted HTML. A
renderer that runs scripted `H` then runs third-party-authored script.

## 2. Clients found

| Client | Lang | Talks to Slopcafe via | Renders `H`? | Audited? |
|---|---|---|---|---|
| `slopcafe_ui` (operator app; Android/iOS, maybe Web) | Dart/Flutter | Bearer REST, `/admin/*` JSON, App Links on `/d/*` `/s/*` | **unknown, by design yes** | **No (F1)** |
| `cli/` (in-repo `slopcafe` CLI) | Dart | agent-key REST | No | Yes |
| `insight_web_server` (`bin/insight_bot_bridge.dart`) | Dart | none; regexes Slopcafe URLs out of Slack text | No | Yes |
| `auto-insight` (`slopcafe_client.py`) | Python | `POST`/`PUT /d` (Markdown), `/text` JSON | No | Yes (writer only) |
| Earshot / Ace | TS | `/mcp` (agent) | No | Spot-checked |
| Pocket Ace | TS | none in code (docs mention Slopcafe specs) | No | Spot-checked |

The 12 other copies of `cli/` under `slopcafe/.worktrees/*/cli` are
worktree checkouts of the same package. `slopcafe-insight/cli` and
`slopcafe-pqc-audit/cli` are older clones of this repo. None is a separate
client.

Evidence that `slopcafe_ui` is the operator's app and holds operator
authority: `src/admin-documents.ts:727` ("a scripted operator client — the
Flutter app"), `:946` ("the operator app sends one object the mobile client
codegens off /openapi.json"), `src/app-links.ts:5-7` ("the operator's mobile
app … in-app handler for `/d/…` and `/s/…`"), and `src/cors.ts:124`
(`resolveCurrentVersion` in the Flutter client).

## 3. Findings

### F1. Blocker (process): `slopcafe_ui` could not be audited. **Blocks 4b** unless Path A.

- Not found on this guest. Two searches completed: `~/Repos` (every
  `pubspec.yaml`, plus every `*.dart` mentioning `slopcafe`/`awh_`) and
  `~/.pub-cache`. `~/development` holds only the Flutter SDK. Two broader
  `find`s for `*slopcafe*` directories, one across `~` and one across
  `~/Documents`, `~/Desktop` and the archive folder, timed out without
  printing a match and were stopped. They are not proof of absence.
- Fetching it is not possible from here. `gh repo view` and
  `git ls-remote https://github.com/Skylled/slopcafe_ui.git` were both refused
  by this guest's permission policy. I did not look for a way around that.
- What *is* known about it from this repo: it has its own pure-Dart OpenAPI
  generator, which the CLI's is vendored from (`docs/design/cli-design.md:105-117`).
  It pins `tool/openapi.json` + `tool/CONTRACT_VERSION`. Its pin is still
  pre-3.0.1 per `CLAUDE.md` ("`slopcafe_ui` still needs its re-pin"). The
  design says it fetches `H` over Bearer `GET /s/:slug` and `GET /d/:id`.

### F2. High: scripted `H` reaches every Bearer byte reader verbatim, and nothing but headers protects it. **Blocks 4b** (Fix PR 1 or Path B).

- `serveDocument` (with `Authorization`) → `serveRaw` (`src/serve.ts:181`).
  `serveBySlug` (with `Authorization`) → `serveRaw` (`:871`). `serveRaw`
  streams the stored R2 object unchanged (`:337-358`), and `serveVersionRaw`
  does the same for `/v/:n/raw` (`:386-431`).
- The only scripted-specific treatment is header-level:
  - `x-script-profile` (`:315`) and the credentialed
    `x-doc-current-script-profile` (`:309`);
  - `BEARER_RAW_CSP = RAW_CSP + "; sandbox"` in multi mode
    (`src/serve-policy.ts:167`, applied at `serve.ts:342`). In single mode it is
    plain `RAW_CSP`.
- **The kill switch does not reach this path.** `scriptsActiveFor`
  (`src/content-origin.ts:260`) is consulted only by the shells
  (`src/serve-shell.ts:1088`, `:1114`) and the content host
  (`src/serve-content.ts:340`). With `ALLOW_DOCUMENT_SCRIPTS` off, a stored
  scripted version still ships its `<script>` to every Bearer reader.
- Why headers are not enough for an app:
  - `webview_flutter`'s `loadRequest(uri, headers: {Authorization})` is
    **safe**. The WebView engine receives the response headers, so
    `default-src 'none'` (no `script-src`) blocks every script, and `sandbox`
    makes the origin opaque.
  - `loadHtmlString`, `loadData`, `flutter_inappwebview`'s `initialData`,
    `flutter_html` / `flutter_widget_from_html` (with a WebView fallback), a
    share-as-`.html` file, or an offline cache rendered later are **unsafe**.
    The CSP never arrives, so script runs. With a `baseUrl` of
    `https://slopcafe.com` it even runs as that origin inside the app's
    WebView, next to any JavaScript channel or cookie the app has set up.
- Impact after 4b: an agent publishes a private scripted doc and sends the
  operator a `/d/<id>` link. If App Links are configured, the OS opens the
  link in the app. If the app renders `H` via any unsafe route, agent-authored
  JavaScript runs in the operator's app. From there it can phish the operator
  token with a fake sign-in, or call any JS bridge the app exposes. The
  born-private rule and promote gate do **not** help: they guard anonymous
  readers, and the operator is the reader here.
- Exposure today (pre-4b): limited to operator-authored or restored scripted
  versions at rung 3. Production has App Links **off**: `GET
  /.well-known/assetlinks.json` and `/apple-app-site-association` both return
  `404` (checked 2026-12-10). But turning them on is a `[vars]` change, not a
  code change.
- **Fix:** Fix PR 1 (server fail-safe), or Path B (prove the app only uses
  header-honouring loads, §5).

### F3. Info / OK: the CLI never renders, launches, shares or caches document HTML. Not blocking.

- No `Process.run`/`start` outside `chmod` on its own config
  (`cli/lib/src/config.dart:230`, `:236`). No `url_launcher`, WebView or
  browser hand-off anywhere in `cli/lib` or `cli/bin`.
- `read --as html` / `get` write the bytes to stdout or `-o <file>`
  (`cli/lib/src/command_base.dart:132-139`, path-confined). Nothing is cached
  between runs.
- It reads `H` via `GET /d/:id/raw` / `GET /s/:slug` (`cli/lib/src/client.dart:328-335`)
  and `/text` (markdown; `markdown.rs` drops `<script>` and the scripted
  controls, `awh-md-v3`).

### F4. Medium: re-pinning ANY Dart client to ≥ 3.0.2 silently degrades its models. Not blocking; must be fixed before or with the re-pin.

- Since `3.0.2` (`bb8d4d3`, QL-813's dependency bump), `openapi.json` encodes
  nullables as `"type": ["string","null"]` (120 sites) instead of
  `anyOf: [{type}, {type:"null"}]`. Every version through `3.0.1` had 0 such
  sites.
- `cli/tool/generate_api.dart` understands only the `anyOf` form (`:181-192`).
  `_resolveType` reads `prop['type']` as a string (`:206` on), so a list falls
  through to `dynamic`. And since the spec lists the field as required, it
  becomes **`required dynamic`**.
- **Reproduced:** in a scratch copy, I copied `openapi.json` (3.3.0) into
  `tool/`, then ran `dart run tool/generate_api.dart` and
  `dart run build_runner build`.
  - About 40 fields regress from typed nullables to `required dynamic`, for
    example `DocumentListing.revokedAt` `DateTime?` → `dynamic`, and
    `currentVer` / `publishedVer` `int?` → `dynamic`.
  - Every `next_cursor` is affected too.
  - `lib/` still compiles (`dynamic` accepts anything), so a re-pin looks
    green. The suite fails to compile (25 analyzer errors in
    `test/pack_render_test.dart` and `test/read_envelope_test.dart`), and typed
    access such as a `DateTime` method on `revokedAt` would now fail at runtime.
- `slopcafe_ui`'s generator is the original the CLI's was vendored from
  (`docs/design/cli-design.md:105-110`, "correct 3.1 nullability (the
  `anyOf:[T,null]` case …)"). **It almost certainly has the same blind
  spot**, which turns its overdue re-pin into a silent type regression. That is
  unverified (F1).
- Fix: teach the generator `type: [T, "null"]` and add a unit test (Fix PR 2).
  Alternatively, make `src/openapi.ts` emit the `anyOf` form again, but the
  generator fix is the durable one.

### F5. Medium: the CLI (pinned `3.0.1`) decodes `3.3.0` cleanly but drops every script-profile signal. Not blocking.

- **Forward-compat probe:** I fed `3.3.0`-shaped envelopes through the `3.0.1`
  models in a scratch copy (6/6 pass). That covered `WriteResponse` and
  `ReadSourceResponse` with `script_profile`, listing and pack rows with
  `current_/published_script_profile`, `HealthzResponse` with
  `content_origin`, and the new `scripted_version_requires_promote` code (which
  falls back to `ErrorCode.unknown`, `cli/lib/api/error_code.dart:53-59`).
  Baseline `dart test`: 189/189. **Nothing breaks.**
- But the fields are **lost**, not passed through:
  - `--json` output is re-serialised from the model (`publish.dart:61`,
    `update.dart:78`, `edit.dart:160` → `res.toJson()`), so `script_profile`
    disappears even for machine callers.
  - `ReadResult` captures only ETag, content type and two version headers
    (`client.dart:38-58`, `:746-752`). `X-Script-Profile` and
    `X-Doc-Current-Script-Profile` are ignored, and so is the
    `--if-match auto` preflight (`:275-308`).
- Consequence:
  - Under 4a, an agent-key `update`/`edit` of an operator's scripted doc is
    silently stored **static**. The only hint is `stripped: script` in human
    output (`publish.dart:76`, mirrored in update/edit).
  - Under 4b (omit-inheritance), the same command silently **keeps** the
    document scripted. Either way the CLI user can't see which they got.
- Fix: re-pin (after F4), and show the profile in human and `--json` output and
  on reads (Fix PR 2). Add a `--script-profile` flag for 4b (Fix PR 3).

### F6. Low: `read --as html -o x.html` / `get > x.html` writes live script to disk. Not blocking.

- The CLI doesn't open the file, but a human who does will run it under
  `file://` with no CSP. This is the same root as F2, and Fix PR 1 makes it
  moot unless the caller opts in. Until then, warn on stderr when the served
  profile is scripted (Fix PR 2).

### F7. Low: in multi-origin mode a keyless `read <id> --as html` now 404s. Not blocking.

- `readRaw` sends the key only when present (`client.dart:328-335`,
  `requireAuth: false`). PR 2 made app-origin `/raw` Bearer-only in multi mode
  (`serve.ts:237`). A behaviour change, not a safety issue. Document it in
  `cli/README.md` with the re-pin.

### F8. Info / OK: the CLI cannot escalate or launder a profile. Not blocking.

- The only `X-Doc-*` request headers it can send are Title, Description, Tags
  and Slug (`client.dart:833-841`). There is no path to `X-Doc-Script-Profile`.
  A CLI create is therefore always `static` (server default), and a CLI write
  can never move a doc static → scripted, before or after 4b.
- `edit` reads retained **source** (`/d/:id/source`), applies the edits and
  `PUT`s in the doc's own `source_format` (`edit.dart:134-159`). That is the
  right input for inheritance. It never round-trips rendered `H`.
- Re-publishing rendered `H` of a scripted doc as a *new* doc (`read --as html`
  then `publish`) goes through the static sanitizer and comes out script-free.
  That is lossy but safe.
- The only "laundering" is the 4a server rule (agent writes of scripted docs
  are stored static), which is deliberate and is flipped by 4b. Its
  invisibility in the CLI is F5.

### F9. Low: `auto-insight`'s upsert would inherit `scripted` under 4b. Not blocking; a 4b design note.

- `auto-insight` (Python, the write side of the `insight_web_server` pipeline)
  publishes Markdown generated from APK analysis. On a slug collision it falls
  back to `PUT` with `If-Match` (`slopcafe_client.py:276-325`). It reads only
  `/text` JSON (`:27-30`). It never renders.
- After 4b, if an operator ever makes one of its slugs scripted, its next
  omitted-profile `PUT` inherits `scripted`. Any raw HTML in APK-derived
  strings would then pass the scripted sanitizer with `<script>` intact.
  Contained: an agent write never moves `published_ver`, and private live
  rendering is per-origin isolated. 4b should say in `docs/http-api.md` that a
  pipeline writing untrusted-derived content should send
  `X-Doc-Script-Profile: static` explicitly.

### F10. Info: `insight_web_server`, Earshot and Pocket Ace don't render `H`.

- `insight_web_server` only extracts `/d/<id>` or `/s/<slug>` from Slack text
  (`bin/insight_bot_bridge.dart:66-90`). It makes no Slopcafe HTTP call.
- Earshot/Ace reaches Slopcafe only through `/mcp` with an agent key. It is a
  *writer* 4b intends to enable, and it renders nothing. Pocket Ace's source
  never calls Slopcafe; the name appears only in its docs.

### F11. Info: production state at audit time.

- `https://slopcafe.com/healthz` has **no `content_origin` field**, so PRs
  87–89 aren't deployed yet. CORS is disabled, so there is no Flutter Web
  client in play. App Links / Universal Links files return `404`. Today's risk
  is therefore latent. 4b's gate is about what config can switch on later
  without a code review.

## 4. Fix list, sized as PRs

| # | PR | Repo | Size | Blocks 4b? |
|---|---|---|---|---|
| 1 | **Bearer byte fail-safe for scripted versions** | slopcafe | S–M | **Yes** (Path A) |
| 2 | CLI: generator `type:[T,"null"]` + re-pin 3.3.0 + surface profile | slopcafe (`cli/`) | M (split 2a/2b if wanted) | No |
| 3 | CLI `--script-profile` → `X-Doc-Script-Profile` | slopcafe (`cli/`) | S | No; ships with or after 4b |
| 4 | `slopcafe_ui`: generator fix + re-pin + renderer hardening per §5 | slopcafe_ui | unknown | Only on Path B |

**PR 1: Bearer byte fail-safe (recommended gate-clearer).** On `serveRaw` and
`serveVersionRaw`, when the **served** version is `scripted`, return a small
static placeholder HTML instead of the stored bytes **unless** the request opts
in. The opt-in is a new request header, `X-Accept-Script-Profile: scripted`.

- The placeholder says "scripted document — open in the viewer", links
  `/d/:id`, and keeps `X-Script-Profile: scripted` plus a new
  `X-Script-Withheld: 1`. ETag, the writer-preflight headers and the 304
  behaviour stay unchanged.
- This mirrors what PR 3 already does for `view_document` (server sends
  `content: ""` for scripted).
- It covers `/d/:id` and `/s/:slug` with `Authorization` (both delegate to
  `serveRaw`), and it closes the kill-switch gap for API readers.
- Files: `src/serve.ts`, `src/serve-policy.ts`, `src/cors.ts` (allowed request
  header, exposed response header), `src/contract.ts` / `src/openapi.ts` /
  `openapi.json`, `docs/http-api.md`, the design note §11.2 (record this
  audit's outcome), `CLAUDE.md`, tests (`test/cors.test.mjs`, an e2e case in
  `test/e2e/scripted-docs.sh` or `script-profile.sh`).
- Contract **3.3.0 → 3.4.0** (additive opt-in; the default changes only for
  scripted versions, which exist only since 3.2.0). 4b then becomes `3.5.0`.
- MCP `read_document format:"html"` is out of scope: agents ingest it and don't
  render it, and MCP Apps is already guarded.

**PR 2: CLI re-pin, done right.**
- (a) `tool/generate_api.dart`: treat `type: [T, "null"]` like `anyOf` (and
  `[T]` as T), with a generator unit test pinned on `DocumentListing`.
- (b) Re-pin to `3.3.0` with the three-pin procedure. Fix
  `test/support/fixtures.dart` for the new required fields, as `CLAUDE.md`
  instructs.
- (c) Surface the profile:
  - `script_profile` in human output for publish/update/edit/restore;
  - `X-Script-Profile` / `X-Doc-Current-Script-Profile` in `ReadResult` and the
    read envelopes;
  - a "will keep / will drop scripts" note in `update`/`edit`;
  - a stderr warning when `read --as html` / `get` returns scripted bytes (F6).
- (d) Document F7 in `cli/README.md`.

**PR 3: CLI scripted writes.** `--script-profile static|scripted` on
publish/update/edit, sending `X-Doc-Script-Profile`. This lands in or after 4b,
since the header does not exist until then. Agent key only: the CLI must still
never grow visibility or promote (`CLAUDE.md`).

**PR 4: `slopcafe_ui` (out of fleet reach from this guest).** Port the
generator fix from PR 2(a) **before** re-pinning (F4), then re-pin. If Path B
is taken, also everything in §5.

## 5. Path B: what the `slopcafe_ui` audit must establish

Run against its source. Each item needs file and line evidence. Any "unsafe"
answer means 4b waits for Fix PR 1 or an app fix.

1. **Renderer inventory.** In `pubspec.yaml`, look for `webview_flutter`,
   `flutter_inappwebview`, `flutter_html`, `flutter_widget_from_html`,
   `url_launcher`, `share_plus`, and any cache store (`path_provider` +
   files, `hive`, `sqflite`, `shared_preferences`, `flutter_cache_manager`).
2. **How `H` reaches the screen.** Search for `loadRequest`, `loadHtmlString`,
   `loadData`, `loadFile`, `initialData`, `initialUrlRequest`, `Html(`,
   `HtmlWidget(`.
   - **Safe:** `loadRequest`/`initialUrlRequest` of `/d/:id/raw` (or the
     viewer `/d/:id`) with the Bearer header, so the CSP applies.
   - **Unsafe:** any path that fetches bytes in Dart and hands a string to a
     WebView or HTML widget.
3. **JavaScript mode.** `setJavaScriptMode(JavaScriptMode.unrestricted)` /
   `javaScriptEnabled: true`. Also any `addJavaScriptChannel` /
   `addJavaScriptHandler` bridges and what they expose (token? navigation?).
4. **Credentials in the WebView.** Is the operator token injected as a header,
   a cookie (`WebViewCookieManager`) or JavaScript? Is the web console
   (`/login`, `/admin/console`) ever opened in the same WebView and cookie
   jar?
5. **Deep links.** Which handler receives `/d/*` and `/s/*` (`app_links`,
   `uni_links`, `go_router` redirect), and does it go down the safe or unsafe
   branch of item 2?
6. **`X-Script-Profile` / `script_profile`.** Is either read anywhere? The
   minimum for "safe" is that scripted → hand off to
   `launchUrl(mode: externalApplication | inAppBrowserView)` (Custom Tabs /
   `SFSafariViewController`) or the viewer URL, never string rendering.
7. **Offline / share.** Are rendered bytes persisted and re-rendered later
   (where the headers are gone), or shared as an `.html` file?
8. **Re-publish / launder.**
   - Does any flow `PUT /admin/documents/:id` with `content` taken from
     rendered `H` (not `/d/:id/source`)? Static `H` re-sent as source is
     lossy; scripted `H` re-sent by the *operator* door inherits `scripted`.
   - Does any "duplicate"/"restore" flow omit or force `script_profile`?
   - Does the version-history UI show the profile before **Restore** or
     **Publish** (`VersionListing.script_profile`)?
9. **Contract.** Current pin; whether its generator handles
   `type: [T, "null"]` (F4); and whether an unknown `ErrorCode` decodes to a
   fallback rather than throwing (`scripted_version_requires_promote` arrives
   from 3.3.0 on promote/visibility calls).
10. **Flutter Web** (if built): with `CORS_ALLOWED_ORIGINS` set, confirm it
    renders `H` only via an `<iframe>` of the viewer, never via
    `HtmlElementView`/`innerHTML` on its own origin.

## 6. Method and limits

- Read the design note §11.2, §11.3 and plan items 4–5, the QL-871 issue and
  every comment on it (the PR 88 and PR 89 summaries are among them). `gh` was refused
  from this guest, so the PR bodies were read only as summarised there.
- Code evidence is from this worktree at `54f5fcc` unless another repo is
  named.
- Dart SDK 3.14.0 (`~/development/flutter`). The CLI checks ran in a scratch
  copy with `dart pub get --offline`, `dart test` (189/189 baseline), a
  6-case forward-compat probe, and a 3.3.0 regenerate + `build_runner` +
  `dart analyze`. No scratch file was committed.
- Production was checked read-only and anonymously:
  `https://slopcafe.com/healthz` and the two `/.well-known` app-link files.
- **Not done:** the `slopcafe_ui` audit itself (F1); any real-device or
  WebView test.
