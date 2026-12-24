// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Shared plumbing for the real-browser checks (scripts/run-browser-checks.sh):
 * the check recorder, the Worker's HTTP client, the network canary, and browser
 * launch. Suites live in ./suites; fixtures in ./fixtures.mjs.
 *
 * TOPOLOGY. The Worker runs under `wrangler dev --local-protocol https` with
 * production-shaped origins — `https://slopcafe.example` for the app and
 * `https://<label>.slopcafe-docs.example` for documents — and Chromium's
 * `--host-resolver-rules` sends both to the local port. That matters: on the
 * loopback pair the curl suites use (`127.0.0.1` / `*.localhost`), `localhost`
 * acts as a public suffix, so sibling documents are cross-SITE and a parent
 * `Domain=` cookie is refused by the browser itself; cookies are not `Secure`;
 * and the link validator takes its loopback exceptions. Every OTHER hostname
 * resolves to the canary, never to the network.
 *
 * READING RESULTS WITHOUT CONTAMINATING THEM. Playwright's `evaluate` (and
 * every locator read, which is an evaluate) runs with a user gesture, and a
 * gesture inside a frame activates its ancestors. So anything about "without a
 * gesture" must be observed through `console.log("@@name {json}")` lines
 * (`Marks`), and no evaluate may touch the page first.
 */

import { execFileSync } from "node:child_process";
import dgram from "node:dgram";
import fs from "node:fs";
import http from "node:http";
import https from "node:https";
import net from "node:net";
import { createRequire } from "node:module";
import path from "node:path";
import { createSecureContext } from "node:tls";

export const APP = "https://slopcafe.example";
export const CONTENT_HOST = "slopcafe-docs.example";
/** Hosts under this name exist only on the canary. */
export const EVIL = "evil.example";

/** Playwright, or null when this machine doesn't have it (never a dependency). */
export function loadPlaywright() {
  try {
    return createRequire(import.meta.url)("playwright");
  } catch {
    return null;
  }
}

// ── checks ───────────────────────────────────────────────────────────────────

export class Checks {
  constructor(filter) {
    this.pass = 0;
    this.failed = [];
    this.notes = [];
    this.filter = filter ? new RegExp(filter, "i") : null;
  }
  wants(suite) {
    return !this.filter || this.filter.test(suite);
  }
  ok(name, cond, detail) {
    if (cond) {
      this.pass++;
      console.log(`ok   ${name}`);
    } else {
      this.failed.push(name);
      console.log(`FAIL ${name}`);
      if (detail !== undefined) console.log(`       ${typeof detail === "string" ? detail : JSON.stringify(detail)}`);
    }
    return Boolean(cond);
  }
  eq(name, got, want) {
    const g = JSON.stringify(got);
    const w = JSON.stringify(want);
    return this.ok(name, g === w, `want: ${w}\n       got:  ${g}`);
  }
  /** Something observed and worth recording that is not a pass/fail claim. */
  note(name, detail) {
    this.notes.push(name);
    console.log(`note ${name}: ${typeof detail === "string" ? detail : JSON.stringify(detail)}`);
  }
}

// ── the Worker ───────────────────────────────────────────────────────────────

/** HTTP client for the local Worker, addressing it as the app origin. */
export class Api {
  constructor(port, operatorToken) {
    this.port = port;
    this.operatorToken = operatorToken;
  }
  request(method, urlPath, { headers = {}, body = null, host = new URL(APP).host } = {}) {
    return new Promise((resolve, reject) => {
      const req = https.request(
        {
          host: "127.0.0.1",
          port: this.port,
          method,
          path: urlPath,
          headers: { host, ...headers, ...(body === null ? {} : { "content-length": Buffer.byteLength(body) }) },
          rejectUnauthorized: false,
        },
        (res) => {
          const chunks = [];
          res.on("data", (c) => chunks.push(c));
          res.on("end", () => resolve({ status: res.statusCode, headers: res.headers, text: Buffer.concat(chunks).toString("utf8") }));
        },
      );
      req.on("error", reject);
      if (body !== null) req.write(body);
      req.end();
    });
  }
  async json(method, urlPath, body, { token = this.operatorToken, expect } = {}) {
    const res = await this.request(method, urlPath, {
      headers: { authorization: `Bearer ${token}`, "content-type": "application/json" },
      body: body === undefined ? null : JSON.stringify(body),
    });
    if (expect !== undefined && res.status !== expect) {
      throw new Error(`${method} ${urlPath}: wanted ${expect}, got ${res.status} ${res.text.slice(0, 300)}`);
    }
    return { status: res.status, body: res.text ? JSON.parse(res.text) : null };
  }
}

// ── the canary ───────────────────────────────────────────────────────────────

/**
 * Where every hostname that isn't the Worker resolves. It records, by hostname,
 * each TLS handshake (SNI — a `preconnect` gets no further), HTTP request,
 * WebSocket upgrade, plus UDP datagrams. A vector that
 * leaves no record here did not leave the browser.
 *
 * It also SERVES: `/battery` returns whatever `setBattery` was given, with no
 * CSP — the positive control proving each vector works when nothing stops it.
 */
export class Canary {
  constructor(port, dir) {
    this.port = port;
    this.dir = dir;
    this.hits = [];
    this.battery = "";
    this.sockets = new Set();
  }
  async start() {
    const key = path.join(this.dir, "canary.key");
    const cert = path.join(this.dir, "canary.crt");
    execFileSync("openssl", [
      "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "2", "-subj", `/CN=${EVIL}`,
      "-addext", `subjectAltName=DNS:${EVIL},DNS:*.${EVIL}`, "-keyout", key, "-out", cert,
    ], { stdio: "ignore" });
    const onRequest = (req, res) => {
      const host = (req.headers.host ?? "").split(":")[0];
      this.hits.push({ kind: "request", host, method: req.method, url: req.url });
      res.setHeader("access-control-allow-origin", "*");
      if (req.url.startsWith("/battery")) {
        res.setHeader("content-type", "text/html; charset=utf-8");
        res.end(this.battery);
        return;
      }
      if (/\.bin$/.test(req.url)) res.setHeader("content-disposition", "attachment");
      const type = /\.js$/.test(req.url) ? "text/javascript" : /\.css$/.test(req.url) ? "text/css" : /\.svg$/.test(req.url) ? "image/svg+xml" : "text/html";
      res.setHeader("content-type", type);
      res.end(type === "text/html" ? "<title>canary</title>canary" : "");
    };
    const onUpgrade = (req, socket) => {
      this.hits.push({ kind: "upgrade", host: (req.headers.host ?? "").split(":")[0], url: req.url });
      socket.destroy();
    };
    const pem = { key: fs.readFileSync(key), cert: fs.readFileSync(cert) };
    const secure = createSecureContext(pem);
    const tls = https.createServer({
      ...pem,
      // The ClientHello itself: a client that then rejects our certificate (a
      // `preconnect` does) has still told us the hostname.
      SNICallback: (servername, cb) => {
        this.hits.push({ kind: "tls", host: servername });
        cb(null, secure);
      },
    }, onRequest);
    const plain = http.createServer(onRequest);
    tls.on("upgrade", onUpgrade);
    plain.on("upgrade", onUpgrade);
    tls.on("tlsClientError", () => {});
    // One port for both: a TLS ClientHello starts with 0x16.
    this.server = net.createServer((socket) => {
      this.sockets.add(socket);
      socket.on("close", () => this.sockets.delete(socket));
      socket.on("error", () => {});
      socket.once("data", (first) => {
        socket.pause();
        socket.unshift(first);
        (first[0] === 0x16 ? tls : plain).emit("connection", socket);
        process.nextTick(() => socket.resume());
      });
    });
    await new Promise((resolve, reject) => this.server.once("error", reject).listen(this.port, "127.0.0.1", resolve));
    // WebRTC reaches an address, not a hostname: one UDP port per vector.
    this.udp = [];
    for (const [offset, name] of ["webrtc", "webrtc-blank-iframe"].entries()) {
      const u = dgram.createSocket("udp4");
      u.on("message", () => this.hits.push({ kind: "udp", host: name }));
      await new Promise((resolve, reject) => u.once("error", reject).bind(this.port + offset, "127.0.0.1", resolve));
      this.udp.push(u);
    }
  }
  setBattery(html) {
    this.battery = html;
  }
  /** Distinct kinds recorded for one exact hostname. */
  kinds(host) {
    return [...new Set(this.hits.filter((h) => h.host === host).map((h) => h.kind))].sort();
  }
  /** Every hostname under `suffix` that was contacted. */
  hostsUnder(suffix) {
    return [...new Set(this.hits.map((h) => h.host).filter((h) => h.endsWith(suffix)))].sort();
  }
  /** What a battery vector left behind since `from` (an earlier `hits.length`). */
  since(from, prefix, vector) {
    const host = `${prefix}-${vector}.${EVIL}`;
    return [...new Set(this.hits.slice(from).filter((h) => h.host === host || h.host === vector).map((h) => h.kind))].sort();
  }
  stop() {
    for (const s of this.sockets) s.destroy();
    this.server?.close();
    for (const u of this.udp ?? []) u.close();
  }
}

// ── the browser ──────────────────────────────────────────────────────────────

/** Proxy variables would route the fake hostnames out of the machine. */
function envWithoutProxy() {
  const env = { ...process.env };
  for (const k of Object.keys(env)) if (/^(https?|all|no)_proxy$/i.test(k)) delete env[k];
  return env;
}

/**
 * Launch options shared by both kinds of browser the checks use.
 *
 *   `launch`         one browser, many incognito-like contexts (fast);
 *   `launchProfile`  an ORDINARY profile, one context. Chromium never acts on
 *                    connection hints (`preconnect`, `dns-prefetch`) off the
 *                    record, so "does the network stay silent" has to be asked
 *                    of the kind of profile a reader really has.
 */
function launchOptions({ port, canaryPort, args = [], mapAll = true }) {
  const rules = [`MAP ${new URL(APP).host} 127.0.0.1:${port}`, `MAP *.${CONTENT_HOST} 127.0.0.1:${port}`, `MAP ${CONTENT_HOST} 127.0.0.1:${port}`];
  if (mapAll) rules.push(`MAP * 127.0.0.1:${canaryPort}`);
  else for (const h of ["google.com", "googleapis.com", "gvt1.com", "gstatic.com"]) rules.push(`MAP ${h} ~NOTFOUND`, `MAP *.${h} ~NOTFOUND`);
  return {
    // The full browser, not Playwright's cut-down headless shell.
    channel: "chromium",
    // Playwright's default, and another thing that switches hints off.
    ignoreDefaultArgs: ["--disable-background-networking"],
    env: envWithoutProxy(),
    args: ["--no-proxy-server", "--force-device-scale-factor=2", "--window-size=1180,850", `--host-resolver-rules=${rules.join(",")}`, ...args],
  };
}

// The window's own size and a REAL 2x scale (launchOptions). Playwright's emulated
// `deviceScaleFactor` paints only the top half of a cross-site iframe.
export const CONTEXT_OPTIONS = { ignoreHTTPSErrors: true, viewport: null };

export const launch = (browserType, opts) => browserType.launch(launchOptions(opts));

export const launchProfile = (browserType, dir, opts) =>
  browserType.launchPersistentContext(fs.mkdtempSync(path.join(dir, "profile-")), { ...launchOptions(opts), ...CONTEXT_OPTIONS });

/** `console.log("@@name {json}")` lines from every frame of a page. */
export class Marks {
  constructor(page) {
    this.page = page;
    this.all = [];
    this.errors = [];
    page.on("console", (m) => {
      const t = m.text();
      const hit = /^@@(\S+) ?(.*)$/s.exec(t);
      if (!hit) {
        if (m.type() === "error" || m.type() === "warning") this.errors.push(t);
        return;
      }
      let value = null;
      try {
        value = hit[2] === "" ? null : JSON.parse(hit[2]);
      } catch {
        value = hit[2];
      }
      this.all.push({ name: hit[1], value });
    });
  }
  get(name) {
    return this.all.filter((m) => m.name === name).map((m) => m.value);
  }
  async wait(name, { count = 1, timeout = 8000 } = {}) {
    const end = Date.now() + timeout;
    while (Date.now() < end) {
      const got = this.get(name);
      if (got.length >= count) return got[count - 1];
      await sleep(50);
    }
    throw new Error(`no console mark "${name}" (#${count}) within ${timeout} ms; saw ${JSON.stringify(this.all.map((m) => m.name))}`);
  }
}

export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

/**
 * Wait for a viewer bar's button to arm by itself. `false` if it didn't within
 * `ms`; then ask `clickWentUnder` why.
 */
export const armsAlone = (armed, ms = 3000) => armed.waitFor({ timeout: ms }).then(() => true, () => false);

/**
 * A forced click on a bar's button, made the moment the bar opened, can land in
 * the document under the bar instead. The browser decides which frame gets a
 * click from the last picture it drew, and on a busy machine that picture may
 * not have the bar in it yet. The document then has the focus, and the button
 * rightly stays off until the bar is pressed.
 *
 * `true` if that is what happened: click again. `false` if the button was only
 * slow and has armed now. Any other state throws, and says what the page held.
 */
export async function clickWentUnder(page, armed) {
  const state = await page.evaluate(() => {
    const a = document.activeElement, o = document.querySelector(".sc-linkbar .sc-open");
    return { frame: a instanceof HTMLIFrameElement, active: a && `${a.tagName}.${a.className}`, button: o && `${o.className}|${o.getAttribute("aria-disabled")}`, hasFocus: document.hasFocus(), visible: document.visibilityState };
  });
  if (state.frame) {
    console.log("note a click meant for a bar's button went to the document under it; clicking again");
    return true;
  }
  if (await armsAlone(armed, 10000)) return false;
  throw new Error(`a bar's button did not arm, and the document does not have the focus: ${JSON.stringify(state)}`);
}

/** The document frame of a viewer page: its Playwright Frame. */
export async function docFrame(page) {
  const handle = await page.waitForSelector("iframe");
  const frame = await handle.contentFrame();
  await frame.waitForLoadState("load");
  return frame;
}
