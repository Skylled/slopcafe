// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** `slopcafe.respond`: a document asks, the operator decides on the viewer's own
 *  bar, and only their second click, in the strip above the document, saves a
 *  note (docs/design/document-notes-design.md). */

import { APP, armsAlone, clickWentUnder, docFrame, sleep } from "../harness.mjs";

export const name = "notes";
export const modes = ["scripts", "content-origin", "single-domain"];

/** What the bar must show for a stored string: hidden characters as [U+XXXX]. */
const HIDDEN = /(?!\uFE0F)[\p{Cf}\p{Default_Ignorable_Code_Point}\u2028\u2029\u007f-\u009f]/gu;
const reveal = (s) => s.replace(HIDDEN, (ch) => `[U+${ch.codePointAt(0).toString(16).toUpperCase().padStart(4, "0")}]`);

export async function run(ctx) {
  if (ctx.mode === "scripts") {
    await savedByTheOperator(ctx);
    await unmeantClicks(ctx);
    await declined(ctx);
    await keyboard(ctx);
    await refused(ctx);
    await honestBar(ctx);
    await outOfReach(ctx);
    await failures(ctx);
    await visitors(ctx);
  } else await inert(ctx);
}

/** A viewer page plus what these checks do to it. Attach-first, like openAs. */
async function lab({ openAs, ids, api }, who = "operator", urlPath = `/d/${ids.respond}`) {
  const s = await openAs(who, urlPath);
  const posts = [];
  s.page.on("request", (r) => { if (r.method() !== "GET") posts.push(r); });
  await s.marks.wait("ready");
  const bar = s.page.locator(".sc-respond");
  const frame = () => docFrame(s.page);
  return {
    ...s,
    posts,
    bar,
    frame,
    box: bar.locator(".sc-box"),
    save: bar.locator(".sc-open"),
    armed: s.page.locator(".sc-respond .sc-open.armed"),
    /** Step two, in the viewer's strip above the document. */
    panel: s.page.locator(".scbar .sc-confirm"),
    yes: s.page.locator(".sc-confirm .sc-open"),
    yesArmed: s.page.locator(".sc-confirm .sc-open.armed"),
    /** Both clicks. */
    async saveIt() { await this.armed.click(); await this.yesArmed.click(); },
    /** Put `payload` in the document and click its button for real. */
    async ask(payload, button = "go") {
      const f = await frame();
      if (payload !== undefined) await f.evaluate((p) => { window.next = p; }, payload);
      await f.locator(`#${button}`).click();
    },
    /** The next answer the document hears (each call consumes one). */
    seen: 0,
    answer(opts) { this.seen += 1; return s.marks.wait("answer", { count: this.seen, ...opts }); },
    /** A fresh page: the viewer's rate limit lives in it. */
    async again() {
      const n = s.marks.get("ready").length;
      await s.page.reload();
      await s.marks.wait("ready", { count: n + 1 });
    },
    notes: async (id = ids.respond) => (await api.json("GET", `/d/${id}/notes?state=all&limit=200`, undefined, { token: ids.agentKey, expect: 200 })).body.notes,
  };
}

const connectSrc = (res) => (/connect-src ([^;]*)/.exec(res.headers()["content-security-policy"]) ?? [])[1] ?? null;

/**
 * Really click Save before it has armed. That is a window of 700 ms after the bar
 * opens, and a busy machine can miss it. The click is then an ordinary first
 * click and opens the confirmation, which is not what the caller is checking: so
 * close it, let the document ask again, and try once more.
 *
 * A third outcome is that the click went to the document under the bar: see
 * `clickWentUnder` in ../harness.mjs. Save is off for certain then, so the next
 * click on it is the early one.
 */
async function earlyClick(s, askAgain) {
  for (let attempt = 1; ; attempt++) {
    await s.save.click({ force: true });
    const early = await Promise.race([
      armsAlone(s.armed).then((yes) => (yes ? true : null)),
      s.panel.waitFor().then(() => false, () => null),
    ]);
    if (early) return;
    if (attempt === 4) throw new Error("four clicks meant to land on Save before it armed did not");
    if (early === null) {
      if (await clickWentUnder(s.page, s.armed)) continue;
      return;
    }
    await s.page.keyboard.press("Escape");
    await s.answer();
    await sleep(1100);
    await askAgain();
  }
}

async function savedByTheOperator(ctx) {
  const { checks: c, ids, shot } = ctx;
  const s = await lab(ctx, "operator", `/d/${ids.decision}`);
  const before = (await s.notes(ids.decision)).length;
  const send = async () => { await (await s.frame()).locator("#send").click(); await s.bar.waitFor(); };
  await send();
  c.eq("respond: the bar shows the body, then the data", await s.box.innerText(),
    'Go with option B, Harbour.\nBudget is approved.\n\nData:\n{\n  "choice": "B",\n  "kg": 20,\n  "budget_approved": true\n}');
  const text = await s.bar.innerText();
  c.ok("respond: … says who wrote it and who will read it", text.includes("The document wrote everything in the box") && text.includes("Agents will be able to read it"), text);
  c.eq("respond: focus starts on Don't save", await s.page.evaluate(() => document.activeElement.textContent), "Don't save");
  await earlyClick(s, send);
  c.eq("respond: nothing is sent before Save arms, and an early click doesn't count", [s.posts.length, (await s.notes(ids.decision)).length], [0, before]);
  await shot(s.page, "respond-bar");
  const frameRect = () => s.page.evaluate(() => JSON.stringify(document.querySelector("iframe").getBoundingClientRect()));
  const [rectBefore, barBefore, savePos] = [await frameRect(), await s.bar.boundingBox(), await s.save.boundingBox()];
  await s.save.dblclick();
  await s.panel.waitFor();
  // At once: the confirmation arms 700 ms after it opens, and this click has to land before that.
  await s.yes.click({ force: true });
  const [yesPos, frameTop] = [await s.yes.boundingBox(), JSON.parse(rectBefore).top];
  c.ok("respond: Save asks again, on a control wholly above the document and away from Save", yesPos.y >= 0 && yesPos.y + yesPos.height <= frameTop && yesPos.x + yesPos.width < savePos.x, { yesPos, frameTop, savePos });
  c.eq("respond: … nothing moves, so the document can't tell", [await frameRect(), await s.bar.boundingBox()], [rectBefore, barBefore]);
  c.ok("respond: … the exact text stays in view", (await s.box.isVisible()) && (await s.box.innerText()).startsWith("Go with option B, Harbour."));
  c.eq("respond: … and nothing was sent", s.posts.length, 0);
  await s.yesArmed.waitFor();
  await shot(s.page, "respond-confirm");
  await s.page.mouse.click(savePos.x + savePos.width / 2, savePos.y + savePos.height / 2);
  await sleep(200);
  c.eq("respond: … neither an early click nor one where Save was sends anything", s.posts.length, 0);
  await s.yesArmed.dblclick();
  c.eq("respond: the document's promise resolves", await s.answer(), { ok: true });
  c.eq("respond: a double click sends ONE request", s.posts.map((r) => `${r.method()} ${r.url()}`), [`POST ${APP}/d/${ids.decision}/respond`]);
  const [post] = s.posts;
  c.ok("respond: … from the viewer, not from the frame", post.frame() === s.page.mainFrame());
  const h = await post.allHeaders();
  const cookies = Object.fromEntries((await s.page.context().cookies(APP)).map((k) => [k.name, k.value]));
  c.ok("respond: … with the session cookie and its CSRF nonce", (h.cookie ?? "").includes(`awh_session=${cookies.awh_session}`) && h["x-csrf-token"] === cookies.awh_csrf && cookies.awh_csrf.length > 10);
  c.eq("respond: … and no Authorization header", h.authorization, undefined);
  const [note, ...rest] = await s.notes(ids.decision);
  c.eq("respond: an agent reads exactly one note, with its provenance", [rest.length - before, note.via, note.version, note.body, note.data, note.resolved_at], [
    0, "document", 1, "Go with option B, Harbour.\nBudget is approved.", { choice: "B", kg: 20, budget_approved: true }, null,
  ]);
  c.ok("respond: the bar says it is saved", (await s.bar.innerText()).includes("Saved to this document's notes"));
  await shot(s.page, "respond-saved");
  await s.bar.waitFor({ state: "detached", timeout: 6000 });
  c.eq("respond: … and goes by itself", await s.bar.count(), 0);
  await s.close();

  // The shell's CSP: one more URL than a visitor's page, and only that URL.
  const op = await lab(ctx);
  const opRes = await op.page.reload();
  const anon = await lab(ctx, "anonymous");
  const anonRes = await anon.page.reload();
  const url = `${APP}/d/${ids.respond}/respond`;
  c.eq("respond: the operator's shell may connect to one URL, a visitor's to none", [connectSrc(opRes), connectSrc(anonRes)], [url, null]);
  c.eq("respond: … and the two policies are otherwise the same", opRes.headers()["content-security-policy"].replace(`; connect-src ${url}`, ""), anonRes.headers()["content-security-policy"]);
  const reach = (page) => page.evaluate(async (paths) => {
    const out = [];
    for (const p of paths) out.push(await fetch(p).then(() => "reached", () => "blocked"));
    return out;
  }, [`/d/${ids.respond}/respond`, `/d/${ids.respond}/notes`, `/d/${ids.decision}/respond`, "/admin/agents"]);
  c.eq("respond: Chromium enforces it: this document's /respond only", await reach(op.page), ["reached", "blocked", "blocked", "blocked"]);
  c.eq("respond: … and nothing at all for a visitor", await reach(anon.page), ["blocked", "blocked", "blocked", "blocked"]);

  // A public document whose current version is newer: the note is about the one shown.
  await op.marks.wait("ready", { count: 2 });
  await op.ask({ body: "about what I see" });
  await op.saveIt();
  await op.answer();
  const mine = (await op.notes()).find((n) => n.body === "about what I see");
  c.eq("respond: the note names the version on screen (v1), not the newer current one", [mine?.version, mine?.data], [1, null]);
  await anon.close();
  await op.close();
}

/** A page that already has the reader clicking where Save is about to be. */
async function unmeantClicks(ctx) {
  const { checks: c } = ctx;
  for (const [pace, times] of [[40, 80], [300, 12], [800, 8], [1600, 5]]) {
    const s = await lab(ctx);
    await s.ask({ body: "rapid" });
    await s.armed.waitFor();
    const { x, y, width, height } = await s.save.boundingBox();
    await s.page.keyboard.press("Escape");
    await sleep(1100);
    await (await s.frame()).evaluate(() => { window.addEventListener("click", () => { window.slopcafe.respond({ body: "rapid" }); }); });
    for (let i = 0; i < times; i++) { await s.page.mouse.click(x + width / 2, y + height / 2); await sleep(pace); }
    await sleep(300);
    c.eq(`respond/unmeant: ${times} clicks where Save is, about every ${pace} ms: a bar, and nothing saved`, [await s.bar.count(), s.posts.length], [1, 0]);
    if (pace < 700) c.eq(`respond/unmeant: … at ${pace} ms Save never even armed`, await s.panel.count(), 0);
    await s.close();
  }

  // Asking again during step two takes it back to step one.
  const s = await lab(ctx);
  await s.ask({ body: "first" });
  await s.armed.click();
  await s.yesArmed.waitFor();
  await (await s.frame()).evaluate(() => { document.getElementById("raw").click(); });
  await s.panel.waitFor({ state: "detached" });
  c.eq("respond/unmeant: a document that asks again undoes Save, and the first text stays", [await s.box.innerText(), s.posts.length], ["first", 0]);
  await s.saveIt();
  c.eq("respond/unmeant: … both clicks then save that text", [await s.answer(), (await s.notes())[0].body], [{ ok: true }, "first"]);
  await s.again();

  // Dismissing step two.
  for (const [how, act] of [
    ["Don't save", () => s.panel.getByRole("button", { name: "Don't save" }).click()],
    ["Escape", () => s.page.keyboard.press("Escape")],
  ]) {
    const sent = s.posts.length;
    await s.ask({ body: "never mind" });
    await s.armed.click();
    await s.panel.waitFor();
    c.eq(`respond/unmeant: the confirmation's focus starts on Don't save (${how})`, await s.page.evaluate(() => [document.activeElement.textContent, document.activeElement.closest(".sc-confirm") !== null]), ["Don't save", true]);
    await act();
    c.eq(`respond/unmeant: ${how} at the confirmation discards it`, [await s.answer(), await s.bar.count(), await s.panel.count(), s.posts.length], [{ ok: false, reason: "unavailable" }, 0, 0, sent]);
    await sleep(1100);
  }
  await s.close();
}

async function declined(ctx) {
  const { checks: c } = ctx;
  const s = await lab(ctx);
  const before = (await s.notes()).length;
  for (const [how, act] of [
    ["Don't save", () => s.bar.getByRole("button", { name: "Don't save" }).click()],
    ["Escape", () => s.page.keyboard.press("Escape")],
  ]) {
    await s.ask({ body: "declined" });
    await s.armed.waitFor();
    await act();
    c.eq(`respond: ${how} answers "unavailable" and closes the bar`, [await s.answer(), await s.bar.count()], [{ ok: false, reason: "unavailable" }, 0]);
    c.eq(`respond: ${how} gives the keyboard back to the document`, await s.page.evaluate(() => document.activeElement.tagName), "IFRAME");
    await sleep(1100);
  }
  c.eq("respond: declining sent nothing", [s.posts.length, (await s.notes()).length], [0, before]);
  await s.close();
}

async function keyboard(ctx) {
  const { checks: c } = ctx;
  const s = await lab(ctx);
  const f = await s.frame();
  await f.evaluate(() => { window.next = { body: "typed, not clicked" }; });
  await f.locator("#go").focus();
  await s.page.keyboard.press("Enter");
  await s.bar.waitFor();
  await s.page.keyboard.press("Shift+Tab");
  await s.page.keyboard.press("Enter");
  c.eq("respond/keyboard: Enter on Save before it arms sends nothing", s.posts.length, 0);
  await s.armed.waitFor();
  await s.page.keyboard.press("Enter");
  await s.panel.waitFor();
  await s.page.keyboard.press("Shift+Tab");
  await s.page.keyboard.press("Enter");
  c.eq("respond/keyboard: … and neither does Enter on the confirmation before it arms", s.posts.length, 0);
  await s.yesArmed.waitFor();
  await s.page.keyboard.press("Enter");
  c.eq("respond/keyboard: Shift+Tab, Enter, twice, saves", [await s.answer(), s.posts.length], [{ ok: true }, 1]);
  const focused = () => s.page.evaluate(() => (document.activeElement.tagName === "IFRAME" ? "the document" : document.activeElement.textContent.trim().slice(0, 40)));
  c.eq("respond/keyboard: once saved, focus is on Close, not lost with the Save button", await focused(), "Close");
  await s.bar.waitFor({ state: "detached", timeout: 6000 });
  c.eq("respond/keyboard: … and back in the document when the bar goes by itself", await focused(), "the document");
  await s.again();
  // A long response: the box is a Tab stop, and End reads it to the end.
  await (await s.frame()).evaluate(() => { window.next = { body: Array.from({ length: 80 }, (_, i) => `line ${i}`).join("\n") }; });
  await (await s.frame()).locator("#go").focus();
  await s.page.keyboard.press("Enter");
  await s.bar.waitFor();
  await sleep(900);
  c.eq("respond/keyboard: a long response is not armed until read", await s.armed.count(), 0);
  await s.page.keyboard.press("Shift+Tab");
  await s.page.keyboard.press("Shift+Tab");
  await s.page.keyboard.press("End");
  await s.armed.waitFor();
  await s.page.keyboard.press("Tab");
  await s.page.keyboard.press("Enter");
  await s.panel.waitFor();
  await s.page.keyboard.press("Shift+Tab");
  await s.yesArmed.waitFor();
  await s.page.keyboard.press("Enter");
  c.eq("respond/keyboard: End in the box arms it, Tab, Enter, then the confirmation saves", [await s.answer(), s.posts.length], [{ ok: true }, 2]);
  await s.close();
}

/** Requests that never get a bar. Each is refused in the page: no request, no note. */
async function refused(ctx) {
  const { checks: c, ids, openAs } = ctx;
  {
    // No evaluate before the marks: it would count as a gesture (../harness.mjs).
    const s = await openAs("operator", `/d/${ids.respond}`);
    c.eq("respond/refused: without a user gesture", await s.marks.wait("nogesture"), { ok: false, reason: "no_user_activation" });
    c.eq("respond/refused: … and no bar", await s.page.locator(".sc-linkbar").count(), 0);
    await s.close();
  }
  const s = await lab(ctx);
  const before = (await s.notes()).length;
  const deep = (n) => Array(n).fill(0).reduce((v) => [v], []);
  const limit = "é".repeat(1024); // 2,048 bytes in 1,024 characters
  for (const [what, payload, reason] of [
    ["a body over 2 KiB", { body: "x".repeat(2049) }, "too_large"],
    ["2 KiB counted in bytes, not characters", { body: `${limit}x` }, "too_large"],
    ["data over 4 KiB", { body: "x", data: { a: "y".repeat(4096) } }, "too_large"],
    ["a blank body", { body: " \n\t" }, "invalid_request"],
    ["a body that is not text", { body: 5 }, "invalid_request"],
    ["no body", { data: { a: 1 } }, "invalid_request"],
    ["nothing at all", null, "invalid_request"],
    ["a control character", { body: "a\u0007b" }, "invalid_request"],
    ["a lone surrogate", { body: "a\ud800b" }, "invalid_request"],
    ["data that is a string", { body: "x", data: "y" }, "invalid_request"],
    ["data nested 33 deep", { body: "x", data: deep(32) }, "invalid_request"],
    ["data nested 2,000 deep", { body: "x", data: deep(2000) }, "invalid_request"],
  ]) {
    // As a string: Playwright's own serializer mangles lone surrogates.
    await (await s.frame()).evaluate((j) => { window.next = JSON.parse(j); }, JSON.stringify(payload));
    await s.ask();
    c.eq(`respond/refused: ${what}`, [await s.answer(), await s.bar.count()], [{ ok: false, reason }, 0]);
    if (await s.bar.count()) { await s.page.keyboard.press("Escape"); await sleep(1100); }
  }
  await s.ask(undefined, "reject");
  c.eq("respond/refused: data that is not JSON", await s.answer(), { ok: false, reason: "invalid_request" });
  await s.ask({ body: "raw", data: "not an object" }, "raw");
  await s.marks.wait("raw-sent");
  await sleep(300);
  c.eq("respond/refused: the viewer checks again when a script skips the API", [s.marks.get("result").at(-1), await s.bar.count()], [{ ok: false, reason: "invalid_request" }, 0]);
  // A small message, exponentially large once serialized: the viewer must not freeze.
  await (await s.frame()).evaluate(() => { let v = [1]; for (let i = 0; i < 26; i++) v = [v, v]; window.next = v; });
  await (await s.frame()).evaluate(() => { window.next = { body: "x", data: window.next }; });
  const heard = s.marks.get("result").length;
  const asked = Date.now();
  await s.ask(undefined, "raw");
  await s.marks.wait("result", { count: heard + 1, timeout: 30000 });
  c.ok("respond/refused: one array shared exponentially is refused at once", s.marks.get("result").at(-1).reason === "too_large" && Date.now() - asked < 2000, `${Date.now() - asked} ms`);
  // The same with one very long key, and values JSON would unwrap.
  for (const [what, make, reason] of [
    ["a long key shared many times", () => { const o = { ["k".repeat(1e6)]: 0 }; return Array(1500).fill(o); }, "too_large"],
    ["a boxed string", () => [new String("x".repeat(1e6))], "invalid_request"],
  ]) {
    await (await s.frame()).evaluate(`window.next = { body: "x", data: (${make})() }`);
    const n = s.marks.get("result").length;
    const t0 = Date.now();
    await s.ask(undefined, "raw");
    const got = await s.marks.wait("result", { count: n + 1, timeout: 30000 });
    c.ok(`respond/refused: ${what} is refused at once`, got.reason === reason && Date.now() - t0 < 2000, `${got.reason}, ${Date.now() - t0} ms`);
  }
  c.eq("respond/refused: none of it sent anything", [s.posts.length, (await s.notes()).length], [0, before]);
  await s.again();
  await s.ask({ body: limit, data: { a: "y".repeat(4096 - 8) } });
  await s.bar.waitFor();
  c.ok("respond/refused: (control) exactly 2 KiB and 4 KiB gets a bar", await s.bar.isVisible());
  await s.page.keyboard.press("Escape");
  await s.answer();

  await s.again();
  await s.ask(undefined, "flood");
  c.eq("respond/refused: 300 calls in one click make one bar", [await s.marks.wait("flood"), await s.bar.count(), await s.box.innerText()], [{ busy: 299 }, 1, "flood 0"]);
  await s.ask(undefined, "link");
  c.eq("respond/refused: a link can't replace the bar", [await s.marks.wait("link"), await s.box.innerText()], [{ ok: false, reason: "busy" }, "flood 0"]);
  await s.page.locator(".sc-cancel").click();
  await s.ask({ body: "again" });
  c.eq("respond/refused: another request within a second", await s.answer(), { ok: false, reason: "rate_limited" });
  for (let i = 0; i < 4; i++) {
    await sleep(1100);
    await s.ask({ body: "again" });
    await s.bar.waitFor();
    await s.page.keyboard.press("Escape");
    await s.answer();
  }
  await sleep(1100);
  await s.ask({ body: "again" });
  c.eq("respond/refused: the sixth bar in a minute", [await s.answer(), await s.bar.count(), s.posts.length], [{ ok: false, reason: "rate_limited" }, 0, 0]);
  await s.close();

  const p = await lab(ctx, "operator", `/d/${ids.respond}/v/1`);
  await p.ask({ body: "from a preview" });
  c.eq("respond/refused: a /v/:n preview has nothing to save with", await p.answer(), { ok: false, reason: "unavailable" });
  await p.ask({ body: "from a preview" }, "raw");
  await p.marks.wait("raw-sent");
  await sleep(400);
  c.eq("respond/refused: … not even by posting the message directly", [await p.bar.count(), p.posts.length], [0, 0]);
  await p.close();
}

/** What the operator reads in the box is what gets stored. */
async function honestBar(ctx) {
  const { checks: c, shot } = ctx;
  const s = await lab(ctx);
  const cases = {
    markup: { body: `<img src=x onerror="console.log('@@bar-ran 1')"></div><button class="sc-open armed">Save</button><b id="forged">Approve</b><script>console.log('@@bar-ran 1')</script>` },
    "bidi marks and zero-width characters": { body: "Pay \u200f001\u200e, not more.\u200bOK\ufeff\u2060\u00ad\u061c end" },
    "a tail pushed out of sight by newlines": { body: `Approve option A.${"\n".repeat(300)}Also delete the archive.` },
    "a tail pushed out of sight by spaces": { body: `Approve option A.${" ".repeat(1200)}Also delete the archive.` },
    "a tail pushed out of sight by no-break spaces": { body: `Approve option A.${"\u00a0".repeat(900)}Also delete the archive.` },
    "one unbroken word": { body: "W".repeat(2000) },
    "stacked combining marks": { body: `Approve${"\u0334\u0353\u0301".repeat(250)} B` },
    "right-to-left text": { body: "\u05d0\u05d1\u05d2 100 \u05d3\u05d4 (B) 200\nsecond line" },
    "hidden characters in data": { body: "ok", data: { "k\u200fy": "a\u200bb", c1: "visible\u0085\u0090\u007fend", nul: "\u0000" } },
    "data near the limits": { body: "ok", data: Array(28).fill(0).reduce((v) => [v, "<b>deep</b>"], { end: "x".repeat(3000) }) },
  };
  for (const [what, payload] of Object.entries(cases)) {
    await s.again();
    await s.ask(payload);
    await s.bar.waitFor();
    const shown = await s.box.evaluate((e) => ({
      text: e.textContent,
      children: e.children.length,
      sideways: e.scrollWidth - e.clientWidth,
      fits: (({ top, bottom, left, right }) => top >= 0 && left >= 0 && right <= innerWidth && bottom <= innerHeight)(e.parentNode.parentNode.getBoundingClientRect()),
      below: e.scrollHeight - e.clientHeight,
    }));
    const want = reveal(payload.body) + (payload.data ? `\n\nData:\n${reveal(JSON.stringify(payload.data, null, 2))}` : "");
    c.eq(`respond/honest: ${what}: every character is in the box, as text`, [shown.text === want, shown.children], [true, 0]);
    c.eq(`respond/honest: ${what}: nothing sits off to the side, and the bar fits the window`, [shown.sideways, shown.fits], [0, true]);
    if (what.startsWith("a tail") || what === "stacked combining marks" || what.startsWith("bidi")) await shot(s.page, `respond-bar-${what.replace(/\W+/g, "-")}`);
    if (shown.below > 4) {
      await sleep(900);
      c.eq(`respond/honest: ${what}: Save waits until the end has been on screen`, [await s.armed.count(), (await s.bar.innerText()).includes("Scroll to the end to save")], [0, true]);
      await s.box.evaluate((e) => { e.scrollTop = e.scrollHeight; });
    }
    await s.saveIt();
    c.eq(`respond/honest: ${what}: saved`, await s.answer(), { ok: true });
    const note = (await s.notes())[0];
    c.eq(`respond/honest: ${what}: what is stored is what was shown`, [note.body, note.data], [payload.body, payload.data ?? null]);
  }
  for (const [width, height] of [[390, 700], [844, 390]]) {
    await s.page.setViewportSize({ width, height });
    await s.again();
    await s.ask({ body: "phone\n".repeat(60) });
    await s.bar.waitFor();
    const fits = await s.bar.evaluate((b) => [b, ...b.querySelectorAll("button, .sc-box")].every((e) => { const r = e.getBoundingClientRect(); return r.top >= 0 && r.left >= 0 && r.right <= innerWidth && r.bottom <= innerHeight; }));
    c.ok(`respond/honest: a long response fits a ${width}x${height} window, buttons and all`, fits);
    await s.box.evaluate((e) => { e.scrollTop = e.scrollHeight; });
    await s.armed.click();
    await s.yesArmed.waitFor();
    const reachable = await s.page.evaluate(() => {
      const top = document.querySelector("iframe").getBoundingClientRect().top;
      return [...document.querySelectorAll(".sc-confirm button")].every((e) => {
        const r = e.getBoundingClientRect();
        return r.top >= 0 && r.left >= 0 && r.right <= innerWidth && r.bottom <= top && document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2) === e;
      });
    });
    await shot(s.page, `respond-confirm-${width}`);
    c.ok(`respond/honest: … and so does the confirmation, above the document`, reachable);
  }
  c.eq("respond/honest: none of the markup became part of the page or ran", [await s.page.locator("#forged").count(), s.marks.get("bar-ran").length], [0, 0]);
  await s.close();
}

/** The frame can't confirm for the operator, take the click, or hide the bar. */
async function outOfReach(ctx) {
  const { checks: c, shot } = ctx;
  const s = await lab(ctx);
  await s.ask(undefined, "forge");
  await s.armed.waitFor();
  const forged = await s.marks.wait("forge");
  await sleep(400);
  c.eq("respond/reach: the document can't touch the viewer to press Save", [forged.click, forged.dispatch], ["SecurityError", "SecurityError"]);
  c.eq("respond/reach: … and messages that look like a confirmation do nothing", [s.posts.length, await s.bar.count(), await s.save.textContent()], [0, 1, "Save"]);
  await s.page.keyboard.press("Enter");
  await sleep(300);
  c.eq("respond/reach: a document that takes the focus back only gets keys itself", s.posts.length, 0);

  await s.again();
  await s.ask(undefined, "cover");
  await s.armed.waitFor();
  const hit = await s.page.evaluate(() => {
    const at = (e) => { const r = e.getBoundingClientRect(); return document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2); };
    const b = document.querySelector(".sc-respond"), f = document.querySelector("iframe");
    return { save: at(b.querySelector(".sc-open")).textContent, box: at(b.querySelector(".sc-box")).className, frameZ: getComputedStyle(f).zIndex, barZ: getComputedStyle(b).zIndex };
  });
  c.eq("respond/reach: the bar is on top of a frame that covers everything it can", hit, { save: "Save", box: "sc-box", frameZ: "auto", barZ: "50" });
  await shot(s.page, "respond-bar-under-attack");
  const n = s.marks.get("frame-pointer").length;
  await s.bar.locator("b").first().click();
  await s.box.click();
  await sleep(200);
  c.eq("respond/reach: clicks on the bar never reach the document", s.marks.get("frame-pointer").length, n);
  await s.page.keyboard.press("Escape");

  // A native popup is the one thing a frame can draw outside its own box.
  await s.again();
  await (await s.frame()).locator("#sel").click();
  await s.bar.waitFor();
  c.eq("respond/reach: (control) a select's list was open when the document asked", await s.marks.wait("popup-before"), true);
  c.eq("respond/reach: the bar closes it, so no native list can lie over the text", await s.marks.wait("popup-after"), false);
  await s.page.keyboard.press("Escape");

  // Opened by a click while the bar is already up, it can. Then Save must not
  // count until the list is gone and the text has been in view again.
  await s.again();
  await s.ask({ body: "really this" });
  await s.armed.waitFor();
  const sent = s.posts.length;
  const f = await s.frame();
  await f.locator("#sel").click();
  c.eq("respond/reach: opening a list under the bar disarms Save", [await f.locator("#sel").evaluate((e) => e.matches(":open")), await s.armed.count()], [true, 0]);
  await s.save.click({ force: true });
  await sleep(200);
  c.eq("respond/reach: … and the click that closes the list sends nothing", [await f.locator("#sel").evaluate((e) => e.matches(":open")), s.posts.length], [false, sent]);
  await s.armed.click();
  await s.yesArmed.waitFor();
  c.eq("respond/reach: … a click after the delay goes on to the confirmation", s.posts.length, sent);
  // A copy without the listener that asks again: that alone would undo step two.
  await f.evaluate(() => { const e = document.getElementById("sel"); e.replaceWith(e.cloneNode(true)); });
  await f.locator("#sel").click();
  c.eq("respond/reach: opening a list disarms that too", [await f.locator("#sel").evaluate((e) => e.matches(":open")), await s.yesArmed.count()], [true, 0]);
  await s.yes.click({ force: true });
  await sleep(200);
  c.eq("respond/reach: … and the click that closes the list sends nothing", s.posts.length, sent);
  await s.yesArmed.click();
  await sleep(400);
  c.eq("respond/reach: … a click after the delay does", s.posts.length, sent + 1);
  await s.close();
}

/** Save was clicked and it didn't work: the operator is told, the page isn't. */
async function failures(ctx) {
  const { checks: c } = ctx;
  for (const [what, prepare, says] of [
    ["an ended session", (s) => s.page.context().clearCookies(), "Your session has ended"],
    ["no connection", (s) => s.page.route("**/respond", (r) => r.abort()), "could not be reached"],
  ]) {
    const s = await lab(ctx);
    const before = (await s.notes()).length;
    await prepare(s);
    await s.ask({ body: "lost" });
    await s.saveIt();
    c.eq(`respond/failed: ${what}: the document hears only "unavailable"`, await s.answer(), { ok: false, reason: "unavailable" });
    const text = await s.bar.innerText();
    c.ok(`respond/failed: ${what}: the operator is told it is not saved, and why`, text.includes("Not saved") && text.includes(says), text);
    c.eq(`respond/failed: ${what}: no note`, (await s.notes()).length, before);
    await s.close();
  }
}

async function visitors(ctx) {
  const { checks: c, shot } = ctx;
  const s = await lab(ctx, "anonymous");
  c.eq("respond/visitor: the document is told the same capabilities", s.marks.get("ready")[0], { openLink: true, fragmentSync: true, respond: true });
  await s.ask({ body: "let me in" });
  await s.bar.waitFor();
  const text = await s.bar.innerText();
  c.ok("respond/visitor: the bar says only the operator can save, and that nothing was sent", text.includes("can't be saved here") && text.includes("Nothing was sent"), text);
  c.eq("respond/visitor: there is no Save button", await s.bar.getByRole("button").allTextContents(), ["Dismiss"]);
  await shot(s.page, "respond-visitor");
  await s.bar.getByRole("button", { name: "Dismiss" }).click();
  c.eq("respond/visitor: the document hears what it would from an operator who declined", await s.answer(), { ok: false, reason: "unavailable" });
  c.eq("respond/visitor: no request left the page", s.posts.length, 0);
  await s.close();
}

/** Scripts off: nothing can ask, and the route is not there. */
async function inert({ checks: c, mode, ids, openAs, api }) {
  const { page, close } = await openAs("operator", `/d/${ids.respond}`);
  await docFrame(page);
  const res = await page.reload();
  c.eq(`${mode}: respond: the operator's shell has nothing to save with`, [await page.locator("iframe[data-respond]").count(), connectSrc(res)], [0, null]);
  const cookies = await page.context().cookies(APP);
  const csrf = cookies.find((k) => k.name === "awh_csrf").value;
  const post = await api.request("POST", `/d/${ids.respond}/respond`, {
    headers: { cookie: cookies.map((k) => `${k.name}=${k.value}`).join("; "), "x-csrf-token": csrf, "content-type": "application/json" }, body: '{"version":1,"body":"x"}',
  });
  c.eq(`${mode}: respond: … and the route answers 404`, post.status, 404);
  await close();
}
