// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for the installable Agent Skill at skills/slopcafe/.
//
// 1. SPEC VALIDITY. The rules come from the Agent Skills specification
//    (github.com/agentskills/agentskills, docs/specification.mdx) and are
//    applied by a small validator here, because the reference validator is a
//    Python package this repo does not depend on. The validator is itself run
//    against broken fixtures, so it cannot pass vacuously.
// 2. FRESHNESS. references/publishing-guide.md is build output. The real
//    builder is re-run into a temp directory and diffed.
// 3. TRUTH. Tool names, presets, codes, routes and section links in SKILL.md
//    are checked against the code. An installed skill cannot be corrected
//    later, so a name that no longer exists must fail here.

import { execFileSync } from "node:child_process";
import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

import { MCP_TOOL_NAMES, MCP_TOOLSETS } from "../src/mcp-toolset.ts";

let failures = 0;
function check(label, cond) {
  console.log(`${cond ? "ok  " : "FAIL"} ${label}`);
  if (!cond) failures++;
}

const repoRoot = fileURLToPath(new URL("../", import.meta.url));
const skillDir = resolve(repoRoot, "skills/slopcafe");

// ---------------------------------------------------------------------------
// The validator
// ---------------------------------------------------------------------------

const ALLOWED_FIELDS = new Set(["name", "description", "license", "compatibility", "metadata", "allowed-tools"]);
const MAX_BODY_LINES = 500;
const MAX_BODY_TOKENS = 5000; // estimated at 4 characters per token

/**
 * Parse one YAML scalar from the deliberately small subset SKILL.md may use:
 * a JSON-style double-quoted string or a plain single-line scalar. A plain
 * scalar YAML would read differently (`a: b`, ` #`, a leading indicator) throws.
 */
function parseScalar(raw, key) {
  const value = raw.trim();
  if (value.startsWith('"')) return JSON.parse(value);
  if (/^[\[\]{}>|*&!%#`@,'"]|^[-?:](\s|$)/.test(value) || /:(\s|$)|\s#/.test(value)) {
    throw new Error(`${key}: a plain YAML value cannot contain this text; double-quote it`);
  }
  return value;
}

function parseSkill(text) {
  const m = text.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
  if (!m) throw new Error("no closed YAML frontmatter at the start of the file");
  const fields = {};
  let openMap = null;
  for (const line of m[1].split("\n")) {
    const top = line.match(/^([A-Za-z][A-Za-z0-9_-]*):(?:\s+(.*))?$/);
    const nested = line.match(/^ {2}([A-Za-z0-9_.-]+):\s+(.+)$/);
    if (top) {
      const [, key, raw] = top;
      if (key in fields) throw new Error(`duplicate field ${key}`);
      openMap = raw === undefined ? (fields[key] = {}) : null;
      if (raw !== undefined) fields[key] = parseScalar(raw, key);
    } else if (nested && openMap) {
      openMap[nested[1]] = parseScalar(nested[2], nested[1]);
    } else {
      throw new Error(`unparseable frontmatter line: ${line}`);
    }
  }
  return { fields, body: m[2] };
}

/** GitHub-style heading anchors of a Markdown file, ignoring fenced code. */
function anchorsOf(markdown) {
  const anchors = new Set();
  let fence = null;
  for (const line of markdown.split("\n")) {
    const mark = line.match(/^\s*(`{3,}|~{3,})/)?.[1];
    if (mark) {
      if (fence === null) fence = mark;
      else if (mark[0] === fence[0] && mark.length >= fence.length) fence = null;
      continue;
    }
    const heading = fence === null && line.match(/^#{1,6}\s+(.+?)\s*$/);
    if (heading) {
      anchors.add(heading[1].toLowerCase().replace(/[^\p{L}\p{N}\s_-]/gu, "").replace(/\s/g, "-"));
    }
  }
  return anchors;
}

/** Relative file targets in a Markdown body: links, plus bare spec-directory paths. */
function fileRefs(body) {
  const refs = [];
  for (const [, target] of body.matchAll(/\]\(([^)\s]+)\)/g)) {
    if (!/^[a-z][a-z0-9+.-]*:/i.test(target) && !target.startsWith("/")) refs.push(target);
  }
  for (const [target] of body.matchAll(/(?<![\w/.(-])(?:references|scripts|assets)\/[\w./-]*\w/g)) refs.push(target);
  return refs;
}

function validateSkill(dir) {
  const errors = [];
  const path = resolve(dir, "SKILL.md");
  if (!existsSync(path)) return ["SKILL.md is missing"];
  let skill;
  try {
    skill = parseSkill(readFileSync(path, "utf8"));
  } catch (err) {
    return [err.message];
  }
  const { fields, body } = skill;
  const text = (v) => typeof v === "string" && v.length > 0;

  for (const key of Object.keys(fields)) if (!ALLOWED_FIELDS.has(key)) errors.push(`unknown field ${key}`);
  if (!text(fields.name) || fields.name.length > 64 || !/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(fields.name)) {
    errors.push("name must be 1-64 characters of a-z, 0-9 and single inner hyphens");
  }
  if (fields.name !== basename(dir)) errors.push("name must equal the directory name");
  if (!text(fields.description) || fields.description.length > 1024) errors.push("description must be 1-1024 characters");
  if ("compatibility" in fields && (!text(fields.compatibility) || fields.compatibility.length > 500)) {
    errors.push("compatibility must be 1-500 characters");
  }
  for (const key of ["license", "allowed-tools"]) {
    if (key in fields && !text(fields[key])) errors.push(`${key} must be a string`);
  }
  if ("metadata" in fields && typeof fields.metadata !== "object") errors.push("metadata must be a mapping");

  if (body.split("\n").length > MAX_BODY_LINES) errors.push(`body is over ${MAX_BODY_LINES} lines`);
  if (body.length / 4 > MAX_BODY_TOKENS) errors.push(`body is over about ${MAX_BODY_TOKENS} tokens`);

  for (const ref of fileRefs(body)) {
    const [file, anchor] = ref.split("#");
    if (file === "") {
      if (!anchorsOf(body).has(anchor)) errors.push(`no such section: ${ref}`);
      continue;
    }
    const target = resolve(dir, file);
    if (!target.startsWith(dir + sep)) errors.push(`reference leaves the skill directory: ${ref}`);
    else if (file.split("/").length > 2) errors.push(`reference is more than one level deep: ${ref}`);
    else if (!existsSync(target)) errors.push(`missing reference: ${ref}`);
    else if (anchor && !anchorsOf(readFileSync(target, "utf8")).has(anchor)) errors.push(`no such section: ${ref}`);
  }
  return errors;
}

// ---------------------------------------------------------------------------
// 1. spec validity
// ---------------------------------------------------------------------------

const errors = validateSkill(skillDir);
check(`skills/slopcafe is a valid Agent Skill (${errors.join("; ") || "clean"})`, errors.length === 0);

const tmp = mkdtempSync(resolve(tmpdir(), "slopcafe-skill-"));
try {
  const doc = (front, body = "Body.") => `---\n${front}\n---\n\n${body}\n`;
  const good = "name: demo\ndescription: Does a thing. Use when asked.";
  const fixtures = [
    ["a minimal skill", doc(good), null],
    ["quoted values and metadata", doc('name: demo\ndescription: "Use when: asked"\nmetadata:\n  version: "1.0"'), null],
    ["no frontmatter", "# Demo\n", /frontmatter/],
    ["an unquoted colon", doc("name: demo\ndescription: Use when: asked"), /double-quote/],
    ["an unknown field", doc(`${good}\nauthor: me`), /unknown field/],
    ["an uppercase name", doc("name: Demo\ndescription: x"), /name must be/],
    ["consecutive hyphens", doc("name: de--mo\ndescription: x"), /name must be/],
    ["a name that is not the directory", doc("name: other\ndescription: x"), /directory name/],
    ["no description", doc("name: demo"), /description/],
    ["a 1025-character description", doc(`name: demo\ndescription: ${"x".repeat(1025)}`), /description/],
    ["a 501-character compatibility", doc(`${good}\ncompatibility: ${"x".repeat(501)}`), /compatibility/],
    ["too many lines", doc(good, "x\n".repeat(501)), /lines/],
    ["too many tokens", doc(good, "x".repeat(20100)), /tokens/],
    ["a missing linked file", doc(good, "[a](references/a.md)"), /missing reference/],
    ["a missing bare path", doc(good, "Run scripts/a.py now."), /missing reference/],
    ["a deep reference", doc(good, "[a](references/a/b.md)"), /one level/],
    ["an escaping reference", doc(good, "[a](../a.md)"), /leaves/],
    ["a dead section link", doc(good, "[a](#nowhere)"), /no such section/],
  ];
  const dir = resolve(tmp, "demo");
  mkdirSync(dir);
  for (const [label, content, expected] of fixtures) {
    writeFileSync(resolve(dir, "SKILL.md"), content);
    const got = validateSkill(dir);
    check(
      `validator ${expected ? "rejects" : "accepts"} ${label}`,
      expected ? got.some((e) => expected.test(e)) : got.length === 0,
    );
  }

  // The directory is installed by copying it, so it must be valid on its own.
  const installed = resolve(tmp, "install/slopcafe");
  cpSync(skillDir, installed, { recursive: true });
  check("a copy outside the repo is still valid", validateSkill(installed).length === 0);

  // -------------------------------------------------------------------------
  // 2. freshness
  // -------------------------------------------------------------------------

  execFileSync("node", [resolve(repoRoot, "scripts/build-skill.mjs")], {
    env: { ...process.env, SKILL_BUILD_OUT: resolve(tmp, "built") },
    stdio: "pipe",
  });
  const guide = "references/publishing-guide.md";
  const built = readFileSync(resolve(tmp, "built", guide), "utf8");
  check(
    "the reference guide is up to date; run `npm run build:skill`",
    existsSync(resolve(skillDir, guide)) && built === readFileSync(resolve(skillDir, guide), "utf8"),
  );
  check("the reference guide says it is generated", built.startsWith("<!-- GENERATED FILE"));
  check("the reference guide carries no frontmatter", !/^name: /m.test(built.slice(0, 500)));
} finally {
  rmSync(tmp, { recursive: true, force: true });
}

// ---------------------------------------------------------------------------
// 3. truth
// ---------------------------------------------------------------------------

const skillText = readFileSync(resolve(skillDir, "SKILL.md"), "utf8");
const quiet = (list) => (list.length ? list.join(", ") : "clean");
const unique = (re) => [...new Set([...skillText.matchAll(re)].map((m) => m[1]))];

const wireSource = ["src/contract.ts", "src/mcp-error-result.ts"]
  .map((p) => readFileSync(resolve(repoRoot, p), "utf8"))
  .join("\n");
const codes = unique(/`((?:slug|version|edit|source|scripts)_(?:locked|conflict|no_match|not_unique|unavailable|disabled))`/g);
const unknownCodes = codes.filter((c) => !wireSource.includes(`"${c}"`));
check(`every error code it names exists (${quiet(unknownCodes)})`, codes.length > 0 && unknownCodes.length === 0);

const toolLike = unique(/`((?:publish|update|edit|read|view|list|search|set|load|create|delete|promote)_[a-z_]+)`/g)
  .filter((t) => !codes.includes(t));
const unknownTools = toolLike.filter((t) => !MCP_TOOL_NAMES.includes(t));
check(`every MCP tool it names exists (${quiet(unknownTools)})`, toolLike.length > 0 && unknownTools.length === 0);

// Inputs, and the values it tells an agent to pass, must be ones the tools take.
const toolSource = ["src/mcp-tool-fields.ts", "src/pagination.ts", "read-document", "list-documents", "add-document-note", "publish-document"]
  .map((p) => readFileSync(resolve(repoRoot, p.endsWith(".ts") ? p : `src/mcp-tools/${p}.ts`), "utf8"))
  .join("\n");
const inputs = ["diff_from", "include_notes", "open_notes", "resolves", "script_profile"];
const badInputs = inputs.filter((i) => !skillText.includes(i) || !new RegExp(`^\\s+${i}(?::|,)`, "m").test(toolSource));
check(`the inputs it teaches exist (${quiet(badInputs)})`, badInputs.length === 0);
const values = unique(/`(?:include_notes|open_notes|script_profile): "([a-z_]+)"`/g);
const badValues = values.filter((v) => !toolSource.includes(`"${v}"`) && !wireSource.includes(`"${v}"`));
check(`the values it teaches exist (${quiet(badValues)})`, values.length > 0 && badValues.length === 0);
check("the count it points at is on the wire", skillText.includes("open_notes_for_agent") && wireSource.includes("open_notes_for_agent:"));

const presets = unique(/\?toolset=([a-z]+)/g);
const unknownPresets = presets.filter((p) => !Object.hasOwn(MCP_TOOLSETS, p));
check(`every toolset preset it names exists (${quiet(unknownPresets)})`, presets.length > 0 && unknownPresets.length === 0);

const registry = JSON.parse(readFileSync(resolve(repoRoot, "scripts/platform-docs.json"), "utf8")).docs;
const routes = unique(/\/docs\/([a-z0-9-]+)/g);
const unknownRoutes = routes.filter((r) => !registry.some((d) => d.name === r));
check(`every /docs route it names is bundled (${quiet(unknownRoutes)})`, routes.length > 0 && unknownRoutes.length === 0);

const twin = readFileSync(resolve(repoRoot, "src/index.ts"), "utf8");
check("the .md address and /llms.txt it names are routes", twin.includes('"/llms.txt"') && /\.md\b/.test(twin));

const slugs = unique(/slopcafe-docs-([a-z0-9-]+)/g);
const unseeded = slugs.filter((s) => !registry.some((d) => d.name === s && d.seed === true));
check(`every documentation slug it names is seeded (${quiet(unseeded)})`, slugs.length > 0 && unseeded.length === 0);

// It says those documents are read-only to agents: the rule, its code and its reach.
const { isReadOnlyToAuthor } = await import("../src/metadata.ts");
check(
  "the documents it calls read-only are read-only to agents, and not to the operator",
  skillText.replace(/\s+/g, " ").includes(
    "Only the deployment and its operator can change those two documents; a write from you is refused with `reserved_document`.",
  ) &&
    slugs.length === 2 &&
    slugs.every((s) => isReadOnlyToAuthor("agent", `slopcafe-docs-${s}`) && !isReadOnlyToAuthor("operator", `slopcafe-docs-${s}`)) &&
    wireSource.includes('"reserved_document"'),
);

const origin = JSON.parse(readFileSync(resolve(repoRoot, "openapi.json"), "utf8")).servers[0].url;
const origins = unique(/(https:\/\/[a-z0-9.-]+)/g);
check(`it names one origin, the default server in openapi.json (${origins.join(", ")})`, origins.length === 1 && origins[0] === origin);

const entry = registry.find((d) => d.path === "skills/slopcafe/SKILL.md");
check(
  "the instance serves SKILL.md byte for byte; run `npm run build:docs`",
  entry?.verbatim === true &&
    readFileSync(resolve(repoRoot, `src/generated/docs/${entry.name}.md`), "utf8") === skillText,
);

console.log(failures === 0 ? "\nall agent-skill tests passed" : `\n${failures} agent-skill test(s) failed`);
process.exit(failures === 0 ? 0 : 1);
