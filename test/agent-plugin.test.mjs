// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for the Agent Plugin bundle at the repo root (plugin.json, mcp.json,
// skills/slopcafe/).
//
// THIS IS NOT A SPEC-CONFORMANCE TEST. The format rules below come from
// secondary sources (see docs/agent-plugin.md). A pass means the bundle agrees
// with those notes and with the rest of this repo, not that a plugin client
// will accept it.

import { existsSync, readFileSync, readdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { resolve } from "node:path";

let failures = 0;
function check(label, cond) {
  console.log(`${cond ? "ok  " : "FAIL"} ${label}`);
  if (!cond) failures++;
}

const repoRoot = fileURLToPath(new URL("../", import.meta.url));
const readJson = (path) => JSON.parse(readFileSync(resolve(repoRoot, path), "utf8"));

const plugin = readJson("plugin.json");
const KNOWN_FIELDS = ["$schema", "name", "version", "description", "author"]; // reported 1.0.0 set; closed
const unknown = Object.keys(plugin).filter((k) => !KNOWN_FIELDS.includes(k));
check(`plugin.json has only fields reported for 1.0.0 (${unknown.join(", ") || "clean"})`, unknown.length === 0);
check(
  "plugin.json targets schema 1.0.0",
  plugin.$schema === "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
);
check("plugin.json name matches the reported pattern", /^[a-z0-9.-]{1,64}$/.test(plugin.name));
check("plugin.json has a description", typeof plugin.description === "string" && plugin.description.length > 0);

const mcp = readJson("mcp.json");
const servers = Object.values(mcp.mcpServers ?? {});
check("mcp.json declares exactly one server and nothing else", servers.length === 1 && Object.keys(mcp).length === 1);
check("the server uses streamable HTTP", servers[0]?.type === "streamable-http");
const defaultOrigin = readJson("openapi.json").servers[0].url;
check(`the server is /mcp on the default origin in openapi.json (${defaultOrigin})`, servers[0]?.url === `${defaultOrigin}/mcp`);
// A committed header or token here would be a leaked credential.
check(
  "the server entry carries only a type and a url",
  servers.length === 1 && Object.keys(servers[0]).sort().join() === "type,url",
);

check("skills/slopcafe/SKILL.md exists", existsSync(resolve(repoRoot, "skills/slopcafe/SKILL.md")));
const strayDirs = readdirSync(resolve(repoRoot, "skills"), { withFileTypes: true })
  .filter((d) => d.isDirectory() && !existsSync(resolve(repoRoot, "skills", d.name, "SKILL.md")))
  .map((d) => d.name);
check(`every directory under skills/ is a skill (${strayDirs.join(", ") || "clean"})`, strayDirs.length === 0);

console.log(failures === 0 ? "\nall agent-plugin tests passed" : `\n${failures} agent-plugin test(s) failed`);
process.exit(failures === 0 ? 0 : 1);
