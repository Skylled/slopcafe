Title: QL-861: raise Node floor to 24, post-quantum dev tunnel

Follow-up to the QL-861 post-quantum crypto audit. These are the three items Kyle approved. Zone TLS settings and backup-export changes are out of scope.

## Changes

- **Node 24+:** `package.json` engines and the `package-lock.json` root now require `>=24`. A new `.nvmrc` contains `24`. No engine-strict. `README.md`, `docs/cloudflare-setup.md` and `docs/agent-setup-runbook.md` now state the same floor.
- **Cloudflare tunnel:** the live-host verification step in `docs/design/mcp-apps-design.md` now runs `npx cloudflared tunnel --post-quantum --url http://localhost:8787`. `src/generated/` was rebuilt with `npm run build:docs`. In current cloudflared (2026.12.0), `--post-quantum` (alias `--pq`, env `TUNNEL_POST_QUANTUM`) is a visible flag on the `tunnel` command, and nothing rejects it for quick tunnels.
- **ssh key exchange pin:** nothing to do. Nothing in the repo spawns or configures ssh: no ssh/scp calls, `GIT_SSH` settings or `git@`/`ssh://` remotes in scripts, tests, CI or the CLI. The only matches are `~/.ssh` used as an example of a sensitive path in the CLI's path guard.

## Not included: CI Node version (needs a manual push)

The brief also asked to change the three `node-version` entries in `.github/workflows/ci.yml` from `"22"` to `"24"` and update the `--experimental-strip-types` comment. GitHub refused that push: the host's push token lacks the `workflow` scope, and GitHub requires that scope to change a workflow file. So `ci.yml` is left unchanged here, and CI still runs on Node 22 until someone with workflow permission applies it. The change is only three `"22"` → `"24"` substitutions and the comment line `node-version: "24" # project floor (engines >=24); the test runner uses --experimental-strip-types, available since Node 22.6`.

## Validation

- `npm test` passed on Node v26.9.0, with no failures.
- `npm run typecheck` is clean.
- `npm run build:docs` regenerated the bundle, so the docs-bundle freshness test sees the new tunnel line.

## Open question: `--protocol quic`

Cloudflare's run-parameters docs say `--post-quantum` applies to `quic` connections only ("Post-quantum key agreements are not supported when using `http2` protocol"). I didn't confirm from cloudflared's source that quick tunnels always use `quic`. Should the example also pass `--protocol quic` so the PQ guarantee holds even if cloudflared falls back to `http2`? That's a one-line follow-up and isn't in this PR.

No deploy.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_014iKvMCZsP4KyXNrwfp1V7j
