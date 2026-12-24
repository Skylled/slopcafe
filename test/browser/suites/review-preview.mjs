// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Rung 3: a script the operator has neither written nor published runs, but as
 * a preview (src/script-review.ts). One document goes through every state in ONE
 * browser profile, so "can't read the live version's data" is about real data.
 */

import { APP, docFrame, sleep } from "../harness.mjs";

export const name = "review-preview";
export const modes = ["scripts"];

const page = (tag) => `<h1>Tally ${tag}</h1><p>A counter that keeps its place.</p>
<button id="ask" type="button">Send</button> <button id="leave" type="button">Leave</button>
<script>
function log(n, v) { console.log("@@" + n + " " + JSON.stringify(v === undefined ? null : v)); }
var kept;
try { kept = localStorage.getItem("kept"); localStorage.setItem("kept", "${tag}"); } catch (e) { kept = e.name; }
log("ran", { tag: "${tag}", origin: self.origin, kept: kept });
slopcafe.ready().then(function (c) { log("ready", c); });
document.getElementById("ask").addEventListener("click", function () { slopcafe.respond({ body: "from ${tag}" }).then(function (r) { log("answer", r); }); });
document.getElementById("leave").addEventListener("click", function () { slopcafe.openLink("https://target.evil.example/"); });
</script>`;

const ON = { openLink: true, fragmentSync: true, respond: true };
const OFF = { openLink: false, fragmentSync: false, respond: false };

export async function run({ checks: c, ids, api, context, shot }) {
  const { body: made } = await api.json("POST", "/admin/documents", { content: page("operator-v1"), format: "html", title: "Tally", script_profile: "scripted", visibility: "private" }, { expect: 201 });
  const id = made.public_id;
  const agentWrites = async (tag) => {
    const r = await api.request("PUT", `/d/${id}`, {
      headers: { authorization: `Bearer ${ids.agentKey}`, "content-type": "text/html", "if-match": "*" },
      body: page(tag),
    });
    if (r.status !== 200) throw new Error(`agent update: ${r.status} ${r.text}`);
  };

  const s = await context("operator");
  const view = s.page;
  let loads = 0;
  const open = async () => {
    await view.goto(`${APP}/d/${id}`);
    loads++;
    return { ran: await s.marks.wait("ran", { count: loads }), ready: await s.marks.wait("ready", { count: loads }) };
  };
  const strip = view.locator(".scbar");

  const isLive = async (what, tag, kept) => {
    const { ran, ready } = await open();
    c.ok(`${what}: runs live on the document's own origin`, ran.tag === tag && ran.origin.startsWith("https://"), ran);
    c.eq(`${what}: with the document's saved data`, ran.kept, kept);
    c.eq(`${what}: and the viewer bridge`, ready, ON);
    c.eq(`${what}: the strip doesn't call it a preview`, (await strip.textContent()).includes("preview"), false);
  };
  const isPreview = async (what, tag) => {
    const { ran, ready } = await open();
    c.eq(`${what}: runs, on an opaque origin that can't read the saved data`, ran, { tag, origin: "null", kept: "SecurityError" });
    c.eq(`${what}: the bridge offers nothing`, ready, OFF);
    c.ok(`${what}: the strip says it is a preview`, (await strip.textContent()).includes("preview"), await strip.textContent());
    c.eq(`${what}: no "Reset saved data"`, await view.locator("[data-reset]").count(), 0);
    const frame = await docFrame(view);
    await frame.locator("#ask").click();
    c.eq(`${what}: respond() is unavailable`, (await s.marks.wait("answer", { count: s.marks.get("answer").length + 1 })).ok, false);
    await frame.locator("#leave").click();
    await sleep(500);
    c.eq(`${what}: neither raises a viewer bar`, await view.locator(".sc-linkbar").count(), 0);
  };

  await isLive("operator-written", "operator-v1", null);
  {
    // Drawn over the page, a Picture-in-Picture window needs no focus and covers the strip.
    const seen = await (await docFrame(view)).evaluate(() => ({
      pip: document.pictureInPictureEnabled,
      fullscreen: document.fullscreenEnabled,
      policy: ["picture-in-picture", "fullscreen", "autoplay"].filter((f) => document.featurePolicy.allowsFeature(f)),
    }));
    c.eq("live frame: no Picture-in-Picture, fullscreen or autoplay", seen, { pip: false, fullscreen: false, policy: [] });
    c.eq("live frame: (control) this browser offers Picture-in-Picture to a page not denied it", await view.evaluate(() => document.pictureInPictureEnabled), true);
  }

  await agentWrites("agent-v2");
  await isPreview("agent rewrite, unpublished", "agent-v2");
  await shot(view, "unreviewed-preview");

  // The way out the strip names, clicked as a person would.
  await strip.getByRole("link", { name: "Manage" }).click();
  await view.waitForURL((u) => u.pathname === `/d/${id}/manage`);
  await view.locator("table.vers tr", { hasText: "v2" }).getByRole("button", { name: "Publish scripted" }).click();
  await view.waitForLoadState();
  const row = (await api.json("GET", `/admin/documents/${id}`)).body;
  c.eq("publishing it from Manage leaves the document private", [row.published_ver, row.visibility], [2, "private"]);
  await isLive("agent version, published", "agent-v2", "operator-v1");

  await agentWrites("agent-v3");
  await isPreview("agent rewrite after a publish", "agent-v3");
  await s.close();
}
