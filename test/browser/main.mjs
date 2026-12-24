// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Runs the browser suites for ONE server mode, against a Worker that
 * scripts/run-browser-checks.sh has already started:
 *
 *   node test/browser/main.mjs <scripts|content-origin|single-domain>
 *
 * To add a check: put it in the matching suite under ./suites, or add a module
 * there exporting `name`, `modes` and `run(ctx)` and list it in SUITES. New
 * documents go in ./fixtures.mjs. `ctx` is built in `makeContext` below.
 *
 * Environment (set by the runner): PORT, CANARY_PORT, OPERATOR_TOKEN, STATE_DIR;
 * optional SHOTS_DIR (screenshots) and ONLY (a regex of suite names).
 */

import fs from "node:fs";
import path from "node:path";
import { Api, APP, Canary, Checks, CONTEXT_OPTIONS, launch, launchProfile, loadPlaywright, Marks } from "./harness.mjs";
import { createFixtures } from "./fixtures.mjs";
import * as scripted from "./suites/scripted.mjs";
import * as reviewPreview from "./suites/review-preview.mjs";
import * as confinement from "./suites/confinement.mjs";
import * as dns from "./suites/dns.mjs";
import * as bridge from "./suites/bridge.mjs";
import * as killSwitch from "./suites/kill-switch.mjs";
import * as everywhere from "./suites/everywhere.mjs";
import * as notes from "./suites/notes.mjs";
import * as operatorPages from "./suites/operator-pages.mjs";
import * as math from "./suites/math.mjs";

const SUITES = [scripted, reviewPreview, confinement, dns, bridge, killSwitch, everywhere, notes, operatorPages, math];

const mode = process.argv[2];
const { PORT, CANARY_PORT, OPERATOR_TOKEN, STATE_DIR, SHOTS_DIR, ONLY } = process.env;
if (!["scripts", "content-origin", "single-domain"].includes(mode) || !PORT || !CANARY_PORT || !OPERATOR_TOKEN || !STATE_DIR) {
  console.error("usage: run it through scripts/run-browser-checks.sh");
  process.exit(2);
}

const playwright = loadPlaywright();
const port = Number(PORT);
const canaryPort = Number(CANARY_PORT);
const api = new Api(port, OPERATOR_TOKEN);
const checks = new Checks(ONLY);

const health = JSON.parse((await api.request("GET", "/healthz")).text).content_origin;
checks.eq(`${mode}: the server is in the mode under test`, [health.mode, health.document_scripts], [mode === "single-domain" ? "single" : "multi", mode === "scripts"]);

const fixturesFile = path.join(STATE_DIR, "browser-fixtures.json");
let ids;
if (fs.existsSync(fixturesFile)) ids = JSON.parse(fs.readFileSync(fixturesFile, "utf8"));
else {
  ids = await createFixtures(api, canaryPort);
  fs.writeFileSync(fixturesFile, JSON.stringify(ids));
}

const canary = new Canary(canaryPort, STATE_DIR);
await canary.start();
const browser = await launch(playwright.chromium, { port, canaryPort });
console.log(`== ${mode}: Chromium ${browser.version()} ==`);

/**
 * A fresh browser profile. `who`: "operator" signs in through the real login
 * form; "anonymous" and "blank" don't. Recorders are attached before anything
 * loads; `popups` are tabs the page opened, `dialogs` any alert/confirm/print.
 * `ordinary: true` uses a non-incognito profile (see launchProfile) — slower, and
 * what every "nothing leaves the frame" check needs.
 */
async function context(who, { ordinary = false } = {}) {
  const ctx = ordinary
    ? await launchProfile(playwright.chromium, STATE_DIR, { port, canaryPort })
    : await browser.newContext(CONTEXT_OPTIONS);
  ctx.setDefaultTimeout(10000);
  const page = await ctx.newPage();
  if (who === "operator") {
    await page.goto(`${APP}/login`);
    await page.locator('input[name="operator_token"]').fill(OPERATOR_TOKEN);
    await Promise.all([page.waitForURL((u) => u.pathname !== "/login"), page.locator('button[type="submit"]').click()]);
  }
  const marks = new Marks(page);
  const popups = [];
  const dialogs = [];
  const pageErrors = [];
  page.on("popup", (p) => popups.push(p));
  page.on("dialog", (d) => { dialogs.push(d.type()); d.dismiss().catch(() => {}); });
  page.on("pageerror", (e) => pageErrors.push(String(e)));
  return { page, marks, popups, dialogs, pageErrors, close: () => ctx.close() };
}

async function openAs(who, urlPath, opts) {
  const s = await context(who, opts);
  await s.page.goto(`${APP}${urlPath}`);
  return s;
}

async function shot(page, name, opts = {}) {
  if (!SHOTS_DIR) return;
  fs.mkdirSync(SHOTS_DIR, { recursive: true });
  await page.screenshot({ path: path.join(SHOTS_DIR, `${name}.png`), ...opts });
}

const ctx = { mode, checks, ids, api, canary, canaryPort, port, playwright, stateDir: STATE_DIR, context, openAs, shot };
for (const suite of SUITES) {
  if (!suite.modes.includes(mode) || !checks.wants(suite.name)) continue;
  console.log(`\n-- ${suite.name} (${mode}) --`);
  // Playwright's `evaluate` has no timeout of its own: a wedged page must fail, not hang.
  let timer;
  const limit = new Promise((_, reject) => { timer = setTimeout(() => reject(new Error("suite timed out after 4 minutes")), 240_000); });
  try {
    await Promise.race([suite.run(ctx), limit]);
  } catch (e) {
    checks.ok(`${mode}: suite ${suite.name} ran to the end`, false, String(e?.stack ?? e));
  } finally {
    clearTimeout(timer);
  }
}

await browser.close();
canary.stop();
console.log(`\nbrowser checks (${mode}): ${checks.pass} passed, ${checks.failed.length} failed`);
for (const f of checks.failed) console.log(`  FAILED ${f}`);
process.exit(checks.failed.length === 0 ? 0 : 1);
