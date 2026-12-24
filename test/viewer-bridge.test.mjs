// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// QL-871 PR 4a — the scripted-document link/fragment bridge.
//
// Every check here runs the SHIPPED JavaScript: the validator source is
// evaluated directly, and the viewer script runs against a minimal fake DOM, so
// a regression in the code the browser actually receives fails here. What a
// fake DOM can't prove (real user-activation propagation, Safari, the confirm
// bar's focus behaviour) is in the PR's staging checklist.

import {
  LINK_VALIDATOR_SRC,
  REQUIRE_USER_ACTIVATION,
  scriptedPrelude,
  VIEWER_BRIDGE_SCRIPT,
} from "../src/viewer-bridge.ts";

let fails = 0;
function check(name, got, want) {
  const ok = JSON.stringify(got) === JSON.stringify(want);
  if (!ok) {
    fails++;
    console.log(`FAIL ${name}\n  want: ${JSON.stringify(want)}\n  got:  ${JSON.stringify(got)}`);
  } else console.log(`ok   ${name}`);
}

const validate = new Function(`${LINK_VALIDATOR_SRC}; return slopcafeValidateLink;`)();

const APP = "https://slopcafe.com";
const DOC = "https://abcdefghijklmnopqrstuvwxyz.slopcafe.tech";
const CTX = { appOrigin: APP, docOrigin: DOC, contentHost: "slopcafe.tech", loopback: false };
const ID = "AAAAAAAAAAAAAAAAAAAAAA";
const reason = (u, ctx = CTX) => {
  const r = validate(u, ctx);
  return r.ok ? (r.external ? "external" : "platform") : r.reason;
};

// ---- the URL matrix ------------------------------------------------------------

for (const [u, want] of [
  // external https
  ["https://example.com/", "external"],
  ["https://example.com/a/b?x=1#frag", "external"],
  ["https://sub.example.co.uk/path", "external"],
  // schemes
  ["http://example.com/", "scheme_disallowed"],
  ["javascript:alert(1)", "scheme_disallowed"],
  ["JaVaScRiPt:alert(1)", "scheme_disallowed"],
  ["data:text/html,<script>alert(1)</script>", "scheme_disallowed"],
  ["blob:https://example.com/uuid", "scheme_disallowed"],
  ["mailto:a@example.com", "scheme_disallowed"],
  ["file:///etc/passwd", "scheme_disallowed"],
  ["ftp://example.com/", "scheme_disallowed"],
  // malformed / hostile strings
  ["", "invalid_url"],
  ["/relative", "invalid_url"],
  ["https://user:pw@example.com/", "invalid_url"],
  ["https://user@example.com/", "invalid_url"],
  ["https://example.com/\u0000", "invalid_url"],
  ["https://example.com/‮exe.txt", "invalid_url"],
  ["https://exa​mple.com/", "invalid_url"],
  ["https://example.com/﻿", "invalid_url"],
  [`https://example.com/${"a".repeat(500)}`, "invalid_url"], // > 512 after canonicalization
  [`https://example.com/${"a".repeat(2100)}`, "invalid_url"],
  // host shapes
  ["https://example.com./", "host_disallowed"],
  ["https://10.0.0.1/", "host_disallowed"],
  ["https://127.0.0.1/", "host_disallowed"],
  ["https://[::1]/", "host_disallowed"],
  ["https://localhost/", "host_disallowed"],
  ["https://foo.localhost/", "host_disallowed"],
  ["https://intranet/", "host_disallowed"],
  ["https://0x7f000001/", "host_disallowed"], // URL parser → 127.0.0.1
  // the content zone
  ["https://slopcafe.tech/", "host_disallowed"],
  ["https://zzzzzzzzzzzzzzzzzzzzzzzzzz.slopcafe.tech/", "host_disallowed"],
  [`${DOC}/d/${ID}/raw`, "path_disallowed"],
  [`${DOC}/d/${ID}/raw?t=abc`, "path_disallowed"],
  [`${DOC}/d/${ID}`, "platform"],
  [`${DOC}/s/some-slug`, "platform"],
  [`${DOC}./d/${ID}`, "host_disallowed"],
  // app origin
  [`${APP}/`, "platform"],
  [`${APP}/d/${ID}`, "platform"],
  [`${APP}/d/${ID}#section-2`, "platform"],
  [`${APP}/s/my-doc`, "platform"],
  [`${APP}/docs`, "platform"],
  [`${APP}/docs/publishing-guide`, "platform"],
  [`${APP}/logout`, "path_disallowed"],
  [`${APP}/login?next=/admin`, "path_disallowed"],
  [`${APP}/authorize?client_id=x`, "path_disallowed"],
  [`${APP}/admin/console`, "path_disallowed"],
  [`${APP}/d/${ID}/manage`, "path_disallowed"],
  [`${APP}/d/${ID}/revoke`, "path_disallowed"],
  [`${APP}/d/${ID}/raw`, "path_disallowed"],
  [`${APP}/d/${ID}?x=1`, "path_disallowed"],
  [`${APP}/d/%41AAAAAAAAAAAAAAAAAAAAA`, "path_disallowed"],
  [`${APP}/s/Bad_Slug`, "path_disallowed"],
  [`${APP}/d/${ID}#bad frag`, "path_disallowed"],
  [`${APP}/d/${ID}#${"a".repeat(128)}`, "path_disallowed"],
  [`${APP}./d/${ID}`, "host_disallowed"],
  ["https://slopcafe.com.evil.example/d/x", "external"], // a different site: external, and disclosed as such
]) {
  check(`validate ${JSON.stringify(u.length > 80 ? `${u.slice(0, 77)}...` : u)} → ${want}`, reason(u), want);
}

{
  // On-platform targets are REBUILT on the app origin (never a content-host tab).
  const r = validate(`${DOC}/d/${ID}`, CTX);
  check("content-origin link rebuilt on the app origin", r.href, `${APP}/d/${ID}`);
  check("rebuilt host is the app host", r.host, "slopcafe.com");
  const h = validate(`${APP}/d/${ID}#part-2`, CTX);
  check("fragment kept on a platform link", h.href, `${APP}/d/${ID}#part-2`);
  // External: canonical href, disclosed pieces.
  const e = validate("https://Example.COM/a%20b?q=secret#x", CTX);
  check("external href is canonical", e.href, "https://example.com/a%20b?q=secret#x");
  check("external host disclosed", e.host, "example.com");
  check("query length disclosed, not the query", e.queryLength, "q=secret".length);
  check("fragment disclosed", e.hash, "#x");
  // Exactly 512 is allowed; 513 isn't.
  const base = "https://example.com/";
  check("512-char href allowed", validate(base + "a".repeat(512 - base.length), CTX).ok, true);
  check("513-char href refused", validate(base + "a".repeat(513 - base.length), CTX).reason, "invalid_url");
  // Loopback mode (wrangler dev): http loopback allowed, nothing else relaxed.
  const L = { appOrigin: "http://localhost:8787", docOrigin: "http://abc.localhost:8788", contentHost: "", loopback: true };
  check("loopback: http://localhost link allowed", validate("http://localhost:9999/x", L).ok, true);
  check("loopback: http to a real host still refused", validate("http://example.com/", L).reason, "scheme_disallowed");
  check("loopback: app platform link", validate(`http://localhost:8787/d/${ID}`, L).external, false);
}

// ---- static source guarantees ---------------------------------------------------

check("REQUIRE_USER_ACTIVATION ships on", REQUIRE_USER_ACTIVATION, true);
check("viewer script embeds the activation flag", VIEWER_BRIDGE_SCRIPT.includes("var NEED_ACTIVATION = true;"), true);
check("viewer script embeds the exact validator", VIEWER_BRIDGE_SCRIPT.includes(LINK_VALIDATOR_SRC), true);
for (const [name, src] of [["viewer", VIEWER_BRIDGE_SCRIPT], ["prelude", scriptedPrelude(APP)]]) {
  check(`${name}: no window.open`, src.includes("window.open"), false);
  check(`${name}: no HTML sinks`, /innerHTML|outerHTML|insertAdjacentHTML|document\.write/.test(src), false);
  check(`${name}: no eval / Function`, /\beval\(|new Function/.test(src), false);
  check(`${name}: no '*' targetOrigin`, /postMessage\([^;]*,\s*["']\*["']\)/.test(src), false);
  check(`${name}: no template leftovers`, src.includes("${"), false);
  check(`${name}: ASCII only (no invisible characters)`, /[^\x09\x0a\x0d\x20-\x7e]/.test(src.replace(/[—…§↔]/g, "")), false);
}

// ---- the viewer script, executed ---------------------------------------------------

function el(tag) {
  const listeners = {};
  const attrs = {};
  const e = {
    tagName: tag.toUpperCase(),
    className: "",
    textContent: "",
    children: [],
    parentNode: null,
    style: {},
    tabIndex: 0,
    href: "",
    target: "",
    rel: "",
    type: "",
    setAttribute(k, v) { attrs[k] = String(v); },
    getAttribute(k) { return k in attrs ? attrs[k] : null; },
    removeAttribute(k) { delete attrs[k]; },
    appendChild(c) { c.parentNode = e; e.children.push(c); return c; },
    removeChild(c) { e.children = e.children.filter((x) => x !== c); c.parentNode = null; },
    addEventListener(t, fn) { (listeners[t] ??= []).push(fn); },
    removeEventListener(t, fn) { listeners[t] = (listeners[t] ?? []).filter((x) => x !== fn); },
    dispatch(t, ev = {}) { for (const fn of listeners[t] ?? []) fn({ preventDefault() { ev.prevented = true; }, ...ev }); return ev; },
    focus() { e.focused = true; el.active = e; },
    contains(x) { return x === e || e.children.some((c) => c.contains(x)); },
    attrs,
    listeners,
  };
  return e;
}

function makeViewer({ docOrigin = DOC, activation = true, withFrame = true, query = "" } = {}) {
  const sent = [];
  const navigations = [];
  const contentWindow = {
    postMessage(m, target) { sent.push({ m: structuredClone(m), target }); },
    location: { replace(url) { navigations.push(url); } },
  };
  const frame = el("iframe");
  frame.contentWindow = contentWindow;
  if (docOrigin !== null) frame.setAttribute("data-doc-origin", docOrigin);
  frame.setAttribute("data-content-host", "slopcafe.tech");
  frame.setAttribute("src", `${docOrigin}/d/${ID}/raw${query}`);
  const reset = el("a");
  reset.setAttribute("href", `${docOrigin}/d/${ID}/reset`);
  const body = el("body");
  const docListeners = {};
  const document = {
    body,
    get activeElement() { return el.active; },
    querySelector(sel) {
      if (sel === "iframe[data-doc-origin]") return withFrame && docOrigin !== null ? frame : null;
      if (sel === "a[data-reset]") return reset;
      return null;
    },
    createElement: el,
    addEventListener(t, fn) { (docListeners[t] ??= []).push(fn); },
    removeEventListener(t, fn) { docListeners[t] = (docListeners[t] ?? []).filter((x) => x !== fn); },
  };
  const winListeners = {};
  const loc = { origin: APP, hostname: "slopcafe.com", hash: "", pathname: `/d/${ID}`, search: "", reload() { navigations.push("(viewer reload)"); } };
  const window = {
    location: loc,
    addEventListener(t, fn) { (winListeners[t] ??= []).push(fn); },
  };
  const ua = { isActive: activation };
  const navigator = { userActivation: ua };
  const history = {
    replaceState(_s, _t, url) { loc.hash = url.slice(url.indexOf("#") === -1 ? url.length : url.indexOf("#")); history.calls.push(url); },
    calls: [],
  };
  const timers = [];
  const setTimeout = (fn, ms) => { timers.push({ fn, ms }); return timers.length; };
  const clearTimeout = (id) => { if (timers[id - 1]) timers[id - 1].fn = () => {}; };
  new Function("window", "document", "navigator", "history", "setTimeout", "clearTimeout", VIEWER_BRIDGE_SCRIPT)(
    window, document, navigator, history, setTimeout, clearTimeout,
  );
  const post = (data, { source = contentWindow, origin = docOrigin } = {}) => {
    for (const fn of winListeners.message ?? []) fn({ source, origin, data });
  };
  const runTimers = (ms) => {
    for (const t of timers.splice(0)) if (t.ms <= ms) t.fn(); else timers.push(t);
  };
  return { sent, post, body, frame, winListeners, ua, history, loc, runTimers, timers, reset, navigations };
}
const msg = (type, extra = {}) => ({ ns: "slopcafe.viewer", v: 1, type, ...extra });
const results = (v) => v.sent.filter((s) => s.m.type === "viewer:open-link-result").map((s) => s.m);
const bar = (v) => v.body.children.find((c) => c.className === "sc-linkbar") ?? null;
const noBar = (v) => bar(v) === null;
const textOf = (n) => [n.textContent, ...n.children.map(textOf)].join(" ");

{
  // Inert without data-doc-origin: registers nothing at all.
  const v = makeViewer({ docOrigin: null });
  check("no data-doc-origin → no message listener", (v.winListeners.message ?? []).length, 0);
  check("no data-doc-origin → nothing sent", v.sent.length, 0);
}
{
  const v = makeViewer();
  check("hello sent at load, to the exact doc origin", v.sent[0]?.target, DOC);
  check("hello shape", v.sent[0]?.m.type, "viewer:hello");
  check("hello advertises capabilities", v.sent[0]?.m.capabilities, { openLink: true, fragmentSync: true });

  // Wrong source / origin / shape → silently dropped.
  v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "a" }), { source: {} });
  v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "b" }), { origin: "https://zzzzzzzzzzzzzzzzzzzzzzzzzz.slopcafe.tech" });
  v.post({ ...msg("doc:open-link", { url: "https://example.com/", reqId: "c" }), ns: "other" });
  v.post({ ...msg("doc:open-link", { url: "https://example.com/", reqId: "d" }), v: 2 });
  v.post([msg("doc:open-link", { url: "https://example.com/" })]);
  check("wrong source/origin/ns/version/shape → no bar, no reply", [noBar(v), results(v).length], [true, 0]);

  // A refused URL is answered with the reason and no bar.
  v.post(msg("doc:open-link", { url: "javascript:alert(1)", reqId: "r1" }));
  check("refused URL → reason, no bar", [noBar(v), results(v).at(-1)], [true, { type: "viewer:open-link-result", ok: false, reqId: "r1", reason: "scheme_disallowed", ns: "slopcafe.viewer", v: 1 }]);

  // A good URL → the confirm bar, built from text nodes only.
  v.post(msg("doc:open-link", { url: "https://example.com/path?secret=1#frag", reqId: "r2" }));
  const b = bar(v);
  check("valid URL → confirm bar", b !== null, true);
  const t = textOf(b);
  check("bar: says Leaving Slopcafe for the host", t.includes("Leaving Slopcafe for example.com"), true);
  check("bar: discloses the path", t.includes("/path"), true);
  check("bar: discloses query LENGTH, not the query", [t.includes("Query string: 8 chars"), t.includes("secret")], [true, false]);
  check("bar: discloses the fragment", t.includes("#frag"), true);
  const [acts] = b.children.filter((c) => c.className === "sc-acts");
  const [open, cancel] = acts.children;
  check("bar: open is a real anchor", [open.tagName, open.target, open.rel, open.href], ["A", "_blank", "noopener noreferrer", "https://example.com/path?secret=1#frag"]);
  check("bar: Cancel has initial focus", cancel.focused === true, true);
  check("bar: open starts disarmed", open.getAttribute("aria-disabled"), "true");
  const early = open.dispatch("click", {});
  check("bar: a click before arming is swallowed", early.prevented === true, true);

  // Second request while the bar is up → busy.
  v.post(msg("doc:open-link", { url: "https://example.org/", reqId: "r3" }));
  check("second request while open → busy", results(v).at(-1).reason, "busy");

  // Arm, click → the bar closes and reports ok.
  v.runTimers(700);
  check("bar: armed after 700 ms", [open.getAttribute("aria-disabled"), open.className], [null, "sc-open armed"]);
  const late = open.dispatch("click", {});
  check("bar: an armed click is NOT prevented (the browser opens the anchor)", late.prevented === undefined, true);
  v.runTimers(0);
  check("bar: closes after the open", noBar(v), true);
  check("bar: reports ok", results(v).at(-1), { type: "viewer:open-link-result", ok: true, reqId: "r2", ns: "slopcafe.viewer", v: 1 });

  // Cooldown: an immediate second open is rate-limited.
  v.post(msg("doc:open-link", { url: "https://example.org/", reqId: "r4" }));
  check("1 s cooldown → rate_limited", results(v).at(-1).reason, "rate_limited");
}
for (const [what, query, back] of [
  ["public", "", `${DOC}/d/${ID}/raw`],
  ["private (the frame's token may have expired)", "?t=token", "(viewer reload)"],
]) {
  // "Reset saved data": the reset page, then the document again, exactly once.
  const v = makeViewer({ query });
  check(`reset, ${what}: the click is ours`, v.reset.dispatch("click", {}).prevented === true, true);
  v.frame.dispatch("load");
  v.frame.dispatch("load");
  check(`reset, ${what}: goes and comes back without the src attribute`, [v.navigations, v.frame.getAttribute("src")], [[`${DOC}/d/${ID}/reset`, back], `${DOC}/d/${ID}/raw${query}`]);
}
{
  // Auto-dismiss + Cancel.
  const v = makeViewer();
  v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "t1" }));
  el.active = v.body; // the reader clicked elsewhere meanwhile
  v.runTimers(30000);
  check("auto-dismiss leaves the keyboard where the reader put it", v.frame.focused, undefined);
  check("30 s auto-dismiss", [noBar(v), results(v).at(-1).reason], [true, "timeout"]);
}
{
  const v = makeViewer();
  v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "c1" }));
  const cancel = bar(v).children.find((c) => c.className === "sc-acts").children[1];
  cancel.dispatch("click");
  check("Cancel gives the keyboard back to the document", v.frame.focused, true);
  check("Cancel closes and reports cancelled", [noBar(v), results(v).at(-1).reason], [true, "cancelled"]);
}
{
  // No user activation → refused before any bar.
  const v = makeViewer({ activation: false });
  v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "u1" }));
  check("no activation → no_user_activation", [noBar(v), results(v).at(-1).reason], [true, "no_user_activation"]);
}
{
  // Sliding window: at most 5 opens per 60 s.
  const v = makeViewer();
  const realNow = Date.now;
  let t = 1_000_000;
  Date.now = () => t;
  try {
    for (let i = 0; i < 5; i++) {
      v.post(msg("doc:open-link", { url: "https://example.com/", reqId: `w${i}` }));
      bar(v).children.find((c) => c.className === "sc-acts").children[1].dispatch("click");
      t += 1500;
    }
    v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "w5" }));
    check("6th open inside 60 s → rate_limited", results(v).at(-1).reason, "rate_limited");
    t += 60_000;
    v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "w6" }));
    check("window slides: allowed again later", bar(v) !== null, true);
  } finally {
    Date.now = realNow;
  }
}
{
  // Fragment mirroring: grammar-checked, hash only, replaceState.
  const v = makeViewer();
  v.post(msg("doc:set-fragment", { fragment: "#results" }));
  check("valid fragment → replaceState hash only", v.history.calls, [`/d/${ID}#results`]);
  v.post(msg("doc:set-fragment", { fragment: "javascript:alert(1)" }));
  v.post(msg("doc:set-fragment", { fragment: "#a b" }));
  v.post(msg("doc:set-fragment", { fragment: "/elsewhere#x" }));
  check("invalid fragments ignored", v.history.calls.length, 1);
  v.ua.isActive = false;
  v.post(msg("doc:set-fragment", { fragment: "#later" }));
  check("fragment without activation ignored", v.history.calls.length, 1);
}

// ---- the prelude ----------------------------------------------------------------------

{
  const p = scriptedPrelude(APP);
  check("prelude: doctype is byte 0", p.indexOf("<!doctype html>"), 0);
  check("prelude: app origin literal", p.includes(`var VIEWER = "${APP}";`), true);
  const evil = scriptedPrelude('https://x.example</script><script>alert(1)//');
  check("prelude: a '<' in the origin can't close the script", evil.includes("</script><script>alert"), false);
  check("prelude: '$&' in the origin isn't a replacement pattern", scriptedPrelude("https://a$&b.example").includes('"https://a$&b.example"'), true);
  check("prelude: freezes document.cookie", p.includes('Object.defineProperty(Document.prototype, "cookie"'), true);
  check("prelude: exposes a frozen window.slopcafe", p.includes('Object.defineProperty(window, "slopcafe", { value: Object.freeze(api)'), true);
  check("prelude: never follows an in-page #anchor itself", p.includes('if (raw.charAt(0) === "#") return;'), true);
}

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall viewer-bridge tests passed");
}
