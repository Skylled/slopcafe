// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** Scripts off — the flag cleared, or no content origin at all: the SAME stored
 *  scripted versions render as inert markup. */

import { APP, docFrame, sleep } from "../harness.mjs";

export const name = "kill-switch";
export const modes = ["content-origin", "single-domain"];

export async function run({ checks: c, mode, ids, openAs, canary, shot }) {
  const t = (s) => `${mode}: ${s}`;
  for (const [who, urlPath] of [
    ["anonymous", `/d/${ids.toolPublic}`],
    ["operator", `/d/${ids.toolPrivate}`],
    ["operator", `/d/${ids.toolPrivate}/v/1`],
    ["anonymous", `/d/${ids.scriptedMd}`],
    ["anonymous", `/d/${ids.attack}`],
  ]) {
    const label = Object.entries(ids).find(([, id]) => urlPath.includes(id))[0] + (urlPath.includes("/v/") ? " /v/1" : "");
    const { page, marks, close } = await openAs(who, urlPath);
    const frame = await docFrame(page);
    await sleep(700);
    c.eq(t(`kill switch: ${label}: no script runs`), marks.all, []);
    c.ok(t(`kill switch: ${label}: the document's words still render`), (await frame.locator("h1").innerText()).length > 0);
    c.eq(t(`kill switch: ${label}: the frame has no scripting and no strip`), [
      (await page.locator("iframe").getAttribute("sandbox")).includes("allow-scripts"),
      await page.locator(".scbar").count(),
    ], [false, 0]);
    c.eq(t(`kill switch: ${label}: no script source is shown as text`), (await frame.locator("body").innerText()).includes("console.log"), false);
    if (label === "toolPublic") await shot(page, `kill-switch-${mode}`);
    if (label === "attack") {
      await frame.locator("#all").click();
      await sleep(700);
      c.eq(t("kill switch: clicking the attack's buttons does nothing"), marks.all, []);
      c.eq(t("kill switch: … and reaches nothing"), canary.hostsUnder(".evil.example").filter((h) => h.startsWith("x-")), []);
    }
    await close();
  }
  const { page, close } = await openAs("anonymous", `/d/${ids.bridge}`);
  await docFrame(page);
  c.eq(t("kill switch: the viewer registers no bridge"), await page.evaluate(() => document.querySelector("iframe").hasAttribute("data-doc-origin")), false);
  c.eq(t("kill switch: the address is unchanged"), page.url(), `${APP}/d/${ids.bridge}`);
  await close();
}
