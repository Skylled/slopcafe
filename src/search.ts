// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Search query preparation for the FTS5-backed document search.
 *
 * FTS5 accepts a small query language (implicit AND across whitespace-
 * separated tokens, plus `"phrases"`, `column:term`, `OR`, `NOT`, `NEAR`,
 * and trailing `*` for prefix match). Exposing it raw to agents has two
 * problems:
 *
 *   1. An unbalanced `"` or stray `(` makes the whole MATCH throw a SQLITE
 *      parse error, which we can't catch structurally — the agent gets a
 *      generic 500 with no learnable signal.
 *   2. `column:term` lets a caller probe the schema (e.g. `tags:foo`),
 *      bypassing the tokenizer guarantees we make in search-core.ts. Not a
 *      security issue, but it muddies the contract.
 *
 * v1 takes the simple route: tokenize on word characters (Unicode letters,
 * digits, `_`, `-`), allow a trailing `*` for prefix match, and AND-join,
 * emitting every token as a double-quoted FTS5 phrase (`"token"`, prefix
 * form `"token"*`). Anything else (quotes, parens, operators, punctuation)
 * is silently dropped. Tokens shorter than 2 chars are dropped — `a*` would
 * otherwise match almost every document and FTS5 evaluates short-prefix
 * searches linearly.
 *
 * The quoting is load-bearing, not cosmetic: `-` is NOT a bareword character
 * in the FTS5 *query* parser, so an unquoted `foo-bar` is a MATCH syntax
 * error ("no such column: bar") that would 500 every search containing a
 * hyphenated word. Quoting every token uniformly (rather than only the
 * hyphenated ones) keeps the emission immune to the parser's bareword rules
 * if the token charset ever widens. A single-term phrase matches exactly
 * like a bareword; a hyphenated phrase like `"my-component"` is tokenized by
 * unicode61 into adjacent terms (`my` then `component`), matching how the
 * same text was split at index time. The token charset excludes `"`, so the
 * quoted emission can never contain an embedded quote.
 *
 * Phrase queries and explicit OR/NEAR are deliberately deferred. If they
 * earn their place later, we'll extend the grammar here; callers see
 * `bad_query` for inputs that tokenize to nothing, which is the only
 * failure shape they need to handle.
 */

/**
 * Convert an agent's raw query string into a sanitized FTS5 MATCH expression.
 * Returns `null` when the input contains no usable tokens — the caller
 * surfaces this as `bad_query` rather than running an FTS MATCH against
 * the empty string (which FTS5 rejects).
 *
 * Examples (each token emitted as a quoted phrase — see module note):
 *   "publishing docs"        → `"publishing" "docs"`  (implicit AND)
 *   "publi*"                 → `"publi"*`             (prefix match)
 *   "my-component"           → `"my-component"`       (hyphen needs the quotes)
 *   "\"quoted phrase\""      → `"quoted" "phrase"`    (input quotes dropped, words kept)
 *   "()"                     → null                   (no usable tokens)
 *   "a b cd"                 → `"cd"`                 (short tokens dropped)
 *   "naïve résumé"           → `"naïve" "résumé"`     (diacritics handled at tokenize time)
 */
export function buildFtsMatchQuery(raw: string): string | null {
  // The regex captures runs of word characters with an optional `*` suffix.
  // `\p{L}\p{N}` covers Unicode letters and numbers; `_-` are tag-charset
  // adjacent and useful inside identifiers. Anything else acts as a separator.
  const matches = raw.matchAll(/[\p{L}\p{N}_-]+\*?/gu);
  const tokens: string[] = [];
  for (const m of matches) {
    // Lowercase before submitting. FTS5 operators (AND, OR, NOT, NEAR) are
    // case-sensitive uppercase keywords — "math AND physics" from a user is
    // almost certainly three words, not a Boolean. Lowercasing collapses
    // them to ordinary terms. unicode61 folds case at index time too, so
    // this also normalizes the comparison without losing matches.
    const t = m[0].toLowerCase();
    // Drop tokens whose base (sans trailing `*`) is shorter than 2 chars —
    // short prefixes are pathological for FTS5, and one-letter terms hit
    // almost every document.
    const base = t.endsWith("*") ? t.slice(0, -1) : t;
    if (base.length < 2) continue;
    // Emit as a quoted phrase. `"base"*` is FTS5's phrase-prefix form; the
    // charset regex guarantees `base` contains no `"` to escape.
    tokens.push(t.endsWith("*") ? `"${base}"*` : `"${t}"`);
  }
  if (tokens.length === 0) return null;
  // FTS5 defaults to implicit AND for space-separated phrases at the top
  // level of a MATCH expression — exactly the semantic we want.
  return tokens.join(" ");
}

/**
 * The largest `documents_fts.body` we hand D1, in UTF-8 bytes.
 *
 * D1 refuses any single bound value (and any row) over 2,000,000 bytes with
 * `SQLITE_TOOBIG`. The input cap is 5 MiB, so a text-heavy document's Markdown
 * can be larger than that, and the FTS insert rides the same `META.batch()` as
 * the version row: the whole publish used to fail as a 500. The index is a
 * ranking aid, not the document (reads re-derive the text from R2 every time),
 * so the answer is to index a bounded head of the text, never to refuse the
 * write. 1.5 MB leaves room for the title and description in the same row.
 */
export const FTS_BODY_MAX_BYTES = 1_500_000;

/**
 * `text` as it goes into `documents_fts.body`: unchanged when it fits, else its
 * longest prefix of whole code points within `FTS_BODY_MAX_BYTES`. Every writer
 * of that column calls this (publish, update, restore) — the tail of a very
 * large document is simply not keyword-searchable.
 */
export function ftsBodyText(text: string): string {
  // UTF-8 is at most 3 bytes per UTF-16 unit: the common case never encodes.
  if (text.length * 3 <= FTS_BODY_MAX_BYTES) return text;
  const bytes = new TextEncoder().encode(text);
  if (bytes.length <= FTS_BODY_MAX_BYTES) return text;
  let end = FTS_BODY_MAX_BYTES;
  // Step back off a continuation byte so the cut never splits a code point.
  while (end > 0 && (bytes[end]! & 0xc0) === 0x80) end--;
  return new TextDecoder().decode(bytes.subarray(0, end));
}
