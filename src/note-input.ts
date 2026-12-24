// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Document-note input rules (migration 0023) — the pure half of
 * src/document-notes.ts, a leaf so test/notes.test.mjs runs it directly.
 *
 * REJECT, NEVER REPAIR. A note is somebody's words (or a form's answers) on
 * their way to somebody who can't ask what was meant, so anything over a limit
 * or malformed is refused with a coded error and nothing is truncated or
 * stripped. The one normalization is CRLF/CR → LF, because an HTML <textarea>
 * submits CRLF for the newline the operator typed.
 */

import type { NoteData } from "./contract.js";

/** Limits are UTF-8 bytes, not characters: that is what storage and an agent's
 *  context both pay for. */
export const MAX_NOTE_BODY_BYTES = 8 * 1024;
export const MAX_NOTE_DATA_BYTES = 16 * 1024;
/** Tighter for a note composed by a document's script: a human has to be able
 *  to actually READ what they are confirming on the viewer's bar. */
export const MAX_RESPONSE_BODY_BYTES = 2 * 1024;
export const MAX_RESPONSE_DATA_BYTES = 4 * 1024;
export const MAX_NOTE_DATA_DEPTH = 32;

/** Notes per document, open and resolved together. The operator's ceiling is
 *  higher so an agent stuck in a loop can fill its own allowance but can never
 *  use up the human's room to say stop. */
export const MAX_NOTES_AGENT = 500;
export const MAX_NOTES_OPERATOR = 600;

export type NoteInput = {
  body: string;
  data?: unknown;
  resolves?: string | null;
  version?: number | null;
};

export type ValidNote = {
  body: string;
  /** Serialized JSON, or null. */
  data: string | null;
  resolves: string | null;
  version: number | null;
};

export type NoteInputErr =
  | { ok: false; code: "invalid_note"; message: string }
  | { ok: false; code: "too_large"; message: string; limit: number };

/** Refusals that depend on stored state (src/document-notes.ts decides them). */
export type NoteRefusal =
  | { code: "note_not_found" }
  | { code: "note_already_resolved" }
  | { code: "notes_full"; limit: number }
  | { code: "version_not_found"; version: number };

/** One sentence per refusal, shared by HTTP, MCP and the Manage page. */
export function noteErrorText(e: Pick<NoteInputErr, "code" | "message"> | NoteRefusal): string {
  switch (e.code) {
    case "invalid_note":
    case "too_large":
      return e.message;
    case "note_not_found":
      return "no such note on this document";
    case "note_already_resolved":
      return "that note is already resolved; add a note without `resolves` if there is more to say";
    case "notes_full":
      return `this document already holds ${e.limit} notes, the most this writer may add to; ask the operator to delete old ones`;
    case "version_not_found":
      return `this document has no version ${e.version} a note of this kind could have been written against`;
  }
}

export type NoteLimits = { body: number; data: number };
export const NOTE_LIMITS: NoteLimits = { body: MAX_NOTE_BODY_BYTES, data: MAX_NOTE_DATA_BYTES };
export const RESPONSE_LIMITS: NoteLimits = { body: MAX_RESPONSE_BODY_BYTES, data: MAX_RESPONSE_DATA_BYTES };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

const bytes = (s: string) => new TextEncoder().encode(s).length;
const invalid = (message: string): NoteInputErr => ({ ok: false, code: "invalid_note", message });

/** C0/C1 controls and DEL, except tab and newline. Built from code points so no
 *  invisible character sits in this source. */
function hasControlChar(s: string): boolean {
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    if (c === 9 || c === 10) continue;
    if (c < 32 || (c >= 127 && c < 160)) return true;
  }
  return false;
}

/** What a body may not consist ENTIRELY of: `HIDDEN_CHARS_SRC`, the emoji selector
 *  it excepts, whitespace, and the characters that are neither hidden nor
 *  whitespace to Unicode but display as nothing: braille blank, the null notehead,
 *  the Egyptian blanks, the Khitan filler. A body like that says nothing to its
 *  reader, yet as an answer it would close the note it answers. */
const isBlank = (s: string): boolean => s.replace(new RegExp(blankCharsSrc(), "gu"), "") === "";
/** A function, because `HIDDEN_CHARS_SRC` is defined further down. */
export const blankCharsSrc = (): string =>
  String.raw`${HIDDEN_CHARS_SRC}|[\uFE0F\p{White_Space}\u2800\u{1D159}\u{13441}\u{13442}\u{16FE4}]`;
/** Everything `refusedCharClass` refuses, for the viewer's own check. */
export const REFUSED_NOTE_CHARS_SRC = String.raw`[\u202A-\u202E\u2066-\u2069\u{E0000}-\u{E007F}]`;

/** Characters that make a note read differently from what is stored, or carry text
 *  only a program sees. The operator's pages mark hidden characters; an agent gets
 *  a note raw, so these never get in. Direction MARKS (U+200E, U+200F, U+061C) stay
 *  legal: ordinary right-to-left text uses them. The cost of the tag rule is three
 *  flag emoji (England, Scotland, Wales), which are spelled with tag characters. */
function refusedCharClass(s: string): string | null {
  if (/[\u202A-\u202E\u2066-\u2069]/.test(s)) {
    return "direction-control characters (U+202A to U+202E, U+2066 to U+2069)";
  }
  if (/[\u{E0000}-\u{E007F}]/u.test(s)) return "Unicode tag characters (U+E0000 to U+E007F)";
  return null;
}

export function validateNoteInput(
  input: NoteInput,
  limits: NoteLimits = NOTE_LIMITS,
): { ok: true; note: ValidNote } | NoteInputErr {
  if (typeof input.body !== "string") return invalid("'body' is required: the note's plain text");
  const body = input.body.replace(/\r\n?/g, "\n");
  if (bytes(body) > limits.body) {
    return { ok: false, code: "too_large", limit: limits.body, message: `note body exceeds ${limits.body} bytes (UTF-8)` };
  }
  if (hasControlChar(body)) return invalid("'body' may not contain control characters other than tab and newline");
  const inBody = refusedCharClass(body);
  if (inBody !== null) return invalid(`'body' may not contain ${inBody}`);
  if (isBlank(body)) return invalid("'body' must not be blank: it needs at least one visible character");
  // A lone surrogate can't be encoded: storing it would silently change it.
  if (/\p{Surrogate}/u.test(body)) return invalid("'body' is not well-formed Unicode");

  let data: string | null = null;
  if (input.data !== undefined && input.data !== null) {
    if (typeof input.data !== "object") return invalid("'data' must be a JSON object or array");
    // Depth first, and bounded: JSON.stringify recurses.
    if (!withinDepth(input.data, MAX_NOTE_DATA_DEPTH)) {
      return invalid(`'data' nests deeper than ${MAX_NOTE_DATA_DEPTH} levels`);
    }
    data = JSON.stringify(input.data);
    if (bytes(data) > limits.data) {
      return { ok: false, code: "too_large", limit: limits.data, message: `note data exceeds ${limits.data} bytes serialized` };
    }
    // JSON leaves these characters as they are, so the text covers every key and value.
    const inData = refusedCharClass(data);
    if (inData !== null) return invalid(`'data' may not contain ${inData}`);
  }

  let resolves: string | null = null;
  if (input.resolves !== undefined && input.resolves !== null) {
    if (typeof input.resolves !== "string" || !UUID.test(input.resolves)) {
      return invalid("'resolves' must be a note id");
    }
    resolves = input.resolves;
  }

  let version: number | null = null;
  if (input.version !== undefined && input.version !== null) {
    if (!Number.isInteger(input.version) || input.version < 1) {
      return invalid("'version' must be a positive integer");
    }
    version = input.version;
  }
  return { ok: true, note: { body, data, resolves, version } };
}

function withinDepth(value: unknown, depth: number): boolean {
  if (typeof value !== "object" || value === null) return true;
  if (depth === 0) return false;
  for (const child of Object.values(value)) if (!withinDepth(child, depth - 1)) return false;
  return true;
}

/** Decode the stored payload. The writer guarantees valid JSON; a bad row
 *  degrades to null rather than taking the whole list down. */
export function parseStoredNoteData(raw: string | null): NoteData | null {
  if (raw === null) return null;
  try {
    const v: unknown = JSON.parse(raw);
    return typeof v === "object" && v !== null ? (v as NoteData) : null;
  } catch {
    return null;
  }
}

/**
 * Make invisible characters visible as `[U+202E]`: bidi controls, zero-widths,
 * tag characters and variation selectors (the emoji presentation selector
 * U+FE0F excepted), plus DEL and the C1 controls. A new note can't hold some of
 * these (`validateNoteInput`), but a document's source, which the review pages
 * show, can hold any. Unicode's own properties rather than a list, so
 * none is missed. For the surfaces where a HUMAN judges a note's text — a
 * right-to-left override that makes a note read differently from what is stored,
 * or text hidden from the reader and not from the next agent, is an attack on
 * exactly that judgement. The viewer bridge splices the same set into its
 * confirmation bar (src/viewer-bridge.ts), and the operator's review pages build
 * on it (src/review-html.ts).
 */
export const HIDDEN_CHARS_SRC = String.raw`(?!\uFE0F)[\p{Cf}\p{Default_Ignorable_Code_Point}\u2028\u2029\u007f-\u009f]`;
export function revealHiddenChars(s: string): string {
  return s.replace(
    new RegExp(HIDDEN_CHARS_SRC, "gu"),
    (c) => `[U+${c.codePointAt(0)!.toString(16).toUpperCase().padStart(4, "0")}]`,
  );
}
