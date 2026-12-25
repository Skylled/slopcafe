// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Per-document content origins (QL-871, docs/design/content-domain-design.md
 * §4.2, §6, §8) — the OUTERMOST host dispatcher and the content-origin branch.
 *
 *   withContentOrigin(withAudit(wrapWithOAuth(withCors(withHeadSupport(innerHandler)))))
 *
 * It sits outside the OAuth provider and `withCors` because both answer some
 * paths before `innerHandler` would ever see them (`/mcp`, `/token`,
 * `/register`, the OAuth `.well-known` docs, CORS preflights). A content host
 * must never reach ANY of that, so the host decision has to come first.
 *
 * ── Dispatch by config mode (src/content-origin.ts ladder) ──────────────────
 *   single   (`CONTENT_ORIGIN` unset) → straight pass-through to the app stack.
 *            Zero behavior change: every host gets today's Worker.
 *   multi    (rung 2) →
 *              host === APP_ORIGIN host            → app stack
 *              <26-char label>.<content host>      → `contentHandler` (GET only)
 *              bare <content host> (the apex)      → GET 302 → APP_ORIGIN/, else 404
 *              anything else (workers.dev, preview URLs, www., a.b., bad labels,
 *              trailing dots, wrong ports)          → opaque 404
 *   invalid  (`CONTENT_ORIGIN` set but unusable) → "serve no content host": only
 *            an exact, parseable `APP_ORIGIN` host that is not itself under the
 *            content hostname reaches the app stack (which then behaves as
 *            single-domain, since every app-side reader sees a non-multi
 *            config); every other host is an opaque 404. Falling back to
 *            single-domain dispatch instead would hand a wildcard-routed
 *            `*.slopcafe.tech` request the whole app surface.
 *
 * ── The content branch ─────────────────────────────────────────────────────
 * Anonymous by construction: it never reads `Authorization` or `Cookie`, never
 * sets a cookie, runs no OAuth and no CORS, and has no `withHeadSupport` (HEAD
 * never carries `Sec-Fetch-Dest: iframe`, so it would fail the gate anyway).
 * In order, before any D1 read:
 *   1. a `Service-Worker` request header → 404 (no SW script is ever served);
 *   2. non-GET → 404;
 *   3. `/d/:id/raw` and `/d/:id/v/:n/raw`: host-to-path binding —
 *      `timingSafeEqual(hostLabel, docOriginLabel(id))` — so document A's
 *      origin can never serve document B's bytes;
 *   4. the framed-only gate (`Sec-Fetch-Dest`): `iframe` → continue;
 *      `document` → syntactic 302 to the viewer on APP_ORIGIN with the query
 *      (`?t=`) stripped; anything else or absent → 404. `Vary: Sec-Fetch-Dest`
 *      on every branch;
 *   5. (version route) the `"version"` capability token.
 * Then D1 (revoked → 404; public → served version, any `?t=` ignored; private
 * → `"live"` token naming exactly the version to serve), then `If-None-Match`,
 * then R2. Every refusal is the same opaque `notFound()` as a missing doc.
 *
 * Other paths: `/s/*`, `/docs`, `/docs/*` and any `/d/*` not ending in `/raw`
 * 302 to the same path on APP_ORIGIN (relative on-platform links inside a
 * document resolve against the document's origin, so without this every
 * cross-document link would 404). Purely syntactic, no D1, origin-checked.
 * Everything else → 404. `GET /d/:id/reset` (the saved-data reset, QL-871 PR
 * 4a) is matched BEFORE that redirect: host-bound, framed-only, no D1, and it
 * answers `Clear-Site-Data: "storage"` for this one origin.
 *
 * Scripted versions (PR 4a): when rung 3 is on and the served version's stored
 * profile is `scripted`, the bytes go out under `contentScriptedRawCsp` (inline
 * classic script only, no network) with `<!doctype html>` + the runtime prelude
 * prepended; live renders get `sandbox allow-scripts allow-same-origin`,
 * previews (history, and an agent's version the operator has not published;
 * src/script-review.ts) the opaque `sandbox allow-scripts`. Rung 3 off → the
 * static CSP, whatever is stored.
 *
 * Any non-empty `Cookie` on a content-zone request earns `Clear-Site-Data:
 * "cookies"` on the response — opportunistic self-healing for stray
 * `Domain=slopcafe.tech` cookies (design §11.1). It cannot help above
 * Cloudflare's 128 KB header limit; that recovery is manual (the viewer's
 * "Document not loading?" help page explains it).
 *
 * Imports only leaf-ish modules (content-origin, content-cap, serve-policy,
 * served-version, conditional, serve-shell for the reader theme), so it loads
 * under the strip-types test runner with a stub D1/R2.
 */

import { timingSafeEqual } from "./auth.js";
import type { Visibility } from "./access.js";
import { etagForVersion, ifNoneMatchSatisfied } from "./conditional.js";
import { verifyContentCap } from "./content-cap.js";
import {
  capEpoch,
  contentOriginConfig,
  docOriginLabel,
  type ParsedOrigin,
  parseContentHost,
  parseOrigin,
  scriptsActiveFor,
} from "./content-origin.js";
import type { Env } from "./env.js";
import {
  COMMON_HEADERS,
  CONTENT_HARDENING_HEADERS,
  contentRawCsp,
  contentResetCsp,
  contentScriptedRawCsp,
  notFound,
  SCRIPTED_CONNECTION_ALLOWLIST,
  SCRIPTED_PREVIEW_SANDBOX,
  SCRIPTED_SANDBOX,
} from "./serve-policy.js";
import { READER_THEME_PREFIX, READER_THEME_STYLE, streamWithPrefix } from "./serve-shell.js";
import { scriptedPrelude } from "./viewer-bridge.js";
import { isReviewedVersion } from "./script-review.js";
import { SERVED_VER_SQL } from "./served-version.js";

type Handler = ExportedHandler<Env>;
type IncomingRequest = Request<unknown, IncomingRequestCfProperties>;

/** `/d/<22-char public_id>/raw` — the live byte route. */
const LIVE_RAW_RE = /^\/d\/([A-Za-z0-9_-]{22})\/raw$/;
/** `/d/<id>/v/<n>/raw` — a positive integer of at most 15 digits (always a safe integer). */
const VERSION_RAW_RE = /^\/d\/([A-Za-z0-9_-]{22})\/v\/([1-9][0-9]{0,14})\/raw$/;
/** `/d/<id>/reset` — the per-document saved-data reset (QL-871 PR 4a, §10.1). */
const RESET_RE = /^\/d\/([A-Za-z0-9_-]{22})\/reset$/;

/** Headers every content-zone response carries (the 404s included). */
const VARY_DEST = { vary: "Sec-Fetch-Dest" };

/**
 * The outermost wrapper. See the module header for the dispatch table.
 */
export function withContentOrigin(app: Handler): Handler {
  return {
    async fetch(request: IncomingRequest, env: Env, ctx: ExecutionContext): Promise<Response> {
      const config = contentOriginConfig(env);
      if (config.mode === "single") return app.fetch!(request, env, ctx);

      const host = new URL(request.url).host;

      if (config.mode === "invalid") {
        const appOrigin = parseOrigin(env.APP_ORIGIN?.trim());
        const contentHostname = parseOrigin(env.CONTENT_ORIGIN?.trim())?.hostname ?? null;
        const underContent =
          contentHostname !== null &&
          appOrigin !== null &&
          (appOrigin.hostname === contentHostname || appOrigin.hostname.endsWith(`.${contentHostname}`));
        if (appOrigin && !underContent && host === appOrigin.host) return app.fetch!(request, env, ctx);
        return notFound();
      }

      if (host === config.appOrigin.host) return app.fetch!(request, env, ctx);

      const contentHost = parseContentHost(host, env);
      if (!contentHost) return notFound();

      let res: Response;
      try {
        res =
          contentHost.kind === "apex"
            ? apexResponse(request, config.appOrigin)
            : await contentHandler(request, env, contentHost.label, config.appOrigin, config.labelKey);
      } catch (err) {
        // Value-free: never the URL (it may carry a `?t=` capability).
        console.error("content.unhandled", { name: err instanceof Error ? err.name : typeof err });
        res = new Response("Internal Error\n", {
          status: 500,
          headers: { "content-type": "text/plain; charset=utf-8", ...COMMON_HEADERS, ...VARY_DEST },
        });
      }
      return withCookieHealing(request, res);
    },
  };
}

/**
 * The bare content apex (e.g. `https://slopcafe.tech`). It exists only so the
 * zone can carry `Strict-Transport-Security: …; includeSubDomains; preload`
 * for the HSTS preload list (the header itself is the zone's setting, §12). It
 * never serves documents or APIs: GET redirects to the app's home page, every
 * other method is a 404.
 */
function apexResponse(req: Request, appOrigin: ParsedOrigin): Response {
  if (req.method !== "GET") return withVary(notFound());
  return redirectResponse(`${appOrigin.origin}/`);
}

/**
 * The per-document origin's handler. `hostLabel` is the shape-checked label
 * from `parseContentHost`; it is bound to the path's id below, never trusted on
 * its own.
 */
export async function contentHandler(
  req: Request,
  env: Env,
  hostLabel: string,
  appOrigin: ParsedOrigin,
  labelKey: string,
): Promise<Response> {
  if (req.headers.has("service-worker")) return withVary(notFound());
  if (req.method !== "GET") return withVary(notFound());

  const url = new URL(req.url);
  const path = url.pathname;

  const live = LIVE_RAW_RE.exec(path);
  const version = live ? null : VERSION_RAW_RE.exec(path);
  if (live || version) {
    const publicId = (live ?? version)![1]!;
    const versionNo = version ? Number(version[2]) : null;

    // Host-to-path binding, before anything else reads the id.
    const expected = await docOriginLabel(publicId, labelKey);
    if (!expected || !timingSafeEqual(hostLabel, expected)) return withVary(notFound());

    // Framed-only gate (still before D1 — no existence oracle).
    const dest = req.headers.get("sec-fetch-dest");
    if (dest === "document") {
      const viewerPath = versionNo === null ? `/d/${publicId}` : `/d/${publicId}/v/${versionNo}`;
      return redirectResponse(`${appOrigin.origin}${viewerPath}`);
    }
    if (dest !== "iframe") return withVary(notFound());

    const token = url.searchParams.get("t");
    return versionNo === null
      ? serveContentRaw(publicId, token, req, env, appOrigin)
      : serveContentVersionRaw(publicId, versionNo, token, req, env, appOrigin);
  }

  // GET /d/:id/reset — matched BEFORE the `/d/*` syntactic redirect below, so it
  // is never bounced to the app origin. Host-bound and framed-only like `/raw`,
  // but a top-level visit is a plain 404 (nothing to redirect to), and there is
  // no D1 read and no token: it discloses nothing, it only clears THIS origin's
  // storage (in the viewer's partition).
  const reset = RESET_RE.exec(path);
  if (reset) {
    const expected = await docOriginLabel(reset[1]!, labelKey);
    if (!expected || !timingSafeEqual(hostLabel, expected)) return withVary(notFound());
    if (req.headers.get("sec-fetch-dest") !== "iframe") return withVary(notFound());
    return resetResponse(appOrigin);
  }

  // Byte routes that didn't match exactly (wrong id shape, `/raw/`, …) stay 404s;
  // they are never bounced to the app origin.
  if (path.endsWith("/raw") || path.endsWith("/raw/")) return withVary(notFound());

  if (path === "/docs" || path.startsWith("/docs/") || path.startsWith("/s/") || path.startsWith("/d/")) {
    return linkRedirect(appOrigin, path, url.search);
  }
  return withVary(notFound());
}

type ServedRow = {
  r2_key: string;
  version_no: number;
  source_format: string;
  script_profile: string;
  // What `isReviewedVersion` needs to pick a scripted version's sandbox.
  author_kind: string | null;
  published_ver: number | null;
};

/**
 * GET <doc origin>/d/:id/raw (framed). Public → the served (promoted) version,
 * any `?t=` ignored, so a token can never lift the publication pin. Private →
 * the `"live"` token must verify, and exactly its `v` is served.
 */
async function serveContentRaw(
  publicId: string,
  token: string | null,
  req: Request,
  env: Env,
  appOrigin: ParsedOrigin,
): Promise<Response> {
  const row = await env.META.prepare(
    `select d.revoked_at, d.visibility, v.r2_key, v.version_no, v.source_format, v.script_profile,
            v.author_kind, d.published_ver
       from documents d
       join versions v on v.document_id = d.id and v.version_no = ${SERVED_VER_SQL}
      where d.public_id = ?`,
  )
    .bind(publicId)
    .first<{ revoked_at: string | null; visibility: Visibility } & ServedRow>();
  // `revoked_at` is load-bearing here exactly as in serveRaw: revoke leaves
  // `published_ver` standing, so a revoked public doc still joins.
  if (!row || row.revoked_at) return withVary(notFound());

  if (row.visibility === "public") return streamDocument(row, req, env, appOrigin, "live");

  const cap = await verifyContentCap(token, {
    scope: "live",
    publicId,
    nowMs: Date.now(),
    pepper: env.HMAC_PEPPER,
    epoch: capEpoch(env),
  });
  if (!cap) return withVary(notFound());
  const pinned = await exactVersion(env, publicId, cap.v);
  if (!pinned) return withVary(notFound());
  return streamDocument(pinned, req, env, appOrigin, "live");
}

/**
 * GET <doc origin>/d/:id/v/:n/raw (framed). Operator history: the `"version"`
 * token is ALWAYS required — public documents included, because unpromoted and
 * historical versions of a public document are operator-only (issue #43).
 */
async function serveContentVersionRaw(
  publicId: string,
  versionNo: number,
  token: string | null,
  req: Request,
  env: Env,
  appOrigin: ParsedOrigin,
): Promise<Response> {
  const cap = await verifyContentCap(token, {
    scope: "version",
    publicId,
    version: versionNo,
    nowMs: Date.now(),
    pepper: env.HMAC_PEPPER,
    epoch: capEpoch(env),
  });
  if (!cap) return withVary(notFound());
  const row = await exactVersion(env, publicId, versionNo);
  if (!row) return withVary(notFound());
  return streamDocument(row, req, env, appOrigin, "version");
}

/** One named version of a live (unrevoked) document, or null. */
async function exactVersion(env: Env, publicId: string, versionNo: number): Promise<ServedRow | null> {
  return env.META.prepare(
    `select v.r2_key, v.version_no, v.source_format, v.script_profile, v.author_kind, d.published_ver
       from documents d
       join versions v on v.document_id = d.id and v.version_no = ?
      where d.public_id = ? and d.revoked_at is null`,
  )
    .bind(versionNo, publicId)
    .first<ServedRow>();
}

/**
 * The 304-or-bytes tail, shared by both byte routes. Runs only after every
 * gate, so a 304 is never an existence oracle. Never emits
 * `x-doc-current-version` — the content branch is anonymous by construction,
 * and that header is a credentialed writer preflight.
 */
async function streamDocument(
  row: ServedRow,
  req: Request,
  env: Env,
  appOrigin: ParsedOrigin,
  route: "live" | "version",
): Promise<Response> {
  // QL-871 PR 4a: the profile THIS version was sanitized under decides the
  // render, gated on rung 3 — a stored scripted version with
  // ALLOW_DOCUMENT_SCRIPTS off renders under the static sandbox + CSP (the
  // kill switch). Live → scripts + same-origin (per-document storage, the link
  // bridge); preview → scripts on an OPAQUE origin, so a draft can't touch the
  // live version's saved data. The live route earns the live sandbox only for a
  // version the operator published or wrote, decided HERE from the row: the
  // token that got a private read this far names a version, not a review.
  const scripted = scriptsActiveFor(env, row.script_profile);
  const live = route === "live" && isReviewedVersion(row);
  const csp = !scripted
    ? contentRawCsp(appOrigin.origin)
    : contentScriptedRawCsp(appOrigin.origin, live ? SCRIPTED_SANDBOX : SCRIPTED_PREVIEW_SANDBOX);
  const base = {
    etag: etagForVersion(row.version_no),
    // The stored profile of the bytes this response names (same meaning as on
    // the app-origin byte routes, PR 3). The CSP above is what enforces it.
    "x-script-profile": row.script_profile,
    ...COMMON_HEADERS,
    ...CONTENT_HARDENING_HEADERS,
    ...VARY_DEST,
  };
  if (ifNoneMatchSatisfied(req.headers.get("if-none-match"), row.version_no)) {
    return new Response(null, { status: 304, headers: base });
  }
  const obj = await env.DOCS.get(row.r2_key);
  if (!obj) return withVary(notFound());
  // Scripted: `<!doctype html>` FIRST, then the runtime prelude, then (Markdown
  // only) the reader theme without a second doctype, then the stored bytes —
  // never a script ahead of the doctype (quirks mode). Static keeps today's
  // bytes exactly (no doctype is added to static HTML; that BackCompat vs
  // CSS1Compat difference is the design's accepted one).
  const prefix = scripted
    ? scriptedPrelude(appOrigin.origin) + (row.source_format === "markdown" ? READER_THEME_STYLE : "")
    : row.source_format === "markdown"
      ? READER_THEME_PREFIX
      : null;
  const body = prefix === null ? obj.body : streamWithPrefix(prefix, obj.body);
  return new Response(body, {
    status: 200,
    headers: {
      // Only ever text/html: a content host never serves a JavaScript MIME type.
      "content-type": "text/html; charset=utf-8",
      "content-security-policy": csp,
      ...(scripted ? { "connection-allowlist": SCRIPTED_CONNECTION_ALLOWLIST } : {}),
      ...base,
    },
  });
}

/**
 * `GET <doc origin>/d/:id/reset` (framed): `Clear-Site-Data: "storage"` for
 * THIS origin only — W3C scopes `"storage"` to the response's origin (and, in a
 * cross-site frame, to the viewer's partition), so no sibling document's data
 * is touched. The viewer's "Reset saved data" menu item navigates the frame
 * here and then reloads the document; without JavaScript the card below tells
 * the reader to reload. Static text, no script.
 */
function resetResponse(appOrigin: ParsedOrigin): Response {
  const html = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>Saved data cleared</title>
<style>body{font:14px/1.5 system-ui,sans-serif;margin:0;padding:40px 24px;color:#2c2a27;background:#fbfaf7}p{max-width:460px;margin:0 auto}@media (prefers-color-scheme:dark){body{background:#201f1c;color:#d8d4cd}}</style>
</head><body><p>This document's saved data has been cleared in this browser. Reload the page to open the document again.</p></body></html>
`;
  return new Response(html, {
    status: 200,
    headers: {
      "content-type": "text/html; charset=utf-8",
      "content-security-policy": contentResetCsp(appOrigin.origin),
      "clear-site-data": '"storage"',
      ...COMMON_HEADERS,
      ...CONTENT_HARDENING_HEADERS,
      ...VARY_DEST,
    },
  });
}

/**
 * The syntactic link redirect: same path (and query) on APP_ORIGIN. A path with
 * a backslash or an empty segment (`//`) is refused outright rather than
 * normalized — no legitimate on-platform link contains one — and the resolved
 * target must still be on APP_ORIGIN.
 */
function linkRedirect(appOrigin: ParsedOrigin, path: string, search: string): Response {
  if (path.includes("//") || path.includes("\\")) return withVary(notFound());
  let target: URL;
  try {
    target = new URL(`${path}${search}`, appOrigin.origin);
  } catch {
    return withVary(notFound());
  }
  if (target.origin !== appOrigin.origin) return withVary(notFound());
  return redirectResponse(target.href);
}

function redirectResponse(location: string): Response {
  return new Response(null, {
    status: 302,
    headers: {
      location,
      "cache-control": "no-store",
      "referrer-policy": "no-referrer",
      ...VARY_DEST,
    },
  });
}

function withVary(res: Response): Response {
  res.headers.set("vary", "Sec-Fetch-Dest");
  return res;
}

/**
 * Adds `Clear-Site-Data: "cookies"` when the request carried any cookie. Added
 * to a value already there: a scripted document may set cookies on its own
 * origin, and replacing the reset route's `"storage"` would make "Reset saved
 * data" clear the cookies and silently keep the data.
 */
function withCookieHealing(req: Request, res: Response): Response {
  const cookie = req.headers.get("cookie");
  if (cookie === null || cookie.trim() === "") return res;
  const out = new Response(res.body, res);
  out.headers.append("clear-site-data", '"cookies"');
  return out;
}
