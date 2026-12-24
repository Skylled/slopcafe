// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Pure HTML helpers for the operator's version-review pages, plus the links
 * other operator surfaces use to reach them. A leaf (html.ts only), so
 * manage.ts, serve-shell.ts and manage-diff.ts can all import it without a cycle.
 *
 * `reviewText` is the one that matters. These pages exist so a human can read
 * agent-written markup and script before it goes public, so what is on screen
 * must be what is in the bytes. Escaping alone does not give that: a bidi
 * override can make code DISPLAY in a different order than it runs ("Trojan
 * Source"), and zero-width characters can hide a difference completely. Both
 * are therefore drawn as visible code-point markers.
 */

import { escapeHtml } from "./html.js";
import { HIDDEN_CHARS_SRC } from "./note-input.js";

export type ReviewView = "markdown" | "html" | "source";

/** `href` value for the diff page, already escaped for an attribute.
 *  `publicId` must be PUBLIC_ID_RE-checked by the caller. */
export function diffHref(publicId: string, from: number | null, to: number, view?: ReviewView): string {
  const q = [from === null ? "" : `from=${from}`, `to=${to}`, view ? `view=${view}` : ""].filter(Boolean);
  return `/d/${publicId}/manage/diff?${q.join("&amp;")}`;
}

/** `href` value for the manage page. `reviewed` is the version the operator has
 *  just read; Manage offers to publish that one and no other. */
export function manageHref(publicId: string, reviewed?: number): string {
  return `/d/${publicId}/manage${reviewed === undefined ? "" : `?reviewed=${reviewed}`}`;
}

/** `href` value for the view-source page, already escaped for an attribute. */
export function sourceHref(publicId: string, version: number, view?: "source" | "html"): string {
  return `/d/${publicId}/manage/source?version=${version}${view ? `&amp;view=${view}` : ""}`;
}

/** The per-row review links of the manage page's version history. */
export function versionReviewLinks(
  publicId: string,
  version: number,
  previous: number | null,
  published: number | null,
): string {
  const links: string[] = [];
  // Nothing published: going public exposes all of it, not just the last edit.
  if (published === null) {
    links.push(`<a href="${diffHref(publicId, 0, version)}">Full text</a>`);
  }
  if (published !== null && published !== version) {
    links.push(`<a href="${diffHref(publicId, published, version)}">Diff vs published</a>`);
  }
  if (previous !== null && previous !== published) {
    links.push(`<a href="${diffHref(publicId, previous, version)}">Diff vs previous</a>`);
  }
  links.push(`<a href="${sourceHref(publicId, version)}">Source</a>`);
  return links.join("<br>");
}

// Characters that render as nothing or reorder their neighbours (the notes' set),
// plus the control characters a note may not contain but a document may: all of
// C0/C1 except tab and newline. CR is shown, since CRLF vs LF is a real difference.
// Escapes only, so no invisible character appears in this file.
const INVISIBLE_RE = new RegExp(String.raw`${HIDDEN_CHARS_SRC}|[\u0000-\u0008\u000B-\u001F\u007F-\u009F]`, "gu");

/** Escape untrusted text for display, drawing invisible characters as markers. */
export function reviewText(s: string): string {
  return markInvisible(s, (cp) => `<span class="inv">${cp}</span>`);
}

function markInvisible(s: string, mark: (codePoint: string) => string): string {
  return escapeHtml(s).replace(INVISIBLE_RE, (c) =>
    mark(`U+${c.codePointAt(0)!.toString(16).toUpperCase().padStart(4, "0")}`),
  );
}

/**
 * Render a unified diff (src/diff.ts output) with line numbers. Parsing by the
 * first character is unambiguous: every content line carries its sign, so a
 * line starting `@@` can only be a hunk header.
 */
export function renderUnifiedDiff(unified: string): string {
  let a = 0;
  let b = 0;
  const row = (cls: string, na: number | "", nb: number | "", text: string) =>
    `<div class="${cls}"><i>${na}</i><i>${nb}</i>${reviewText(text)}</div>`;
  return unified
    .split("\n")
    .slice(2, -1) // the ---/+++ labels, and the empty tail after the last newline
    .map((l) => {
      switch (l[0]) {
        case "@": {
          const h = /^@@ -(\d+)(?:,\d+)? \+(\d+)/.exec(l);
          a = Number(h?.[1] ?? 0);
          b = Number(h?.[2] ?? 0);
          return row("hunk", "", "", l);
        }
        case "-":
          return row("del", a++, "", l);
        case "+":
          return row("add", "", b++, l);
        case "\\":
          return row("meta", "", "", l);
        default:
          return row("ctx", a++, b++, l);
      }
    })
    .join("");
}

/** Beyond this many lines the per-line numbering costs more than it helps. */
const MAX_NUMBERED_LINES = 20_000;
/** Beyond this many invisible characters a marker is bare text, `[U+200B]`. A
 *  styled one is ~34x the byte it stands for, so a 5 MiB document made of them
 *  would be a 160 MB page, more than an isolate holds, and couldn't be reviewed. */
const MAX_STYLED_MARKERS = 50_000;

/** One text, escaped, with line numbers while that stays affordable. */
export function renderPlainText(text: string): string {
  let markers = 0;
  for (const _ of text.matchAll(INVISIBLE_RE)) if (++markers > MAX_STYLED_MARKERS) return markInvisible(text, (cp) => `[${cp}]`);
  const lines = text.split("\n");
  if (lines[lines.length - 1] === "") lines.pop();
  if (lines.length > MAX_NUMBERED_LINES) return reviewText(text);
  return lines.map((l, i) => `<div><i>${i + 1}</i>${reviewText(l)}</div>`).join("");
}
