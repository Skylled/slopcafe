// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** Every mode: static documents, the Markdown twin, the withheld bytes, a11y. */

import { AGENT_NAME } from "../fixtures.mjs";
import { APP, docFrame, sleep } from "../harness.mjs";

export const name = "everywhere";
export const modes = ["scripts", "content-origin", "single-domain"];

export async function run({ checks: c, mode, ids, api, openAs, context, canary, shot }) {
  const t = (s) => `${mode}: ${s}`;

  // ── static documents ──────────────────────────────────────────────────────
  {
    const { page, marks, close } = await openAs("anonymous", `/d/${ids.staticHtml}`);
    const frame = await docFrame(page);
    c.eq(t("static HTML renders, with its own styles"), await frame.locator("h1").evaluate((e) => [e.textContent, getComputedStyle(e).color]), ["Static page", "rgb(10, 60, 120)"]);
    c.eq(t("static HTML has no strip"), await page.locator(".scbar").count(), 0);
    await frame.locator("#jump").click();
    await sleep(300);
    c.ok(t("static: an anchor link scrolls in place"), (await frame.evaluate(() => scrollY)) > 1500 && page.url() === `${APP}/d/${ids.staticHtml}`);
    await frame.evaluate(() => scrollTo(0, 0));
    const [popup] = await Promise.all([page.context().waitForEvent("page"), frame.locator("#cross").click()]);
    await popup.waitForLoadState();
    c.eq(t("static: an on-platform link opens a new tab on the app origin"), popup.url(), `${APP}/docs/for-agents`);
    c.eq(t("static: no script ran"), marks.get("static-script-ran").length, 0);
    await close();
  }
  {
    const { page, marks, close } = await openAs("anonymous", `/d/${ids.staticMd}`);
    const frame = await docFrame(page);
    const look = await frame.evaluate(() => ({ compat: document.compatMode, width: getComputedStyle(document.body).maxWidth, table: document.querySelectorAll("table td").length }));
    c.eq(t("static Markdown gets the reading theme"), look, { compat: "CSS1Compat", width: "704px", table: 2 });
    c.eq(t("static Markdown: no script or handler ran"), marks.get("static-script-ran").length, 0);
    await close();
  }

  // ── the Markdown face ─────────────────────────────────────────────────────
  {
    const { page, marks, close } = await openAs("anonymous", `/d/${ids.toolPublic}`);
    const twin = `${APP}/d/${ids.toolPublic}.md`;
    c.eq(t("markdown: <link rel=alternate> names the twin"), await page.locator('link[rel="alternate"][type="text/markdown"]').getAttribute("href"), twin);
    await page.locator("details.menu summary").click();
    const before = marks.get("ran").length;
    await Promise.all([page.waitForURL(twin), page.getByRole("menuitem", { name: "Markdown" }).click()]);
    // Playwright can't evaluate in this sandboxed page right after a click took it
    // there (single-domain mode); the page itself is fine, and a reload settles it.
    await page.reload();
    const seen = await page.evaluate(() => ({ type: document.contentType, h1: document.querySelectorAll("h1").length, scripts: document.scripts.length, text: document.body.innerText }));
    c.ok(t("markdown: the menu item shows the document as text"), seen.text.includes("Espresso shot timer") && seen.text.includes("Tap once per shot"), seen);
    c.eq(t("markdown: the browser treats it as text, not HTML"), [seen.type === "text/html", seen.h1, seen.scripts], [false, 0, 0]);
    c.eq(t("markdown: nothing in it ran"), marks.get("ran").length, before);
    await close();
  }

  // ── bytes handed to a client that renders them itself ─────────────────────
  {
    const auth = { authorization: `Bearer ${ids.agentKey}` };
    const plain = await api.request("GET", `/d/${ids.attack}/raw`, { headers: auth });
    const opted = await api.request("GET", `/d/${ids.attack}/raw`, { headers: { ...auth, "x-accept-script-profile": "scripted" } });
    const { page, marks, close } = await context("blank");
    const hitsBefore = canary.hostsUnder(".evil.example").length;
    await page.setContent(plain.text);
    await sleep(500);
    c.eq(t("withheld: a client that renders the body as a string runs nothing"), [plain.status, marks.all.length, await page.evaluate(() => document.scripts.length)], [200, 0, 0]);
    c.eq(t("withheld: … and it contacts nothing"), canary.hostsUnder(".evil.example").length, hitsBefore);
    c.eq(t("withheld: the placeholder links to the viewer"), await page.locator("a").getAttribute("href"), `${APP}/d/${ids.attack}`);
    if (mode === "scripts") await shot(page, "withheld-placeholder");
    await close();
    const ctl = await context("blank");
    await ctl.page.setContent(opted.text);
    c.ok(t("withheld: (control) the opted-in bytes do run when rendered that way"), (await ctl.marks.wait("ran").catch(() => "never")) === null);
    await ctl.close();
  }

  // ── the byline ────────────────────────────────────────────────────────────
  for (const [author, id, want] of [["operator", ids.bridge, "Operator"], ["agent", ids.toolPublic, AGENT_NAME]]) {
    const { page, close } = await openAs(author === "operator" ? "operator" : "anonymous", `/d/${id}`);
    c.ok(t(`byline: an ${author}-authored document says so`), (await page.locator(".topbar, header").first().innerText()).replace(/\s+/g, " ").includes(`Author ${want}`));
    await close();
  }

  // ── the shell's accessibility ─────────────────────────────────────────────
  for (const [kind, id] of [["scripted", ids.toolPublic], ["static", ids.staticHtml]]) {
    const { page, close } = await openAs("anonymous", `/d/${id}`);
    await docFrame(page);
    const title = await page.locator("iframe").getAttribute("title");
    c.ok(t(`a11y/${kind}: the frame has a title`), title !== null && title.trim() !== "", title);
    const active = () => page.evaluate(() => { const e = document.activeElement; const r = e.getBoundingClientRect(); return { text: e.getAttribute("aria-label") ?? e.textContent.trim(), tag: e.tagName, onScreen: r.top >= 0 && r.left >= 0 && r.width > 0 }; });
    await page.keyboard.press("Tab");
    await sleep(100);
    const skip = await active();
    c.ok(t(`a11y/${kind}: the first Tab stop is the "Read as Markdown" skip link, on screen`), skip.text.startsWith("Read this document as Markdown") && skip.onScreen, skip);
    await page.keyboard.press("Tab");
    c.eq(t(`a11y/${kind}: then the actions menu`), (await active()).text, "Document actions");
    await page.keyboard.press("Enter");
    const items = [];
    for (let i = 0; i < 8; i++) {
      await page.keyboard.press("Tab");
      const a = await active();
      if (a.tag !== "A") break;
      items.push(a.text);
    }
    const want = ["Markdown", "Sign in"];
    if (kind === "scripted" && mode === "scripts") want.push("Reset saved data");
    if (mode !== "single-domain") want.push("Document not loading?");
    c.eq(t(`a11y/${kind}: Tab reaches every menu item`), items, want);
    c.eq(t(`a11y/${kind}: … and then enters the document`), (await active()).tag, "IFRAME");
    await page.locator("details.menu summary").focus();
    await page.keyboard.press("Escape");
    c.eq(t(`a11y/${kind}: Escape closes the menu and keeps focus on it`), await page.evaluate(() => [document.querySelector("details.menu").open, document.activeElement.tagName]), [false, "SUMMARY"]);
    if (kind === "scripted") {
      const tree = await page.locator("body").ariaSnapshot();
      if (mode === "scripts") {
        c.ok(t("a11y/scripted: the accessibility tree carries the strip and the named frame"), /note.*\n?.*Scripted document/s.test(tree) && /iframe/.test(tree), tree);
      }
      c.note(t("a11y/scripted: accessibility tree"), `\n${tree}`);
    }
    await page.reload();
    await docFrame(page);
    await page.keyboard.press("Tab");
    await Promise.all([page.waitForURL(/\.md$/), page.keyboard.press("Enter")]);
    c.ok(t(`a11y/${kind}: Enter on the skip link opens the Markdown`), page.url() === `${APP}/d/${id}.md`);
    await close();
  }
}
