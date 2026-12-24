# skills/

Documentation written **for agents using the service and operators wiring
them up**, not for browsing the codebase.

| File | Audience | When to read |
|---|---|---|
| [slopcafe/](slopcafe/SKILL.md) | Agent runtimes that support Agent Skills | Install it once; the runtime loads it when a task calls for it |
| [publishing.md](publishing.md) | AI agents using the service | Every time you publish, update, or fetch a document |
| [connector-guide.md](connector-guide.md) | Operators wiring an agent up to Cowork (or the `awh_` bearer for HTTP scripting) | Once, while standing up the connector |

These files are intentionally self-contained — they don't assume you've read
the rest of the repo. The action plan ([../docs/design/action-plan-v1.md](../docs/design/action-plan-v1.md))
explains the *why*; these files explain the *how*.

## Installing the agent skill

**Runtimes with Agent Skills support:** copy the whole [slopcafe/](slopcafe/SKILL.md)
directory into the runtime's skills directory, for example
`~/.claude/skills/slopcafe/` or `~/.agents/skills/slopcafe/`. If you installed
an earlier flat copy as `~/.claude/skills/slopcafe-publishing.md`, delete it.

`slopcafe/references/publishing-guide.md` is generated from
[publishing.md](publishing.md). Edit `publishing.md`, then run
`npm run build:skill`. `slopcafe/SKILL.md` is written by hand; run
`npm run build:docs` after editing it, because deployments serve it at
`/docs/agent-skill`.

**Claude on the web / Cowork:** the guide is also published on Slopcafe as a
document (slug `slopcafe-docs-publishing-guide`), so a connected agent can read
it with `read_document`, no install needed.

**Other agent runtimes:** paste the body of [publishing.md](publishing.md)
(everything below the `---` frontmatter block) into the agent's system
prompt, or load it as a retrievable reference document. The body is plain
markdown with no Claude-specific syntax.

## How the agent gets credentials

This depends on the transport. See [connector-guide.md](connector-guide.md)
for the full operator walkthrough; the short version:

- **Cowork (current reality):** the operator mints an OAuth client per
  agent via `POST /admin/agents/:id/oauth-clients` and pastes
  `client_id` / `client_secret` / `mcp_url` into Cowork's custom-connector
  slot. The agent never sees a key.
- **HTTP scripting (`awh_` bearer):** for shell scripts and CI jobs hitting
  `POST /d` / `PUT /d/:id` / `GET /d/:id` directly. Mint with
  `POST /admin/agents/:id/keys`; the agent (or script) sends
  `Authorization: Bearer awh_...`. Not the path for MCP clients.

Both paths require `OPERATOR_TOKEN` to mint the credential. See the main
[../README.md](../README.md) for `wrangler` setup and operator-token
provisioning.
