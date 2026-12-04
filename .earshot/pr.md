Title: QL-813: bump cross-spawn to 7.1.2 (GHSA-ghv9-86vm-4v8m)

Rollup for QL-848. Fixes GHSA-ghv9-86vm-4v8m (cross-spawn command injection on Windows when spawning batch files; patched in the 7.1.x line).

- `npm audit fix` (no `--force`), lockfile-only: cross-spawn 7.0.6 -> 7.1.2. No other packages changed, no overrides needed.
- Only one `package-lock.json` in the repo.
- `npm audit`: 0 vulnerabilities. `npm run typecheck` and `npm test` pass.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMCB7Qb6jGjFm7fjFyZ
