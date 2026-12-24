# The Agent Plugin bundle

> **Drafted from secondary sources; validate against the published
> specification before distributing.** The Agent Plugins specification could not
> be read first-hand when `plugin.json` and `mcp.json` were written, and neither
> file has been loaded by a plugin client.

This repository doubles as an Agent Plugin: a client that supports the format
and can install from a repository should find everything at the root.

| File | What it is |
|---|---|
| [`plugin.json`](../plugin.json) | The manifest: name and description. |
| [`mcp.json`](../mcp.json) | A pointer to the deployment's MCP server. |
| [`skills/slopcafe/`](../skills/slopcafe/SKILL.md) | The Agent Skill. It also installs on its own, without the plugin. |

## Installing it grants nothing

The bundle contains no credential. The first connection to the MCP server goes
through the normal OAuth flow, and nothing works until the deployment's operator
approves it on the consent screen. What an agent can do after that is the same as
for any other connection: see [Connecting](for-agents.md#connecting).

## Point it at your own deployment

A fork changes the origin in three places:

1. the `url` in `mcp.json`;
2. every `https://slopcafe.com` in `skills/slopcafe/SKILL.md`, then
   `npm run build:docs`;
3. `DEFAULT_SERVER_URL` in `src/openapi.ts`, then `npm run build:openapi`.

`npm test` fails if the three disagree.

## What is verified and what is not

**Verified:** the skill. It follows the
[Agent Skills specification](https://agentskills.io/specification), passes that
project's reference validator, and is checked by `npm run test:agent-skill`.

**Not verified:** everything about the plugin format. Check these against the
published specification:

- Both files sit at the plugin root and are named `plugin.json` and `mcp.json`.
- The `$schema` URL is right, and the schema rejects unknown top-level fields.
  The manifest carries only `$schema`, `name` and `description` for that reason.
- A remote server entry is written `{"type": "streamable-http", "url": "…"}`.
  This exact shape is a best guess.
- Loose files in `skills/` are ignored. This repository keeps `README.md`,
  `publishing.md` and `connector-guide.md` beside the `slopcafe/` directory, and
  a client that expects only skill directories there could object.
- A plugin root that is a whole source repository is acceptable. If it is not,
  copy the two JSON files and `skills/slopcafe/` into a directory of their own
  and distribute that.

The files target version 1.0.0 of the format. A 1.1.0 is reported to exist, to
require a `$schema` in `mcp.json`, and to be rejected by some clients.

`npm run test:agent-plugin` checks only that the files are consistent with this
repository. It cannot show that a plugin client accepts them.
