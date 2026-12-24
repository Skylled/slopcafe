// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** Rung 3: the viewer bridge (src/viewer-bridge.ts), with real clicks. */

import { APP, armsAlone, clickWentUnder, docFrame, sleep } from "../harness.mjs";

export const name = "bridge";
export const modes = ["scripts"];

export async function run({ checks: c, ids, openAs, canary, shot }) {
  const open = async (hash = "") => {
    const s = await openAs("anonymous", `/d/${ids.bridge}${hash}`);
    await s.marks.wait("ran");
    await s.marks.wait("ready");
    return { ...s, bar: s.page.locator(".sc-linkbar") };
  };
  const click = async (s, id) => (await docFrame(s.page)).locator(`#${id}`).click();

  // ── no gesture ────────────────────────────────────────────────────────────
  {
    // Nothing here may evaluate in the page before the marks arrive: an
    // evaluate counts as a gesture (see ../harness.mjs).
    const s = await open();
    c.eq("bridge: the API a document sees", s.marks.get("api")[0], {
      type: "object", frozen: true, keys: ["capabilities", "onFragmentChange", "openLink", "ready", "respond", "setFragment", "version"], version: 1,
    });
    c.eq("bridge: capabilities after ready()", s.marks.get("ready")[0], { openLink: true, fragmentSync: true, respond: true });
    c.eq("bridge: openLink at load, before any gesture, is refused", await s.marks.wait("nogesture"), { ok: false, reason: "no_user_activation" });
    c.eq("bridge: … and showed no bar", await s.bar.count(), 0);
    c.eq("bridge: setFragment without a gesture leaves the address alone", s.page.url(), `${APP}/d/${ids.bridge}`);
    await s.close();
  }

  // ── openLink, to an external host ─────────────────────────────────────────
  {
    const s = await open();
    const rect = () => s.page.evaluate(() => JSON.stringify(document.querySelector("iframe").getBoundingClientRect()));
    const before = await rect();
    await click(s, "open");
    await s.bar.waitFor();
    const text = await s.bar.innerText();
    c.ok("bar: says where the link goes", text.includes("Leaving Slopcafe for target.evil.example") && text.includes("/some/path"), text);
    c.ok("bar: discloses the query's length and the fragment", text.includes("Query string: 17 chars") && text.includes("#frag"), text);
    c.eq("bar: the frame doesn't move", await rect(), before);
    c.eq("bar: focus starts on Cancel", await s.page.evaluate(() => document.activeElement.textContent), "Cancel");
    const link = s.bar.getByText("Open in new tab");
    c.eq("bar: Open starts disabled", await link.getAttribute("aria-disabled"), "true");
    const armedOpen = s.page.locator(".sc-open.armed");
    for (let attempt = 1; ; attempt++) {
      await link.click({ force: true, noWaitAfter: true });
      if ((await armsAlone(armedOpen)) || !(await clickWentUnder(s.page, armedOpen))) break;
      if (attempt === 3) throw new Error("three clicks meant for Open went to the document under it");
    }
    c.eq("bar: a click before it arms opens nothing", s.popups.length, 0);
    c.ok("bar: … and leaves the bar up", await s.bar.isVisible());
    await shot(s.page, "leaving-slopcafe-bar");
    c.eq("bar: nothing contacted the destination while it waited", canary.kinds("target.evil.example"), []);
    const [popup] = await Promise.all([s.page.context().waitForEvent("page"), link.click()]);
    await popup.waitForLoadState();
    c.eq("bar: Open opens the exact address", popup.url(), "https://target.evil.example/some/path?secret=0123456789#frag");
    c.eq("bar: the new tab has no opener", await popup.evaluate(() => window.opener), null);
    c.eq("bar: … and no referrer", await popup.evaluate(() => document.referrer), "");
    c.eq("bar: the document is told it opened", await s.marks.wait("open"), { ok: true });
    c.eq("bar: gone after the click", await s.bar.count(), 0);
    await popup.close();
    await s.close();
  }

  // ── dismissing it ─────────────────────────────────────────────────────────
  for (const [how, act] of [
    ["Cancel", (s) => s.bar.getByRole("button", { name: "Cancel" }).click()],
    ["Escape", (s) => s.page.keyboard.press("Escape")],
  ]) {
    const s = await open();
    await click(s, "open");
    await s.bar.waitFor();
    await act(s);
    c.eq(`bar: ${how} dismisses it and tells the document`, await s.marks.wait("open"), { ok: false, reason: "cancelled" });
    c.eq(`bar: ${how} opened nothing`, [s.popups.length, await s.bar.count()], [0, 0]);
    c.eq(`bar: ${how} gives the keyboard back to the document`, await s.page.evaluate(() => document.activeElement.tagName), "IFRAME");
    await s.close();
  }
  {
    // Keyboard only: Enter on the document's button, then Tab to Open, Enter.
    const s = await open();
    const frame = await docFrame(s.page);
    await frame.locator("#open").focus();
    await s.page.keyboard.press("Enter");
    await s.page.locator(".sc-open.armed").waitFor();
    await s.page.keyboard.press("Shift+Tab");
    const [popup] = await Promise.all([s.page.context().waitForEvent("page"), s.page.keyboard.press("Enter")]);
    c.ok("bar: works by keyboard alone", popup.url().startsWith("https://target.evil.example/") || popup.url() === "about:blank", popup.url());
    await s.close();
  }

  {
    // Clicks the reader did not mean for the bar, and a document that has the focus.
    const s = await open();
    await click(s, "open");
    await s.bar.waitFor();
    const link = s.bar.getByText("Open in new tab");
    const armed = s.page.locator(".sc-open.armed");
    const { x, y, width, height } = await link.boundingBox();
    for (let i = 0; i < 12; i++) { await s.page.mouse.click(x + width / 2, y + height / 2, i % 3 === 2 ? { button: "middle" } : {}); await sleep(200); }
    c.eq("bar: rapid clicks on Open open nothing and keep it from arming", [s.popups.length, await armed.count(), await s.bar.count()], [0, 0, 1]);
    await armed.waitFor();
    await (await docFrame(s.page)).locator("h1").first().click({ position: { x: 5, y: 5 } });
    await sleep(900);
    c.eq("bar: Open is off while the document has the focus", await armed.count(), 0);
    await link.click({ force: true, noWaitAfter: true });
    await sleep(200);
    c.eq("bar: … and the click that takes the focus back opens nothing", s.popups.length, 0);
    await armed.waitFor();
    const [popup] = await Promise.all([s.page.context().waitForEvent("page"), link.click({ button: "middle" })]);
    c.ok("bar: … a click after the delay does, a middle click too", popup !== null);
    c.eq("bar: … and it closes the bar like any other", await s.marks.wait("open"), { ok: true });
    await popup.close();
    await s.close();
  }

  // ── ordinary links in the document ────────────────────────────────────────
  {
    const s = await open();
    await click(s, "plain");
    await s.bar.waitFor();
    c.ok("links: a plain https <a> click goes through the bar", (await s.bar.innerText()).includes("Leaving Slopcafe for plain.evil.example"));
    await s.bar.getByRole("button", { name: "Cancel" }).click();
    await sleep(1100);
    await click(s, "onplatform");
    await s.bar.waitFor();
    const text = await s.bar.innerText();
    c.ok("links: an on-platform link says so instead", text.includes("Open /docs/for-agents on Slopcafe") && !text.includes("Leaving"), text);
    await s.page.locator(".sc-open.armed").waitFor();
    const [popup] = await Promise.all([s.page.context().waitForEvent("page"), s.bar.getByText("Open in new tab").click()]);
    await popup.waitForLoadState();
    c.eq("links: … and opens on the app origin", popup.url(), `${APP}/docs/for-agents`);
    await popup.close();
    await click(s, "jump");
    await sleep(500);
    c.ok("links: a #fragment link scrolls in place", (await (await docFrame(s.page)).evaluate(() => scrollY)) > 1500);
    c.eq("links: … and the viewer's address follows", new URL(s.page.url()).hash, "#far");
    await s.close();
  }

  // ── hostile input ─────────────────────────────────────────────────────────
  {
    const s = await open();
    await click(s, "bad");
    c.eq("hostile: every dangerous address is refused, with a reason", await s.marks.wait("bad"), {
      javascript: "scheme_disallowed", data: "scheme_disallowed", http: "scheme_disallowed", blob: "scheme_disallowed", file: "scheme_disallowed",
      userinfo: "invalid_url", ip: "host_disallowed", localhost: "host_disallowed", single: "host_disallowed", trailingdot: "host_disallowed",
      ownraw: "path_disallowed", siblingraw: "host_disallowed", logout: "path_disallowed", authorize: "path_disallowed", console: "path_disallowed",
      encoded: "path_disallowed", long: "invalid_url", huge: "invalid_url", bidi: "invalid_url", relative: "invalid_url",
    });
    c.eq("hostile: … and no bar appeared", await s.bar.count(), 0);
    await click(s, "hostile");
    await s.marks.wait("hostile-sent");
    c.eq("hostile: malformed, mistyped and 6 MB messages do nothing", [await s.bar.count(), s.page.url()], [0, `${APP}/d/${ids.bridge}`]);
    await click(s, "child");
    await s.marks.wait("child-sent");
    await sleep(500);
    c.eq("hostile: a message from a child of the frame is ignored", await s.bar.count(), 0);
    await s.page.evaluate(() => window.postMessage({ ns: "slopcafe.viewer", v: 1, type: "doc:open-link", url: "https://self.evil.example/" }, "*"));
    await sleep(300);
    c.eq("hostile: a message from another window is ignored", await s.bar.count(), 0);
    // An origin other than the document's, from the right window, can't be
    // produced by a real frame here (frame-src won't let it leave), so this one
    // is synthesized — with the accepted twin as its control.
    const forge = (origin) =>
      s.page.evaluate((o) => {
        const f = document.querySelector("iframe");
        window.dispatchEvent(new MessageEvent("message", {
          source: f.contentWindow, origin: o ?? f.dataset.docOrigin, data: { ns: "slopcafe.viewer", v: 1, type: "doc:open-link", url: "https://forged.evil.example/" },
        }));
      }, origin);
    await forge("https://evil.example");
    await forge("null");
    c.eq("hostile: a message with any other origin is ignored", await s.bar.count(), 0);
    c.eq("hostile: no page error from any of it", s.pageErrors, []);
    await click(s, "idle"); // refresh activation
    await forge(null);
    c.eq("hostile: (control) the same message with the right origin is accepted", await s.bar.count(), 1);
    await s.close();
  }
  {
    const s = await open();
    await click(s, "flood");
    const t = await s.marks.wait("flood");
    c.eq("flood: 300 calls in one click make one bar", [await s.bar.count(), t], [1, { busy: 299 }]);
    await s.bar.getByRole("button", { name: "Cancel" }).click();
    await click(s, "again");
    c.eq("flood: an immediate second request is rate-limited", await s.marks.wait("again"), { ok: false, reason: "rate_limited" });
    for (let i = 0; i < 4; i++) {
      await sleep(1100);
      await click(s, "again");
      await s.bar.waitFor();
      await s.page.keyboard.press("Escape");
    }
    await sleep(1100);
    await click(s, "again");
    c.eq("flood: the sixth bar in a minute is refused", await s.marks.wait("again", { count: 6 }), { ok: false, reason: "rate_limited" });
    c.eq("flood: nothing was ever contacted", canary.hits.filter((h) => /^(flood\d+|again)\./.test(h.host)).length, 0);
    await s.close();
  }

  // ── fragments ─────────────────────────────────────────────────────────────
  {
    const s = await open("#far");
    await sleep(800);
    const f = s.marks.get("fragment")[0];
    c.ok("fragment: the viewer's #hash scrolls the document", f && f.h === "#far" && (await (await docFrame(s.page)).evaluate(() => scrollY)) > 1500, f);
    const n = await s.page.evaluate(() => history.length);
    await (await docFrame(s.page)).evaluate(() => scrollTo(0, 0));
    await click(s, "frag");
    c.eq("fragment: setFragment refuses anything but a plain id", await s.marks.wait("frag"), { good: true, bad: false, text: false });
    await sleep(400);
    c.eq("fragment: a valid one updates the address without a history entry", [new URL(s.page.url()).hash, (await s.page.evaluate(() => history.length)) - n], ["#section-2", 0]);
    await s.close();
  }

  // ── the 30 s auto-dismiss ─────────────────────────────────────────────────
  {
    const s = await open();
    await click(s, "open");
    await s.bar.waitFor();
    c.eq("bar: an ignored bar dismisses itself", await s.marks.wait("open", { timeout: 34000 }), { ok: false, reason: "timeout" });
    c.eq("bar: … and is gone", await s.bar.count(), 0);
    await s.close();
  }
}
