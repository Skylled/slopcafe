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

export type ReviewView = "markdown" | "html" | "source";

/** `href` value for the diff page, already escaped for an attribute.
 *  `publicId` must be PUBLIC_ID_RE-checked by the caller. */
export function diffHref(publicId: string, from: number | null, to: number, view?: ReviewView): string {
  const q = [from === null ? "" : `from=${from}`, `to=${to}`, view ? `view=${view}` : ""].filter(Boolean);
  return `/d/${publicId}/manage/diff?${q.join("&amp;")}`;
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
  if (published !== null && published !== version) {
    links.push(`<a href="${diffHref(publicId, published, version)}">Diff vs published</a>`);
  }
  if (previous !== null && previous !== published) {
    links.push(`<a href="${diffHref(publicId, previous, version)}">Diff vs previous</a>`);
  }
  links.push(`<a href="${sourceHref(publicId, version)}">Source</a>`);
  return links.join("<br>");
}

// Characters that render as nothing, or that reorder their neighbours. Built
// from hex ranges so no invisible character appears in this file. U+FE0F (emoji
// presentation) is deliberately absent: it is everywhere and hides nothing.
const INVISIBLE_RANGES: ReadonlyArray<readonly [number, number]> = [
  [0x00, 0x08], // C0 controls; tab and newline are legitimate
  [0x0b, 0x1f], // …and CR is shown, since CRLF vs LF is a real difference
  [0x7f, 0x9f], // DEL + C1 controls
  [0xad, 0xad], // soft hyphen
  [0x34f, 0x34f], // combining grapheme joiner
  [0x61c, 0x61c], // Arabic letter mark
  [0x115f, 0x1160], // Hangul fillers
  [0x17b4, 0x17b5],
  [0x180b, 0x180e], // Mongolian selectors + vowel separator
  [0x200b, 0x200f], // zero-width + directional marks
  [0x2028, 0x202e], // line/paragraph separators + bidi embeddings/overrides
  [0x2060, 0x206f], // word joiner, invisible operators, bidi isolates
  [0x3164, 0x3164], // Hangul filler
  [0xfe00, 0xfe0e], // variation selectors
  [0xfeff, 0xfeff], // BOM / zero-width no-break space
  [0xffa0, 0xffa0],
  [0xfff9, 0xfffb], // interlinear annotation
  [0xe0000, 0xe0fff], // tags + supplementary variation selectors
];
const hex = (n: number) => `\\u{${n.toString(16)}}`;
const INVISIBLE_RE = new RegExp(`[${INVISIBLE_RANGES.map(([a, b]) => `${hex(a)}-${hex(b)}`).join("")}]`, "gu");

/** Escape untrusted text for display, drawing invisible characters as markers. */
export function reviewText(s: string): string {
  return escapeHtml(s).replace(
    INVISIBLE_RE,
    (c) => `<span class="inv">U+${c.codePointAt(0)!.toString(16).toUpperCase().padStart(4, "0")}</span>`,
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

/** One text, escaped, with line numbers while that stays affordable. */
export function renderPlainText(text: string): string {
  const lines = text.split("\n");
  if (lines[lines.length - 1] === "") lines.pop();
  if (lines.length > MAX_NUMBERED_LINES) return reviewText(text);
  return lines.map((l, i) => `<div><i>${i + 1}</i>${reviewText(l)}</div>`).join("");
}
