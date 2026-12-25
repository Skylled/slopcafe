// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Optional document metadata: title and description (per-version) plus tags
 * (document-level since migration 0012, like slug).
 *
 * Three concerns live here so src/document-write.ts can stay focused on the
 * sanitize/cap-check/R2/D1 sequence:
 *
 *   1. Input validation — what an agent supplies (via MCP tool args or HTTP
 *      X-Doc-* headers) before we store it. Lightweight: NFC normalize,
 *      strip ASCII control characters, collapse whitespace, length cap.
 *      Tags additionally have a [A-Za-z0-9_-] charset restriction enforced
 *      by silently stripping disallowed bytes (per the user's "sanitize"
 *      framing — invalid chars don't reject the request).
 *
 *   2. Derivation — when an agent omits a title, pull one out of the
 *      already-sanitized HTML. First <h1>'s text content, or fall back to
 *      the first ~80 chars of stripped-tag text. Runs on POST-sanitize
 *      bytes so derived titles can't leak content the sanitizer stripped.
 *
 *   3. Display normalization — applied at SHELL render time (src/serve-shell.ts),
 *      NOT at write. Strips Unicode bidi overrides + zero-width + control
 *      chars so a malicious title can't reorder the " | Slopcafe" brand
 *      suffix visually in a browser tab. The defense is intentionally
 *      layered: write-time validation preserves agent intent for the API
 *      surface (list_documents returns the raw stored value), and the
 *      shell page applies the stronger anti-phishing pass for humans.
 *
 * The "shape" of inputs the rest of the system uses (DocumentMetadataInput,
 * ResolvedMetadata) is exported here too so neither callers nor core have
 * to redefine it.
 */

import type { ScriptProfile } from "./contract.js";


// ---------------------------------------------------------------------------
// Public limits & constants
// ---------------------------------------------------------------------------

/** Brand suffix appended to the shell `<title>` tag — see formatPageTitle. */
export const SITE_BRAND = "Slopcafe";

/** Cap on agent-supplied title input (pre-display-normalization). */
export const TITLE_MAX_INPUT_CHARS = 300;

/** Cap on titles derived from document content (H1 or first-N fallback). */
export const TITLE_MAX_DERIVED_CHARS = 200;

/** Final cap applied at display time after anti-phishing normalization. */
export const TITLE_DISPLAY_MAX_CHARS = 200;

/** Cap on agent-supplied description input. */
export const DESCRIPTION_MAX_CHARS = 500;

/** Max number of tags retained per document (extras are silently dropped). */
export const TAGS_MAX_COUNT = 10;

/** Cap on a single tag's char count after sanitization. */
export const TAG_MAX_CHARS = 32;

/** Anything not in this set is stripped from tags at write time. */
const TAG_CHAR_RE = /[^A-Za-z0-9_-]/g;

/** Cap on a slug's char count. Lower than tags' 32 because URL-style slugs */
/** are typically much shorter; 64 leaves room for kebab-case multi-word IDs. */
export const SLUG_MAX_CHARS = 64;

/**
 * Allowed slug shape: lowercase URL-safe identifier, 1-64 chars, must start
 * and end with alphanumeric (so `-foo`, `foo-`, `_foo`, `foo_` are rejected).
 * Underscore and hyphen are allowed in the middle. Single-char slugs match
 * the `[a-z0-9]` half of the alternation.
 *
 * Unlike tags (which silently sanitize invalid chars), slug validation
 * REJECTS invalid input — uniqueness means a silently-mutated input could
 * unexpectedly collide with another doc. The caller surfaces invalid_slug
 * as a distinct error code (see resolveSlug in src/document-slug.ts).
 */
const SLUG_RE = /^[a-z0-9](?:[a-z0-9_-]{0,62}[a-z0-9])?$/;

// ---------------------------------------------------------------------------
// Char-range strip regexes, built programmatically.
//
// We construct these from numeric ranges rather than embedding literal
// control / bidi / zero-width characters in source — those are invisible
// in most editors and trivially lost in a refactor or copy-paste. The
// hex-number tables below are the reviewable surface.
// ---------------------------------------------------------------------------

/**
 * Code-point ranges stripped from titles at DISPLAY time
 * (normalizeTitleForDisplay). Each tuple is inclusive [lo, hi]:
 *
 *   0x0000–0x0008  C0 controls (non-whitespace)
 *   0x000E–0x001F  C0 controls (non-whitespace)
 *   0x007F–0x009F  DEL + C1 controls
 *   0x200B–0x200D  ZWSP, ZWNJ, ZWJ
 *   0x2060         word joiner
 *   0x202A–0x202E  legacy bidi overrides (LRE/RLE/PDF/LRO/RLO)
 *   0x2066–0x2069  Unicode 6.3 bidi isolates (LRI/RLI/FSI/PDI)
 *   0xFEFF         BOM / zero-width no-break space
 *
 * The whitespace-class controls (U+0009 TAB, U+000A LF, U+000B VT, U+000C FF,
 * U+000D CR) are deliberately NOT stripped here — they pass through and get
 * folded to a single space by WS_RUN_RE. Stripping them outright would
 * silently merge words ("a\tb" → "ab" instead of "a b"), which is worse
 * for screen-reader / search use than the visible whitespace they replace.
 */
const DISPLAY_STRIP_RANGES: ReadonlyArray<readonly [number, number]> = [
  [0x0000, 0x0008],
  [0x000e, 0x001f],
  [0x007f, 0x009f],
  [0x200b, 0x200d],
  [0x2060, 0x2060],
  [0x202a, 0x202e],
  [0x2066, 0x2069],
  [0xfeff, 0xfeff],
];

/**
 * Code-point ranges stripped at WRITE time (validateTitleInput,
 * validateDescriptionInput). Just non-whitespace C0 + C1 controls; bidi
 * and zero-width are preserved in storage so agents reading back via
 * list_documents see what they supplied byte-for-byte (modulo NFC +
 * whitespace fold + length). Whitespace controls (TAB/LF/CR/VT/FF) pass
 * through to be folded to spaces by WS_RUN_RE — see the comment on
 * DISPLAY_STRIP_RANGES for why.
 */
const INPUT_STRIP_RANGES: ReadonlyArray<readonly [number, number]> = [
  [0x0000, 0x0008],
  [0x000e, 0x001f],
  [0x007f, 0x009f],
];

const DISPLAY_STRIP_RE = makeCharRangeRegExp(DISPLAY_STRIP_RANGES);
const INPUT_CONTROL_STRIP_RE = makeCharRangeRegExp(INPUT_STRIP_RANGES);

/** Collapse any run of whitespace (space/tab/newline/etc.) to a single space. */
const WS_RUN_RE = /\s+/g;

/**
 * Compose a global RegExp matching any character in the supplied code-point
 * ranges. Built via the RegExp constructor with `\\uXXXX` escapes so the
 * source file stays printable-ASCII.
 */
function makeCharRangeRegExp(
  ranges: ReadonlyArray<readonly [number, number]>,
): RegExp {
  const cls = ranges
    .map(([lo, hi]) =>
      lo === hi ? unicodeEscape(lo) : `${unicodeEscape(lo)}-${unicodeEscape(hi)}`,
    )
    .join("");
  return new RegExp("[" + cls + "]", "g");
}

function unicodeEscape(cp: number): string {
  return "\\u" + cp.toString(16).toUpperCase().padStart(4, "0");
}

// ---------------------------------------------------------------------------
// Public types
// ---------------------------------------------------------------------------

/**
 * Caller-supplied metadata for a publish/update operation.
 *
 * Semantics:
 *   - `undefined` field → inherit from prior version on UPDATE; default
 *     (derive title / null description) on PUBLISH. EXCEPT `tags`, which is
 *     document-level (migration 0012, like `slug`): `undefined` leaves the
 *     document's tags ALONE on update; PUBLISH defaults to `[]`.
 *   - `""` title → re-derive from new content (override prior derivation).
 *   - `""` description → clear to null.
 *   - `[]` tags → clear the document's tags (NULL on `documents.tags`).
 *   - Non-empty value → use as-is (after validation/sanitization).
 *
 * The resolution happens inside src/document-write.ts — title/description against the
 * prior version, tags against the document row; this module just defines the
 * shape.
 */
export type DocumentMetadataInput = {
  title?: string;
  description?: string;
  tags?: string[];
  /**
   * Optional document slug (unique handle, releaseable on revoke). Lives
   * on the `documents` row — not per-version — so the resolution path in
   * document-write.ts treats this field differently from the per-version triple:
   *
   *   - `undefined` → no change (keep current slug on update; null on publish)
   *   - `""`        → clear (release the slug; documents.slug = NULL)
   *   - non-empty   → claim after validateSlugInput; collides if taken
   *
   * Validation is REJECT-on-invalid (not silently sanitize), so the caller
   * surfaces a distinct `invalid_slug` error code rather than mutating the
   * agent's input.
   */
  slug?: string;
};

/**
 * What ends up stored on the versions row (and surfaced to agents on read).
 * `title` is null when neither agent input nor derivation produced one
 * (typical for documents with no text content).
 *
 * Tags are NOT here: since migration 0012 they live on `documents` (document-
 * level classification, like `slug`), resolved separately by the write path —
 * see `resolveTagsForWrite` in src/document-write.ts.
 */
export type ResolvedMetadata = {
  title: string | null;
  description: string | null;
};

// ---------------------------------------------------------------------------
// Input validators
// ---------------------------------------------------------------------------

/**
 * Normalize an agent-supplied title for storage. Returns the cleaned string
 * (may be empty — callers interpret "" as "re-derive from content").
 *
 * Bidi chars are preserved here — the anti-phishing strip lives at display
 * time so list_documents can return the raw stored value to agents.
 */
export function validateTitleInput(raw: string): string {
  return raw
    .normalize("NFC")
    .replace(INPUT_CONTROL_STRIP_RE, "")
    .replace(WS_RUN_RE, " ")
    .trim()
    .slice(0, TITLE_MAX_INPUT_CHARS);
}

/**
 * Normalize an agent-supplied description for storage. Returns the cleaned
 * string (may be empty — callers interpret "" as "clear to null").
 *
 * Same shape as validateTitleInput: NFC + strip control + collapse whitespace
 * + trim + cap. Bidi is preserved (description isn't a phishing surface — it
 * surfaces as <meta name="description"> which the browser doesn't render in
 * the tab title).
 */
export function validateDescriptionInput(raw: string): string {
  return raw
    .normalize("NFC")
    .replace(INPUT_CONTROL_STRIP_RE, "")
    .replace(WS_RUN_RE, " ")
    .trim()
    .slice(0, DESCRIPTION_MAX_CHARS);
}

/**
 * Clean an array of agent-supplied tags. Per tag: strip chars outside
 * [A-Za-z0-9_-], truncate to TAG_MAX_CHARS, drop empties. Dedupe
 * (case-sensitive — "AI" and "ai" are distinct, preserving agent intent).
 * Cap the array to TAGS_MAX_COUNT.
 *
 * Defensive: accepts `unknown` so it can safely handle MCP / JSON inputs
 * that may not have been type-checked at the boundary.
 */
export function sanitizeTagsInput(input: unknown): string[] {
  if (!Array.isArray(input)) return [];
  const seen = new Set<string>();
  const out: string[] = [];
  for (const raw of input) {
    if (typeof raw !== "string") continue;
    const cleaned = raw.replace(TAG_CHAR_RE, "").slice(0, TAG_MAX_CHARS);
    if (cleaned.length === 0) continue;
    if (seen.has(cleaned)) continue;
    seen.add(cleaned);
    out.push(cleaned);
    if (out.length >= TAGS_MAX_COUNT) break;
  }
  return out;
}

/** Why a slug input was rejected — used by core to map to error codes. */
export type SlugReject =
  | "too_long"
  | "bad_charset"
  | "must_start_alnum"
  | "must_end_alnum"
  | "empty"
  | "reserved_prefix";

/**
 * Slug namespace reserved for the platform's own bundled documentation
 * (GitHub issue #4). The seeder publishes each seeded doc as
 * `slopcafe-docs-<name>`; no other writer — agent OR operator — may claim a
 * slug under this prefix.
 *
 * WHY OPERATORS TOO. The reservation exists so a seeded slug means exactly one
 * thing on every instance: the platform doc of that name, built from the
 * deployed commit. An operator-authored document sitting at one of these names
 * would be indistinguishable from the real thing to any agent following a tool
 * description, and would collide the moment the seeder ran.
 *
 * The check is enforced in ONE place, `resolveSlug` (src/document-slug.ts) — the
 * chokepoint every write door already funnels through. The seeder is the single
 * caller that passes it explicitly.
 */
export const RESERVED_SLUG_PREFIX = "slopcafe-docs-";

/** True when `slug` falls in the reserved platform-documentation namespace. */
export function isReservedSlug(slug: string): boolean {
  return slug.startsWith(RESERVED_SLUG_PREFIX);
}

/**
 * True when a document holding `slug` is READ-ONLY to this author: an agent may
 * not change the content, tags or status of a document in the reserved
 * namespace. Tool descriptions and the Agent Skill tell every agent to follow
 * those documents, so only the deployment and its operator may say what they
 * contain. Keyed on the document's CURRENT slug, which is set at birth by the
 * seeder and which no agent write can change. Notes stay open: they change no
 * content and are marked untrusted wherever they are listed.
 *
 * Enforced inside the cores (`updateDocumentCore`, `setDocumentTagsCore`,
 * `setDocumentStatusCore`), never in a route handler, as `reserved_document`.
 */
export function isReadOnlyToAuthor(authorKind: "operator" | "agent", slug: string | null): boolean {
  return authorKind === "agent" && slug !== null && isReservedSlug(slug);
}

/** The one message behind `reserved_document`, on HTTP (403) and MCP alike. */
export const RESERVED_DOCUMENT_MESSAGE =
  "this document is maintained by the deployment and is read-only to agents, so nothing was changed; " +
  "ask the operator if it needs correcting (a note on it is allowed)";

/**
 * Validate an agent-supplied slug for storage.
 *
 * Returns `{ ok: true, slug }` on success (lowercased + trimmed input that
 * matches SLUG_RE), or `{ ok: false, reason }` on rejection. The caller
 * surfaces a structured `invalid_slug` error rather than silently mutating
 * input — uniqueness means agents need to know exactly what was rejected.
 *
 * Input is trimmed and lowercased BEFORE the regex check, so `"  My-Slug  "`
 * becomes `"my-slug"` and validates. This is a courtesy convenience — the
 * canonical form an agent should send and store is the lowercased version.
 *
 * Empty input (after trim) is the explicit "clear slug" signal at the
 * caller (`""` in DocumentMetadataInput); this function rejects it so the
 * caller's "is the field present and non-empty?" check handles the clear
 * case before getting here.
 */
export function validateSlugInput(raw: string): { ok: true; slug: string } | { ok: false; reason: SlugReject } {
  const trimmed = raw.trim().toLowerCase();
  if (trimmed.length === 0) return { ok: false, reason: "empty" };
  if (trimmed.length > SLUG_MAX_CHARS) return { ok: false, reason: "too_long" };
  if (!SLUG_RE.test(trimmed)) {
    // Distinguish the three common failure modes so the error message can
    // tell the agent exactly which rule was broken.
    if (!/^[a-z0-9]/.test(trimmed)) return { ok: false, reason: "must_start_alnum" };
    if (!/[a-z0-9]$/.test(trimmed)) return { ok: false, reason: "must_end_alnum" };
    return { ok: false, reason: "bad_charset" };
  }
  return { ok: true, slug: trimmed };
}

/**
 * Render a `SlugReject` code as a human/agent-readable message. Shared by every
 * surface that surfaces an `invalid_slug` error (HTTP `POST`/`PUT /d`, the
 * operator `POST /admin/documents/:id/slug`, and the browser slug form) so the
 * wording stays in lockstep with the validation rules above.
 */
export function formatSlugReject(reason: SlugReject): string {
  switch (reason) {
    case "empty":
      return "slug must be non-empty (pass an empty value to clear an existing slug)";
    case "too_long":
      return "slug exceeds 64 characters";
    case "bad_charset":
      return "slug may only contain lowercase letters, digits, '-', '_'";
    case "must_start_alnum":
      return "slug must start with a lowercase letter or digit";
    case "must_end_alnum":
      return "slug must end with a lowercase letter or digit";
    case "reserved_prefix":
      return `\`${RESERVED_SLUG_PREFIX}\` slugs are reserved for platform documentation`;
  }
}

// ---------------------------------------------------------------------------
// Title derivation from document content
// ---------------------------------------------------------------------------

/** Match the first <h1>...</h1>. `[\s\S]` so newlines inside survive. */
const H1_RE = /<h1\b[^>]*>([\s\S]*?)<\/h1>/i;

/** Strip every HTML tag — used to flatten H1 inner content (or whole-doc). */
const TAG_RE = /<[^>]+>/g;

/**
 * `<script>` elements, whose body is code rather than text. `<style>` is matched
 * (and kept) only so its CSS can't be misread as opening a script. A static
 * document has no `<script>`, so this never changes its title.
 */
const SCRIPT_OR_STYLE_RE = /<(script|style)\b[^>]*>[\s\S]*?<\/\1\s*>/gi;

/** Cap on the fallback-to-first-N-chars derivation when no <h1> exists. */
const TITLE_FALLBACK_CHARS = 80;

/**
 * Pull a usable title out of already-sanitized HTML.
 *
 *   1. First <h1>'s text content (inline tags stripped, entities decoded).
 *   2. Fallback: first TITLE_FALLBACK_CHARS of the document's stripped-tag
 *      text — useful for docs that lead with a paragraph instead of a heading.
 *   3. Returns null when there's no extractable text at all.
 *
 * Runs on POST-sanitize bytes, never on raw agent input. Two reasons that
 * order matters: (a) derived titles reflect exactly what the renderer would
 * show, not what the agent tried to ship; (b) anything the sanitizer
 * stripped can't leak back through the title channel.
 */
export function deriveTitleFromHtml(cleanedHtml: string): string | null {
  const html = cleanedHtml.replace(SCRIPT_OR_STYLE_RE, (el, tag: string) =>
    tag.toLowerCase() === "script" ? " " : el,
  );
  const h1 = H1_RE.exec(html);
  if (h1) {
    const text = flattenHtmlText(h1[1]!);
    if (text.length > 0) {
      return text.slice(0, TITLE_MAX_DERIVED_CHARS);
    }
  }

  // Fallback: whole-document text, first N chars.
  const allText = flattenHtmlText(html);
  if (allText.length === 0) return null;
  return allText.slice(0, TITLE_FALLBACK_CHARS);
}

const MATH_RE = /<math\b[\s\S]*?<\/math>/g;
const ANNOTATION_RE = /<annotation\b((?:"[^"]*"|[^">])*)>([\s\S]*?)<\/annotation>/g;
const TEX_ENCODING_RE = /\sencoding="application\/x-tex"/i;

/**
 * A formula in a heading becomes `$tex$`, as in the text channel. Without this
 * the tag strip would print it twice: once as loose tokens, once as TeX. Any
 * other annotation is invisible on the page, so it stays out of the title.
 */
function mathToText(math: string): string {
  for (const [, attrs, body] of math.matchAll(ANNOTATION_RE)) {
    const tex = TEX_ENCODING_RE.test(attrs!) ? body!.trim() : "";
    if (tex) return `$${tex}$`;
  }
  return math.replace(ANNOTATION_RE, " ");
}

/**
 * Strip HTML tags, decode the entity set our sanitizer emits, collapse
 * whitespace, trim. Used by both the H1 path and the fallback path. Not
 * a full HTML parser — the input is bounded by the sanitizer's allowlist,
 * so a small regex is sufficient.
 */
function flattenHtmlText(html: string): string {
  return decodeEntities(html.replace(MATH_RE, mathToText).replace(TAG_RE, " "))
    .replace(WS_RUN_RE, " ")
    .trim();
}

/**
 * Lightweight HTML entity decoder. Handles the named entities the sanitizer
 * is most likely to emit, plus decimal (`&#N;`) and hex (`&#xH;`) numeric
 * references. Unknown named entities pass through unchanged rather than
 * being silently corrupted.
 *
 * Single pass with a dispatching regex — no double-decode bugs (e.g.
 * "&amp;lt;" stays as "&lt;", not as "<").
 */
function decodeEntities(s: string): string {
  return s.replace(
    /&(?:(#x[0-9A-Fa-f]+)|(#[0-9]+)|([A-Za-z][A-Za-z0-9]*));/g,
    (full, hex, dec, named) => {
      if (hex) {
        // hex matches "#xNNNN" — slice off both "#" and "x".
        const cp = parseInt(hex.slice(2), 16);
        return safeFromCodePoint(cp) ?? full;
      }
      if (dec) {
        // dec matches "#NNN" — slice off the leading "#".
        const cp = parseInt(dec.slice(1), 10);
        return safeFromCodePoint(cp) ?? full;
      }
      if (named) {
        return NAMED_ENTITIES[named] ?? full;
      }
      return full;
    },
  );
}

const NAMED_ENTITIES: Record<string, string> = {
  amp: "&",
  lt: "<",
  gt: ">",
  quot: '"',
  apos: "'",
  nbsp: " ", // intentional: collapse to plain space so WS_RUN_RE folds runs
};

function safeFromCodePoint(cp: number): string | null {
  if (!Number.isFinite(cp) || cp < 0 || cp > 0x10ffff) return null;
  try {
    return String.fromCodePoint(cp);
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------------------
// Display-time normalization (browser-tab phishing mitigation)
// ---------------------------------------------------------------------------

/**
 * Shared display normalization helper. Applies NFC normalization, strips
 * dangerous control / bidi / zero-width characters, collapses whitespace,
 * trims, and truncates to the specified character limit.
 */
function normalizeForDisplay(text: string, maxChars: number): string {
  return text
    .normalize("NFC")
    .replace(DISPLAY_STRIP_RE, "")
    .replace(WS_RUN_RE, " ")
    .trim()
    .slice(0, maxChars);
}

/**
 * Anti-phishing pass for the shell page `<title>` rendering. Removes Unicode
 * mechanisms a malicious title could use to reorder visible characters in
 * the browser tab — most notably the right-to-left override (U+202E) which
 * could flip "Login | Slopcafe" into "efacpolS | nigoL" (visually) while
 * the stored value still says "Login".
 *
 * Strips:
 *   - C0/C1 control chars
 *   - Bidi overrides (LRE/RLE/PDF/LRO/RLO) and bidi isolates (LRI/RLI/FSI/PDI)
 *   - Zero-width formatting chars (ZWSP, ZWNJ, ZWJ, WJ, BOM)
 *
 * Then NFC-normalizes, collapses whitespace, trims, and length-caps.
 * Final HTML-escape happens at interpolation in src/serve-shell.ts (existing
 * escapeHtml helper — single point for the encoding layer).
 */
export function normalizeTitleForDisplay(title: string): string {
  return normalizeForDisplay(title, TITLE_DISPLAY_MAX_CHARS);
}

/**
 * Anti-phishing pass for description fields (rendered in shell page meta tags
 * and social cards). Prevents malicious spoofing of preview text rendering.
 *
 * Same normalization logic as normalizeTitleForDisplay, but capped at
 * DESCRIPTION_MAX_CHARS (500).
 */
export function normalizeDescriptionForDisplay(desc: string): string {
  return normalizeForDisplay(desc, DESCRIPTION_MAX_CHARS);
}

/**
 * Compose the shell `<title>` value: normalized title + " | Slopcafe".
 * Falls back to bare brand for a null/empty title so a doc without one
 * still shows a usable tab label.
 */
export function formatPageTitle(rawTitle: string | null | undefined): string {
  if (!rawTitle) return SITE_BRAND;
  const normalized = normalizeTitleForDisplay(rawTitle);
  if (normalized.length === 0) return SITE_BRAND;
  return `${normalized} | ${SITE_BRAND}`;
}

// ---------------------------------------------------------------------------
// HTTP header parsing
// ---------------------------------------------------------------------------

/** Reused, non-streaming UTF-8 decoder for header recovery (see below). */
const HEADER_UTF8_DECODER = new TextDecoder("utf-8", { fatal: true, ignoreBOM: false });

/**
 * Read an `X-Doc-*` header value as UTF-8.
 *
 * Per the Fetch standard, an HTTP header value is a *ByteString*: `Headers.get`
 * hands back one JS char per raw byte (a Latin-1 view). So a client that sent
 * the UTF-8 bytes for `café — résumé` (`63 61 66 c3 a9 …`) gets the mojibake
 * `cafÃ© â€" rÃ©sumÃ©` — and a character that can't fit in one byte (an em-dash,
 * a curly quote, any CJK/emoji) is unrepresentable in a Latin-1 header at all.
 * That mismatch is exactly why an agent felt it had to downgrade an em-dash to a
 * hyphen: the header contract was implicitly Latin-1 while everything else here
 * (the request body, MCP JSON args, the served `charset=utf-8`) is UTF-8.
 *
 * This re-reads the byte view and decodes it as UTF-8 so the `X-Doc-*` metadata
 * contract is unambiguously UTF-8, matching the rest of the surface. The decode
 * is *fatal* with a fall-back, which makes it lossless across the realistic
 * client behaviors:
 *   - pure ASCII            → valid UTF-8, decodes to itself (the common case);
 *   - UTF-8 multi-byte      → recovered exactly (`café — résumé`), so an em-dash
 *                             in a title now just works;
 *   - a lone Latin-1 byte   → e.g. a browser `fetch` sends `é` as the single
 *                             byte `0xE9`, which is *invalid* UTF-8 → the decode
 *                             throws and we keep the original char, preserving
 *                             the value that was already correct.
 *
 * The leading guard covers a runtime that already decoded the value for us
 * (chars beyond 0xFF can't be a raw ByteString): re-encoding those would corrupt
 * them, so we return the string untouched.
 */
function decodeHeaderUtf8(value: string): string {
  for (let i = 0; i < value.length; i++) {
    if (value.charCodeAt(i) > 0xff) return value; // already decoded by the runtime
  }
  try {
    const bytes = Uint8Array.from(value, (c) => c.charCodeAt(0));
    return HEADER_UTF8_DECODER.decode(bytes);
  } catch {
    return value; // not UTF-8 — the bytes were already a faithful Latin-1 string
  }
}

/**
 * Lift `X-Doc-Title` / `X-Doc-Description` / `X-Doc-Tags` headers off a
 * request into the DocumentMetadataInput shape `document-write.ts` expects.
 *
 * Header semantics:
 *   - Header absent      → field stays `undefined` (inherit on update,
 *                          default on publish)
 *   - Header present     → field is set, even if empty. Empty string is
 *                          the "clear / re-derive" signal.
 *
 * Every value is decoded as UTF-8 first (see `decodeHeaderUtf8`) so the header
 * channel carries the full Unicode range, just like the request body and the
 * MCP JSON args — no need to ASCII-fold or entity-encode metadata defensively.
 *
 * `X-Doc-Tags` is comma-separated (charset is restricted to [A-Za-z0-9_-]
 * so the comma is always a safe delimiter). Each segment is trimmed, then
 * routed through `sanitizeTagsInput` for charset + length + dedupe + cap.
 *
 * `X-Doc-Slug` is passed through as a raw (UTF-8-decoded) string — the
 * validateSlugInput call happens in core so the REJECT path is symmetric across
 * HTTP and MCP (a non-ASCII slug then rejects with a clear `bad_charset` rather
 * than a confusing mojibake one). An empty header value is preserved as the
 * explicit "clear slug" signal.
 */
export function parseMetadataHeaders(req: Request): DocumentMetadataInput {
  const opts: DocumentMetadataInput = {};

  const titleHeader = req.headers.get("x-doc-title");
  if (titleHeader !== null) {
    opts.title = validateTitleInput(decodeHeaderUtf8(titleHeader));
  }

  const descHeader = req.headers.get("x-doc-description");
  if (descHeader !== null) {
    opts.description = validateDescriptionInput(decodeHeaderUtf8(descHeader));
  }

  const tagsHeader = req.headers.get("x-doc-tags");
  if (tagsHeader !== null) {
    // Empty header → empty array (the explicit "clear all tags" signal).
    const decoded = decodeHeaderUtf8(tagsHeader);
    const parts =
      decoded.length === 0 ? [] : decoded.split(",").map((s) => s.trim());
    opts.tags = sanitizeTagsInput(parts);
  }

  const slugHeader = req.headers.get("x-doc-slug");
  if (slugHeader !== null) {
    // Raw pass-through — empty preserved for the "clear" signal, validation
    // (and lowercase/trim) lives in core so MCP and HTTP share one error path.
    opts.slug = decodeHeaderUtf8(slugHeader);
  }

  return opts;
}

/**
 * `X-Doc-Script-Profile: static | scripted` on `POST /d` / `PUT /d/:id` (QL-871).
 *
 * Separate from `parseMetadataHeaders` because its rules differ: the profile
 * picks the sanitizer allowlist rather than describing the document, so an
 * unknown value is REJECTED (`null`), never ignored — silently storing a typo'd
 * `scriptd` as static would strip the caller's scripts, and silently inheriting
 * would be worse. An empty value is unknown too: there is nothing to "clear".
 * Header absent → `undefined` (static on create, inherit on update).
 */
export function parseScriptProfileHeader(req: Request): ScriptProfile | undefined | null {
  const raw = req.headers.get("x-doc-script-profile");
  if (raw === null) return undefined;
  const value = raw.trim().toLowerCase();
  return value === "static" || value === "scripted" ? value : null;
}
