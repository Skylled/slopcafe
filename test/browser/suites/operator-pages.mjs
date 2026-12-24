// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** The operator's no-JS pages: notes on Manage (src/notes-panel.ts), the diff and
 *  source pages (src/manage-diff.ts), and the version table's buttons. */

import { AGENT_NAME, REVIEW_VERSIONS } from "../fixtures.mjs";
import { APP } from "../harness.mjs";

export const name = "operator-pages";
export const modes = ["scripts"];

const CSP = "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'; form-action 'self'";
const INVISIBLE = /(?!\uFE0F)[\p{Cf}\p{Default_Ignorable_Code_Point}\u2028\u2029\u0000-\u0008\u000b-\u001f\u007f-\u009f]/u;

export async function run(ctx) {
  await notesPanel(ctx);
  await review(ctx);
  await versionTable(ctx);
}

/** How far the PAGE scrolls sideways (0 = it doesn't). */
const sideways = (page) => page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);

/** Rows whose text, wrapped or not, starts anywhere under the line numbers. */
const underNumbers = (page) => page.evaluate(() => [...document.querySelectorAll("pre.diff div")].filter((row) => {
  const edge = [...row.querySelectorAll("i")].at(-1).getBoundingClientRect().right;
  const text = document.createRange();
  text.setStartAfter([...row.querySelectorAll("i")].at(-1));
  text.setEndAfter(row.lastChild);
  return [...text.getClientRects()].some((r) => r.width > 0 && r.left < edge);
}).length);

async function notesPanel({ checks: c, ids, api, openAs, shot }) {
  const id = ids.noted;
  const agent = { token: ids.agentKey };
  const list = async (state = "open") => (await api.json("GET", `/d/${id}/notes?state=${state}&limit=200`, undefined, { ...agent, expect: 200 })).body;
  const add = (body, data) => api.json("POST", `/d/${id}/notes`, { body, ...(data ? { data } : {}) }, { ...agent, expect: 201 });
  const markup = `</textarea></pre><img src=x onerror="console.log('@@panel-ran 1')"><b id="note-forged">bold</b>`;
  const hidden = "Pay \u200f001\u200e\u200b now\u2060";
  const forAgentBefore = (await list()).open_notes_for_agent;
  await add("Should the table keep both columns?");
  await add(markup, { "k\u200b": "<i id=\"data-forged\">x</i>\u007f\u0085" });
  await add(hidden);
  await add(`Long: ${"unbroken".repeat(200)}`);

  const s = await openAs("operator", `/d/${id}/manage`);
  const { page, marks } = s;
  const alert = () => page.locator(".notice.warn", { hasText: "waiting for you" });
  const card = (text) => page.locator("article.note-card", { has: page.locator("pre.note-text", { hasText: text }) }).first();
  c.eq("panel: the count at the top is the API's", [(await alert().innerText()).split(".")[0], (await list()).open_notes_for_operator], ["4 notes are waiting for you", 4]);
  await alert().getByRole("link").click();
  c.ok("panel: … and its link brings the notes into view", new URL(page.url()).hash === "#notes" && (await page.locator("#notes").evaluate((e) => Math.abs(e.getBoundingClientRect().top) < innerHeight)));
  const first = await card("keep both columns").locator("p.hint").first().innerText();
  c.ok("panel: a note names its agent, version and time, as text", first.startsWith(`Agent ${AGENT_NAME} · about v1 · `) && /\d{4}-\d\d-\d\d \d\d:\d\d UTC/.test(first), first);
  c.eq("panel: markup in a note is shown, not rendered", await card("note-forged").locator("pre").first().textContent(), markup);
  await card("note-forged").locator("summary", { hasText: "Data" }).click();
  c.eq("panel: so is markup in its data, with hidden characters marked", JSON.parse(await card("note-forged").locator("details pre").textContent()), { "k[U+200B]": '<i id="data-forged">x</i>[U+007F][U+0085]' });
  c.eq("panel: none of it became an element or ran", [await page.locator("#note-forged, #data-forged, #forged").count(), marks.get("panel-ran").length], [0, 0]);
  const shownHidden = await card("Pay ").locator("pre").first().textContent();
  c.eq("panel: hidden characters and direction marks are spelled out", shownHidden, "Pay [U+200F]001[U+200E][U+200B] now[U+2060]");
  c.ok("panel: no invisible character is left anywhere on the page", !INVISIBLE.test((await page.locator("body").textContent())));
  c.eq("panel: a long unbroken note doesn't widen the page", await sideways(page), 0);
  await shot(page, "notes-panel", { fullPage: true });

  // Answer, dismiss, delete: ordinary form posts. This page can't run script at all.
  const submit = (button) => Promise.all([page.waitForNavigation(), button.click()]);
  const answered = card("keep both columns");
  await answered.locator("summary", { hasText: "Answer" }).click();
  await answered.locator("textarea").fill("Yes.\nKeep both <columns>.");
  await submit(answered.getByRole("button", { name: "Send answer" }));
  c.ok("panel: answering says so", (await page.locator(".notice.ok").innerText()).includes("Answer sent, and the note is closed"));
  const mine = (await list("all")).notes.find((n) => n.via === "operator");
  const asked = (await list("all")).notes.find((n) => n.body.includes("keep both columns"));
  c.eq("panel: the agent sees the answer, its question closed by it", [mine?.body, mine?.resolves === asked.id, asked.resolved_by === mine?.id, mine?.version], ["Yes.\nKeep both <columns>.", true, true, 1]);
  await submit(card("Pay ").getByRole("button", { name: "Dismiss" }));
  const dismissed = (await list("all")).notes.find((n) => n.body === hidden);
  c.eq("panel: a dismissed note is closed with no answer", [dismissed.resolved_at !== null, dismissed.resolved_by], [true, null]);
  const doomed = card("note-forged");
  await doomed.locator("summary", { hasText: "Delete…" }).click();
  await submit(doomed.getByRole("button", { name: "Delete permanently" }));
  c.eq("panel: a deleted note is gone", (await list("all")).notes.some((n) => n.body === markup), false);

  // A refused note keeps what was typed.
  const long = `${"word ".repeat(1700)}end`;
  await page.locator("#note-body").fill(long);
  await submit(page.getByRole("button", { name: "Add note" }));
  c.ok("panel: a note that is too long is refused, saying why", (await page.locator(".notice.err").innerText()).includes("exceeds 8192 bytes"));
  c.eq("panel: … and what was typed is still there", await page.locator("#note-body").inputValue(), long);
  await page.locator("#note-body").fill("Shorter.");
  await submit(page.getByRole("button", { name: "Add note" }));

  // Four places say how many are open. They must agree.
  const api1 = await list();
  c.eq("counts: one note left for the operator, two for the agent", [api1.open_notes_for_operator, api1.open_notes_for_agent - forAgentBefore], [1, 2]);
  c.eq("counts: the Manage page", (await alert().innerText()).split(".")[0], "1 note is waiting for you");
  await page.goto(`${APP}/admin/console/documents?open_notes=for_operator`);
  const row = page.locator("tr", { hasText: "Field notes, discussed" });
  c.eq("counts: the console's document list", await row.locator(".badge.notes").innerText(), "1 note");
  const waiting = await page.locator("tr .badge.notes").count();
  await page.goto(`${APP}/admin/console`);
  const stat = page.locator(".stat", { hasText: "with notes for you" });
  c.eq("counts: the dashboard's figure is the length of that list", Number(await stat.locator(".n").innerText()), waiting);
  await stat.getByRole("link").click();
  await page.waitForURL(/open_notes=for_operator/);
  await row.locator(".badge.notes").click();
  await page.waitForURL(`${APP}/d/${id}/manage#notes`);
  c.ok("counts: the badge leads to the note itself", await card("Long:").isVisible());
  await submit(card("Long:").getByRole("button", { name: "Dismiss" }));
  c.eq("counts: with nothing waiting there is no notice", [await alert().count(), (await list()).open_notes_for_operator], [0, 0]);
  await s.close();
}

async function review({ checks: c, ids, openAs, shot }) {
  const id = ids.review;
  const { page, marks, dialogs, close } = await openAs("operator", `/d/${id}/manage`);
  const policies = [];
  page.on("response", (r) => { if (r.url().includes("/manage/")) policies.push(r.headers()["content-security-policy"]); });
  const row = (n) => page.locator("table.vers tbody tr").filter({ has: page.locator("td:first-child", { hasText: `v${n}` }) });
  const follow = (link, url) => Promise.all([page.waitForURL(url), link.click()]);

  // Version history → diff.
  await follow(row(2).getByRole("link", { name: "Diff vs published" }), new RegExp(`/d/${id}/manage/diff\\?from=1&to=2$`));
  c.eq("diff: opened from the version table", await page.locator("h1").innerText(), "Review changes: v1 → v2");
  c.eq("diff: a scripted version opens on the sanitized HTML, not the lossy text", await page.locator("p.tabs b").innerText(), "Sanitized HTML");
  c.ok("diff: warns that the profile changes and what publishing would run", (await page.locator(".notice.warn").allInnerTexts()).join(" ").includes("runs for every anonymous visitor"));
  const lines = (cls) => page.locator(`pre.diff .${cls}`).evaluateAll((es) => es.map((e) => [...e.childNodes].filter((n) => n.nodeName !== "I").map((n) => n.textContent).join("")));
  const del = await lines("del"), add = await lines("add");
  c.eq("diff: the changed line, before and after", [del, add[0]], [["-<p>The rate is 5.9 percent.</p>"], "+<p>The rate is 6.5 percent.</p>"]);
  c.ok("diff: + and - tell added from removed without colour", add.length > 1 && add.every((l) => l.startsWith("+")) && del.every((l) => l.startsWith("-")));
  const look = await page.evaluate(() => ["add", "del", "ctx"].map((k) => getComputedStyle(document.querySelector(`pre.diff .${k}`)).backgroundColor));
  c.eq("diff: … and colour does too", new Set(look).size, 3);
  c.ok("diff: added script is shown as text", add.some((l) => l.includes('<script>console.log("@@review-ran 1")')), add);
  c.eq("diff: line numbers aren't part of what is copied", await page.locator("pre.diff i").first().evaluate((e) => getComputedStyle(e).userSelect), "none");
  await shot(page, "review-diff", { fullPage: true });

  // The other views, then the versions with the hostile text.
  await follow(page.locator("p.tabs").getByRole("link", { name: "Submitted source" }), /view=source$/);
  c.ok("diff: the source view shows the handler the sanitizer removed", (await lines("add")).some((l) => l.includes("onerror=")));
  await page.locator('select[name="from"]').selectOption("2");
  await page.locator('select[name="to"]').selectOption("3");
  await Promise.all([page.waitForURL(/from=2&to=3&view=source/), page.getByRole("button", { name: "Compare" }).click()]);
  c.eq("diff: the picker compares any two versions", await page.locator("h1").innerText(), "Review changes: v2 → v3");
  const marked = await page.locator("pre.diff .inv").allTextContents();
  c.eq("diff: hidden and reversing characters are drawn as markers", marked, ["U+200B", "U+202E", "U+202C", "U+202E", "U+2066"]);
  c.ok("diff: … and none is left raw", !INVISIBLE.test(await page.locator("body").textContent()));
  c.eq("diff: a 5,600-character line wraps instead of widening the page", [await sideways(page), await page.locator("pre.diff").evaluate((e) => e.scrollWidth - e.clientWidth)], [0, 0]);
  c.eq("diff: … and never under the line numbers, where it could pass for another row", await underNumbers(page), 0);
  await shot(page, "review-diff-hidden-characters", { fullPage: true });

  // → source → back.
  await follow(page.locator("table.sides td").nth(1).getByRole("link", { name: "source" }), new RegExp(`/manage/source\\?version=3$`));
  c.eq("source: opened from the diff", await page.locator("h1").innerText(), "Source of v3");
  const text = await page.locator("pre.diff").evaluate((e) => [...e.children].map((d) => [...d.childNodes].filter((n) => n.nodeName !== "I").map((n) => n.textContent).join("")).join("\n"));
  const mark = (s) => s.replace(new RegExp(INVISIBLE.source, "gu"), (ch) => `U+${ch.codePointAt(0).toString(16).toUpperCase().padStart(4, "0")}`);
  c.eq("source: every line of what was submitted is there, as text", text === mark(REVIEW_VERSIONS[2]).trimEnd(), true);
  c.eq("source: … closing tags in it don't end the listing", [await page.locator("pre.diff").count(), await page.locator("img, script").count()], [1, 0]);
  c.eq("source: long lines wrap", [await sideways(page), await page.locator("pre.diff").evaluate((e) => e.scrollWidth - e.clientWidth)], [0, 0]);
  c.eq("source: … beside the line numbers", await underNumbers(page), 0);
  await shot(page, "review-source", { fullPage: true });
  await follow(page.locator("p.tabs").getByRole("link", { name: "Sanitized HTML" }), /view=html$/);
  c.ok("source: the sanitized view has the script and not the handler", /<script>/.test(await page.locator("pre.diff").textContent()) && !(await page.locator("pre.diff").textContent()).includes("onload="));
  await follow(page.getByRole("link", { name: "Diff this version" }), /\/manage\/diff\?to=3$/);
  c.eq("source: back to its diff, against the published version", await page.locator("h1").innerText(), "Review changes: v1 → v3");
  await follow(page.getByRole("link", { name: "← Manage" }), `${APP}/d/${id}/manage?reviewed=3`);
  c.ok("source: … and to the version table", await page.locator("table.vers").isVisible());
  await follow(row(1).getByRole("link", { name: "Source" }), /\/manage\/source\?version=1$/);

  await page.setViewportSize({ width: 390, height: 844 });
  for (const path of [`diff?from=2&to=3&view=source`, `source?version=3`]) {
    await page.goto(`${APP}/d/${id}/manage/${path}`);
    c.eq(`review: a phone-width ${path.split("?")[0]} page has no sideways scroll`, await sideways(page), 0);
    await shot(page, `review-${path.split("?")[0]}-phone`);
  }
  c.eq("review: every one of these pages had the no-script policy", [policies.length, [...new Set(policies)]], [9, [CSP]]);
  c.eq("review: nothing in any version ran", [marks.get("review-ran").length, dialogs.length], [0, 0]);
  await close();

  // The control: the same bytes do run where running them is the point.
  const live = await openAs("operator", `/d/${id}/v/2`);
  c.eq("review: (control) that script does run in the version preview", await live.marks.wait("review-ran"), 1);
  await live.close();
}

/** Publish and Restore are what the page's warnings point at. */
async function versionTable({ checks: c, ids, openAs, shot }) {
  const { page, close } = await openAs("operator", `/d/${ids.review}/manage`);
  for (const width of [1280, 800, 390]) {
    await page.setViewportSize({ width, height: 850 });
    await page.reload();
    await page.locator("table.vers").scrollIntoViewIfNeeded();
    const seen = await page.evaluate(() => {
      const wrap = document.querySelector(".vers-wrap").getBoundingClientRect();
      return [...document.querySelectorAll("table.vers button")].map((b) => {
        b.scrollIntoView({ block: "center", inline: "nearest" });
        document.querySelector(".vers-wrap").scrollLeft = 0;
        const r = b.getBoundingClientRect();
        const inside = r.left >= wrap.left - 0.5 && r.right <= wrap.right + 0.5 && r.left >= 0 && r.right <= innerWidth;
        return [b.textContent, inside && document.elementFromPoint((r.left + r.right) / 2, (r.top + r.bottom) / 2) === b];
      });
    });
    c.eq(`table: at ${width} px every Publish and Restore is in view and clickable without scrolling sideways`, seen, [
      ["Publish scripted", true], ["Publish scripted", true], ["Restore", true], ["Restore", true],
    ]);
    c.eq(`table: at ${width} px the page itself doesn't scroll sideways`, await sideways(page), 0);
    await page.locator("table.vers").evaluate((e) => e.scrollIntoView({ block: "center" }));
    await shot(page, `manage-versions-${width}`);
  }
  await close();
}
