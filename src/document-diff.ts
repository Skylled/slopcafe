// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The version-diff core: what changed between two versions of one document.
 *
 * Mirrors `read_document`'s two axes instead of inventing new ones —
 * `representation` picks WHICH artifact is compared (the sanitized render or
 * the retained source), `format` picks the encoding of a rendered comparison
 * and is ignored for source. The bytes come from the existing read cores, so a
 * diff can show nothing a read of the same version would not.
 *
 * Key invariants:
 *   - Gating-agnostic, like the read cores: every caller has already resolved a
 *     credential (`requireReader`, the MCP door, or the operator page). It reads
 *     the whole version history, so it must NEVER back an anonymous surface.
 *   - Works on `current_ver` and explicit versions. `published_ver` is only a
 *     default BASE to compare against; this is not a render path and the
 *     served-version rule (src/served-version.ts) is untouched.
 *   - A version with no retained source fails `source_unavailable`, naming the
 *     version. Never a fallback to the sanitized HTML.
 *   - Markdown is a lossy view: styling and attributes do not appear in it, and
 *     a scripted version's large script blocks are elided (its other scripts,
 *     data and controls DO appear — sanitizer/src/markdown/scripted.rs).
 *     `markup_only` reports the case where that hides the whole change, and
 *     `unshown_markup` any case where it hides part of one (`hidesMarkup`).
 *   - Version 0 is the empty document, valid only as `from`: "show me all of
 *     it", which is the question when nothing has been published yet.
 */

import type { DiffSide, DiffStats, DocumentDiffOk, DocumentStatus, ScriptProfile } from "./contract.js";
import { DEPTH_SCAN_CAP, maxNestingDepth } from "./depth.js";
import { diffLines, type DiffOptions, markupSkeleton } from "./diff.js";
import { loadRetainedSource, readDocumentCore } from "./document-read.js";
import type { Env } from "./env.js";
import { PUBLIC_ID_RE } from "./ids.js";
import { converterVersion, htmlToMarkdown, markdownToHtml, sanitize } from "./sanitizer.js";

export type DiffRepresentation = "rendered" | "source";
export type DiffFormat = "markdown" | "html";

/** `from: 0` compares with an empty document. Real versions start at 1. */
export const EMPTY_VERSION = 0;

export type DiffErr =
  | { ok: false; code: "not_found" }
  | { ok: false; code: "version_not_found" | "source_unavailable"; version: number };

export type DiffPair = {
  ok: true;
  from: number;
  to: number;
  current_ver: number;
  published_ver: number | null;
  from_profile: ScriptProfile;
  to_profile: ScriptProfile;
};

/**
 * Resolve which two versions to compare. An omitted `to` is the current
 * version. An omitted `from` answers "what would publishing this change?": the
 * published version when it is older than `to`, else the version before `to`
 * (which is looked up, not computed as `to - 1` — a restored corpus can have
 * gaps). A first version has nothing before it and compares with itself.
 *
 * `unpublishedBase: "empty"` changes the default for a document with NOTHING
 * published: publishing would expose the whole text, including what an earlier
 * unpublished version added, so the operator's review starts from nothing.
 */
export async function resolveDiffPair(
  env: Env,
  publicId: string,
  from: number | null,
  to: number | null,
  unpublishedBase: "previous" | "empty" = "previous",
): Promise<DiffPair | DiffErr> {
  if (!PUBLIC_ID_RE.test(publicId)) return { ok: false, code: "not_found" };
  const doc = await env.META.prepare(
    "select id, current_ver, published_ver from documents where public_id = ? and revoked_at is null",
  )
    .bind(publicId)
    .first<{ id: string; current_ver: number | null; published_ver: number | null }>();
  if (!doc || doc.current_ver === null) return { ok: false, code: "not_found" };

  const toVer = to ?? doc.current_ver;
  let fromVer = from;
  if (fromVer === null && doc.published_ver !== null && doc.published_ver < toVer) {
    fromVer = doc.published_ver;
  }
  if (fromVer === null && doc.published_ver === null && unpublishedBase === "empty") {
    fromVer = EMPTY_VERSION;
  }
  if (fromVer === null) {
    const prev = await env.META.prepare(
      "select max(version_no) as n from versions where document_id = ? and version_no < ?",
    )
      .bind(doc.id, toVer)
      .first<{ n: number | null }>();
    fromVer = prev?.n ?? toVer;
  }

  const rows = await env.META.prepare(
    "select version_no, script_profile from versions where document_id = ? and version_no in (?, ?)",
  )
    .bind(doc.id, fromVer, toVer)
    .all<{ version_no: number; script_profile: ScriptProfile }>();
  const profiles = new Map((rows.results ?? []).map((r) => [r.version_no, r.script_profile]));
  // Nothing in it, so nothing scripted: only `to` can carry a profile here.
  if (fromVer === EMPTY_VERSION) profiles.set(EMPTY_VERSION, "static");
  for (const version of [toVer, fromVer]) {
    if (!profiles.has(version)) return { ok: false, code: "version_not_found", version };
  }
  return {
    ok: true,
    from: fromVer,
    to: toVer,
    current_ver: doc.current_ver,
    published_ver: doc.published_ver,
    from_profile: profiles.get(fromVer)!,
    to_profile: profiles.get(toVer)!,
  };
}

/** Document-level fields every read envelope echoes; the same on both sides. */
type DocFields = { tags: string[]; slug: string | null; status: DocumentStatus; superseded_by: string | null };

type LoadedSide = { ok: true; side: DiffSide; doc: DocFields; text: string; html: string | null };

async function loadSide(
  env: Env,
  publicId: string,
  version: number,
  representation: DiffRepresentation,
  format: DiffFormat,
): Promise<LoadedSide | DiffErr> {
  const failed = (code: DiffErr["code"]): DiffErr =>
    code === "not_found" ? { ok: false, code } : { ok: false, code, version };
  if (representation === "source") {
    const r = await loadRetainedSource(env, publicId, version);
    if (!r.ok) return failed(r.code);
    return { ok: true, side: sideOf(r), doc: docFieldsOf(r), text: r.source, html: null };
  }
  const r = await readDocumentCore(env, publicId, version);
  if (!r.ok) return failed(r.code);
  const html = new TextDecoder().decode(r.bytes);
  return { ok: true, side: sideOf(r), doc: docFieldsOf(r), text: format === "html" ? html : htmlToMarkdown(html), html };
}

/** The empty `from` side. It has no authoring facts of its own, so the ones that
 *  only matter when they DIFFER (format, sanitizer) repeat the other side's. */
function emptySide(to: LoadedSide): LoadedSide {
  const side: DiffSide = { ...to.side, version: EMPTY_VERSION, title: null, description: null, script_profile: "static" };
  return { ok: true, side, doc: to.doc, text: "", html: to.html === null ? null : "" };
}

/** Beyond this much Markdown, `markdownShowsAll` answers "no" without trying. */
const MAX_ROUND_TRIP_CHARS = 256 * 1024;

/**
 * Whether Markdown carries ALL of this version's markup: turning it back into
 * HTML gives the same skeleton. That proves the markup is a function of the
 * Markdown, so any difference in it also shows in a Markdown diff. Every
 * shortcut below answers "no", the safe direction. The HTML made here is only
 * compared, never stored or served.
 */
function markdownShowsAll(html: string, markdown: string): boolean {
  if (html === "") return true;
  if (markdown.length > MAX_ROUND_TRIP_CHARS) return false;
  let back: string;
  try {
    const raw = markdownToHtml(markdown);
    if (maxNestingDepth(raw) >= DEPTH_SCAN_CAP) return false;
    back = sanitize(raw);
  } catch {
    return false;
  }
  // The converter writes a multi-paragraph quote as several. Undone on this side
  // only, so real empty or adjacent quotes still count as a difference.
  const again = markupSkeleton(back)
    .replaceAll("<blockquote></blockquote>", "")
    .replaceAll("</blockquote><blockquote>", "");
  // A fence's language class isn't in the Markdown, and does nothing without a
  // stylesheet, which alone would fail this comparison.
  return again === markupSkeleton(html).replace(/<code class="language-[^"]*">/g, "<code>");
}

/**
 * For a Markdown comparison: whether the sanitized HTML of the two sides differs
 * in something the diff may not show. Errs towards true: a needless notice costs
 * a click, a missing one lets a style change that hides text pass as a spelling
 * fix.
 */
function hidesMarkup(from: LoadedSide, to: LoadedSide): boolean {
  if (from.html === null || to.html === null || from.html === to.html) return false;
  // Same text, different HTML; or script, which Markdown may elide.
  if (from.text === to.text) return true;
  if (from.side.script_profile === "scripted" || to.side.script_profile === "scripted") return true;
  if (markupSkeleton(from.html) === markupSkeleton(to.html)) return false;
  return !(markdownShowsAll(from.html, from.text) && markdownShowsAll(to.html, to.text));
}

function sideOf(r: Omit<DiffSide, "version"> & { version_no: number }): DiffSide {
  return {
    version: r.version_no,
    title: r.title,
    description: r.description,
    source_format: r.source_format,
    script_profile: r.script_profile,
    sanitizer_v: r.sanitizer_v,
  };
}

function docFieldsOf(r: DocFields): DocFields {
  return { tags: r.tags, slug: r.slug, status: r.status, superseded_by: r.superseded_by };
}

export type DiffRequest = {
  from?: number | null;
  to?: number | null;
  representation?: DiffRepresentation;
  format?: DiffFormat;
  limits?: DiffOptions;
};

/** Diff two versions of a live document. See the module header. */
export async function diffDocumentCore(
  env: Env,
  publicId: string,
  req: DiffRequest = {},
): Promise<DocumentDiffOk | DiffErr> {
  const pair = await resolveDiffPair(env, publicId, req.from ?? null, req.to ?? null);
  if (!pair.ok) return pair;
  const representation = req.representation ?? "rendered";
  const format = req.format ?? "markdown";

  const to = await loadSide(env, publicId, pair.to, representation, format);
  if (!to.ok) return to;
  const from =
    pair.from === pair.to
      ? to
      : pair.from === EMPTY_VERSION
        ? emptySide(to)
        : await loadSide(env, publicId, pair.from, representation, format);
  if (!from.ok) return from;

  const d = diffLines(from.text, to.text, {
    ...req.limits,
    fromLabel: pair.from === EMPTY_VERSION ? "empty" : `v${pair.from}`,
    toLabel: `v${pair.to}`,
  });
  const change: DiffStats = {
    identical: d.identical,
    markup_only: d.identical && from.html !== to.html,
    unshown_markup: representation === "rendered" && format === "markdown" && hidesMarkup(from, to),
    unified: d.unified,
    added: d.added,
    removed: d.removed,
    truncated: d.truncated,
    truncated_by: d.truncatedBy,
  };
  return {
    ok: true,
    public_id: publicId,
    representation,
    format: representation === "source" ? to.side.source_format : format,
    from: from.side,
    to: to.side,
    current_version: pair.current_ver,
    published_version: pair.published_ver,
    converter_v: representation === "rendered" && format === "markdown" ? converterVersion() : null,
    ...to.doc,
    ...change,
  };
}
