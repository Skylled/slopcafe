# Standing up Slopcafe: the agent setup runbook

This is the agent-executable twin of [`cloudflare-setup.md`](cloudflare-setup.md),
for a model driving the provisioning of a **new Slopcafe instance** on behalf of
a human operator. Same sequence, restructured for execution: every step is
run → expect → if-it-fails, with the points that *require* the human called out
explicitly. If this file and `cloudflare-setup.md` ever disagree, that one wins —
it's the canonical narrative (dashboard click-paths, cost notes, the full
troubleshooting section live there).

Active time is ~30 minutes. Everything fits Cloudflare's free tier at
personal-publishing volumes (R2 activation requires a payment method on file
even at $0).

## Ground rules

**Secrets discipline.** Never print a secret into your transcript, a log, a
commit, or a document. Generate-and-consume in a single pipe wherever possible.
`OPERATOR_TOKEN` belongs to the human: you should finish this entire runbook
without ever seeing its value.

**The operator is in the loop at five points.** Don't stall mid-run — collect
these up front:

| # | Operator action | Why it can't be you |
|---|---|---|
| 1 | Cloudflare account exists, payment method on file | Account ownership; R2 refuses to activate without one. |
| 2 | Pick the `*.workers.dev` subdomain (dashboard) | Account-wide, globally unique, breaks shared URLs if changed later. |
| 3 | Click **Allow** in the browser for `wrangler login` | Interactive OAuth. |
| 4 | Generate and set `OPERATOR_TOKEN` | It's the root credential; the agent should never hold it. |
| 5 | (Later, optional) custom domain + Always Use HTTPS | Zone ownership. |

**Keep a ledger.** Three values are captured mid-run and consumed later; losing
one means re-running a `list` command, not re-creating the resource:

| Value | Captured in | Used in |
|---|---|---|
| Account ID | Phase 2 (`wrangler whoami`) | `wrangler.toml` `account_id` |
| D1 `database_id` (UUID) | Phase 3 | `wrangler.toml` `[[d1_databases]]` |
| KV namespace `id` | Phase 3 | `wrangler.toml` `[[kv_namespaces]]` |

**Don't improvise parameters.** The Vectorize index's dimensions/metric are
immutable after creation (`1024` / `cosine`, exactly). The default resource
names (`slopcafe-docs`, `slopcafe-meta`) are referenced by `wrangler.toml`
alone — the `db:*` scripts in `package.json` address the database by its
binding (`META`), not by name, so renaming a resource means updating
`wrangler.toml` and nothing else.

## Phase 0 — preflight (local machine)

```sh
node --version      # expect ≥ v24.0.0 (the project floor; the test suite uses --experimental-strip-types)
cargo --version     # any recent stable
wasm-pack --version # any
rustup target list --installed | grep wasm32-unknown-unknown   # must print it
```

Missing Rust pieces: install via [rustup](https://rustup.rs), then
`rustup target add wasm32-unknown-unknown` and `cargo install wasm-pack`
(or `brew install wasm-pack`).

```sh
git clone https://github.com/Skylled/slopcafe.git && cd slopcafe
npm install          # expect: "found 0 vulnerabilities"
npm run build:wasm   # a fresh clone has no sanitizer/pkg/ (gitignored) — build once
npm run typecheck && npm test   # expect green before touching the cloud
```

If `npm install` reports vulnerabilities, see the
[troubleshooting entry](cloudflare-setup.md#npm-audit-reports-vulnerabilities-after-installing-wrangler)
— it usually means an old Wrangler major got resolved.

## Phase 1 — operator actions (do these before provisioning)

Hand the operator this checklist (details for each are in
[`cloudflare-setup.md`](cloudflare-setup.md) §1–2):

1. Confirm the Cloudflare account + payment method (needed for R2, even at $0).
2. Pick the account-wide `workers.dev` subdomain: dashboard →
   **Compute → Workers & Pages → Subdomain**. The Worker will land at
   `slopcafe.<subdomain>.workers.dev`.
3. Activate R2 if the account hasn't (dashboard → **R2 Object Storage** →
   accept the $0 subscription).

## Phase 2 — authenticate Wrangler

```sh
npx wrangler login    # opens a browser — the OPERATOR clicks Allow
npx wrangler whoami   # expect: their email + Account ID → record the Account ID
```

Running somewhere a browser can't open? The non-interactive alternative is an
operator-created API token in `CLOUDFLARE_API_TOKEN` (edit rights for Workers
scripts, R2, D1, KV, and Vectorize).

## Phase 3 — provision the four resources

```sh
npx wrangler r2 bucket create slopcafe-docs
npx wrangler d1 create slopcafe-meta          # RECORD the printed database_id (a UUID)
npx wrangler kv namespace create OAUTH_KV           # RECORD the printed id
npx wrangler vectorize create slopcafe-docs --dimensions=1024 --metric=cosine
```

Verify all four (each must show what you just created):

```sh
npx wrangler r2 bucket list        # slopcafe-docs
npx wrangler d1 list               # slopcafe-meta + its UUID
npx wrangler kv namespace list     # OAUTH_KV + its id
npx wrangler vectorize list        # slopcafe-docs — 1024 dims, cosine
```

Lost an id? Re-run the matching `list` — never re-`create`. Workers AI (the
embedding model) needs no provisioning; it's just a binding in the config.

## Phase 4 — configuration

```sh
cp wrangler.toml.example wrangler.toml   # gitignored on purpose
cp .dev.vars.example .dev.vars           # gitignored on purpose
```

Edit `wrangler.toml` and replace exactly three placeholders with the ledger
values: `account_id`, the D1 `database_id`, and the KV `id`. Verify none
remain:

```sh
grep -n 'YOUR_' wrangler.toml   # expect: no output
```

The `[vars]` defaults (`STORAGE_CAP_BYTES` 2 GiB, `SESSION_EPOCH "1"`,
`DEFAULT_DOCUMENT_VISIBILITY "private"`) are sensible — surface them to the
operator only if they've asked for something different. `CORS_ALLOWED_ORIGINS`
is deliberately absent from the template: leave it that way unless the operator
is hosting a separate web front end and names its origin, since unset means
cross-origin access is off entirely. If they do name one, add it verbatim as an
exact origin (scheme + host + port, no path, no wildcard) and confirm with
`curl -H 'Origin: <theirs>' https://<host>/healthz` — the `cors` block must
report `request_origin_allowed: true`.

## Phase 5 — secrets

`HMAC_PEPPER` you may set yourself — generated and consumed in one pipe, so the
value never appears anywhere:

```sh
openssl rand -base64 48 | tr -d '\n=' | tr '/+' '_-' | npx wrangler secret put HMAC_PEPPER
```

No one ever needs to know this value. (Rotating it later invalidates every
agent key — it's a set-and-forget secret.)

`OPERATOR_TOKEN` — **stop: this is the operator's step.** They generate a
strong random value — the same `openssl rand -base64 48 | tr -d '\n=' | tr '/+' '_-'`
recipe used for `HMAC_PEPPER` above works equally well here — into their
password manager, then run:

```sh
npx wrangler secret put OPERATOR_TOKEN   # operator runs this and pastes at the prompt
```

It is the root credential for the whole deployment (mints agents, revokes
documents, flips visibility, backs the browser login). Every admin surface
derives its strength from this one value, including the operator browser
session's HMAC signing key (`src/session.ts`) — tell the operator to generate
it, never hand-invent or reuse a password, since rotating it later ends every
operator session, not just API access. You should never see it; if later
automation needs it, ask the operator to export it into your environment rather
than paste it into chat.

Finally, put **fresh, different** values in `.dev.vars` — it only guards the
local `wrangler dev` shadow, and not sharing production values is the point:

```sh
printf 'HMAC_PEPPER=%s\nOPERATOR_TOKEN=%s\n' "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" > .dev.vars
```

(You'll know the *local* operator token isn't secret from you — that's fine;
it opens nothing beyond your own machine's dev shadow.)

## Phase 6 — database schema

```sh
npm run db:migrate:remote   # production D1
npm run db:migrate:local    # the local shadow `wrangler dev` uses
```

Verify:

```sh
npx wrangler d1 migrations list META --remote   # expect: nothing pending
```

## Phase 7 — deploy and smoke-test

Optional local rehearsal first: `npm run dev`, then
`curl -s http://localhost:8787/healthz` in another shell.

```sh
npm run deploy   # predeploy rebuilds the WASM sanitizer + regenerates openapi.json
```

```sh
BASE=https://slopcafe.<subdomain>.workers.dev   # substitute the real subdomain
curl -s "$BASE/healthz"
# expect: {"ok":true,"service":"slopcafe",...} with d1/r2 sections and
#         absolute pointers to /openapi.json, the docs, and /mcp
curl -s -o /dev/null -w '%{http_code}\n' "$BASE/openapi.json"   # expect: 200
```

`healthz` failing on D1 or R2 almost always means a name/ID mismatch between
`wrangler.toml` and what Phase 3 created — see
[the troubleshooting entry](cloudflare-setup.md#could-not-find-bucket--database--namespace--index-on-deploy).

## Phase 8 — first agent, first document

The operator mints the first agent + key (shown **exactly once**, never
recoverable). Browser path: `$BASE/login` → paste the operator token →
**Agents** → **Mint agent**. Or curl (operator runs it):

```sh
curl -s -X POST "$BASE/admin/agents" \
  -H "Authorization: Bearer $OPERATOR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"first-agent"}'
# → { "agent_id": "…", "key_id": "…", "key": "awh_…" }   ← capture the key NOW
```

The `awh_` **key** is the credential meant for you — receive it as an
environment variable (`export AWH_KEY=…`), not pasted into the transcript.
Then run the acceptance test yourself:

```sh
curl -si -X POST "$BASE/d" \
  -H "Authorization: Bearer $AWH_KEY" \
  -H "Content-Type: text/markdown" \
  -H "X-Doc-Title: Setup acceptance test" \
  --data-binary $'# Setup acceptance test\n\nIf this reads back, auth, sanitization, and storage all work.'
# expect: HTTP/2 201 + JSON with "public_id" and "version": 1
```

```sh
curl -s "$BASE/d/<public_id>/text" -H "Authorization: Bearer $AWH_KEY"
# expect: the markdown back

curl -s -o /dev/null -w '%{http_code}\n' "$BASE/d/<public_id>"   # no auth
# expect: 404 — this is a PASS: documents are born private
```

That anonymous `404` is the born-private default proving itself. Keep the
document as the corpus' first entry, or have the operator revoke it
(`DELETE /d/<public_id>` with the operator token).

## Phase 8b — set the homepage (operator decision)

Until `HOMEPAGE_PUBLIC_ID` is set, `$BASE/` serves a "Slopcafe is running"
placeholder. That is the correct state for a fresh deployment — do **not**
report it as a failure. It stays that way until a document is chosen as the
landing page, which is an operator call about what the public sees, not a
setup step you can complete unilaterally.

When the operator has picked one, it must be **public and promoted** (born
private → `POST /admin/documents/<id>/visibility` then `.../promote`, or the
Visibility + Publish controls on `$BASE/d/<id>/manage`). Then, in
`wrangler.toml`:

```toml
[vars]
HOMEPAGE_PUBLIC_ID = "<the 22-char public_id>"
```

```sh
npm run deploy
```

Verify: `curl -s "$BASE/" | head -20` should show the document's title in
`<title>`, not "Slopcafe is running". A malformed id, or one naming a private,
missing, or revoked document, silently falls back to the placeholder — so if
the title doesn't change, re-check the id and that the document is public.

## Phase 9 — hand off

Setup is done. Point the humans (and yourself) at:

- [`operating.md`](operating.md) — every day-to-day operator task, via the web
  console at `$BASE/admin/console` *and* via curl.
- [`../skills/connector-guide.md`](../skills/connector-guide.md) — wiring
  claude.ai / ChatGPT / Claude Code to `$BASE/mcp` (DCR is on: pasting the URL
  is enough; the operator approves at consent).
- [`for-agents.md`](for-agents.md) — the orientation to give every other agent
  that joins this fleet.
- When ready for a real domain:
  [custom domain + Always Use HTTPS](cloudflare-setup.md#custom-domain-instead-of-workersdev)
  — one `routes` block in `wrangler.toml`, no code change.

## Phase 9b — rate limit the credential-guessing surfaces (operator, recommended)

**Stop: this needs the operator's own Cloudflare credentials, not yours.**
`/login` (and, if DCR is on, `/register`) accept unauthenticated guesses at
`OPERATOR_TOKEN`; the Worker keeps no durable per-IP state to throttle them in
code, so the control is a Cloudflare WAF rule at the edge. It also only works
**after** the previous bullet — a WAF rule attaches to a zone, and
`*.workers.dev` isn't one — and it needs Zone-level WAF permissions the Phase 2
`CLOUDFLARE_API_TOKEN` (scoped to Workers/R2/D1/KV/Vectorize) doesn't carry.

Full detail — the free plan's exact one-rule quota, the combined path
expression, dashboard click-path, and the Pro/Business upgrade path — is in
[`cloudflare-setup.md` §13](cloudflare-setup.md#13-rate-limiting-the-credential-guessing-surfaces-recommended).
If the operator wants it scripted rather than clicked, hand them this (their own
Zone API token, never yours or `OPERATOR_TOKEN`):

```sh
curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/rulesets/$RULESET_ID/rules" \
  -H "Authorization: Bearer $CF_ZONE_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "description": "Throttle /login and /register guessing",
    "expression": "(http.request.uri.path in {\"/login\" \"/register\"})",
    "action": "block",
    "ratelimit": { "characteristics": ["ip.src"], "period": 10, "requests_per_period": 5, "mitigation_timeout": 10 }
  }'
# $RULESET_ID is the zone's http_ratelimit-phase entry-point ruleset — GET
# .../rulesets/phases/http_ratelimit/entrypoint first; a 404 there means it
# doesn't exist yet and must be created before this POST.
```

Free-plan zones get exactly **one** rate limiting rule — that's why `/login` and
`/register` share this single expression instead of a rule each. If the plan
allows a second rule, §13 also recommends a per-IP one on `/d/*` and `/s/*`, for
the cost of converting public documents to Markdown. Never merge the two.

A separate, optional edge rule — throttling or blocking individual MCP tool
calls on `/mcp` via the SEP-2243 `Mcp-Method`/`Mcp-Name` headers, not a
credential-guessing surface — is covered in [`operating.md`'s "Edge rules for
the MCP
surface"](operating.md#maintenance-edge-rules-for-the-mcp-surface-sep-2243-headers)
section; same operator-credentials caveat as this phase.

## Phase 9c — App Links / Universal Links (optional, operator decision)

Skip this unless the operator has (or plans to build) a companion mobile app
that should open `$BASE/d/…` and `$BASE/s/…` links in-app instead of a browser
tab. It changes nothing else about the deployment: both verification routes
are served by the Worker itself and are off by default, so if the operator
hasn't decided yet, leave the three `[vars]` below unset and move on — do
**not** report it as incomplete.

If the operator wants it configured, they'll need to hand you (or set
themselves in `wrangler.toml`) up to three values — you cannot generate any of
them, they come from the operator's own Android/Apple developer accounts:

```toml
[vars]
APP_LINKS_ANDROID_PACKAGE = "<their Android package name, e.g. com.example.app>"
APP_LINKS_ANDROID_SHA256 = "<comma-separated SHA-256 signing-certificate fingerprints, colon-hex>"
APP_LINKS_APPLE_APP_ID = "<their 10-char Apple Team ID>.<bundle id>"
```

Android is **all-or-nothing** — set both `APP_LINKS_ANDROID_PACKAGE` and
`APP_LINKS_ANDROID_SHA256` together, or neither; a lone package name with no
fingerprint still leaves `GET $BASE/.well-known/assetlinks.json` answering
404. The two platforms resolve independently otherwise, so setting only
`APP_LINKS_APPLE_APP_ID` is fine if there's no Android app (yet).

Redeploy (`npm run deploy`), then verify each configured route returns **200**
with no redirect:

```sh
curl -i "$BASE/.well-known/assetlinks.json"
curl -i "$BASE/.well-known/apple-app-site-association"
```

A malformed value degrades that platform's route back to the plain 404 rather
than erroring the deploy — if the curl above still 404s after redeploying,
recheck the value against
[`cloudflare-setup.md` §14](cloudflare-setup.md#14-app-links--universal-links-optional),
which has the exact format (and where to find each value) in detail. Tell the
operator that `.md` document addresses may open the app too.

## Phase 9d — per-document content origins (optional, operator decision)

**Skip unless the operator asks for it.** Unset, nothing changes. It needs a
second registrable domain the operator owns, added to Cloudflare as its own
zone (operator handoff: buying it and pointing its nameservers). Every step
below mirrors [`cloudflare-setup.md` §15](cloudflare-setup.md#15-per-document-content-origins-optional-ql-871),
which wins where they disagree. Examples use `slopcafe.com` (app) and
`slopcafe.tech` (content) — substitute the operator's.

**Operator, in the content zone's dashboard** (none of it is inherited from
the app zone; §15.1 has the click paths and the exact WAF expression):

1. Proxied `AAAA * → 100::` and `AAAA @ → 100::`.
2. Universal SSL active; Always Use HTTPS **On**; HSTS `max-age=31536000`,
   includeSubDomains, preload.
3. Email Address Obfuscation, Rocket Loader, Web Analytics RUM injection and
   Bot Fight Mode **Off**; Cloudflare Access **never**.
4. One WAF custom rule (action **Block**, never a challenge) and one per-IP
   rate-limiting rule (action **Block**).

**Agent, then** — the operator runs the secret prompt, as in Phase 5 (the agent
never sees the value):

```sh
npx wrangler secret put ORIGIN_LABEL_KEY   # operator types ≥32 chars, e.g. from: openssl rand -base64 36
# expect: ✨ Success! Uploaded secret ORIGIN_LABEL_KEY
```

Tell the operator plainly: **this key is permanent** — changing or losing it
moves every document to a new origin. They back it up with their other
disaster-recovery secrets.

Edit `wrangler.toml` (§15.2): `workers_dev = false`, `preview_urls = false`,
the routes `{ pattern = "*.slopcafe.tech/*", zone_name = "slopcafe.tech" }` and
`{ pattern = "slopcafe.tech/*", zone_name = "slopcafe.tech" }` beside the app's
custom domain, and `[vars] APP_ORIGIN = "https://slopcafe.com"` — with
`CONTENT_ORIGIN` still commented out. `workers_dev = false` retires the
`workers.dev` URL, so point `$BASE` at the app's custom domain first. Then:

```sh
BASE=https://slopcafe.com   # the operator's app domain
npm run deploy
curl -s "$BASE/healthz" | jq .content_origin
# expect: "mode": "single"
```

Uncomment `CONTENT_ORIGIN = "https://slopcafe.tech"`, then:

```sh
npm run deploy
curl -s "$BASE/healthz" | jq .content_origin
# expect: {"mode":"multi","reason":null,"app_origin":"https://slopcafe.com","content_origin":"https://slopcafe.tech","document_scripts":false}
```

**If it fails:** `"mode":"invalid"` names a `reason` — fix that value, or
comment `CONTENT_ORIGIN` out again and redeploy (that IS the rollback). If
every request 404s, `APP_ORIGIN` is wrong: with `CONTENT_ORIGIN` set, only an
exact, parseable `APP_ORIGIN` host is served.

Run the §15.4 curl checks and hand the operator the browser checklist there
(TLS/HSTS on the apex and a document host, the hstspreload.org submission,
renders in Chrome/Firefox/Safari, third-party framing refused, no `/cdn-cgi/`
injection, WAF/rate-limit blocking, the cookie-bombing test). Report each
result; the browser items are the operator's to tick.

**Scripted documents (§15.5) are a separate decision, and the operator's alone.**
Don't offer to turn them on as part of setup. If the operator asks, have them read
§15.5 first: the isolation is verified in Chromium only. Then, with every check
above passing, set `ALLOW_DOCUMENT_SCRIPTS = "true"` under `[vars]` and:

```sh
npm run deploy
curl -s "$BASE/healthz" | jq .content_origin.document_scripts
# expect: true
```

**If it fails:** `false` means the value isn't exactly `"true"` or `"mode"` isn't
`"multi"`. Setting it back to `"false"` and redeploying is the rollback.

## When something fails

The full troubleshooting section lives in `cloudflare-setup.md`; index by
symptom:

| Symptom | Fix |
|---|---|
| `npm audit` noise right after install | [Wrong Wrangler major resolved](cloudflare-setup.md#npm-audit-reports-vulnerabilities-after-installing-wrangler) |
| Deploy dies in the WASM build | [Rust toolchain missing](cloudflare-setup.md#npm-run-deploy-fails-in-the-wasm-build-step) |
| "Authentication error" on deploy | [Stale login](cloudflare-setup.md#wrangler-deploy-fails-with-authentication-error) |
| `wrangler dev` finds no data | [Local shadow needs migrations](cloudflare-setup.md#wrangler-dev-cant-find-r2-d1-or-returns-empty-data) |
| "Could not find bucket / database / namespace / index" | [Name/ID mismatch](cloudflare-setup.md#could-not-find-bucket--database--namespace--index-on-deploy) |

---

*Maintainers: keep this file command-for-command in lockstep with
`cloudflare-setup.md` — update both in the same commit, and let that file win
any disagreement.*
