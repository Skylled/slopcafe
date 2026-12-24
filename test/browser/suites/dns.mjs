// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Does a name lookup leave the frame? The other suites map every hostname to
 * the canary, which hides lookups, so this one launches its own browser with
 * real resolution for unknown names and reads Chromium's net log. The names are
 * under the reserved `.example` TLD. No CSP directive governs connection hints;
 * what stops them is `Connection-Allowlist` (src/serve-policy.ts).
 */

import fs from "node:fs";
import path from "node:path";
import { APP, launchProfile, Marks, sleep } from "../harness.mjs";

export const name = "dns";
export const modes = ["scripts"];

export async function run({ checks: c, ids, playwright, port, canaryPort, stateDir }) {
  const log = path.join(stateDir, "netlog.json");
  const ctx = await launchProfile(playwright.chromium, stateDir, { port, canaryPort, mapAll: false, args: [`--log-net-log=${log}`] });
  const page = await ctx.newPage();
  const marks = new Marks(page);
  const hint = (rel, host) => {
    const l = document.createElement("link");
    l.rel = rel;
    l.href = `https://${host}/`;
    document.head.appendChild(l);
  };
  await page.goto(`${APP}/d/${ids.attack}`);
  await marks.wait("ran");
  const frame = page.frames().find((f) => f !== page.mainFrame());
  for (const rel of ["dns-prefetch", "preconnect"]) {
    await frame.evaluate(`(${hint})(${JSON.stringify(rel)}, ${JSON.stringify(`framed-${rel}.evil.example`)})`);
  }
  await page.goto("https://slopcafe.example/healthz");
  for (const rel of ["dns-prefetch", "preconnect"]) {
    await page.evaluate(`(${hint})(${JSON.stringify(rel)}, ${JSON.stringify(`top-${rel}.evil.example`)})`);
  }
  await sleep(2500);
  await ctx.close();
  const text = fs.readFileSync(log, "utf8");
  const looked = Object.fromEntries(["framed-dns-prefetch", "framed-preconnect", "top-dns-prefetch", "top-preconnect"].map((n) => [n, text.includes(`${n}.evil.example`)]));
  c.eq("dns: a contained document looks up nothing", [looked["framed-dns-prefetch"], looked["framed-preconnect"]], [false, false]);
  c.eq("dns: (control) an uncontained page's hints do cause lookups", [looked["top-dns-prefetch"], looked["top-preconnect"]], [true, true]);
}
