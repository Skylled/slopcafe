Title: QL-813: bump hono 4.13.19 -> 4.13.26 (GHSA-fchq-xxfc-3c5m)

Fixes the low-severity Hono advisory GHSA-fchq-xxfc-3c5m (CVE-2026-154431). Tracked in QL-813.

**This repo was not exposed.** The bug is in Hono's AWS Lambda and Lambda@Edge adapters. A search of our code and installed dependencies (outside hono itself) found no import of `hono/aws-lambda` or `hono/lambda-edge`, and slopcafe targets Cloudflare Workers.

**Change:** lockfile only. hono is a transitive dependency (`agents` → `@modelcontextprotocol/sdk`). 4.13.26 is the first fixed release, public since 2026-12-12.

**Validation:**
- `npm audit`: 1 low before, 0 after
- after a clean `npm ci`: typecheck, `npm run build:wasm` and `npm test` pass

Not run: `wrangler deploy --dry-run`. Nothing was deployed.

The semver advisory GHSA-rfgr-cjwv-66j6, also on QL-813, is already fixed on main (PR 91).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMC1Gp6vGDEjCyihKjA
