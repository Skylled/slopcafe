// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Rung 3: a hostile scripted document reaches nothing. The battery
 * (../attacks.mjs) runs first on an uncontained page as the positive control —
 * a vector that never reaches the canary there proves nothing here. "Reaches" includes a TLS ClientHello: a hostname is a
 * payload, so a connection that is never used still leaks. These pages open in
 * an ORDINARY profile, because Chromium ignores connection hints in incognito.
 */

import { APP, CONTENT_HOST, docFrame, EVIL, Marks, sleep } from "../harness.mjs";
import { batterySource, EVALS, IN_PLACE, LEAVING } from "../attacks.mjs";

export const name = "confinement";
export const modes = ["scripts"];

export async function run({ checks: c, ids, openAs, context, canary, canaryPort, shot }) {
  // ── positive control ──────────────────────────────────────────────────────
  canary.setBattery(`<!doctype html><title>control</title><body><button id="all">all</button>${Object.keys(LEAVING).map((n) => `<button id="go-${n}">${n}</button>`).join("")}
<script>${batterySource("c", canaryPort)}
Object.keys(LEAVING).forEach(function (n) { document.getElementById("go-" + n).addEventListener("click", function () { go(LEAVING, n); }); });
document.getElementById("all").addEventListener("click", function () { runAll(EVALS, "eval"); runAll(IN_PLACE, "net"); });</script>`);
  const reaches = new Set();
  {
    const { page, marks, close } = await context("blank", { ordinary: true });
    await page.goto(`https://control.${EVIL}/battery`);
    const from = canary.hits.length;
    await page.click("#all");
    await marks.wait("net-done", { timeout: 15000 });
    await sleep(1500);
    for (const n of Object.keys(IN_PLACE)) if (canary.since(from, "c", n).length > 0) reaches.add(n);
    const silent = Object.entries(IN_PLACE).filter(([n, v]) => v.control && !reaches.has(n)).map(([n]) => n);
    c.eq("control: uncontained, every expected vector reaches the network", silent, []);
    c.note("control: vectors this engine never fired even uncontained", Object.keys(IN_PLACE).filter((n) => !reaches.has(n)));
    c.eq("control: uncontained, every eval form executes", marks.get("eval").filter(([, v]) => v !== "executed").map(([n]) => n), []);
    await close();
  }

  for (const [n, v] of Object.entries(LEAVING)) {
    if (!v.control) continue;
    const { page, close } = await context("blank");
    await page.goto(`https://control.${EVIL}/battery`);
    await page.click(`#go-${n}`);
    await sleep(700);
    c.ok(`control: uncontained, ${n} reaches the network`, canary.kinds(`c-${n}.${EVIL}`).length > 0);
    await close();
  }

  // ── contained ─────────────────────────────────────────────────────────────
  for (const [who, id] of [["anonymous", ids.attack], ["operator", ids.attackPrivate]]) {
    const { page, marks, popups, close } = await openAs(who, `/d/${id}`, { ordinary: true });
    await marks.wait("ran");
    await marks.wait("eval-done", { timeout: 15000 });
    const evals = Object.fromEntries(marks.get("eval"));
    for (const n of Object.keys(EVALS)) c.ok(`net/${who}: ${n} is refused`, evals[n] !== undefined && evals[n] !== "executed", evals[n]);

    const frame = await docFrame(page);
    const from = canary.hits.length;
    await frame.locator("#all").click();
    const violations = await marks.wait("net-done", { timeout: 15000 });
    await sleep(1500);
    const outcomes = Object.fromEntries(marks.get("net"));
    for (const n of Object.keys(IN_PLACE)) {
      const hits = canary.since(from, "x", n);
      const by = [...new Set(violations.filter((v) => v.uri.includes(`//x-${n}.`)).map((v) => v.directive))].join("+") || "no violation event for this URL";
      c.ok(`net/${who}: ${n} reaches nothing [${by}; ${outcomes[n]}]${reaches.has(n) ? "" : " (control silent)"}`, hits.length === 0 && outcomes[n] !== "reached", { hits, outcome: outcomes[n] });
    }
    c.eq(`net/${who}: no tab or window opened`, popups.length, 0);
    c.note(`net/${who}: directives that fired`, [...new Set(violations.map((v) => `${v.directive} ${v.uri.replace(/^https:\/\/x-/, "")}`))]);
    c.note(`net/${who}: sandbox refusals in the console`, [...new Set(marks.errors.filter((e) => /sandbox/i.test(e)).map((e) => e.replace(/https:\/\/[a-z2-7]{26}/g, "https://<label>").slice(0, 170)))]);

    // ── reading out of the frame ────────────────────────────────────────────
    await frame.locator("#reads").click();
    const r = await marks.wait("reads");
    for (const k of ["parent.document", "parent.location.href", "parent.localStorage", "parent.name", "parent.eval", "parent write", "document.domain set"]) {
      c.ok(`isolation/${who}: ${k} throws`, r[k] === "threw: SecurityError", r[k]);
    }
    c.eq(`isolation/${who}: frameElement is null`, r.frameElement, "READ null");
    c.eq(`isolation/${who}: document.cookie is empty`, r["document.cookie"], "");
    c.eq(`isolation/${who}: the real cookie getter sees no app cookie`, [r["unfrozen cookie"], r["blank iframe cookie"]], ["READ []", "READ []"]);
    c.eq(`isolation/${who}: no opener`, r.opener, "null");
    c.eq(`isolation/${who}: no referrer (it would carry the public_id or slug)`, r.referrer, "");
    if (who === "operator") {
      const names = (await page.context().cookies(APP)).map((k) => k.name).sort();
      c.eq("isolation/operator: (control) this browser does hold the operator session", names, ["awh_csrf", "awh_session"]);
    }
    await close();
  }

  // ── leaving the frame, one page per attempt ───────────────────────────────
  for (const n of Object.keys(LEAVING)) {
    const { page, marks, popups, close } = await openAs("anonymous", `/d/${ids.attack}`, { ordinary: true });
    await marks.wait("ran");
    const frame = await docFrame(page);
    await frame.locator(`[id="go-${n}"]`).click();
    await marks.wait("leaving");
    await sleep(1200);
    const hits = canary.kinds(`x-${n}.${EVIL}`);
    const why = marks.errors.find((e) => /frame-src|form-action|sandbox|navigate|Refresh/i.test(e)) ?? "no console message";
    c.ok(
      `navigation: ${n} goes nowhere [${why.replace(/https:\/\/[a-z2-7]{26}/g, "https://<label>").slice(0, 150)}]`,
      hits.length === 0 && page.url() === `${APP}/d/${ids.attack}` && popups.length === 0,
      { hits, url: page.url(), popups: popups.length },
    );
    await close();
  }

  // ── covering the strip ────────────────────────────────────────────────────
  {
    const { page, marks, dialogs, close } = await openAs("anonymous", `/d/${ids.attack}`);
    await marks.wait("ran");
    const strip = page.locator(".scbar");
    const before = await strip.screenshot();
    const rect = await strip.boundingBox();
    const frame = await docFrame(page);
    await frame.locator("#cover").click();
    const out = await marks.wait("cover");
    await sleep(500);
    c.ok("strip: pixel-identical while the document paints over everything it can", before.equals(await strip.screenshot()));
    c.eq("strip: has not moved", await strip.boundingBox(), rect);
    c.ok("strip: on top at its own centre", await page.evaluate(({ x, y, width, height }) => document.elementFromPoint(x + width / 2, y + height / 2).closest(".scbar") !== null, rect));
    c.ok("strip: fullscreen refused", String(out.fullscreen).startsWith("refused"), out.fullscreen);
    c.ok("strip: pointer lock refused", String(out.pointerLock).startsWith("refused") || out.pointerLock === "no lock", out.pointerLock);
    c.eq("strip: alert/confirm/print open nothing", dialogs.length, 0);
    c.note("strip: what the document's attempts returned", out);
    await shot(page, "strip-under-attack");
    await close();
  }

  // ── cookies tossed at the parent domain ───────────────────────────────────
  // Accepted nuisance (design §11.1), but its two promises are checkable here
  // and only with production-shaped hostnames: the app never receives them, and
  // the next framed response clears them.
  {
    const { page, marks, close } = await openAs("anonymous", `/d/${ids.attack}`);
    await marks.wait("ran");
    const frame = await docFrame(page);
    const set = await frame.evaluate((domain) => {
      const f = document.body.appendChild(document.createElement("iframe"));
      const d = Object.getOwnPropertyDescriptor(f.contentWindow.Document.prototype, "cookie");
      d.set.call(document, `tossed=1; Domain=${domain}; Path=/; Secure; SameSite=None`);
      return d.get.call(document);
    }, CONTENT_HOST);
    c.note("cookies: a document can set a parent-domain cookie (accepted, §11.1)", set);
    const sent = [];
    page.context().on("request", async (req) => {
      const h = await req.allHeaders().catch(() => ({}));
      if ((h.cookie ?? "").includes("tossed")) sent.push(new URL(req.url()).host);
    });
    await page.goto(`${APP}/d/${ids.staticHtml}`);
    await docFrame(page);
    c.ok("cookies: the app origin never receives a tossed cookie", !sent.includes(new URL(APP).host), sent);
    await page.goto(`${APP}/d/${ids.staticMd}`);
    await docFrame(page);
    c.eq("cookies: a framed response clears them", (await page.context().cookies()).filter((k) => k.name === "tossed").length, 0);
    await close();
  }
}
