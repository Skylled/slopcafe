Title: Security: ws 8.23.4 (dev tooling) and ammonia 4.1.11 (sanitizer), QL-813

Two dependency security fixes, one commit each.

## Advisories fixed

| Advisory | Package | Change |
|---|---|---|
| GHSA-rx28-c24h-x234, GHSA-w7p6-25gg-jppr (fixed in 8.23.2) | `ws` | override 8.23.1 → 8.23.4 |
| GHSA-8862-65x6-997w, GHSA-25qv-j4h4-x525 (fixed in 8.23.4) | `ws` | same change |
| RUSTSEC-2026-0716 | `ammonia` | 4.1.9 → 4.1.11 |

## Is the affected code reachable in production?

**`ws`: no.** It is development tooling only, reached through `wrangler` → `miniflare`. `npm ls ws --omit=dev` is empty, and an esbuild bundle of `src/index.ts` contains no `ws` code (checked with esbuild directly, not with Wrangler's bundler). miniflare still pins `ws` exactly, so the scoped override is still needed.

One thing this does not change: Wrangler's prebuilt `cli.js` carries its own inlined copy of `ws` 8.21.0. An npm override cannot reach it and `npm audit` does not report it. I did not trace how Wrangler uses that copy, or check newer Wrangler releases.

**`ammonia`: the sanitizer runs in production, but the advisory's case is not reachable with our configuration.** The flaw is that `<set href>` inside MathML skipped URL filtering. Our allowlist has never admitted `<set>`, so this is defence in depth.

## Behaviour change

- A `cite` attribute on `<blockquote>`, `<q>`, `<ins>` or `<del>` with a disallowed URL scheme (such as `javascript:` or `data:`) is now **removed**.
- The sanitizer stamps move to **`ammonia-v1.10`** (static) and **`ammonia-scripted-v1.2`** (scripted). The first identical re-push of an existing document therefore writes a new version instead of being a no-op.
- **Stored documents keep their bytes** until they are next written.
- No API contract change. The Markdown converter's output did not change.

## Tested

- Sanitizer `cargo test`, `npm run build:wasm`, `npm run typecheck`, `npm test` and the end-to-end suites all pass.
- New regression tests for the advisory case and for `cite` filtering. Both fail on ammonia 4.1.9.
- Old and new WASM builds compared over 56,785 inputs (397,495 comparisons): the only differences were removed `cite` attributes.
- `npm audit`: 3 high before the `ws` change, 0 after. `cargo audit`: no vulnerabilities.

## Not run

- `wrangler deploy --dry-run`
- The real-browser checks (`npm run test:browser`)

ammonia 4.1.12 was not taken: it was less than 3 days old when this was prepared.

Merging does not deploy anything.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMExwkXt8fEKe7wjayZ
