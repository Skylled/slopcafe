// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The scripted-document bridge: links & fragments (QL-871 PR 4a,
 * docs/design/content-domain-design.md §9.2–§9.3) and responses saved as notes
 * (docs/design/document-notes-design.md). Near-leaf — it imports constants from
 * the pure src/note-input.ts and nothing else — so the strip-types test runner
 * can load it and execute what ships.
 *
 * Two halves of ONE `postMessage` protocol (`ns: "slopcafe.viewer"`, `v: 1`):
 *
 *   - `VIEWER_BRIDGE_SCRIPT` runs in the app-origin viewer (`/shell.js`). It is
 *     the SOLE trust boundary: exact `event.source` + exact `event.origin`,
 *     strict schema, the URL validator below, a recent-user-activation
 *     pre-filter, cooldown + sliding-window rate limits, a single in-flight
 *     confirm bar, and every open performed by a REAL user click on an
 *     `<a target="_blank" rel="noopener noreferrer">` in a fixed chrome slot —
 *     never `window.open()`. It registers NO `message` listener unless the
 *     iframe carries `data-doc-origin`, which only a live scripted shell at
 *     rung 3 emits (static shells and opaque `/d/:id/v/:n` previews never do).
 *
 *   - `scriptedPrelude(appOrigin)` is prepended (after `<!doctype html>`) to a
 *     live scripted document's bytes on its content origin. It is ERGONOMICS
 *     ONLY — a hostile script can ignore it and post anything; the viewer
 *     re-checks everything. It freezes `document.cookie`/`cookieStore` (accident
 *     prevention, not containment), exposes a frozen `window.slopcafe`, and
 *     forwards plain `<a>` clicks to the viewer.
 *
 * All the scripts are fixed server constants. The only interpolations are the
 * validated APP origin (JSON-encoded, `<` escaped) into the prelude and our own
 * size limits and character class into the viewer. They are
 * written with `String.raw` so regex escapes reach the browser verbatim; they
 * must never contain a template `${…}` or a backtick.
 */

import { HIDDEN_CHARS_SRC, MAX_NOTE_DATA_DEPTH, MAX_RESPONSE_BODY_BYTES, MAX_RESPONSE_DATA_BYTES } from "./note-input.js";

/**
 * The link-target validator, as JavaScript source defining
 * `function slopcafeValidateLink(raw, ctx)`. Embedded in `VIEWER_BRIDGE_SCRIPT`
 * AND evaluated directly by `test/viewer-bridge.test.mjs`, so the tested code
 * is the shipped code.
 *
 * `ctx`: `{ appOrigin, docOrigin, contentHost, loopback }` — the viewer's own
 * origin, the framed document's exact origin, the bare content hostname
 * (`slopcafe.tech`, no port), and whether the viewer runs on a loopback host
 * (`wrangler dev`).
 *
 * Result: `{ ok: false, reason }` or `{ ok: true, external, href, host, path,
 * queryLength, hash }`. `href` is ALWAYS the canonical `URL#href` (never the
 * raw string); an on-platform target is rebuilt on the app origin.
 */
export const LINK_VALIDATOR_SRC = String.raw`function slopcafeValidateLink(raw, ctx) {
  if (typeof raw !== "string" || raw.length < 1 || raw.length > 2048) return { ok: false, reason: "invalid_url" };
  if (/[\u0000-\u001f\u007f-\u009f\u00ad\u061c\u180e\u200b-\u200f\u202a-\u202e\u2060-\u2064\u2066-\u206f\ufeff\ufff9-\ufffb]/.test(raw)) {
    return { ok: false, reason: "invalid_url" };
  }
  var u;
  try { u = new URL(raw); } catch (e) { return { ok: false, reason: "invalid_url" }; }
  var host = u.hostname;
  var norm = host.replace(/\.+$/, "");
  var trailingDot = norm !== host;
  var loopHost = norm === "localhost" || /\.localhost$/.test(norm) || /^127(?:\.\d{1,3}){3}$/.test(norm) || norm === "[::1]";
  if (u.protocol !== "https:" && !(ctx.loopback && u.protocol === "http:" && loopHost)) {
    return { ok: false, reason: "scheme_disallowed" };
  }
  if (u.username !== "" || u.password !== "") return { ok: false, reason: "invalid_url" };
  var FRAG = /^#[A-Za-z0-9._-]{1,127}$/;
  var SAFE = [
    /^\/$/,
    /^\/d\/[A-Za-z0-9_-]{22}$/,
    /^\/s\/[a-z0-9](?:[a-z0-9_-]{0,62}[a-z0-9])?$/,
    /^\/docs(?:\/[a-z0-9-]+)?$/
  ];
  function platform() {
    var p = u.pathname;
    if (p.indexOf("%") !== -1 || u.search !== "") return { ok: false, reason: "path_disallowed" };
    if (u.hash !== "" && !FRAG.test(u.hash)) return { ok: false, reason: "path_disallowed" };
    var safe = false;
    for (var i = 0; i < SAFE.length; i++) if (SAFE[i].test(p)) safe = true;
    if (!safe) return { ok: false, reason: "path_disallowed" };
    var app = new URL(ctx.appOrigin);
    return { ok: true, external: false, href: app.origin + p + u.hash, host: app.host, path: p, queryLength: 0, hash: u.hash };
  }
  if (!trailingDot && u.origin === ctx.appOrigin) return platform();
  var ch = typeof ctx.contentHost === "string" ? ctx.contentHost.toLowerCase() : "";
  if (ch !== "" && (norm === ch || norm.slice(-(ch.length + 1)) === "." + ch)) {
    // The content zone: only the framing document's OWN origin, and only an
    // on-platform path, which is rebuilt on the app origin. Never a /raw tab,
    // never another document's origin, never a ?t= bounce.
    if (!trailingDot && u.origin === ctx.docOrigin) return platform();
    return { ok: false, reason: "host_disallowed" };
  }
  if (trailingDot) return { ok: false, reason: "host_disallowed" };
  if (!ctx.loopback) {
    if (/^\d{1,3}(?:\.\d{1,3}){3}$/.test(norm) || /^\[.*\]$/.test(norm) || loopHost || norm.indexOf(".") === -1) {
      return { ok: false, reason: "host_disallowed" };
    }
  }
  if (u.href.length > 512) return { ok: false, reason: "invalid_url" };
  return {
    ok: true,
    external: true,
    href: u.href,
    host: u.host,
    path: u.pathname,
    queryLength: u.search.length > 0 ? u.search.length - 1 : 0,
    hash: u.hash
  };
}`;

/**
 * Set to `false` (here, once, for every browser — never by UA sniffing) if the
 * Safari staging test shows WebKit does not propagate a cross-origin iframe
 * click's user activation to the parent (design §9.2 step 4). The rate limits,
 * single in-flight bar, arming delay and auto-dismiss stay either way.
 */
export const REQUIRE_USER_ACTIVATION = true;

/** The confirm bar's styles, spliced into a scripted shell's `<style>` only. */
export const LINK_BAR_CSS = `
.sc-linkbar{position:fixed;left:12px;right:12px;bottom:12px;z-index:50;display:flex;flex-wrap:wrap;align-items:center;gap:10px 16px;padding:12px 14px;border-radius:8px;border:1px solid #c9b27a;background:#fffaf0;color:#2c2a27;box-shadow:0 6px 24px rgba(0,0,0,.22);font:13px/1.4 system-ui,sans-serif}
.sc-linkbar .sc-msg{flex:1 1 320px;min-width:0;display:flex;flex-direction:column;gap:3px}
.sc-linkbar .sc-msg b{font-weight:600;overflow-wrap:anywhere}
.sc-linkbar .sc-path{font:12px/1.4 ui-monospace,SFMono-Regular,Menlo,monospace;overflow-wrap:anywhere;max-height:4.2em;overflow:auto}
.sc-linkbar .sc-warn{color:#8a5a00;font-size:12px;overflow-wrap:anywhere}
.sc-linkbar .sc-acts{display:flex;gap:8px;flex:0 0 auto}
.sc-linkbar .sc-open,.sc-linkbar .sc-cancel{padding:7px 14px;border-radius:5px;font:13px/1.4 system-ui,sans-serif;text-decoration:none;cursor:pointer;border:1px solid #6b655c}
.sc-linkbar .sc-open{background:#d8d4cd;color:#6b655c;cursor:default}
.sc-linkbar .sc-open.armed{background:#1d4f8a;border-color:#1d4f8a;color:#fff;cursor:pointer}
.sc-linkbar .sc-cancel{background:#fff;color:#2c2a27}
.sc-respond .sc-msg{flex-basis:100%;gap:6px}
.sc-respond .sc-box{box-sizing:border-box;max-height:38vh;overflow:auto;padding:8px 10px;border:1px solid #c9b27a;border-radius:5px;background:#fff;white-space:pre-wrap;overflow-wrap:anywhere;unicode-bidi:plaintext}
.sc-respond .sc-acts{margin-left:auto}
@media (prefers-color-scheme:dark){
.sc-respond .sc-box{background:#201f1c;border-color:#5a4a1e}
.sc-linkbar{background:#2e2715;border-color:#5a4a1e;color:#ededea}
.sc-linkbar .sc-warn{color:#e0a850}
.sc-linkbar .sc-cancel{background:#201f1c;color:#ededea}
}
`;

/**
 * The response half of the viewer bridge (migration 0023,
 * docs/design/document-notes-design.md): a scripted document asks for something
 * to be saved as a note, the viewer SHOWS a person exactly what would be saved,
 * and only their click on the viewer's own button saves it.
 *
 * What the document may learn is deliberately one bit, and only on success. The
 * bar appears for every viewer and everything after it that isn't a save answers
 * the same `unavailable`, so a public document's script can't tell a signed-in
 * operator who declined from a visitor who dismissed the explanation.
 *
 * `slopcafeCheckResponse(d)` → `{ ok: true, body, data }` with `data` as the ONE
 * serialized string that is both displayed and sent, or `{ ok: false, reason }`.
 *
 * It runs before the gesture check, on whatever a script posts, so it must be
 * cheap for any input: `data` is serialized under a budget, because a structured
 * clone may share one array thousands of times over and a few hundred bytes of
 * message would otherwise serialize to gigabytes and freeze the viewer. Keys count
 * like values, and only what JSON itself can hold is accepted: a boxed string, for
 * one, looks like an empty object until it is serialized. Depth is
 * the server's rule, checked here so nobody confirms what will be refused (and
 * because indenting 4 KiB of brackets makes megabytes of spaces).
 */
export const RESPONSE_CHECK_SRC =
  String.raw`function slopcafeCheckResponse(d) {
  var bytes = function (s) { return new TextEncoder().encode(s).length; };
  if (typeof d.body !== "string" || d.body.length > ` +
  String(MAX_RESPONSE_BODY_BYTES) +
  String.raw`) return { ok: false, reason: typeof d.body === "string" ? "too_large" : "invalid_request" };
  var body = d.body.replace(/\r\n?/g, "\n");
  if (body.trim() === "" || /[\u0000-\u0008\u000b-\u001f\u007f-\u009f]/.test(body) || /\p{Surrogate}/u.test(body)) return { ok: false, reason: "invalid_request" };
  if (bytes(body) > ` +
  String(MAX_RESPONSE_BODY_BYTES) +
  String.raw`) return { ok: false, reason: "too_large" };
  var data = null;
  if (d.data !== undefined && d.data !== null) {
    if (typeof d.data !== "object") return { ok: false, reason: "invalid_request" };
    var max = ` +
  String(MAX_RESPONSE_DATA_BYTES) +
  String.raw`, spent = 0;
    try {
      // Charges never exceed the real cost: a byte per value, a string's or a
      // key's own length, and a key's quotes and colon. A key of "" with nothing
      // spent yet is JSON.stringify's own wrapper around the whole value. The raw
      // value is read off its holder because toJSON has already run on v.
      data = JSON.stringify(d.data, function (k) {
        var v = this[k], t = typeof v;
        if (spent > 0 && !Array.isArray(this)) spent += k.length + 3;
        spent += t === "string" ? v.length + 1 : 1;
        if (spent > max) throw new Error("too large");
        if (v !== null && t !== "string" && t !== "boolean" && !(t === "number" && isFinite(v)) &&
          !(t === "object" && (Array.isArray(v) || Object.getPrototypeOf(v) === Object.prototype))) throw new Error("not JSON");
        return v;
      });
    } catch (e) { return { ok: false, reason: spent > max ? "too_large" : "invalid_request" }; }
    if (typeof data !== "string" || !/^[\[{]/.test(data)) return { ok: false, reason: "invalid_request" };
    if (bytes(data) > max) return { ok: false, reason: "too_large" };
    var within = function (v, depth) {
      if (typeof v !== "object" || v === null) return true;
      return depth > 0 && Object.keys(v).every(function (k) { return within(v[k], depth - 1); });
    };
    if (!within(JSON.parse(data), ` +
  String(MAX_NOTE_DATA_DEPTH) +
  String.raw`)) return { ok: false, reason: "invalid_request" };
  }
  return { ok: true, body: body, data: data };
}`;

const RESPOND_SRC =
  RESPONSE_CHECK_SRC +
  String.raw`
  var HIDDEN = /` +
  HIDDEN_CHARS_SRC +
  String.raw`/gu;
  function reveal(s) {
    return s.replace(HIDDEN, function (c) {
      var h = c.codePointAt(0).toString(16).toUpperCase();
      while (h.length < 4) h = "0" + h;
      return "[U+" + h + "]";
    });
  }
  function respondReply(reqId, ok, reason) {
    var m = { type: "viewer:respond-result", ok: ok };
    if (reqId) m.reqId = reqId;
    if (reason) m.reason = reason;
    send(m);
  }
  function save(path, version, r) {
    var m = /(?:^|;\s*)awh_csrf=([^;]*)/.exec(document.cookie);
    var ctl = new AbortController();
    var t = setTimeout(function () { ctl.abort(); }, 15000);
    var payload = '{"version":' + version + ',"body":' + JSON.stringify(r.body) + (r.data === null ? "" : ',"data":' + r.data) + "}";
    return fetch(path, {
      method: "POST",
      credentials: "same-origin",
      redirect: "error",
      headers: { "content-type": "application/json", "x-csrf-token": m ? m[1] : "" },
      body: payload,
      signal: ctl.signal
    }).then(function (res) {
      clearTimeout(t);
      if (res.status === 201) return null;
      if (res.status === 401 || res.status === 403) return "Your session has ended. Sign in again, then retry.";
      if (res.status === 409) return "This document holds as many notes as it can. Delete some on its Manage page.";
      return "The server did not accept it (" + res.status + ").";
    }, function () { clearTimeout(t); return "The server could not be reached."; });
  }
  function showRespondBar(r, reqId) {
    var path = f.getAttribute("data-respond") || "";
    var version = f.getAttribute("data-version") || "";
    var can = /^\/d\/[A-Za-z0-9_-]{22}\/respond$/.test(path) && /^[1-9]\d*$/.test(version);
    var b = node("div", "sc-linkbar sc-respond", null);
    b.setAttribute("role", "alertdialog");
    b.setAttribute("aria-label", can ? "Save a response from this document" : "Response not saved");
    var msg = node("div", "sc-msg", null);
    var box = null, hint = null;
    if (can) {
      msg.appendChild(node("b", null, "Save this response to your notes?"));
      msg.appendChild(node("span", null, "The document wrote everything in the box. Agents will be able to read it. Save it only if it says what you mean."));
      var shown = reveal(r.body);
      if (r.data !== null) shown += "\n\nData:\n" + reveal(JSON.stringify(JSON.parse(r.data), null, 2));
      box = node("div", "sc-box", shown);
      box.setAttribute("role", "region");
      box.setAttribute("aria-label", "What will be saved");
      box.setAttribute("dir", "auto");
      box.tabIndex = 0;
      msg.appendChild(box);
      hint = node("span", "sc-warn", shown.length + " characters, " + shown.split("\n").length + " lines.");
      msg.appendChild(hint);
    } else {
      msg.appendChild(node("b", null, "This response can't be saved here"));
      msg.appendChild(node("span", null, "Only this site's signed-in operator can save a response, from the document's own page. Nothing was sent."));
    }
    b.appendChild(msg);
    var acts = node("div", "sc-acts", null);
    var s = node("button", "sc-open", "Save");
    s.type = "button";
    s.setAttribute("aria-disabled", "true");
    var c = node("button", "sc-cancel", can ? "Don't save" : "Dismiss");
    c.type = "button";
    if (can) acts.appendChild(s);
    acts.appendChild(c);
    b.appendChild(acts);
    var waited = false, read = false, armed = false, busy = false, done = false, armT = 0, killT = 0;
    function onKey(e) { if (e.key === "Escape" && !busy) close(); }
    function answer(ok, reason) { if (done) return; done = true; respondReply(reqId, ok, reason); }
    function close() {
      clearTimeout(armT);
      clearTimeout(killT);
      document.removeEventListener("keydown", onKey, true);
      window.removeEventListener("blur", cool);
      window.removeEventListener("focus", warm);
      // Give the keyboard back, unless the reader has already moved on.
      var held = b.contains(document.activeElement);
      if (b.parentNode) b.parentNode.removeChild(b);
      if (held) f.focus();
      bar = null;
      answer(false, "unavailable");
    }
    // A native popup (an open <select> list) is the one thing the document can
    // draw over this bar, and its text is the author's. Opening one takes focus
    // into the frame, so Save disarms on blur and only arms again after the
    // popup is gone and the bar has been in front for the full delay.
    function cool() {
      if (busy || done) return;
      clearTimeout(armT);
      armT = 0;
      waited = armed = false;
      s.setAttribute("aria-disabled", "true");
      s.className = "sc-open";
    }
    function warm() {
      if (busy || done || waited) return;
      clearTimeout(armT);
      armT = setTimeout(function () { waited = true; arm(); }, 700);
    }
    function arm() {
      if (!can || busy || armed) return;
      if (box.scrollHeight - box.clientHeight - box.scrollTop > 4) {
        if (!read) hint.textContent = shown.length + " characters, " + shown.split("\n").length + " lines. Scroll to the end to save.";
      } else read = true;
      if (!waited || !read) return;
      armed = true;
      s.removeAttribute("aria-disabled");
      s.className = "sc-open armed";
    }
    s.addEventListener("click", function () {
      if (busy || done) return;
      if (!armed) { if (armT === 0) warm(); return; }
      busy = true;
      clearTimeout(killT);
      s.setAttribute("aria-disabled", "true");
      s.className = "sc-open";
      s.textContent = "Saving…";
      save(path, version, r).then(function (problem) {
        busy = false;
        armed = false;
        while (msg.children.length) msg.removeChild(msg.children[0]);
        msg.setAttribute("role", "status");
        msg.appendChild(node("b", null, problem === null ? "Saved to this document's notes" : "Not saved"));
        if (problem !== null) msg.appendChild(node("span", null, problem));
        c.textContent = "Close";
        // Save is about to go, and focus with it.
        if (b.contains(document.activeElement)) c.focus();
        acts.removeChild(s);
        answer(problem === null, problem === null ? null : "unavailable");
        killT = setTimeout(close, problem === null ? 4000 : 20000);
      });
    });
    c.addEventListener("click", function () { if (!busy) close(); });
    document.addEventListener("keydown", onKey, true);
    if (box) box.addEventListener("scroll", arm);
    window.addEventListener("blur", cool);
    window.addEventListener("focus", warm);
    warm();
    killT = setTimeout(close, 120000);
    bar = b;
    document.body.appendChild(b);
    arm();
    c.focus();
  }
  function onRespond(d) {
    var reqId = typeof d.reqId === "string" && REQ.test(d.reqId) ? d.reqId : null;
    var r = slopcafeCheckResponse(d);
    if (!r.ok) { respondReply(reqId, false, r.reason); return; }
    var no = refuse();
    if (no) { respondReply(reqId, false, no); return; }
    showRespondBar(r, reqId);
  }`;

/**
 * The viewer half, appended to `/shell.js`. Inert unless a live scripted shell
 * put `data-doc-origin` on its iframe.
 */
export const VIEWER_BRIDGE_SCRIPT =
  String.raw`(function(){
  var f = document.querySelector("iframe[data-doc-origin]");
  if (!f) return;
  var DOC = f.getAttribute("data-doc-origin") || "";
  if (!/^https?:\/\/[A-Za-z0-9.-]+(?::\d{1,5})?$/.test(DOC)) return;
  var CTX = {
    appOrigin: window.location.origin,
    docOrigin: DOC,
    contentHost: f.getAttribute("data-content-host") || "",
    loopback: /^(?:localhost|127\.0\.0\.1|\[::1\])$/.test(window.location.hostname)
  };
  var NS = "slopcafe.viewer";
  var FRAG = /^#[A-Za-z0-9._-]{1,127}$/;
  var REQ = /^[A-Za-z0-9_-]{1,64}$/;
  var NEED_ACTIVATION = ` +
  String(REQUIRE_USER_ACTIVATION) +
  String.raw`;
  var lastOpen = 0, opens = [], lastFrag = 0, frags = [], bar = null;
  ` +
  LINK_VALIDATOR_SRC +
  "\n  " +
  RESPOND_SRC +
  String.raw`
  function send(m) { m.ns = NS; m.v = 1; try { f.contentWindow.postMessage(m, DOC); } catch (e) {} }
  function viewerHash() { var h = window.location.hash; return FRAG.test(h) ? h : ""; }
  function hello() { send({ type: "viewer:hello", capabilities: { openLink: true, fragmentSync: true, respond: true }, fragment: viewerHash() }); }
  function activated() {
    if (!NEED_ACTIVATION) return true;
    var ua = navigator.userActivation;
    return !ua || ua.isActive === true;
  }
  function room(list, now, max, span) { while (list.length && now - list[0] > span) list.shift(); return list.length < max; }
  function reply(reqId, ok, reason) {
    var m = { type: "viewer:open-link-result", ok: ok };
    if (reqId) m.reqId = reqId;
    if (reason) m.reason = reason;
    send(m);
  }
  function node(tag, cls, text) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text !== null && text !== undefined) e.textContent = text;
    return e;
  }
  function showBar(r, reqId) {
    var b = node("div", "sc-linkbar", null);
    b.setAttribute("role", "alertdialog");
    b.setAttribute("aria-label", r.external ? "Leaving Slopcafe" : "Open on Slopcafe");
    var msg = node("div", "sc-msg", null);
    if (r.external) {
      msg.appendChild(node("b", null, "Leaving Slopcafe for " + r.host));
      msg.appendChild(node("span", "sc-path", r.path));
      if (r.queryLength > 0) msg.appendChild(node("span", "sc-warn", "Query string: " + r.queryLength + " chars — check nothing private is attached."));
      if (r.hash) msg.appendChild(node("span", "sc-warn", "Fragment (" + (r.hash.length - 1) + " chars): " + r.hash));
    } else {
      msg.appendChild(node("b", null, "Open " + r.path + r.hash + " on Slopcafe"));
    }
    b.appendChild(msg);
    var acts = node("div", "sc-acts", null);
    var a = node("a", "sc-open", "Open in new tab");
    a.href = r.href;
    a.target = "_blank";
    a.rel = "noopener noreferrer";
    a.setAttribute("aria-disabled", "true");
    a.tabIndex = -1;
    var c = node("button", "sc-cancel", "Cancel");
    c.type = "button";
    acts.appendChild(a);
    acts.appendChild(c);
    b.appendChild(acts);
    var armed = false, done = false, armT = 0, killT = 0;
    function onKey(e) { if (e.key === "Escape") finish(false, "cancelled"); }
    function finish(ok, reason) {
      if (done) return;
      done = true;
      clearTimeout(armT);
      clearTimeout(killT);
      document.removeEventListener("keydown", onKey, true);
      // Give the keyboard back, unless the reader has already moved on.
      var held = b.contains(document.activeElement);
      if (b.parentNode) b.parentNode.removeChild(b);
      if (held) f.focus();
      bar = null;
      reply(reqId, ok, reason);
    }
    a.addEventListener("click", function (e) {
      if (!armed) { e.preventDefault(); return; }
      setTimeout(function () { finish(true, null); }, 0);
    });
    a.addEventListener("keydown", function (e) {
      if (!armed && (e.key === "Enter" || e.key === " ")) e.preventDefault();
    });
    c.addEventListener("click", function () { finish(false, "cancelled"); });
    document.addEventListener("keydown", onKey, true);
    armT = setTimeout(function () {
      armed = true;
      a.removeAttribute("aria-disabled");
      a.tabIndex = 0;
      a.className = "sc-open armed";
    }, 700);
    killT = setTimeout(function () { finish(false, "timeout"); }, 30000);
    bar = b;
    document.body.appendChild(b);
    c.focus();
  }
  // Shared by links and responses: one bar at a time, one budget for both.
  function refuse() {
    if (!activated()) return "no_user_activation";
    if (bar) return "busy";
    var now = Date.now();
    if (now - lastOpen < 1000 || !room(opens, now, 5, 60000)) return "rate_limited";
    lastOpen = now;
    opens.push(now);
    return null;
  }
  function onOpen(d) {
    var reqId = typeof d.reqId === "string" && REQ.test(d.reqId) ? d.reqId : null;
    var r = slopcafeValidateLink(d.url, CTX);
    if (!r.ok) { reply(reqId, false, r.reason); return; }
    var no = refuse();
    if (no) { reply(reqId, false, no); return; }
    showBar(r, reqId);
  }
  function onFrag(d) {
    var h = d.fragment;
    if (typeof h !== "string" || (h !== "" && !FRAG.test(h))) return;
    if (!activated()) return;
    var now = Date.now();
    if (now - lastFrag < 250 || !room(frags, now, 20, 60000)) return;
    lastFrag = now;
    frags.push(now);
    if (h === window.location.hash) return;
    history.replaceState(null, "", window.location.pathname + window.location.search + h);
  }
  window.addEventListener("message", function (e) {
    if (e.source !== f.contentWindow || e.origin !== DOC) return;
    var d = e.data;
    if (!d || typeof d !== "object" || Array.isArray(d) || d.ns !== NS || d.v !== 1 || typeof d.type !== "string") return;
    if (d.type === "doc:ready") hello();
    else if (d.type === "doc:open-link") onOpen(d);
    else if (d.type === "doc:respond") onRespond(d);
    else if (d.type === "doc:set-fragment") onFrag(d);
  });
  window.addEventListener("hashchange", function () { send({ type: "viewer:set-fragment", fragment: viewerHash() }); });
  f.addEventListener("load", hello);
  hello();
  var reset = document.querySelector("a[data-reset]");
  if (reset) {
    reset.addEventListener("click", function (e) {
      e.preventDefault();
      var menu = document.querySelector("details.menu");
      if (menu) menu.removeAttribute("open");
      var live = f.getAttribute("src") || "";
      // replace(), not the src attribute: each src change is a stop on the Back button.
      var go = function (url) { f.contentWindow.location.replace(url); };
      f.addEventListener("load", function back() {
        f.removeEventListener("load", back);
        // A private frame's address carries a token that expires in minutes, so
        // only a fresh viewer page can bring that document back.
        if (live.indexOf("?t=") !== -1) window.location.reload(); else go(live);
      });
      go(reset.getAttribute("href"));
    });
  }
})();
`;

/** In-frame runtime, as a fixed source with one placeholder for the viewer origin. */
const PRELUDE_SRC = String.raw`(function(){
"use strict";
var VIEWER = __SLOPCAFE_VIEWER_ORIGIN__;
var NS = "slopcafe.viewer";
var FRAG = /^#[A-Za-z0-9._-]{1,127}$/;
try { Object.defineProperty(Document.prototype, "cookie", { configurable: false, enumerable: true, get: function () { return ""; }, set: function () {} }); } catch (e) {}
try { Object.defineProperty(window, "cookieStore", { configurable: false, enumerable: false, writable: false, value: undefined }); } catch (e) {}
var caps = { openLink: false, fragmentSync: false, respond: false };
var seen = false, waiters = [], pending = {}, seq = 0, listeners = [], last = null;
function post(m) { m.ns = NS; m.v = 1; try { window.parent.postMessage(m, VIEWER); } catch (e) {} }
function snapshot() { return Object.freeze({ openLink: caps.openLink, fragmentSync: caps.fragmentSync, respond: caps.respond }); }
function goTo(h) {
  if (h !== "" && !FRAG.test(h)) return;
  last = h;
  var run = function () {
    if (h !== "") { var t = document.getElementById(h.slice(1)); if (t && t.scrollIntoView) t.scrollIntoView(); }
    for (var i = 0; i < listeners.length; i++) { try { listeners[i](h); } catch (e) {} }
  };
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", run); else run();
}
window.addEventListener("message", function (e) {
  if (e.source !== window.parent || e.origin !== VIEWER) return;
  var d = e.data;
  if (!d || typeof d !== "object" || d.ns !== NS || d.v !== 1) return;
  if (d.type === "viewer:hello") {
    var c = d.capabilities || {};
    caps.openLink = c.openLink === true;
    caps.fragmentSync = c.fragmentSync === true;
    caps.respond = c.respond === true;
    var first = !seen;
    seen = true;
    if (first && typeof d.fragment === "string" && d.fragment !== "") goTo(d.fragment);
    var w = waiters; waiters = [];
    for (var i = 0; i < w.length; i++) w[i](snapshot());
  } else if ((d.type === "viewer:open-link-result" || d.type === "viewer:respond-result") && typeof d.reqId === "string" && Object.prototype.hasOwnProperty.call(pending, d.reqId)) {
    var r = pending[d.reqId];
    delete pending[d.reqId];
    r({ ok: d.ok === true, reason: typeof d.reason === "string" ? d.reason : undefined });
  } else if (d.type === "viewer:set-fragment" && typeof d.fragment === "string") {
    goTo(d.fragment);
  }
});
function openLink(url) {
  return new Promise(function (res) {
    var id = "l" + (++seq);
    pending[id] = res;
    post({ type: "doc:open-link", url: String(url), reqId: id });
    setTimeout(function () { if (pending[id]) { delete pending[id]; res({ ok: false, reason: "timeout" }); } }, 35000);
  });
}
function respond(input) {
  return ready().then(function (c) {
    if (!c.respond) return { ok: false, reason: "unavailable" };
    var data;
    try { data = input.data === undefined || input.data === null ? null : JSON.parse(JSON.stringify(input.data)); } catch (e) { return { ok: false, reason: "invalid_request" }; }
    if (!input || typeof input.body !== "string") return { ok: false, reason: "invalid_request" };
    return new Promise(function (res) {
      var id = "r" + (++seq);
      pending[id] = res;
      post({ type: "doc:respond", body: input.body, data: data, reqId: id });
      setTimeout(function () { if (pending[id]) { delete pending[id]; res({ ok: false, reason: "unavailable" }); } }, 150000);
    });
  });
}
function setFragment(h) {
  if (typeof h !== "string" || (h !== "" && !FRAG.test(h))) return false;
  last = h;
  post({ type: "doc:set-fragment", fragment: h });
  return true;
}
function ready() {
  return new Promise(function (res) {
    if (seen) { res(snapshot()); return; }
    waiters.push(res);
    setTimeout(function () { var i = waiters.indexOf(res); if (i !== -1) { waiters.splice(i, 1); res(snapshot()); } }, 3000);
  });
}
var api = {
  version: 1,
  openLink: openLink,
  respond: respond,
  setFragment: setFragment,
  ready: ready,
  onFragmentChange: function (cb) { if (typeof cb === "function") listeners.push(cb); }
};
Object.defineProperty(api, "capabilities", { enumerable: true, get: snapshot });
try { Object.defineProperty(window, "slopcafe", { value: Object.freeze(api), writable: false, configurable: false, enumerable: true }); } catch (e) {}
document.addEventListener("click", function (e) {
  if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
  var n = e.target;
  while (n && n.nodeType !== 1) n = n.parentNode;
  var a = n && n.closest ? n.closest("a[href]") : null;
  if (!a) return;
  var raw = a.getAttribute("href") || "";
  if (raw.charAt(0) === "#") return;
  var u;
  try { u = new URL(a.href); } catch (x) { return; }
  if (u.origin === location.origin && u.pathname === location.pathname && u.search === location.search) return;
  var onPlatform = u.origin === location.origin && /^\/(?:d|s|docs)(?:\/|$)/.test(u.pathname);
  if (u.protocol !== "https:" && !onPlatform) return;
  e.preventDefault();
  openLink(u.href);
});
window.addEventListener("hashchange", function () {
  if (!caps.fragmentSync) return;
  var h = location.hash;
  if (h === last || (h !== "" && !FRAG.test(h))) return;
  last = h;
  post({ type: "doc:set-fragment", fragment: h });
});
post({ type: "doc:ready" });
document.addEventListener("DOMContentLoaded", function () { post({ type: "doc:ready" }); });
})();`;

/**
 * The bytes prepended to every scripted `/raw` render on a content origin, in
 * the ORDER the design requires (§9.2): `<!doctype html>` FIRST — a `<script>`
 * ahead of the doctype would drop the document into quirks mode and the
 * doctype in the stored bytes would be ignored — then the runtime prelude. A
 * Markdown source's reader theme follows this (without its own doctype).
 *
 * `appOrigin` is the validated APP_ORIGIN (`ParsedOrigin.origin`); it is still
 * JSON-encoded with `<` escaped so nothing in it can close the script element.
 */
export function scriptedPrelude(appOrigin: string): string {
  const literal = JSON.stringify(appOrigin).replace(/</g, "\\u003c");
  return `<!doctype html>\n<script>${PRELUDE_SRC.replace("__SLOPCAFE_VIEWER_ORIGIN__", () => literal)}</script>\n`;
}
