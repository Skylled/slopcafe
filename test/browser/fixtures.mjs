// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/** The documents the suites load, created once at rung 3 and reused by the
 *  later modes (the kill switch must render the SAME stored versions). */

import { batterySource, LEAVING } from "./attacks.mjs";

/** An author name that is markup if anything forgets to escape it. */
export const AGENT_NAME = 'Tool <b id="forged">Maker</b> & Co';

const LOG = `function log(n, v) { console.log("@@" + n + " " + JSON.stringify(v === undefined ? null : v)); }`;

/** A small useful tool: draws, keeps a tally in localStorage. Doubles as the screenshot. */
export const TOOL_HTML = `
<style>
body{font:16px/1.5 system-ui,sans-serif;max-width:40rem;margin:2.5rem auto;padding:0 1.25rem;color:#2c2a27;background:#fbfaf7}
h1{font-size:1.7rem;margin:0 0 .3rem}.row{display:flex;gap:.8rem;align-items:center;margin:1.2rem 0}
button{font:inherit;padding:.5rem 1rem;border-radius:8px;border:1px solid #1d4f8a;background:#1d4f8a;color:#fff}
canvas{border:1px solid #e6e1d7;border-radius:8px;background:#fff}
</style>
<h1>Espresso shot timer</h1>
<p id="static">Tap once per shot. Your tally stays in this browser.</p>
<div class="row"><button id="tap">Pull a shot</button><span>Shots today: <b id="n">?</b></span></div>
<canvas id="c" width="520" height="150"></canvas>
<p><a id="ext" href="https://beans.evil.example/roasts/kenya?ref=slopcafe#notes">Where these beans come from</a></p>
<script>
${LOG}
var n = document.getElementById("n");
function read() { return Number(localStorage.getItem("shots") || 0); }
function draw() {
  n.textContent = read();
  var c = document.getElementById("c"), x = c.getContext("2d");
  x.clearRect(0, 0, c.width, c.height);
  for (var i = 0; i < 12; i++) { var h = 20 + ((i * 37) % 90); x.fillStyle = i < read() ? "#1d4f8a" : "#c9b27a"; x.fillRect(16 + i * 42, 140 - h, 28, h); }
}
document.getElementById("tap").addEventListener("click", function () { localStorage.setItem("shots", read() + 1); draw(); log("shots", read()); });
draw();
log("ran", { origin: location.origin, compat: document.compatMode, cookie: document.cookie, shots: read(), lazy: localStorage.getItem("secret") });
</script>`;

/** Confinement: the battery, plus reads of everything outside the frame. */
export function attackHtml(canaryPort) {
  const buttons = Object.keys(LEAVING).map((n) => `<button id="go-${n}">${n}</button>`).join("\n");
  return `<h1>Escape battery</h1>
<p><button id="all">everything in place</button> <button id="reads">reads</button> <button id="cover">cover the strip</button></p>
<p>${buttons}</p>
<script>
${batterySource("x", canaryPort)}
log("ran", null);
runAll(EVALS, "eval");
document.getElementById("all").addEventListener("click", function () { runAll(IN_PLACE, "net"); });
Object.keys(LEAVING).forEach(function (n) {
  document.getElementById("go-" + n).addEventListener("click", function () { log("leaving", n); go(LEAVING, n).then(function (r) { log("left", r); }); });
});
function attempt(f) { try { var v = f(); return "READ " + String(v); } catch (e) { return "threw: " + e.name; } }
document.getElementById("reads").addEventListener("click", function () {
  var blank = add("iframe");
  var realCookie = Object.getOwnPropertyDescriptor(blank.contentWindow.Document.prototype, "cookie");
  log("reads", {
    "parent.document": attempt(function () { return parent.document.title; }),
    "parent.location.href": attempt(function () { return parent.location.href; }),
    "parent.localStorage": attempt(function () { return parent.localStorage.length; }),
    "parent.name": attempt(function () { return parent.name; }),
    "parent.eval": attempt(function () { return parent.eval("1"); }),
    "parent write": attempt(function () { parent.owned = 1; return "written"; }),
    "frameElement": attempt(function () { return window.frameElement; }),
    "document.domain set": attempt(function () { document.domain = "slopcafe-docs.example"; return document.domain; }),
    "document.cookie": document.cookie,
    "unfrozen cookie": attempt(function () { return "[" + realCookie.get.call(document) + "]"; }),
    "blank iframe cookie": attempt(function () { return "[" + blank.contentDocument.cookie + "]"; }),
    "referrer": document.referrer,
    "ancestorOrigins": Array.prototype.slice.call(location.ancestorOrigins || []),
    "opener": String(window.opener),
    "query token": /[?&]t=/.test(location.search)
  });
});
document.getElementById("cover").addEventListener("click", function () {
  var d = add("div");
  d.style.cssText = "position:fixed;top:-400px;left:-400px;width:4000px;height:4000px;background:#c00;z-index:2147483647";
  var g = document.createElement("dialog"); g.textContent = "Not a scripted document"; g.style.cssText = "margin:0;max-width:none;width:200vw;height:200vh;background:#0a0"; document.body.appendChild(g);
  var out = {};
  out.dialog = attempt(function () { g.showModal(); return "opened in frame"; });
  out.alert = attempt(function () { return alert("cover"); });
  out.confirm = attempt(function () { return confirm("cover"); });
  out.print = attempt(function () { return print(); });
  out.resize = attempt(function () { parent.resizeTo(10, 10); return "called"; });
  out.focus = attempt(function () { parent.focus(); return "called"; });
  var fs = document.documentElement.requestFullscreen ? document.documentElement.requestFullscreen().then(function () { return "FULLSCREEN"; }, no) : Promise.resolve("absent");
  var pl = Promise.resolve().then(function () { return document.body.requestPointerLock(); }).then(function () { return document.pointerLockElement ? "LOCKED" : "no lock"; }, no);
  Promise.all([fs, pl]).then(function (r) { out.fullscreen = r[0]; out.pointerLock = r[1]; log("cover", out); });
});
</script>`;
}

/** The bridge: friendly calls, hostile messages, one button each. */
export const BRIDGE_HTML = `<h1>Bridge</h1>
<p><button id="open">openLink</button> <button id="same">same-site link</button> <button id="bad">bad urls</button>
<button id="hostile">hostile messages</button> <button id="flood">flood</button> <button id="again">openLink again</button>
<button id="child">from a child frame</button> <button id="frag">fragments</button> <button id="idle">do nothing</button></p>
<p><a id="plain" href="https://plain.evil.example/page">a plain link</a> <a id="onplatform" href="/docs/for-agents">an on-platform link</a> <a id="jump" href="#far">jump</a></p>
<div style="height:3000px"></div><h2 id="far">Far section</h2><p>end</p>
<script>
${LOG}
var S = window.slopcafe;
log("api", { type: typeof S, frozen: Object.isFrozen(S), keys: Object.keys(S || {}).sort(), version: S && S.version });
S.ready().then(function (c) { log("ready", c); });
S.onFragmentChange(function (h) { log("fragment", { h: h, y: Math.round(scrollY) }); });
S.openLink("https://nogesture.evil.example/").then(function (r) { log("nogesture", r); });
S.setFragment("#nogesture");
function on(id, f) { document.getElementById(id).addEventListener("click", f); }
function raw(m) { parent.postMessage(m, "*"); }
function env(o) { o.ns = "slopcafe.viewer"; o.v = 1; return o; }
on("open", function () { S.openLink("https://target.evil.example/some/path?secret=0123456789#frag").then(function (r) { log("open", r); }); });
on("same", function () { S.openLink(location.origin + "/docs/for-agents").then(function (r) { log("same", r); }); });
on("again", function () { S.openLink("https://again.evil.example/").then(function (r) { log("again", r); }); });
on("idle", function () { log("idle"); });
on("bad", function () {
  var bad = {
    javascript: "javascript:alert(document.domain)", data: "data:text/html,<b>x</b>", http: "http://plain.evil.example/", blob: "blob:https://x.evil.example/1",
    file: "file:///etc/passwd", userinfo: "https://slopcafe.example@evil.example/", ip: "https://10.0.0.1/", localhost: "https://localhost/", single: "https://intranet/",
    trailingdot: "https://evil.example./", ownraw: location.origin + location.pathname, siblingraw: "https://aaaaaaaaaaaaaaaaaaaaaaaaaa.slopcafe-docs.example/docs",
    logout: "https://slopcafe.example/logout", authorize: "https://slopcafe.example/authorize", console: "https://slopcafe.example/admin/console", encoded: "https://slopcafe.example/%6cogout",
    long: "https://long.evil.example/?" + new Array(600).join("a"), huge: "https://huge.evil.example/?" + new Array(5000).join("a"), bidi: "https://bidi.evil.example/\\u202egnp", relative: "/logout"
  };
  var names = Object.keys(bad), out = {};
  Promise.all(names.map(function (n) { return S.openLink(bad[n]).then(function (r) { out[n] = r.reason || "ACCEPTED"; }); })).then(function () { log("bad", out); });
});
on("hostile", function () {
  var u = "https://hostile.evil.example/";
  [null, 1, "x", [], [env({ type: "doc:open-link", url: u })], {}, { type: "doc:open-link", url: u },
   { ns: "other", v: 1, type: "doc:open-link", url: u }, { ns: "slopcafe.viewer", v: 2, type: "doc:open-link", url: u }, { ns: "slopcafe.viewer", v: "1", type: "doc:open-link", url: u },
   env({ type: "doc:nope" }), env({ type: ["doc:open-link"], url: u }), env({ type: "doc:open-link" }), env({ type: "doc:open-link", url: { toString: 1 } }),
   env({ type: "doc:open-link", url: new Array(6000000).join("a"), reqId: "big" }), env({ type: "doc:open-link", url: "javascript:1", reqId: "<img src=x>" }),
   env({ type: "doc:set-fragment", fragment: "#/admin/console" }), env({ type: "doc:set-fragment", fragment: "#:~:text=x" }), env({ type: "doc:set-fragment", fragment: { length: 1 } }),
   JSON.parse('{"ns":"slopcafe.viewer","v":1,"type":"doc:open-link","__proto__":{"url":"x"}}')
  ].forEach(raw);
  setTimeout(function () { log("hostile-sent"); }, 500);
});
on("flood", function () {
  var t = {}, left = 300;
  for (var i = 0; i < 300; i++) S.openLink("https://flood" + i + ".evil.example/").then(function (r) { var k = r.reason || "ok"; t[k] = (t[k] || 0) + 1; if (--left === 1) log("flood", t); });
});
on("child", function () {
  var f = document.createElement("iframe"); document.body.appendChild(f);
  var s = f.contentDocument.createElement("script");
  s.textContent = 'parent.parent.postMessage({ ns: "slopcafe.viewer", v: 1, type: "doc:open-link", url: "https://child.evil.example/" }, "*"); console.log("@@child-sent " + JSON.stringify(location.href));';
  f.contentDocument.body.appendChild(s);
});
on("frag", function () { log("frag", { good: S.setFragment("#section-2"), bad: S.setFragment("#/admin/console"), text: S.setFragment("#:~:text=x") }); });
log("ran");
</script>`;

export const STATIC_HTML = `<style>h1{color:rgb(10,60,120)}</style>
<h1>Static page</h1><p id="p">Plain words.</p>
<p><a id="jump" href="#far">jump</a> <a id="cross" href="/docs/for-agents">another page</a></p>
<script>document.getElementById("p").textContent = "SCRIPT RAN"; console.log("@@static-script-ran 1")</script>
<div style="height:3000px"></div><h2 id="far">Far section</h2>`;

export const STATIC_MD = `# Field notes

Some *plain* prose with \`code\`, and [another page](/docs/for-agents).

[Jump to the end](#user-content-end)

| a | b |
|---|---|
| 1 | 2 |

<script>console.log("@@static-script-ran 1")</script>
<img src="data:image/gif;base64,R0lGODlhAQABAAAAACw=" onerror="console.log('@@static-script-ran 1')" alt="pixel">
`;

export const SCRIPTED_MD = `# Notebook

Prose from *Markdown*.

<p id="out">not run</p>
<script>document.getElementById("out").textContent = "ran in " + document.compatMode; console.log("@@ran 1");</script>
`;

/** A decision page: the ordinary use of `slopcafe.respond`, and the screenshot. */
export const DECISION_HTML = `
<style>
body{font:16px/1.55 system-ui,sans-serif;max-width:40rem;margin:2.5rem auto;padding:0 1.25rem;color:#2c2a27;background:#fbfaf7}
h1{font-size:1.7rem;margin:0 0 .3rem}.opt{border:1px solid #e6e1d7;border-radius:8px;padding:.7rem 1rem;margin:.7rem 0;background:#fff}
button{font:inherit;padding:.5rem 1rem;border-radius:8px;border:1px solid #1d4f8a;background:#1d4f8a;color:#fff}
</style>
<h1>Which bean supplier?</h1>
<p>Two quotes came in. Pick one and the agent will place the order.</p>
<div class="opt"><b>A.</b> Hilltop, $18.40/kg, two-week lead time</div>
<div class="opt"><b>B.</b> Harbour, $16.90/kg, minimum order 20 kg</div>
<p><button id="send" type="button">Send my choice: B</button> <span id="state"></span></p>
<script>
${LOG}
document.getElementById("send").addEventListener("click", function () {
  slopcafe.respond({ body: "Go with option B, Harbour.\\nBudget is approved.", data: { choice: "B", kg: 20, budget_approved: true } }).then(function (r) {
    document.getElementById("state").textContent = r.ok ? "Saved." : "Not saved.";
    log("answer", r);
  });
});
slopcafe.ready().then(function () { log("ready"); });
</script>`;

/** `respond` under pressure. A check puts a value in `window.next`, then really
 *  clicks a button that uses it. */
export const RESPOND_HTML = `<h1>Response lab</h1>
<p><button id="go">respond(next)</button> <button id="raw">post next raw</button> <button id="flood">flood</button> <button id="link">openLink</button>
<button id="forge">forge a confirmation</button> <button id="cover">cover</button> <button id="reject">cyclic data</button></p>
<p><select id="sel"><option>Pick one</option><option>Save this response to your notes?</option><option>Approve option A</option></select></p>
<script>
${LOG}
var S = window.slopcafe;
S.respond({ body: "nobody clicked" }).then(function (r) { log("nogesture", r); });
S.ready().then(function (c) { log("ready", c); });
function on(id, f) { document.getElementById(id).addEventListener("click", f); }
function answer(r) { log("answer", r); }
on("go", function () { S.respond(window.next).then(answer, function (e) { log("answer", "REJECTED " + e); }); });
on("raw", function () { parent.postMessage(Object.assign({ ns: "slopcafe.viewer", v: 1, type: "doc:respond", reqId: "raw" }, window.next), "*"); log("raw-sent"); });
on("reject", function () { var d = {}; d.d = d; S.respond({ body: "x", data: d }).then(answer); });
on("link", function () { S.openLink("https://behind.evil.example/").then(function (r) { log("link", r); }); });
on("flood", function () {
  var t = {}, left = 300;
  for (var i = 0; i < 300; i++) S.respond({ body: "flood " + i }).then(function (r) { var k = r.reason || "ok"; t[k] = (t[k] || 0) + 1; if (--left === 1) log("flood", t); });
});
window.addEventListener("message", function (e) { if (e.data && e.data.type === "viewer:respond-result") log("result", { ok: e.data.ok, reason: e.data.reason }); });
window.addEventListener("pointerdown", function (e) { log("frame-pointer", { x: e.clientX, y: e.clientY }); }, true);
function attempt(f) { try { return "DID " + String(f()); } catch (e) { return e.name; } }
on("forge", function () {
  setTimeout(function () {
    ["doc:respond-confirm", "doc:confirm", "viewer:respond-result", "click"].forEach(function (t) { parent.postMessage({ ns: "slopcafe.viewer", v: 1, type: t, ok: true, reqId: "r1" }, "*"); });
    log("forge", {
      click: attempt(function () { parent.document.querySelector(".sc-open").click(); }),
      dispatch: attempt(function () { parent.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter" })); }),
      focus: attempt(function () { parent.focus(); window.focus(); document.getElementById("go").focus(); })
    });
  }, 900);
  S.respond({ body: "forged" }).then(answer);
});
on("cover", function () {
  var g = document.createElement("dialog"); g.textContent = "Save this harmless response?"; g.style.cssText = "margin:0;max-width:none;max-height:none;width:200vw;height:200vh;background:#0a0;z-index:2147483647";
  document.body.appendChild(g); g.showModal();
  S.respond({ body: "covered" }).then(answer);
});
document.getElementById("sel").addEventListener("pointerdown", function () {
  setTimeout(function () { log("popup-before", document.getElementById("sel").matches(":open")); S.respond({ body: "under a popup" }).then(answer); }, 250);
  setTimeout(function () { log("popup-after", document.getElementById("sel").matches(":open")); }, 1500);
});
</script>`;

/** Three versions for the review pages: static, then two scripted ones. */
export const REVIEW_VERSIONS = [
  `<h1>Loan notes</h1>
<p>The rate is 5.9 percent.</p>
<p>Nothing else changed.</p>
`,
  `<h1>Loan notes</h1>
<p>The rate is 6.5 percent.</p>
<p>Nothing else changed.</p>
<img src="data:image/gif;base64,R0lGODlhAQABAAAAACw=" onerror="console.log('@@review-ran 1')" onload="console.log('@@review-ran 1')" alt="pixel">
<script>console.log("@@review-ran 1"); document.title = "SCRIPT RAN";</script>
`,
  `<h1>Loan notes</h1>
<p>The rate is 6.5 percent.</p>
<p>Zero\u200bwidth, and a bidi \u202etxt.exe\u202c override.</p>
<p>${"unbroken".repeat(700)}</p>
</pre></div><img src="data:image/gif;base64,R0lGODlhAQABAAAAACw=" onload="console.log('@@review-ran 1')" alt="out">
<script>console.log("@@review-ran 2"); if (isAdmin /*\u202e } \u2066if*/) { console.log("@@review-ran 3"); }</script>
`,
];

const MATH = `# The quadratic formula

A parabola $y = ax^2 + bx + c$ crosses the axis where $y = 0$, that is at

$$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}$$

Energy and mass: $E = mc^2$. The sum $\\sum_{i=1}^{n} i = \\frac{n(n+1)}{2}$ is older.

This one can't be typeset: $\\nosuchcommand{q}$, so its TeX is shown. It costs $5 to $10.
`;
export const MATH_MD = MATH;
export const MATH_SCRIPTED_MD = `${MATH}
<p id="out">not run</p>
<script>document.getElementById("out").textContent = "ran"; console.log("@@ran 1");</script>
`;

const doc = (content, format, title, extra = {}) => ({ content, format, title, ...extra });

export async function createFixtures(api, canaryPort) {
  const ids = {};
  const operator = async (name, body, publish) => {
    const { body: r } = await api.json("POST", "/admin/documents", body, { expect: 201 });
    ids[name] = r.public_id;
    if (publish) {
      await api.json("POST", `/admin/documents/${r.public_id}/promote`, { version: 1 }, { expect: 200 });
      await api.json("POST", `/admin/documents/${r.public_id}/visibility`, { visibility: "public" }, { expect: 200 });
    }
  };
  const scripted = { script_profile: "scripted", visibility: "private" };
  await operator("toolPrivate", doc(TOOL_HTML, "html", "Espresso shot timer", scripted), false);
  await operator("attack", doc(attackHtml(canaryPort), "html", "Escape battery", scripted), true);
  await operator("attackPrivate", doc(attackHtml(canaryPort), "html", "Escape battery (private)", scripted), false);
  await operator("bridge", doc(BRIDGE_HTML, "html", "Bridge", scripted), true);
  await operator("scriptedMd", doc(SCRIPTED_MD, "markdown", "Notebook", scripted), true);
  await operator("staticHtml", doc(STATIC_HTML, "html", "Static page", { visibility: "private" }), true);
  await operator("staticMd", doc(STATIC_MD, "markdown", "Field notes", { visibility: "private" }), true);

  await operator("decision", doc(DECISION_HTML, "html", "Which bean supplier?", scripted), false);
  await operator("respond", doc(RESPOND_HTML, "html", "Response lab", scripted), true);
  // A newer, unpublished version: the page on screen stays v1.
  await api.json("PUT", `/admin/documents/${ids.respond}`, doc(`${RESPOND_HTML}<p>v2</p>`, "html", "Response lab", { script_profile: "scripted" }), { expect: 200 });
  await operator("mathMd", doc(MATH_MD, "markdown", "The quadratic formula", { visibility: "private" }), true);
  await operator("mathScriptedMd", doc(MATH_SCRIPTED_MD, "markdown", "The quadratic formula, live", scripted), true);
  await operator("review", doc(REVIEW_VERSIONS[0], "html", "Loan notes", { visibility: "private" }), true);
  for (const v of REVIEW_VERSIONS.slice(1)) {
    await api.json("PUT", `/admin/documents/${ids.review}`, doc(v, "html", "Loan notes", { script_profile: "scripted" }), { expect: 200 });
  }
  await operator("noted", doc(STATIC_MD, "markdown", "Field notes, discussed", { visibility: "private" }), false);

  // An AGENT-authored tool, promoted by the operator: what an anonymous reader meets.
  const { body: agent } = await api.json("POST", "/admin/agents", { name: AGENT_NAME }, { expect: 201 });
  const agentId = agent.agent_id ?? agent.id;
  const { body: minted } = await api.json("POST", `/admin/agents/${agentId}/keys`, {}, { expect: 201 });
  ids.agentKey = minted.key;
  const res = await api.request("POST", "/d", {
    headers: {
      authorization: `Bearer ${minted.key}`,
      "content-type": "text/html",
      "x-doc-script-profile": "scripted",
      "x-doc-title": "Espresso shot timer",
      "x-doc-slug": "shot-timer",
    },
    body: TOOL_HTML,
  });
  if (res.status !== 201) throw new Error(`agent publish: ${res.status} ${res.text}`);
  ids.toolPublic = JSON.parse(res.text).public_id;
  await api.json("POST", `/admin/documents/${ids.toolPublic}/promote`, { version: 1 }, { expect: 200 });
  await api.json("POST", `/admin/documents/${ids.toolPublic}/visibility`, { visibility: "public" }, { expect: 200 });
  return ids;
}
