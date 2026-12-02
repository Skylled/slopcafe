Title: QL-813: fix ws and url dependency advisories

Fixes two of the three advisories on QL-813.

- **ws GHSA-37g9-w4hg-h9qr (high):** miniflare (via wrangler 4.128.0) pins ws 8.21.0 exactly. Added scoped override `miniflare.ws = 8.23.1` (published 2026-11-27); lockfile diff is the ws entry only. CLAUDE.md dependency note updated.
- **url RUSTSEC-2026-0592:** `sanitizer/Cargo.lock` url 2.5.8 -> 2.5.9 (published 2026-11-20), plus form_urlencoded 1.2.2 -> 1.2.3 pulled in by it. Patch bump via `cargo update -p url --precise 2.5.9`.
- **Not touched:** cross-spawn GHSA-ghv9-86vm-4v8m, held until Dec 4 (QL-848).

Validation:
- `npm audit`: 4 vulnerabilities (3 high, 1 critical) -> 1 (cross-spawn only).
- `npm run typecheck` and full `npm test` pass (after `npm run build:wasm`).
- `cargo test` in `sanitizer/`: 142 + 2 passed, 0 failed.
- Not run: `wrangler deploy --dry-run` (permission denied in the session).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMByknuVHpXHsHvRHdJ
