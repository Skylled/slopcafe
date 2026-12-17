Title: QL-813: bump semver 7.8.5 -> 7.8.6 (GHSA-rfgr-cjwv-66j6)

Fixes the node-semver range-parsing ReDoS (moderate, GHSA-rfgr-cjwv-66j6). Fixed in 7.8.6 on the 7.x line.

## Change
- `npm update semver`: lockfile-only bump 7.8.5 -> 7.8.6. No `package.json` or override changes were needed.
- semver is transitive and dev-only (`agents` -> `@babel/core`, and `wrangler` -> `miniflare` -> `sharp`). It is not in the Worker runtime bundle.

## Validation
- `npm audit`: 0 vulnerabilities (was 1 moderate).
- `npm run typecheck`: clean.
- `npm test`: full suite passes (after `npm run build:wasm` in the fresh worktree).
- **Skipped:** `wrangler deploy --dry-run` was not run; the auto-mode rules deny `wrangler deploy` commands in this session. Please run it before merging if wanted.

Not merged or deployed.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMEzciQP1iVXUb5nAKF
