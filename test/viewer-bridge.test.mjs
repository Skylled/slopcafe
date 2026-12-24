// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// QL-871 PR 4a — the scripted-document link/fragment bridge.
//
// Every check here runs the SHIPPED JavaScript: the validator source is
// evaluated directly, and the viewer script runs against a minimal fake DOM, so
// a regression in the code the browser actually receives fails here. What a
// fake DOM can't prove (real user-activation propagation, Safari, the confirm
// bar's focus behaviour) is in the PR's staging checklist.

import { MAX_NOTE_DATA_DEPTH, MAX_RESPONSE_BODY_BYTES, MAX_RESPONSE_DATA_BYTES } from "../src/note-input.ts";
import {
  LINK_VALIDATOR_SRC,
  REQUIRE_USER_ACTIVATION,
  RESPONSE_CHECK_SRC,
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

function makeViewer({ docOrigin = DOC, activation = true, withFrame = true, respond = null, cookie = "", status = 201, overflow = false, query = "", hasStrip = true } = {}) {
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
  if (respond) {
    frame.setAttribute("data-respond", respond.path);
    frame.setAttribute("data-version", respond.version);
  }
  const fetches = [];
  const fetch = (url, init) => {
    fetches.push({ url, init });
    return status === null ? Promise.reject(new Error("offline")) : Promise.resolve({ status });
  };
  const sized = (tag) => Object.assign(el(tag), { scrollTop: 0, clientHeight: 200, scrollHeight: overflow ? 1000 : 200 });
  const reset = el("a");
  reset.setAttribute("href", `${docOrigin}/d/${ID}/reset`);
  const body = el("body");
  const strip = hasStrip ? el("div") : null;
  const docListeners = {};
  const document = {
    body,
    get activeElement() { return el.active; },
    querySelector(sel) {
      if (sel === "iframe[data-doc-origin]") return withFrame && docOrigin !== null ? frame : null;
      if (sel === "a[data-reset]") return reset;
      if (sel === ".scbar") return strip;
      return null;
    },
    cookie,
    createElement: sized,
    addEventListener(t, fn) { (docListeners[t] ??= []).push(fn); },
    removeEventListener(t, fn) { docListeners[t] = (docListeners[t] ?? []).filter((x) => x !== fn); },
  };
  const winListeners = {};
  const loc = { origin: APP, hostname: "slopcafe.com", hash: "", pathname: `/d/${ID}`, search: "", reload() { navigations.push("(viewer reload)"); } };
  const window = {
    location: loc,
    addEventListener(t, fn) { (winListeners[t] ??= []).push(fn); },
    removeEventListener(t, fn) { winListeners[t] = (winListeners[t] ?? []).filter((x) => x !== fn); },
  };
  const ua = { isActive: activation };
  const navigator = { userActivation: ua };
  const history = {
    replaceState(_s, _t, url) { loc.hash = url.slice(url.indexOf("#") === -1 ? url.length : url.indexOf("#")); history.calls.push(url); },
    calls: [],
  };
  // A clock that only moves when a check says so.
  const timers = new Map();
  let clock = 0, lastId = 0;
  const setTimeout = (fn, ms) => { timers.set(++lastId, { fn, at: clock + ms }); return lastId; };
  const clearTimeout = (id) => { timers.delete(id); };
  new Function("window", "document", "navigator", "history", "setTimeout", "clearTimeout", "fetch", VIEWER_BRIDGE_SCRIPT)(
    window, document, navigator, history, setTimeout, clearTimeout, fetch,
  );
  const post = (data, { source = contentWindow, origin = docOrigin } = {}) => {
    for (const fn of winListeners.message ?? []) fn({ source, origin, data });
  };
  const runTimers = (ms) => {
    const end = clock + ms;
    for (;;) {
      const [id, t] = [...timers].sort((x, y) => x[1].at - y[1].at)[0] ?? [];
      if (!t || t.at > end) break;
      timers.delete(id);
      clock = t.at;
      t.fn();
    }
    clock = end;
  };
  const key = (k) => { for (const fn of docListeners.keydown ?? []) fn({ key: k }); };
  return { key, fetches, sent, post, body, strip, frame, winListeners, ua, history, loc, runTimers, timers, reset, navigations };
}
/** What a browser fires for one press: bubbling, trusted, in order. */
function fire(n, type, ev = {}) {
  const e = { type, isTrusted: true, prevented: false, preventDefault() { e.prevented = true; }, ...ev };
  for (let at = n; at; at = at.parentNode) for (const fn of [...(at.listeners[type] ?? [])]) fn(e);
  return e;
}
const down = (n) => fire(n, "pointerdown");
const up = (n, detail = 1, ev = {}) => { fire(n, "pointerup"); return fire(n, "click", { detail, ...ev }); };
const tap = (n, detail = 1, ev = {}) => { down(n); return up(n, detail, ev); };
const type = (n, key, ev = {}) => { fire(n, "keydown", { key, ...ev }); return fire(n, "click", { detail: 0 }); };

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
  check("hello advertises capabilities", v.sent[0]?.m.capabilities, { openLink: true, fragmentSync: true, respond: true });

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
  const early = tap(open);
  check("bar: a click before arming is swallowed", early.prevented === true, true);

  // Second request while the bar is up → busy.
  v.post(msg("doc:open-link", { url: "https://example.org/", reqId: "r3" }));
  check("second request while open → busy", results(v).at(-1).reason, "busy");

  // Arm, click → the bar closes and reports ok.
  v.runTimers(700);
  check("bar: armed after 700 ms", [open.getAttribute("aria-disabled"), open.className], [null, "sc-open armed"]);
  const late = tap(open);
  check("bar: an armed click is NOT prevented (the browser opens the anchor)", late.prevented, false);
  check("bar: … a second one is", tap(open).prevented, true);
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
  // A click on Open counts only if it clearly began once Open was ready.
  const open = () => {
    const v = makeViewer();
    v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "g" }));
    const a = bar(v).children.find((c) => c.className === "sc-acts").children[0];
    return { v, a, armed: () => a.className === "sc-open armed", win: (t) => { for (const fn of [...(v.winListeners[t] ?? [])]) fn({ type: t }); } };
  };
  {
    const { v, a, armed } = open();
    for (let i = 0; i < 6; i++) { v.runTimers(400); check(`link guard: rapid click ${i + 1} opens nothing`, tap(a).prevented, true); }
    v.runTimers(699);
    check("link guard: … and each one restarted the delay", armed(), false);
    v.runTimers(1);
    check("link guard: … which then runs in full", [armed(), tap(a).prevented], [true, false]);
  }
  {
    const { v, a, armed } = open();
    down(a);
    v.runTimers(700);
    check("link guard: a press that began too early does not count when released", [armed(), up(a).prevented, armed()], [true, true, false]);
    v.runTimers(700);
    check("link guard: a scripted click does not count", tap(a, 1, { isTrusted: false }).prevented, true);
    v.runTimers(700);
    check("link guard: the second click of a double click does not count", tap(a, 2).prevented, true);
    v.runTimers(700);
    check("link guard: a click with no press does not count", fire(a, "click", { detail: 1 }).prevented, true);
    v.runTimers(700);
    check("link guard: a middle click after the delay does, like any other", (down(a), fire(a, "auxclick", { button: 1, detail: 1 })).prevented, false);
  }
  {
    const { v, a } = open();
    check("link guard: an early middle click does not count", (down(a), fire(a, "auxclick", { button: 1, detail: 1 })).prevented, true);
    check("link guard: Enter before it arms does not count", type(a, "Enter").prevented, true);
    fire(a, "keydown", { key: "Enter" });
    v.runTimers(700);
    check("link guard: … nor does a key held down since then", type(a, "Enter", { repeat: true }).prevented, true);
    v.runTimers(700);
    check("link guard: a fresh Enter does", type(a, "Enter").prevented, false);
  }
  {
    const { v, a, armed, win } = open();
    v.runTimers(700);
    win("blur");
    check("link guard: focus into the document disarms Open", [armed(), a.getAttribute("aria-disabled")], [false, "true"]);
    v.frame.focus();
    down(a);
    v.runTimers(700);
    check("link guard: … and it stays so while the document has the focus", armed(), false);
    a.focus();
    win("focus");
    v.runTimers(699);
    check("link guard: … then takes the full delay", armed(), false);
    v.runTimers(1);
    check("link guard: … and arms", armed(), true);
    v.key("Escape");
    check("link guard: the closed bar leaves no window listeners", [v.winListeners.blur.length, v.winListeners.focus.length], [0, 0]);
  }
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

// ---- responses: window.slopcafe.respond → a confirm bar → a note ----------------------

const flush = () => new Promise((r) => setImmediate(r));
const respondResults = (v) => v.sent.filter((s) => s.m.type === "viewer:respond-result").map((s) => s.m);
const rbar = (v) => v.body.children.find((c) => c.className.includes("sc-respond")) ?? null;
const all = (n) => [n, ...n.children.flatMap(all)];
const button = (v, label) => all(rbar(v)).find((n) => n.tagName === "BUTTON" && n.textContent === label) ?? null;
/** The confirmation, in the viewer's own strip above the frame. */
const step2 = (v) => v.strip.children[0] ?? null;
const inStep2 = (v, label) => all(step2(v)).find((n) => n.tagName === "BUTTON" && n.textContent === label) ?? null;
/** Both clicks, each after its own delay. */
const saveTwice = (v) => { v.runTimers(700); tap(button(v, "Save")); v.runTimers(700); tap(inStep2(v, "Confirm and save")); };
const box = (v) => all(rbar(v)).find((n) => n.className === "sc-box") ?? null;
const OPERATOR = { respond: { path: `/d/${ID}/respond`, version: "4" }, cookie: "a=b; awh_csrf=nonce123" };

{
  const checkResponse = new Function(`${RESPONSE_CHECK_SRC}; return slopcafeCheckResponse;`)();
  for (const d of [{ body: "\u200b\u2800" }, { body: "a\u202eb" }, { body: "x", data: { "k\u{E0041}": 1 } }]) {
    check(`respond: what the server would refuse is refused before the bar (${JSON.stringify(d)})`, checkResponse(d).reason, "invalid_request");
  }
  check("respond: direction marks are fine", checkResponse({ body: "a\u200fb" }).ok, true);
  const verdict = (d) => { const r = checkResponse(d); return r.ok ? "ok" : r.reason; };
  const deep = {}; deep.self = deep;
  const nested = (n) => (n === 1 ? [] : [nested(n - 1)]);
  const shared = (n) => (n === 0 ? [] : Array(2).fill(shared(n - 1)));
  for (const [name, d, want] of [
    ["a body", { body: "yes" }, "ok"],
    ["body + object", { body: "yes", data: { a: 1 } }, "ok"],
    ["body + array", { body: "yes", data: [1, 2] }, "ok"],
    ["null data", { body: "yes", data: null }, "ok"],
    ["no body", {}, "invalid_request"],
    ["blank body", { body: " \n" }, "invalid_request"],
    ["non-string body", { body: { a: 1 } }, "invalid_request"],
    ["control character", { body: "a\u0007b" }, "invalid_request"],
    ["lone surrogate", { body: "a\ud800b" }, "invalid_request"],
    ["string data", { body: "x", data: "str" }, "invalid_request"],
    ["Date data (serializes to a string)", { body: "x", data: new Date(0) }, "invalid_request"],
    ["cyclic data", { body: "x", data: deep }, "invalid_request"],
    ["body at the limit", { body: "a".repeat(MAX_RESPONSE_BODY_BYTES) }, "ok"],
    ["body over the limit", { body: "a".repeat(MAX_RESPONSE_BODY_BYTES + 1) }, "too_large"],
    ["body over the limit in BYTES", { body: "é".repeat(MAX_RESPONSE_BODY_BYTES / 2 + 1) }, "too_large"],
    ["data over the limit", { body: "x", data: ["a".repeat(MAX_RESPONSE_DATA_BYTES)] }, "too_large"],
    ["data over the limit only in BYTES", { body: "x", data: ["é".repeat(MAX_RESPONSE_DATA_BYTES / 2)] }, "too_large"],
    ["data exactly at the limit", { body: "x", data: ["a".repeat(MAX_RESPONSE_DATA_BYTES - 4)] }, "ok"],
    ["dense data near the limit", { body: "x", data: Array(MAX_RESPONSE_DATA_BYTES / 2 - 1).fill(0) }, "ok"],
    ["data as deep as the server takes", { body: "x", data: nested(MAX_NOTE_DATA_DEPTH) }, "ok"],
    ["data deeper than the server takes", { body: "x", data: nested(MAX_NOTE_DATA_DEPTH + 1) }, "invalid_request"],
    ["an object exactly at the limit", { body: "x", data: { ["k".repeat(MAX_RESPONSE_DATA_BYTES - 6)]: 1 } }, "ok"],
    ["an object one byte over", { body: "x", data: { ["k".repeat(MAX_RESPONSE_DATA_BYTES - 5)]: 1 } }, "too_large"],
["many short keys near the limit", { body: "x", data: Object.fromEntries(Array.from({ length: 409 }, (_, i) => [`k${1000 + i}`, 0])) }, "ok"],
    ["an empty key", { body: "x", data: { "": { "": 1 } } }, "ok"],
    ["a long key under one shared object", { body: "x", data: Array(1500).fill({ ["k".repeat(1_000_000)]: 0 }) }, "too_large"],
    ["a boxed string", { body: "x", data: [new String("a")] }, "invalid_request"],
    ["a boxed number", { body: "x", data: { a: new Number(1) } }, "invalid_request"],
    ["a boxed boolean", { body: "x", data: [new Boolean(true)] }, "invalid_request"],
    ["a boxed string as the whole data", { body: "x", data: new String("[1]") }, "invalid_request"],
    ["a nested Date", { body: "x", data: [new Date(0)] }, "invalid_request"],
    ["a Map", { body: "x", data: { a: new Map([[1, 2]]) } }, "invalid_request"],
    ["a typed array", { body: "x", data: [new Uint8Array(2)] }, "invalid_request"],
    ["a BigInt", { body: "x", data: [1n] }, "invalid_request"],
    ["NaN", { body: "x", data: [NaN] }, "invalid_request"],
    ["Infinity", { body: "x", data: { a: Infinity } }, "invalid_request"],
    ["undefined inside", { body: "x", data: { a: undefined } }, "invalid_request"],
    ["a sparse array", { body: "x", data: new Array(1e9) }, "invalid_request"],
    ["every JSON type", { body: "x", data: { a: [1, -0.5, "s", true, false, null, {}] } }, "ok"],
    // 2^60 leaves in one small message: this must return, not hang.
    ["one array shared exponentially", { body: "x", data: shared(60) }, "too_large"],
  ]) check(`respond check: ${name} → ${want}`, verdict(d), want);
}
{
  // The operator: nothing leaves until a person clicks Save, and what is sent is what was shown.
  const v = makeViewer(OPERATOR);
  v.post(msg("doc:respond", { body: "Ship <b>it</b>\u200f", data: { pick: "B\u200b", n: 2 }, reqId: "r1" }));
  check("respond: bar shown, nothing sent, nothing answered", [rbar(v) !== null, v.fetches.length, respondResults(v).length], [true, 0, 0]);
  const shown = box(v).textContent;
  check("respond: body is shown as literal text", shown.startsWith("Ship <b>it</b>"), true);
  check("respond: hidden characters are made visible", [shown.includes("[U+200F]"), shown.includes("[U+200B]"), /[\u200f\u200b]/.test(shown)], [true, true, false]);
  check("respond: the data is shown", [shown.includes('"pick"'), shown.includes('"n": 2')], [true, true]);
  check("respond: the safe button has focus", button(v, "Don't save").focused === true, true);
  const s = button(v, "Save");
  tap(s);
  check("respond: Save is inert before it arms", [v.fetches.length, step2(v)], [0, null]);
  v.post(msg("doc:respond", { body: "second", reqId: "r2" }));
  check("respond: one at a time", respondResults(v).at(-1), { type: "viewer:respond-result", ok: false, reqId: "r2", reason: "busy", ns: "slopcafe.viewer", v: 1 });
  v.post(msg("doc:open-link", { url: "https://example.com/", reqId: "l1" }));
  check("respond: a link can't cover the bar", results(v).at(-1).reason, "busy");
  v.runTimers(700);
  const acts = s.parentNode;
  tap(s);
  tap(s, 2);
  check("respond: Save sends nothing, it asks again in the strip above the document", [v.fetches.length, step2(v).getAttribute("role"), rbar(v).contains(step2(v))], [0, "alertdialog", false]);
  check("respond: … the text stays, the bar's buttons are out of reach, the safe button has focus", [box(v).textContent, acts.className, el.active === inStep2(v, "Don't save")], [shown, "sc-acts sc-held", true]);
  const yes = inStep2(v, "Confirm and save");
  tap(yes);
  check("respond: the confirmation has a delay of its own", v.fetches.length, 0);
  v.runTimers(700);
  tap(s);
  check("respond: a click where Save was never saves", v.fetches.length, 0);
  tap(yes);
  tap(yes);
  check("respond: one confirmation, one request", v.fetches.length, 1);
  const { url, init } = v.fetches[0];
  check("respond: the request", [url, init.method, init.credentials, init.redirect, init.headers["x-csrf-token"], init.headers["content-type"]],
    [`/d/${ID}/respond`, "POST", "same-origin", "error", "nonce123", "application/json"]);
  check("respond: sends the version on screen and exactly what was shown", JSON.parse(init.body), { version: 4, body: "Ship <b>it</b>\u200f", data: { pick: "B\u200b", n: 2 } });
  await flush();
  check("respond: saved → ok, once", respondResults(v).filter((r) => r.reqId === "r1"), [{ type: "viewer:respond-result", ok: true, reqId: "r1", ns: "slopcafe.viewer", v: 1 }]);
  check("respond: says it saved", textOf(rbar(v)).includes("Saved to this document's notes"), true);
  check("respond: the confirmation is gone", step2(v), null);
  check("respond: … so the keyboard is on Close", el.active === button(v, "Close"), true);
  v.runTimers(4000);
  check("respond: bar closes itself, no second answer", [rbar(v), respondResults(v).filter((r) => r.reqId === "r1").length], [null, 1]);
}
{
  // A long response must be scrolled to its end before Save arms.
  const v = makeViewer({ ...OPERATOR, overflow: true });
  v.post(msg("doc:respond", { body: "x\n".repeat(400), reqId: "s1" }));
  v.runTimers(700);
  const s = button(v, "Save");
  tap(s);
  check("respond: unread overflow keeps Save disarmed", [step2(v), s.getAttribute("aria-disabled"), textOf(rbar(v)).includes("Scroll to the end")], [null, "true", true]);
  v.runTimers(700);
  box(v).scrollTop = 800;
  box(v).dispatch("scroll");
  tap(s);
  check("respond: arms once the end was seen", step2(v) !== null, true);
}
{
  // Focus in the frame may mean a native popup over the bar: Save needs the full delay again.
  const v = makeViewer(OPERATOR);
  const win = (t) => { for (const fn of [...(v.winListeners[t] ?? [])]) fn({}); };
  v.post(msg("doc:respond", { body: "x", reqId: "b1" }));
  v.runTimers(700);
  const s = button(v, "Save");
  const state = () => [s.getAttribute("aria-disabled"), s.className];
  check("respond: armed", state(), [null, "sc-open armed"]);
  win("blur");
  check("respond: focus into the document disarms Save", state(), ["true", "sc-open"]);
  tap(s);
  check("respond: … so that click does nothing, even with no focus event", step2(v), null);
  v.runTimers(700);
  check("respond: … but does start the delay again", state(), [null, "sc-open armed"]);
  win("blur");
  win("focus");
  check("respond: focus coming back does not arm it at once", state(), ["true", "sc-open"]);
  v.runTimers(700);
  tap(s);
  check("respond: … it does after the delay", step2(v) !== null, true);
  v.runTimers(700);
  win("blur");
  tap(inStep2(v, "Confirm and save"));
  check("respond: the confirmation follows the same rule", v.fetches.length, 0);
  v.runTimers(700);
  tap(inStep2(v, "Confirm and save"));
  check("respond: … and works after its delay", v.fetches.length, 1);
  await flush();
  button(v, "Close").dispatch("click");
  check("respond: the closed bar leaves no window listeners", [v.winListeners.blur.length, v.winListeners.focus.length], [0, 0]);
}
{
  // Clicks the reader did not mean for the bar never save, at any pace.
  for (const pace of [50, 200, 699, 700, 1500]) {
    const v = makeViewer(OPERATOR);
    v.post(msg("doc:respond", { body: "x", reqId: "p" }));
    const s = button(v, "Save");
    for (let i = 0; i < 30; i++) { tap(s); v.runTimers(pace); }
    check(`respond: 30 clicks on Save, one every ${pace} ms, save nothing`, v.fetches.length, 0);
  }
  const v = makeViewer(OPERATOR);
  v.post(msg("doc:respond", { body: "x", reqId: "p" }));
  v.runTimers(699);
  fire(rbar(v), "pointerdown");
  v.runTimers(699);
  check("respond: a press anywhere on the bar restarts the delay", button(v, "Save").className, "sc-open");
  v.runTimers(1);
  check("respond: … and then it arms", button(v, "Save").className, "sc-open armed");
}
{
  // Everything but the confirmation discards what Save asked for.
  const upTo = () => {
    const v = makeViewer(OPERATOR);
    v.post(msg("doc:respond", { body: "first", reqId: "d" }));
    v.runTimers(700);
    tap(button(v, "Save"));
    v.runTimers(700);
    return v;
  };
  for (const [name, act] of [
    ["Don't save", (v) => tap(inStep2(v, "Don't save"))],
    ["Escape", (v) => v.key("Escape")],
    ["30 s", (v) => v.runTimers(30000)],
  ]) {
    const v = upTo();
    act(v);
    check(`respond: ${name} at the confirmation discards it`, [rbar(v), step2(v), v.fetches.length, respondResults(v).at(-1).reason], [null, null, 0, "unavailable"]);
  }
  // Asking again takes the reader back to step one. The document hears what it
  // would have heard before Save was clicked, valid request or not.
  for (const [name, d, activation] of [["again", { body: "second", reqId: "n" }, true], ["again, badly", { body: 5, reqId: "n" }, true], ["again, without a gesture", { body: "second", reqId: "n" }, false]]) {
    const heard = (v) => { v.ua.isActive = activation; v.post(msg("doc:respond", d)); return respondResults(v); };
    const before = makeViewer(OPERATOR);
    before.post(msg("doc:respond", { body: "first", reqId: "d" }));
    const v = upTo();
    const yes = inStep2(v, "Confirm and save");
    check(`respond: asking ${name}: the answer does not tell that Save was clicked`, heard(v), heard(before));
    tap(yes);
    check(`respond: asking ${name}: the confirmation is gone, the first text stays`, [step2(v), v.fetches.length, box(v).textContent, el.active === button(v, "Don't save")], [null, 0, "first", true]);
    tap(button(v, "Save"));
    check(`respond: asking ${name}: Save needs its delay again`, step2(v), null);
    saveTwice(v);
    check(`respond: asking ${name}: both clicks again save the text shown`, v.fetches.map((r) => JSON.parse(r.init.body).body), ["first"]);
  }
  const v = makeViewer({ ...OPERATOR, hasStrip: false });
  v.post(msg("doc:respond", { body: "x", reqId: "d" }));
  check("respond: a page with nowhere to confirm has no Save", button(v, "Save"), null);
}
{
  // The document learns ONE thing, and only on success: every other ending is the same bytes.
  const endings = {};
  const run = async (name, opts, act) => {
    const v = makeViewer(opts);
    v.post(msg("doc:respond", { body: "x", reqId: "e" }));
    await act(v);
    await flush();
    endings[name] = JSON.stringify(respondResults(v));
    return v;
  };
  const click = (label) => (v) => button(v, label).dispatch("click");
  const save = saveTwice;
  const visitor = await run("visitor dismisses", {}, click("Dismiss"));
  check("respond: a visitor's page has no Save and never fetches", visitor.fetches.length, 0);
  await run("operator declines", OPERATOR, click("Don't save"));
  await run("operator, Escape", OPERATOR, (v) => v.key("Escape"));
  await run("operator, timeout", OPERATOR, (v) => v.runTimers(120000));
  await run("visitor, timeout", {}, (v) => v.runTimers(120000));
  await run("session expired", { ...OPERATOR, status: 401 }, save);
  await run("csrf refused", { ...OPERATOR, status: 403 }, save);
  await run("note cap", { ...OPERATOR, status: 409 }, save);
  await run("network failure", { ...OPERATOR, status: null }, save);
  for (const [name, got] of Object.entries(endings)) {
    check(`respond: ${name} → the one "unavailable" answer`, JSON.parse(got), [{ type: "viewer:respond-result", ok: false, reqId: "e", reason: "unavailable", ns: "slopcafe.viewer", v: 1 }]);
  }
  const a = makeViewer({}), b = makeViewer(OPERATOR);
  check("respond: visitor and operator shells say the same hello", a.sent, b.sent);
  const w = makeViewer({});
  w.post(msg("doc:respond", { body: "x", reqId: "q" }));
  check("respond: a visitor's request is not answered early (timing would tell)", [respondResults(w).length, button(w, "Save"), textOf(rbar(w)).includes("signed-in operator")], [0, null, true]);
}
{
  const v = makeViewer({ ...OPERATOR, activation: false });
  v.post(msg("doc:respond", { body: "x", reqId: "n" }));
  check("respond: no user activation → refused, no bar", [rbar(v), respondResults(v).at(-1).reason], [null, "no_user_activation"]);
  const bad = makeViewer({ ...OPERATOR, respond: { path: "/admin/agents", version: "4" } });
  bad.post(msg("doc:respond", { body: "x", reqId: "p" }));
  check("respond: any path but /d/<id>/respond is not a Save", button(bad, "Save"), null);
  const o = makeViewer(OPERATOR);
  o.post(msg("doc:respond", { body: "x", reqId: "o" }), { origin: "https://evil.example" });
  o.post(msg("doc:respond", { body: "x", reqId: "o" }), { source: {} });
  check("respond: another origin or window is ignored", [rbar(o), respondResults(o).length], [null, 0]);
  const off = makeViewer({ ...OPERATOR, docOrigin: null });
  check("respond: inert without data-doc-origin", (off.winListeners.message ?? []).length, 0);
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
