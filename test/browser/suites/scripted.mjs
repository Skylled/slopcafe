// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** Rung 3: a scripted document runs, on its own origin, with its own storage. */

import { APP, CONTENT_HOST, docFrame, sleep } from "../harness.mjs";

export const name = "scripted";
export const modes = ["scripts"];

const ORIGIN_RE = new RegExp(`^https://[a-z2-7]{26}\\.${CONTENT_HOST.replace(".", "\\.")}$`);

/** Pixels actually painted into the document's canvas. */
const paintedPixels = (frame) =>
  frame.evaluate(() => {
    const c = document.getElementById("c");
    const d = c.getContext("2d").getImageData(0, 0, c.width, c.height).data;
    let n = 0;
    for (let i = 3; i < d.length; i += 4) if (d[i] !== 0) n++;
    return n;
  });

export async function run({ checks: c, ids, openAs, shot }) {
  const origins = {};
  for (const [who, id, author] of [
    ["operator", ids.toolPrivate, "the operator"],
    ["anonymous", ids.toolPublic, 'Tool <b id="forged">Maker</b> & Co'],
  ]) {
    const { page, marks, close } = await openAs(who, `/d/${id}`);
    const ran = await marks.wait("ran");
    c.ok(`scripted/${who}: the inline script runs`, ran !== null);
    const frame = await docFrame(page);
    c.ok(`scripted/${who}: what the script draws is on screen`, (await paintedPixels(frame)) > 1000 && (await frame.locator("#c").isVisible()));
    c.ok(`scripted/${who}: the frame runs on a per-document origin`, ORIGIN_RE.test(ran.origin) && ran.origin !== APP, ran.origin);
    c.eq(`scripted/${who}: standards mode (the prelude comes after the doctype)`, ran.compat, "CSS1Compat");
    origins[who] = ran.origin;

    const strip = page.locator(".scbar");
    c.ok(`strip/${who}: "Scripted document" is visible above the frame`, (await strip.isVisible()) && (await strip.textContent()).includes("Scripted document"));
    c.eq(`strip/${who}: names the version's author, as text`, await strip.locator("b").textContent(), author);
    c.eq(`strip/${who}: an author name can't inject markup`, await page.locator("#forged").count(), 0);

    // Storage: write through the document's own UI, reload the VIEWER, read back.
    await frame.locator("#tap").click();
    await frame.locator("#tap").click();
    await marks.wait("shots", { count: 2 });
    await frame.evaluate(() => {
      localStorage.setItem("secret", "s3cret");
      sessionStorage.setItem("secret", "s3cret");
      return new Promise((resolve, reject) => {
        const r = indexedDB.open("db", 1);
        r.onupgradeneeded = () => r.result.createObjectStore("s");
        r.onsuccess = () => { r.result.close(); resolve(); };
        r.onerror = () => reject(r.error);
      });
    });
    if (who === "operator") await shot(page, "scripted-viewer-operator");
    else await shot(page, "scripted-viewer-anonymous");
    await page.reload();
    const again = await marks.wait("ran", { count: 2 });
    c.eq(`storage/${who}: localStorage survives a reload`, [again.shots, again.lazy], [2, "s3cret"]);
    c.eq(`storage/${who}: the app origin has none of it`, await page.evaluate(() => [localStorage.length, sessionStorage.length]), [0, 0]);
    c.eq(`storage/${who}: nor a database`, await page.evaluate(async () => (await indexedDB.databases()).length), 0);

    // Connection-Allowlist must still let a document reload itself.
    await (await docFrame(page)).evaluate(() => setTimeout(() => location.reload(), 0));
    c.ok(`scripted/${who}: a document may reload itself`, (await marks.wait("ran", { count: 3 })).shots === 2);

    // A second document in the SAME browser: different origin, empty storage.
    const other = await page.context().newPage();
    await other.goto(`${APP}/d/${ids.scriptedMd}`);
    const of = await docFrame(other);
    const seen = await of.evaluate(async () => ({
      origin: location.origin,
      local: localStorage.length,
      session: sessionStorage.length,
      dbs: (await indexedDB.databases()).length,
      text: document.getElementById("out").textContent,
    }));
    c.ok(`storage/${who}: another document has another origin`, ORIGIN_RE.test(seen.origin) && seen.origin !== ran.origin, seen.origin);
    c.eq(`storage/${who}: another document can't see it`, [seen.local, seen.session, seen.dbs], [0, 0, 0]);
    c.eq(`scripted/${who}: a Markdown-sourced document runs too, in standards mode`, seen.text, "ran in CSS1Compat");
    await of.evaluate(() => localStorage.setItem("mine", "1"));

    // Reset saved data — the menu item a reader clicks.
    const historyBefore = await page.evaluate(() => history.length);
    await page.locator("details.menu summary").click();
    await page.getByRole("menuitem", { name: "Reset saved data" }).click();
    const after = await marks.wait("ran", { count: 4 });
    c.eq(`storage/${who}: "Reset saved data" clears it and brings the document back`, [after.shots, after.lazy], [0, null]);
    const frame2 = await docFrame(page);
    c.eq(`storage/${who}: reset clears IndexedDB too`, await frame2.evaluate(async () => (await indexedDB.databases()).length), 0);
    c.eq(`storage/${who}: reset leaves another document's data alone`, await of.evaluate(() => localStorage.getItem("mine")), "1");
    c.eq(`storage/${who}: reset adds nothing to the Back button`, (await page.evaluate(() => history.length)) - historyBefore, 0);
    await close();
  }
  c.ok("scripted: the two documents' origins differ", origins.operator !== origins.anonymous);

  // A private frame's address carries a five-minute token. A reader who resets
  // after that must still get the document back, not the frame's 404.
  {
    const { page, marks, close } = await openAs("operator", `/d/${ids.toolPrivate}`);
    await marks.wait("ran");
    await page.route("**/raw?t=*", (route) => (route.request().url().includes("t=expired") ? route.continue() : route.fallback()));
    await page.evaluate(() => {
      const f = document.querySelector("iframe");
      f.setAttribute("src", f.getAttribute("src").replace(/t=.*/, "t=expired"));
    });
    await sleep(500);
    await page.locator("details.menu summary").click();
    await page.getByRole("menuitem", { name: "Reset saved data" }).click();
    const back = await marks.wait("ran", { count: 2 }).catch(() => null);
    c.ok("storage/operator: reset works after the frame's token has expired", back !== null, "the frame stayed on the opaque 404");
    await close();
  }

  // History preview: runs, but on an opaque origin with no storage and no bridge.
  {
    const { page, marks, close } = await openAs("operator", `/d/${ids.toolPrivate}/v/1`);
    await sleep(1500);
    const frame = await docFrame(page);
    const got = await frame.evaluate(() => {
      const t = (f) => { try { return f(); } catch (e) { return e.name; } };
      return { origin: self.origin, storage: t(() => localStorage.length) };
    });
    c.eq("preview: /v/:n runs on an opaque origin without the live document's storage", got, { origin: "null", storage: "SecurityError" });
    c.eq("preview: the document's storage read threw, so its script stopped there", marks.get("ran").length, 0);
    c.ok("preview: carries the strip, saying links are disabled", (await page.locator(".scbar").textContent()).includes("links are disabled"));
    await shot(page, "version-preview");
    await close();
  }
  {
    const { page, marks, close } = await openAs("operator", `/d/${ids.bridge}/v/1`);
    await marks.wait("ran");
    c.eq("preview: the bridge reports no capabilities", await marks.wait("ready"), { openLink: false, fragmentSync: false, respond: false });
    const frame = await docFrame(page);
    await frame.locator("#open").click();
    await sleep(500);
    c.eq("preview: openLink shows no bar", await page.locator(".sc-linkbar").count(), 0);
    await close();
  }

  // The slug address is the same viewer.
  {
    const { page, marks, close } = await openAs("anonymous", "/s/shot-timer");
    c.ok("scripted: /s/<slug> runs the document too", (await marks.wait("ran")).origin === origins.anonymous);
    c.ok("strip: present on /s/<slug>", await page.locator(".scbar").isVisible());
    await close();
  }

  // Where the operator reviews scripted versions.
  {
    const { page, close } = await openAs("operator", `/d/${ids.toolPrivate}/manage`);
    const row = page.locator("table.vers");
    c.ok("manage: the version history marks a scripted version", (await row.locator(".prof.scripted").count()) >= 1);
    c.ok("manage: publishing it is labelled as scripted", await page.getByRole("button", { name: "Publish scripted" }).isVisible());
    // `isVisible()` is true for a button scrolled out of its container, which is
    // exactly how this one was once hidden: the table is wider than the card.
    const inView = await page.evaluate(() => {
      const b = [...document.querySelectorAll("table.vers button")].find((x) => x.textContent.trim() === "Publish scripted");
      const w = document.querySelector(".vers-wrap");
      if (!b || !w) return null;
      const r = b.getBoundingClientRect(), o = w.getBoundingClientRect();
      return r.left >= o.left && r.right <= o.right + 0.5;
    });
    c.eq("manage: the Publish button is in view without scrolling the table sideways", inView, true);
    await row.scrollIntoViewIfNeeded();
    await shot(page, "manage-version-history", { fullPage: true });
    await close();
  }
}
