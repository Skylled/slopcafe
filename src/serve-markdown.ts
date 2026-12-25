// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The Markdown twin of a document page: `GET /d/<id>.md`, `GET /s/<slug>.md`,
 * and the same un-suffixed URLs under `Accept: text/markdown`. One document,
 * two faces: whoever may see the page may read it as text, so a public link
 * works when it is pasted into any assistant, with no key.
 *
 * WHAT THIS DISCLOSES: nothing new. It is a fresh rendering of bytes the same
 * caller can already load, held to the page's two rules:
 *   - access is `canRead` (private / missing / revoked / malformed all get the
 *     one `notFoundJson()`, byte for byte);
 *   - the version is `SERVED_VER_SQL`, so a public document yields its PROMOTED
 *     version to every caller, credentialed or not.
 * That second rule is what separates it from `/d/:id/text` (src/serve.ts),
 * which stays credentialed and on `current_ver`: the fleet's working copy,
 * including staged edits. Do not merge the two.
 *
 * The operator's session cookie counts here in every mode, unlike the
 * app-origin `/raw` at rung 2, which is Bearer-only because its body is HTML.
 * This body can never be a document (`MARKDOWN_CSP`, `nosniff`,
 * `text/markdown`), and `/text` already accepts the cookie; without it the
 * shell's own Markdown link would 404 on a private document.
 */

import { canRead, resolvePrincipal, type Visibility } from "./access.js";
import type { RedirectTarget, ScriptProfile } from "./contract.js";
import { ConvertedCache } from "./converted-cache.js";
import { resolvePublicIdBySlug } from "./document-query.js";
import { findSlugTombstoneCore, resolveRedirectTarget } from "./document-slug.js";
import type { Env } from "./env.js";
import { PUBLIC_ID_RE } from "./ids.js";
import { etagListMatches, markdownEtag, markdownHeaderBlock } from "./markdown-twin.js";
import { validateSlugInput } from "./metadata.js";
import { converterVersion, htmlToMarkdown } from "./sanitizer.js";
import { COMMON_HEADERS, notFoundJson, unauthorizedJson } from "./serve-policy.js";
import { goneJson, redirectTargetReadableBy, slugRedirectedJson } from "./serve-retired-slug.js";
import { SERVED_VER_SQL } from "./served-version.js";

/**
 * No source of any kind, no framing, and an opaque-origin `sandbox` with every
 * flag off. `text/markdown` + `nosniff` already keep a browser from parsing the
 * body as HTML; this is what holds if something in the path ever defeats them.
 * It matters because the text is served from the APP origin and can quote
 * markup and script source verbatim in code blocks.
 */
export const MARKDOWN_CSP =
  "default-src 'none'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'; sandbox";

/**
 * Converted bodies, for a public link that many readers open at once. Keyed by
 * the version's own blob key and the converter; holds only the body, so the
 * header block (origin, page path) is always this request's.
 */
const converted = new ConvertedCache(8 * 1024 * 1024);

/** What selects a representation at `/d/:id` and `/s/:slug`. */
const NEGOTIATED_VARY = "Accept, Authorization, Cookie";

/**
 * Stamp `Vary` on a page response from a negotiated URL (merged with any
 * `Vary` the handler set itself). 404s are returned
 * untouched so the opaque refusal stays exactly the bytes and headers it has
 * always been (they are `no-store`, so no cache can confuse them anyway).
 */
export function withNegotiatedVary(res: Response): Response {
  if (res.status === 404) return res;
  const out = new Response(res.body, res);
  // ADD to whatever the page handler already varies on, never replace it: the
  // bytes branch of a scripted version varies on `X-Accept-Script-Profile` too
  // (src/script-withhold.ts), and dropping that would let a cache hand the
  // withheld placeholder to a caller who opted in, or the reverse. The
  // negotiated names lead, so the common value stays the documented one.
  const names = NEGOTIATED_VARY.split(", ");
  const seen = new Set(names.map((n) => n.toLowerCase()));
  for (const raw of (out.headers.get("vary") ?? "").split(",")) {
    const n = raw.trim();
    if (n && !seen.has(n.toLowerCase())) {
      seen.add(n.toLowerCase());
      names.push(n);
    }
  }
  out.headers.set("vary", names.join(", "));
  return out;
}

/**
 * A presented-but-invalid credential is refused loudly, as on `/d/:id` and
 * `/s/:slug`, rather than quietly answered as anonymous. Runs before the handle
 * is even shape-checked, so the 401 depends on the credential alone.
 */
async function refuseBadCredential(req: Request, env: Env): Promise<Response | null> {
  if (!req.headers.has("authorization")) return null;
  const principal = await resolvePrincipal(req, env);
  return principal.kind === "anonymous"
    ? unauthorizedJson("invalid credentials — provide a valid agent key or operator token")
    : null;
}

/** GET /d/<public_id>.md (or negotiated). */
export async function serveMarkdown(publicId: string, req: Request, env: Env): Promise<Response> {
  const denied = await refuseBadCredential(req, env);
  if (denied) return denied;
  return renderTwin(publicId, `/d/${publicId}`, req, env);
}

/**
 * GET /s/<slug>.md (or negotiated). A retired slug answers like `/s/:slug/text`:
 * `409 slug_redirected` naming the target, or the target itself under
 * `?follow_redirects=true`; `410` when there is no target THIS caller may read,
 * so an unreadable target is never named.
 */
export async function serveMarkdownBySlug(slug: string, req: Request, env: Env): Promise<Response> {
  const denied = await refuseBadCredential(req, env);
  if (denied) return denied;

  const v = validateSlugInput(slug);
  if (!v.ok) return notFoundJson();
  const publicId = await resolvePublicIdBySlug(env, v.slug);
  // A live slug on a private document falls to the 404 inside renderTwin.
  if (publicId) return renderTwin(publicId, `/s/${v.slug}`, req, env);

  const tomb = await findSlugTombstoneCore(env, v.slug);
  if (!tomb) return notFoundJson();
  if (tomb.redirect_to) {
    const target = await resolveRedirectTarget(env, tomb.redirect_to);
    if (target && (await redirectTargetReadableBy(env, req, target))) {
      return new URL(req.url).searchParams.get("follow_redirects") === "true"
        ? renderTwin(target.public_id, targetPath(target), req, env)
        : slugRedirectedJson(v.slug, target);
    }
  }
  return goneJson();
}

function targetPath(target: RedirectTarget): string {
  return target.slug ? `/s/${target.slug}` : `/d/${target.public_id}`;
}

/** The one gated read. `pagePath` is the human page's path, for the header block. */
async function renderTwin(publicId: string, pagePath: string, req: Request, env: Env): Promise<Response> {
  if (!PUBLIC_ID_RE.test(publicId)) return notFoundJson();

  const row = await env.META.prepare(
    `select d.revoked_at, d.visibility, d.created_at, v.r2_key, v.version_no, v.sanitizer_v,
       v.script_profile, v.title, v.description
     from documents d
     join versions v on v.document_id = d.id and v.version_no = ${SERVED_VER_SQL}
     where d.public_id = ?`,
  )
    .bind(publicId)
    .first<{
      revoked_at: string | null;
      visibility: Visibility;
      created_at: string;
      r2_key: string;
      version_no: number;
      sanitizer_v: string;
      script_profile: ScriptProfile;
      title: string | null;
      description: string | null;
    }>();
  if (!row || row.revoked_at) return notFoundJson();
  const principal = await resolvePrincipal(req, env);
  if (!canRead(principal, { visibility: row.visibility, revoked: false })) return notFoundJson();

  const converterV = converterVersion();
  const headers: Record<string, string> = {
    "content-type": "text/markdown; charset=utf-8",
    "content-security-policy": MARKDOWN_CSP,
    etag: markdownEtag(publicId, row.version_no, converterV),
    vary: NEGOTIATED_VARY,
    "x-converter-version": converterV,
    "x-sanitizer-version": row.sanitizer_v,
    "x-script-profile": row.script_profile,
    ...COMMON_HEADERS,
  };

  // After the gate, never before: a 304 confirms existence and version.
  if (etagListMatches(req.headers.get("if-none-match"), headers.etag!)) {
    return new Response(null, { status: 304, headers });
  }

  // Also after the gate: `row` is what says that this caller may have this
  // version now. A revoke or a flip to private never reaches this line.
  const cacheKey = `${row.r2_key} ${converterV}`;
  let body = converted.get(cacheKey);
  if (body === undefined) {
    const obj = await env.DOCS.get(row.r2_key);
    if (!obj) return notFoundJson(); // a revoke landing between the two reads
    body = htmlToMarkdown(await obj.text());
    converted.set(cacheKey, body);
  }

  const block = markdownHeaderBlock({
    title: row.title,
    description: row.description,
    url: `${new URL(req.url).origin}${pagePath}`,
    version: row.version_no,
    createdAt: row.created_at,
  });
  return new Response(block + body, { status: 200, headers });
}
