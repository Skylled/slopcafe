// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Pure half of the Markdown twin (`/d/<id>.md`, `/s/<slug>.md`, and
 * `Accept: text/markdown` on the un-suffixed URLs): addressing, negotiation,
 * the validator, and the header block. No env, no I/O — the gated read is
 * src/serve-markdown.ts. Unit-tested in test/markdown-twin.test.mjs.
 */

import { normalizeDescriptionForDisplay, normalizeTitleForDisplay } from "./metadata.js";

/**
 * The address suffix. A dot is in neither the `public_id` charset
 * (`PUBLIC_ID_RE`) nor the slug charset (`SLUG_RE`), so `<handle>.md` can never
 * collide with a real handle. It exists because most agent fetch tools cannot
 * set request headers; `Accept` serves the ones that can.
 */
export const MARKDOWN_SUFFIX = ".md";

/** The twin's URL for a document's canonical human URL (`…/d/<id>`, `…/s/<slug>`). */
export function markdownTwinUrl(canonicalUrl: string): string {
  return canonicalUrl + MARKDOWN_SUFFIX;
}

/** The `Link` header value advertising the twin from a shell response. */
export function markdownAlternateLink(canonicalUrl: string): string {
  return `<${markdownTwinUrl(canonicalUrl)}>; rel="alternate"; type="text/markdown"`;
}

/** RFC 9110 qvalue; a malformed one disqualifies its range (0), so garbage never flips a default. */
function qvalue(params: string[]): number {
  for (const p of params) {
    const m = /^\s*q\s*=\s*(.*?)\s*$/i.exec(p);
    if (m) return /^(?:0(?:\.\d{0,3})?|1(?:\.0{0,3})?)$/.test(m[1]!) ? Number(m[1]) : 0;
  }
  return 1;
}

/**
 * Does this `Accept` value ask for Markdown and not prefer HTML?
 *
 * Markdown must be NAMED (`text/markdown`, or the older `text/x-markdown`): a
 * wildcard is what curl, HTTP libraries and browsers send, and none of them may
 * be moved off the representation they get today. HTML's quality is resolved by
 * RFC 9110 precedence (exact type, then `text/*`, then the full wildcard). A
 * tie goes to Markdown: `text/markdown, text/html` comes from an agent fetch
 * tool, and no browser names Markdown at all.
 */
export function prefersMarkdown(accept: string | null): boolean {
  if (!accept) return false;
  let markdown = 0;
  let html: number | null = null;
  let anyText: number | null = null;
  let any: number | null = null;
  for (const range of accept.split(",")) {
    const [rawType, ...params] = range.split(";");
    const type = rawType!.trim().toLowerCase();
    const q = qvalue(params);
    if (type === "text/markdown" || type === "text/x-markdown") markdown = Math.max(markdown, q);
    else if (type === "text/html" || type === "application/xhtml+xml") html = Math.max(html ?? 0, q);
    else if (type === "text/*") anyText = Math.max(anyText ?? 0, q);
    else if (type === "*/*") any = Math.max(any ?? 0, q);
  }
  return markdown > 0 && markdown >= (html ?? anyText ?? any ?? 0);
}

/**
 * The handle whose Markdown twin a `GET /d/<segment>` or `GET /s/<segment>`
 * wants, or null when the request is for the ordinary page. The suffix wins
 * regardless of `Accept`: a URL that names a representation is unambiguous.
 */
export function markdownTarget(segment: string, accept: string | null): string | null {
  if (segment.endsWith(MARKDOWN_SUFFIX)) return segment.slice(0, -MARKDOWN_SUFFIX.length);
  return prefersMarkdown(accept) ? segment : null;
}

/** Bump when `markdownHeaderBlock` changes its output, so cached twins revalidate. */
const HEADER_BLOCK_VERSION = 1;

/**
 * Strong validator for the twin. Deliberately NOT the `"v<n>"` of the HTML:
 *   - an HTML tag presented here (or this one there) must not produce a 304 for
 *     the other representation, since `Accept` puts both at one URL;
 *   - sent back as `If-Match` on a `PUT`, it fails `parseIfMatch` outright
 *     instead of being read as a version to overwrite.
 * The converter stamp is in the tag because this body, unlike the HTML, changes
 * when the converter does. The `public_id` is in it because a slug URL can come
 * to serve a different document (a re-pointed redirect followed with
 * `?follow_redirects=true`, or a released slug claimed again), and the version
 * alone would validate the old document's text as the new one's.
 */
export function markdownEtag(publicId: string, versionNo: number, converterV: string): string {
  return `"md${HEADER_BLOCK_VERSION}-${publicId}-v${versionNo}-${converterV}"`;
}

/** `If-None-Match` against one tag: exact, `*`, comma list, weak comparison. No bare-version tolerance. */
export function etagListMatches(header: string | null, tag: string): boolean {
  if (!header) return false;
  return header.split(",").some((part) => {
    const t = part.trim();
    return t === "*" || t === tag || t === `W/${tag}`;
  });
}

/** A YAML double-quoted scalar: JSON's string form, plus the line breaks YAML 1.1 honours and JSON leaves raw. */
function yamlString(s: string): string {
  return JSON.stringify(s).replace(
    /[\u007f-\u009f\u2028\u2029]/g,
    (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`,
  );
}

/**
 * The YAML front matter that opens every twin.
 *
 * Front matter because it is the one Markdown metadata convention that both
 * tooling and models already read as "about the document, not part of it".
 * ALWAYS present and always first, so the first block is always the server's: a
 * body that opens with its own `---` block cannot pass for it. Strings go
 * through the shell's display normalization (bidi/control/zero-width stripped,
 * capped) and are quoted, so a title cannot add a key or close the block.
 *
 * ONLY fields the anonymous shell already shows. In particular no last-modified
 * time: `documents.updated_at` moves on an UNPROMOTED write, so printing it on
 * a public document would announce staged work; and the served version's own
 * timestamp is not on any anonymous surface today. Tags, status, slug (unless
 * it is the address asked for) and author are likewise left out.
 */
export function markdownHeaderBlock(meta: {
  title: string | null;
  description: string | null;
  /** The human page this is the twin of. */
  url: string;
  /** The SERVED version (src/served-version.ts), never `current_ver`. */
  version: number;
  /** `documents.created_at` — the shell toolbar's "Created". */
  createdAt: string;
}): string {
  const title = meta.title ? normalizeTitleForDisplay(meta.title) : "";
  const description = meta.description ? normalizeDescriptionForDisplay(meta.description) : "";
  const lines = ["---"];
  if (title) lines.push(`title: ${yamlString(title)}`);
  if (description) lines.push(`description: ${yamlString(description)}`);
  lines.push(
    `url: ${yamlString(meta.url)}`,
    `version: ${meta.version}`,
    `created: ${yamlString(meta.createdAt)}`,
    "---",
  );
  return `${lines.join("\n")}\n\n`;
}
