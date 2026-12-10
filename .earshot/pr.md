Title: QL-871 PR 1: content-origin config ladder, keyed DNS label & capability-token core

Implementation PR 1 of QL-871, following the plan merged in PR 85 (`docs/design/content-domain-design.md`, "Proposed implementation plan", item 1). **Pure modules only: nothing in the request path imports them yet**, so a deployment behaves byte-identically whether or not the new variables are set. Host dispatch, the framed-only gate and the shell/token wiring are PR 2.

## What's in it

- **`src/content-origin.ts`** (new): the single reader for `CONTENT_ORIGIN`, `APP_ORIGIN`, `ALLOW_DOCUMENT_SCRIPTS`, `CAP_EPOCH` and the `ORIGIN_LABEL_KEY` secret.
  - `contentOriginConfig(env)` returns `single` (CONTENT_ORIGIN unset), `multi` (rung 2), or `invalid` with a value-free reason. Origins go through `cors.ts`'s `normalizeOrigin` plus an LDH hostname check. https is required except on loopback. The content host may not be an IP literal or end in a trailing dot, and the two origins must be distinct and not share a registrable domain. `ORIGIN_LABEL_KEY` must be set and at least 32 characters.
  - Readers: `appOrigin`, `contentOrigin`, `allowDocumentScripts` (exactly `"true"` and only at rung 2; refused in single or invalid mode), and `capEpoch` (default `"1"`).
  - `docOriginLabel(publicId, key)` = `base32Lower(HMAC-SHA256(key, "awh-doc-origin/v1:" + publicId)[0..16))`, which always matches `/^[a-z2-7]{26}$/`. It returns null for an empty key or an id that fails `PUBLIC_ID_RE`.
  - `docOrigin(env, publicId)` builds e.g. `https://<label>.slopcafe.tech`, or `http://<label>.localhost:8787` in dev.
  - `parseContentHost(host, env)` returns `{kind:"doc", label}`, `{kind:"apex"}` or null. It refuses non-ASCII and non-printable bytes first, then lowercases and matches, dropping an explicit default port. It rejects trailing dots, multi-level and `www.` hosts, labels of the wrong length or alphabet, wrong ports, userinfo and lookalike suffixes. The non-ASCII rule exists because `toLowerCase()` maps U+212A KELVIN SIGN to ASCII `k`.
- **`src/content-cap.ts`** (new): `mintContentCap` / `verifyContentCap`. The payload is `{pv:1, s:"live"|"version", d, v, exp}` and the key is `HMAC("awh-content-cap/v" + CAP_EPOCH, HMAC_PEPPER)`, with a default TTL of 5 minutes. Verification runs in this order: token length cap (512), single-dot split, 64-char lowercase-hex signature shape, HMAC with `timingSafeEqual`, and only then base64url decode and `JSON.parse`. After that it checks `pv`, scope, exact `d`, `v` as a safe integer ≥ 1 (equal to the path's `n` for `version` scope), and `exp` (finite, `now < exp`). It returns a rebuilt payload, so extra fields are never echoed, and fails closed when the pepper is unset.
- **`src/env.ts`, `wrangler.toml.example`, `.dev.vars.example`**: the new vars and secret, documented and commented out (the default is off).
- **Tests**: `test/content-origin.test.mjs` (194 checks) and `test/content-cap.test.mjs` (88 checks), wired into `npm test`.
  - The label is checked against an independent node:crypto + BigInt base32 implementation and against two literal snapshot vectors, which I cross-checked with `openssl` + Python. A change to the prefix, key order, truncation or alphabet fails loudly; that matters because such a change would move every document's origin.
  - Ids cover the whole `PUBLIC_ID_RE` alphabet, including uppercase, `_`, leading and trailing `-`, and ids that differ only by case. Each id gets a distinct label under a distinct key.
  - Token field checks run on correctly signed payloads, so the checks after the HMAC are proven independently of it.
- **`CLAUDE.md`**: a "Where things live" entry for the two modules, with the content-domain bullet tightened.

## Where I departed from or added to the plan

- **`invalid` is its own mode.** The design says "fail closed and log" but doesn't say what that means. Falling back to single-domain would be unsafe: once the wildcard route exists, single-domain dispatch would hand `*.slopcafe.tech` the whole app surface. The module header records that PR 2's dispatcher must treat `invalid` as "serve no content host", and every reader already refuses scripts in that mode.
- **Minimum `ORIGIN_LABEL_KEY` length of 32.** The design only asks for a non-empty key, but this key can never be rotated, so I reject a weak one before any origin is derived from it.
- **The same-site check is a heuristic.** Without a Public Suffix List, "distinct registrable domains" is approximated by comparing the last two DNS labels. That is exact for `slopcafe.com` vs `slopcafe.tech`. On a multi-label suffix like `co.uk` it rejects valid pairs, which is the safe direction. The check is skipped when both origins are loopback, which is the design's dev pair `http://127.0.0.1:8787` + `http://localhost:8787`.
- **Left for PR 2:** the `rawSrc` / `versionRawSrc` URL builders, which §13 places in `content-origin.ts` but the PR 1 plan item doesn't list, and the commented wildcard/apex route examples in `wrangler.toml.example`, which the plan assigns to PR 2.
- **Files outside the plan's list:** `.dev.vars.example` (a commented `ORIGIN_LABEL_KEY` line), `package.json` (test scripts) and `CLAUDE.md` (the repo's same-commit rule for new `src/` modules).
- **The plan matched the existing code.** `hmacSha256Hex` and `timingSafeEqual` are in `auth.ts`, `normalizeOrigin` is in `cors.ts`, `PUBLIC_ID_RE` is in `ids.ts`, and the session-token discipline matches `session.ts`.

## What Kyle must configure

**Nothing for this PR.** It adds no routes and no behavior, and changes nothing at Cloudflare, DNS, certificates or proxies. Leave every new variable unset in production.

Optional, ahead of PR 2: generate the permanent `ORIGIN_LABEL_KEY` (`openssl rand -base64 48 | tr -d '\n=' | tr '/+' '_-'`) and back it up with the disaster-recovery secrets. **Don't** run `wrangler secret put ORIGIN_LABEL_KEY` or set `CONTENT_ORIGIN` until PR 2 lands and its staging checklist is done. The DNS, Workers Route, WAF and HSTS steps belong to PR 2's rollout gate (design §12).

## Validation

- `npm run typecheck`: clean.
- `npm test`: exit 0. Every suite passed, including cargo (142 + 2) and the two new suites.
- `npm run build:wasm && npm run build:docs`: exit 0, 22 docs written with no changes to `src/generated/` (no bundled doc changed).
- `scripts/lockstep-check.mjs` on the changed files: no warnings.
- Not run: `npm run test:e2e`, since nothing here is reachable over HTTP.

## Known nits

- `CLAUDE.md` was already over its ~150k-character soft budget (152,991) and is now 153,309 (+318). I didn't trim unrelated guidance to compensate.
- A misconfiguration is logged on every reader call, which is the same posture as `cors.bad_origin`. If that gets noisy once PR 2 calls it per request, PR 2 may want an isolate-level latch.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMEVhAGXjoB1wa3Adc6
