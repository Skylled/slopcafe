// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Regenerates `skills/slopcafe/references/publishing-guide.md`, the copy of the
// authoring contract that ships inside the installable Agent Skill. Run with:
//
//   npm run build:skill
//
// which is wired into `predeploy`. `test/agent-skill.test.mjs` re-runs this
// script into a temp directory (via SKILL_BUILD_OUT) and fails when the
// committed copy is stale, so `skills/publishing.md` stays the one file anybody
// edits.
//
// WHY A COPY AT ALL. A skill is installed by copying its directory, so
// everything SKILL.md points at has to be inside that directory. The guide
// itself stays at `skills/publishing.md` because the docs bundler, several
// tests and the seeded corpus document all name that path.
//
// WHAT CHANGES IN THE COPY: the guide's own YAML frontmatter is dropped (inside
// a skill it would be a second, competing name and description), a "generated"
// comment is added, and links to other repo files become GitHub URLs, since the
// installed copy has no repo around it. In-page `#anchor` links are untouched.

import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, relative, resolve } from "node:path";

const repoRoot = fileURLToPath(new URL("../", import.meta.url));
const sourcePath = resolve(repoRoot, "skills/publishing.md");
const { githubBlobBase } = JSON.parse(readFileSync(resolve(repoRoot, "scripts/platform-docs.json"), "utf8"));

const outRoot = process.env.SKILL_BUILD_OUT
  ? resolve(process.cwd(), process.env.SKILL_BUILD_OUT)
  : resolve(repoRoot, "skills/slopcafe");
const outPath = resolve(outRoot, "references/publishing-guide.md");

const source = readFileSync(sourcePath, "utf8");
const body = source.replace(/^---\n[\s\S]*?\n---\n+/, "");
if (body === source) {
  console.error("skills/publishing.md no longer starts with YAML frontmatter; update scripts/build-skill.mjs");
  process.exit(1);
}

// Only rewrite a target that is a real repo file. The guide quotes regexes and
// placeholder URLs in prose that also match the Markdown link shape.
const linked = body.replace(/\]\(([^)\s#]+)(#[^)\s]*)?\)/g, (whole, target, fragment = "") => {
  if (target.startsWith("/") || /^[a-z][a-z0-9+.-]*:/i.test(target)) return whole;
  const abs = resolve(dirname(sourcePath), target);
  return existsSync(abs) ? `](${githubBlobBase}${relative(repoRoot, abs)}${fragment})` : whole;
});

const banner =
  "<!-- GENERATED FILE: do not edit. Built from skills/publishing.md by `npm run build:skill`. -->\n\n";

mkdirSync(dirname(outPath), { recursive: true });
writeFileSync(outPath, banner + linked);
console.log(`wrote ${relative(process.cwd(), outPath)}`);
