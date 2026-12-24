// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The operator's version-review pages — where a human decides whether an
 * agent's newer version should be promoted:
 *
 *   GET /d/:public_id/manage/diff?from=&to=&view=markdown|html|source
 *   GET /d/:public_id/manage/source?version=&view=source|html
 *
 * No-JS and READ-ONLY: neither page has a mutating form, so there is no CSRF
 * surface; publishing stays on the manage page.
 *
 * Auth runs before any DB read. A caller that presented an `Authorization`
 * header which is not the operator's gets the opaque 404 every agent surface
 * gives; a plain browser gets a sign-in card whose bytes do not depend on the
 * document. Because nothing here needs a CSRF nonce, an operator Bearer token
 * opens these pages too (the manage page, which does need one, is cookie-only).
 *
 * Document text is shown ONLY through `reviewText` (src/review-html.ts):
 * escaped, never rendered, with invisible and bidi characters made visible.
 * Every response carries REVOKE_CSP, under which no script can run.
 *
 * Markdown shows a scripted version's code, but not all of it (large script
 * blocks are elided) and no styling or attributes, so the default view switches
 * to the sanitized HTML — the bytes that would actually be served — as soon as
 * either version is scripted. A partial view of changed JavaScript is the one
 * answer this page must never lead with. A static version stays on Markdown, and
 * the page says so whenever the markup changed in a way Markdown leaves out.
 *
 * With nothing published, the default base is an EMPTY document: going public
 * would expose the whole text, so the whole text is what there is to review.
 * Every link back to Manage names the version shown here, so what "Make public"
 * publishes is the version that was read (src/manage.ts).
 */

import type { DiffSide, DocumentDiffOk, VersionListing } from "./contract.js";
import { type DiffErr, diffDocumentCore, EMPTY_VERSION, resolveDiffPair } from "./document-diff.js";
import { listVersionsCore, loadRetainedSource, readDocumentCore } from "./document-read.js";
import type { Env } from "./env.js";
import { escapeHtml, formatCreatedAt } from "./html.js";
import { PUBLIC_ID_RE } from "./ids.js";
import { REVOKE_CSP } from "./manage.js";
import { normalizeDescriptionForDisplay, normalizeTitleForDisplay, SITE_BRAND } from "./metadata.js";
import { diffHref, manageHref, renderPlainText, renderUnifiedDiff, type ReviewView, sourceHref } from "./review-html.js";
import { parseBaseParam, parseVersionParam } from "./serve-diff.js";
import { COMMON_HEADERS, notFound } from "./serve-policy.js";
import { authenticateOperatorRequest } from "./session.js";

/** A browser page can carry far more than an agent's context can. */
const PAGE_LIMITS = { maxOutputChars: 1024 * 1024, maxLineChars: 20_000 };

const VIEWS: ReadonlyArray<readonly [ReviewView, string]> = [
  ["markdown", "Text (Markdown)"],
  ["html", "Sanitized HTML"],
  ["source", "Submitted source"],
];

/** Null when the request may proceed; otherwise the response to return. */
async function gate(publicId: string, req: Request, env: Env, next: string): Promise<Response | null> {
  if (!PUBLIC_ID_RE.test(publicId)) return notFound();
  if ((await authenticateOperatorRequest(req, env)).ok) return null;
  if (req.headers.has("authorization")) return notFound();
  const login = escapeHtml(`/login?next=${encodeURIComponent(next)}`);
  return page(
    "Sign in to review",
    `<h1>Sign in to review</h1>
<p>Reviewing versions needs an operator browser session.</p>
<p><a href="${login}">Sign in</a></p>`,
  );
}

/** GET /d/:public_id/manage/diff */
export async function serveManageDiff(publicId: string, req: Request, env: Env): Promise<Response> {
  const q = new URL(req.url).searchParams;
  const from = parseBaseParam(q.get("from"));
  const to = parseVersionParam(q.get("to"));
  const asked = VIEWS.find(([v]) => v === q.get("view"))?.[0];
  // Rebuilt from the parsed values, so nothing caller-shaped reaches the link.
  const keep = new URLSearchParams();
  if (from != null) keep.set("from", String(from));
  if (to) keep.set("to", String(to));
  if (asked) keep.set("view", asked);
  const denied = await gate(publicId, req, env, `/d/${publicId}/manage/diff?${keep}`);
  if (denied) return denied;
  if (from === undefined || to === undefined) return errorCard(publicId, 400, "Version numbers must be positive integers (or 0, an empty document, to compare from).");

  const pair = await resolveDiffPair(env, publicId, from, to, "empty");
  if (!pair.ok) return coreError(publicId, pair);
  const scripted = pair.from_profile === "scripted" || pair.to_profile === "scripted";
  const view: ReviewView = asked ?? (scripted ? "html" : "markdown");

  const result = await diffDocumentCore(env, publicId, {
    from: pair.from,
    to: pair.to,
    representation: view === "source" ? "source" : "rendered",
    format: view === "html" ? "html" : "markdown",
    limits: PAGE_LIMITS,
  });
  const tabs = VIEWS.map(([v, label]) =>
    v === view ? `<b>${label}</b>` : `<a href="${diffHref(publicId, pair.from, pair.to, v)}">${label}</a>`,
  ).join(" · ");
  // A version without retained source still has the other two views.
  if (!result.ok) return coreError(publicId, result, `<p class="tabs">${tabs}</p>`);

  const history = await listVersionsCore(env, publicId);
  return page(
    "Review changes",
    renderDiffPage(publicId, result, view, tabs, history.ok ? history.versions : []),
  );
}

function renderDiffPage(
  publicId: string,
  d: DocumentDiffOk,
  view: ReviewView,
  tabs: string,
  versions: VersionListing[],
): string {
  const { from, to } = d;
  const whole = from.version === EMPTY_VERSION;
  const name = (n: number) => (n === EMPTY_VERSION ? "empty" : `v${n}`);
  const notices: string[] = [];
  const warn = (html: string) => notices.push(`<p class="notice warn">${html}</p>`);

  // The profile first: it decides whether publishing puts JavaScript in front
  // of anonymous readers, which no amount of diff text says as plainly.
  if (!whole && from.script_profile !== to.script_profile) {
    warn(
      `The script profile changes: v${from.version} is <b>${from.script_profile}</b>, v${to.version} is <b>${to.script_profile}</b>.`,
    );
  }
  if (to.script_profile === "scripted" && d.published_version !== to.version) {
    warn(
      `<b>v${to.version} is scripted.</b> If you publish it on a public document, its sandboxed JavaScript runs for every anonymous visitor. Review the script before publishing.`,
    );
  }
  if (view === "markdown" && (from.script_profile === "scripted" || to.script_profile === "scripted")) {
    warn(
      `This view <b>does not show every script change</b> — Markdown elides large script blocks and leaves out styling and attributes. Approve from the <a href="${diffHref(publicId, from.version, to.version, "html")}">sanitized HTML</a> instead.`,
    );
  } else if (d.markup_only) {
    warn(
      `The text is identical, but the markup is not (styling, attributes or structure changed). Compare the <a href="${diffHref(publicId, from.version, to.version, "html")}">sanitized HTML</a> to see it.`,
    );
  } else if (d.unshown_markup) {
    warn(
      `${whole ? `v${to.version} has markup` : "The markup changed too, and some of that is"} <b>not shown in this view</b> (styling, attributes or structure). It can hide or move text. Compare the <a href="${diffHref(publicId, from.version, to.version, "html")}">sanitized HTML</a> before deciding.`,
    );
  }
  if (d.truncated_by.includes("input_too_large")) {
    warn(
      whole
        ? `v${to.version} is too large to show here. Open its <a href="${sourceHref(publicId, to.version)}">source</a> instead.`
        : `These versions differ too much to compare here. Open each version's source instead.`,
    );
  } else if (d.truncated) {
    const why = [
      d.truncated_by.includes("too_many_changes") ? "the changed region is shown as one block" : "",
      d.truncated_by.includes("long_lines") ? "long lines are cut" : "",
      d.truncated_by.includes("output_limit") ? "the text stops early" : "",
    ].filter(Boolean);
    warn(`<b>This is not the complete diff</b>: ${why.join("; ")}. Check v${to.version}'s full source before deciding.`);
  }
  if (whole) {
    const why = d.published_version === null ? "Nothing is published yet, so this" : "Compared with an empty document: this";
    notices.push(`<p class="hint">${why} shows all of v${to.version}, not just its last edit.</p>`);
  }
  if (view === "source") {
    notices.push(
      `<p class="hint">This is what was <b>submitted</b>, before sanitization. Readers get the sanitized HTML, which can differ.</p>`,
    );
  }
  if (from.sanitizer_v !== to.sanitizer_v && view === "html") {
    notices.push(
      `<p class="hint">The two versions went through different sanitizer versions (${escapeHtml(from.sanitizer_v)}, ${escapeHtml(to.sanitizer_v)}), so some differences may not be the author's.</p>`,
    );
  }

  const row = (label: string, cell: (s: DiffSide) => string) =>
    `<tr><th>${label}</th><td>${whole ? "—" : cell(from)}</td><td>${cell(to)}</td></tr>`;
  const listed = (s: DiffSide) => versions.find((v) => v.version_no === s.version);
  const sides = `<table class="sides"><tbody>
${row("Version", (s) => {
  const marks = [
    s.version === d.current_version ? "current" : "",
    s.version === d.published_version ? "published" : "",
  ].filter(Boolean);
  return `<a href="/d/${publicId}/v/${s.version}">v${s.version}</a>${marks.length ? ` (${marks.join(", ")})` : ""} · <a href="${sourceHref(publicId, s.version)}">source</a>`;
})}
${row("Written", (s) => {
  const v = listed(s);
  if (!v) return "—";
  const who = v.author_kind === "operator" ? "operator" : `agent ${escapeHtml(normalizeTitleForDisplay(v.author_name ?? v.author_id ?? "unknown"))}`;
  return `${escapeHtml(formatCreatedAt(v.created_at))} by ${who}`;
})}
${row("Profile", (s) => (s.script_profile === "scripted" ? `<b class="scripted">scripted</b>` : "static"))}
${row("Format", (s) => s.source_format)}
${row("Title", (s) => escapeHtml(normalizeTitleForDisplay(s.title ?? "")) || "(untitled)")}
${row("Description", (s) => escapeHtml(normalizeDescriptionForDisplay(s.description ?? "")) || "—")}
</tbody></table>`;

  // Newest first, and only what the manifest lists; the two compared versions
  // are always offered even when they are older than its cap.
  const numbers = [...new Set([...versions.map((v) => v.version_no), from.version, to.version, EMPTY_VERSION])].sort((x, y) => y - x);
  const select = (field: "from" | "to", chosen: number) =>
    `<label>${field} <select name="${field}">${numbers
      .filter((n) => field === "from" || n !== EMPTY_VERSION)
      .map((n) => `<option value="${n}"${n === chosen ? " selected" : ""}>${name(n)}</option>`)
      .join("")}</select></label>`;

  const summary = d.identical
    ? `<p>No differences in this view.</p>`
    : d.added === null
      ? ""
      : `<p><b class="plus">+${d.added}</b> <b class="minus">−${d.removed}</b> lines</p>`;

  return `<h1>Review changes: ${name(from.version)} → v${to.version}</h1>
${notices.join("\n")}
${sides}
<form method="GET" action="/d/${publicId}/manage/diff">${select("from", from.version)} ${select("to", to.version)}
<input type="hidden" name="view" value="${view}"><button type="submit">Compare</button></form>
<p class="tabs">${tabs}</p>
${summary}
${d.unified ? `<pre class="diff">${renderUnifiedDiff(d.unified)}</pre>` : ""}
<p><a href="${manageHref(publicId, to.version)}">← Manage (publish or restore a version)</a></p>`;
}

/** GET /d/:public_id/manage/source */
export async function serveManageSource(publicId: string, req: Request, env: Env): Promise<Response> {
  const q = new URL(req.url).searchParams;
  const asked = parseVersionParam(q.get("version"));
  const view = q.get("view") === "html" ? "html" : "source";
  const next = `/d/${publicId}/manage/source?${asked ? `version=${asked}&` : ""}view=${view}`;
  const denied = await gate(publicId, req, env, next);
  if (denied) return denied;
  if (asked === undefined) return errorCard(publicId, 400, "The version number must be a positive integer.");

  const loaded = view === "source" ? await loadRetainedSource(env, publicId, asked) : await readDocumentCore(env, publicId, asked);
  if (!loaded.ok) {
    const version = asked ?? 0;
    if (loaded.code === "source_unavailable") {
      const alt = asked === null ? `/d/${publicId}/manage/source?view=html` : sourceHref(publicId, asked, "html");
      return coreError(publicId, { ok: false, code: loaded.code, version }, `<p><a href="${alt}">Show its sanitized HTML</a></p>`);
    }
    return coreError(publicId, loaded.code === "not_found" ? { ok: false, code: "not_found" } : { ok: false, code: loaded.code, version });
  }
  const n = loaded.version_no;
  const text = "source" in loaded ? loaded.source : new TextDecoder().decode(loaded.bytes);
  const scripted =
    loaded.script_profile === "scripted"
      ? `<p class="notice warn"><b>v${n} is scripted.</b> Its inline JavaScript is part of the text below.</p>`
      : "";
  const tabs =
    view === "source"
      ? `<b>Submitted source</b> · <a href="${sourceHref(publicId, n, "html")}">Sanitized HTML</a>`
      : `<a href="${sourceHref(publicId, n, "source")}">Submitted source</a> · <b>Sanitized HTML</b>`;
  const hint =
    view === "source"
      ? `What was submitted (${loaded.source_format}), before sanitization. Readers get the sanitized HTML, which can differ.`
      : `The sanitized HTML that is served to readers of this version.`;
  return page(
    "View source",
    `<h1>Source of v${n}</h1>
${scripted}
<p class="tabs">${tabs}</p>
<p class="hint">${hint}</p>
<pre class="diff source">${renderPlainText(text)}</pre>
<p><a href="${diffHref(publicId, null, n)}">Diff this version</a> · <a href="${manageHref(publicId, n)}">← Manage</a></p>`,
  );
}

function coreError(publicId: string, err: DiffErr, extra = ""): Response {
  switch (err.code) {
    case "not_found":
      return notFound();
    case "version_not_found":
      return errorCard(publicId, 404, `This document has no version ${err.version}.`, extra);
    case "source_unavailable":
      return errorCard(
        publicId,
        409,
        `${err.version ? `Version ${err.version}` : "The current version"} has no retained source (it predates source retention).`,
        extra,
      );
  }
}

/** `message` is our own text; `extra` is already-safe HTML. */
function errorCard(publicId: string, status: number, message: string, extra = ""): Response {
  return page(
    "Review changes",
    `<h1>Can't show that</h1>
<p class="notice err">${escapeHtml(message)}</p>
${extra}
<p><a href="/d/${publicId}/manage">← Manage</a></p>`,
    status,
  );
}

function page(title: string, body: string, status = 200): Response {
  const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>${escapeHtml(title)} | ${SITE_BRAND}</title>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>
body{font:14px/1.5 system-ui,sans-serif;margin:0;padding:32px 24px;color:#222;background:#fafafa}
.card{max-width:1100px;margin:0 auto;background:#fff;border:1px solid #e5e5e5;border-radius:8px;padding:24px}
h1{font-size:18px;margin:0 0 12px;font-weight:600}
p{margin:0 0 14px;color:#555}
.hint{font-size:12px;color:#777}
.notice{padding:9px 12px;border-radius:4px;font-size:13px}
.notice.err{background:#fdecec;border:1px solid #f3c2c2;color:#a02020}
.notice.warn{background:#fdf6e3;border:1px solid #ecd9a0;color:#7a5c12}
table.sides{border-collapse:collapse;font-size:13px;margin:0 0 14px;width:100%;table-layout:fixed}
table.sides th,table.sides td{text-align:left;padding:5px 9px;border-bottom:1px solid #eee;vertical-align:top;overflow-wrap:anywhere}
table.sides th{width:90px;color:#777;font-weight:600}
.scripted{color:#7a5c12;background:#fdf6e3;border:1px solid #ecd9a0;border-radius:3px;padding:1px 6px}
form{margin:0 0 14px}
label{margin-right:8px}
.plus{color:#256029}.minus{color:#a02020}
pre.diff{font:12px/1.5 ui-monospace,SFMono-Regular,Menlo,monospace;border:1px solid #e5e5e5;border-radius:4px;margin:0 0 14px;padding:0;white-space:pre-wrap;overflow-wrap:anywhere}
/* A wrapped line continues beside the numbers, never under them, where a long
   line could be padded to look like a row of its own. */
pre.diff div{min-height:1.5em;padding:0 8px 0 104px;text-indent:-104px}
pre.source div{padding-left:52px;text-indent:-52px}
pre.diff i{display:inline-block;width:44px;margin-right:8px;text-align:right;text-indent:0;color:#999;font-style:normal;user-select:none}
pre.diff .add{background:#e8f6e8}
pre.diff .del{background:#fdeaea}
pre.diff .hunk{background:#eef2f8;color:#4a5a78}
pre.diff .meta{color:#777}
.inv{background:#7a1fa2;color:#fff;border-radius:2px;padding:0 3px;font-size:10px}
</style>
</head>
<body>
<div class="card">
${body}
</div>
</body>
</html>
`;
  return new Response(html, {
    status,
    headers: {
      "content-type": "text/html; charset=utf-8",
      "content-security-policy": REVOKE_CSP,
      vary: "Cookie",
      ...COMMON_HEADERS,
    },
  });
}
