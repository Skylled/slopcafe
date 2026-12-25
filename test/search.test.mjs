// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for src/search.ts — query tokenization for the FTS5-backed
// document search. Pure-function tests in the same Node-strip-types harness
// as the other test/*.test.mjs files. Integration with the actual FTS5
// index is exercised end-to-end via wrangler dev (no D1 mock in v1).
//
// Every emitted token is a double-quoted FTS5 phrase (`"token"`, prefix form
// `"token"*`). The quoting is load-bearing: `-` is not a bareword character
// in the FTS5 query parser, so an unquoted hyphenated token ("my-component",
// "covid-19") is a MATCH syntax error that would 500 the whole search. See
// the module comment in src/search.ts.

import { buildFtsMatchQuery, FTS_BODY_MAX_BYTES, ftsBodyText } from "../src/search.ts";

let fails = 0;

function check(label, got, want) {
  const okEq = got === want;
  console.log(`${okEq ? "ok  " : "FAIL"} ${label}`);
  if (!okEq) {
    console.log(`  want: ${JSON.stringify(want)}`);
    console.log(`  got:  ${JSON.stringify(got)}`);
    fails++;
  }
}

// ----- basic tokenization ---------------------------------------------------

check("empty input → null", buildFtsMatchQuery(""), null);
check("whitespace only → null", buildFtsMatchQuery("   \t\n"), null);
check("single short token → null", buildFtsMatchQuery("a"), null);
check("two short tokens → null", buildFtsMatchQuery("a b"), null);
check("single usable token", buildFtsMatchQuery("publish"), `"publish"`);
check("two usable tokens", buildFtsMatchQuery("publish docs"), `"publish" "docs"`);
check(
  "mixed short + usable: shorts dropped",
  buildFtsMatchQuery("a publish b docs"),
  `"publish" "docs"`,
);

// Script source is in the FTS body since awh-md-v4; identifiers and option
// values tokenize like any other word, with no operator or syntax leaking.
check("snake_case identifier stays one phrase", buildFtsMatchQuery("loan_amount"), `"loan_amount"`);
check(
  "a pasted code expression is just its words",
  buildFtsMatchQuery('document.getElementById("rates") || NOT'),
  `"document" "getelementbyid" "rates" "not"`,
);

// ----- prefix match ---------------------------------------------------------

// `"base"*` is FTS5's phrase-prefix form — the `*` sits OUTSIDE the quotes.
check("prefix preserved", buildFtsMatchQuery("publi*"), `"publi"*`);
check("prefix on short base dropped", buildFtsMatchQuery("a*"), null);
check(
  "mixed bare + prefix",
  buildFtsMatchQuery("publish docs*"),
  `"publish" "docs"*`,
);

// ----- case folding ---------------------------------------------------------

check("uppercase folded", buildFtsMatchQuery("PUBLISH DOCS"), `"publish" "docs"`);
check(
  "mixed case folded",
  buildFtsMatchQuery("Publishing Workflow"),
  `"publishing" "workflow"`,
);
// The FTS5 operators AND/OR/NOT/NEAR are case-sensitive uppercase keywords.
// Lowercasing (and now also phrase-quoting) means agent queries like
// "math AND physics" are treated as three ordinary terms, not as a Boolean
// expression.
check(
  "FTS5 operators de-fanged via lowercase",
  buildFtsMatchQuery("math AND physics"),
  `"math" "and" "physics"`,
);
check("OR de-fanged", buildFtsMatchQuery("foo OR bar"), `"foo" "or" "bar"`);
check("NEAR de-fanged", buildFtsMatchQuery("foo NEAR bar"), `"foo" "near" "bar"`);

// ----- punctuation stripping -----------------------------------------------

check(
  "quotes stripped, words kept",
  buildFtsMatchQuery(`"quoted phrase"`),
  `"quoted" "phrase"`,
);
check(
  "parens stripped",
  buildFtsMatchQuery("(foo) (bar)"),
  `"foo" "bar"`,
);
check(
  "column-prefix syntax neutralized",
  // `tags:foo` would be an FTS5 column filter. The `:` is excluded from the
  // token charset so it acts as a separator — both halves survive as plain
  // terms, neither retains the column-filter meaning.
  buildFtsMatchQuery("tags:foo"),
  `"tags" "foo"`,
);
check(
  "punctuation-only input → null",
  buildFtsMatchQuery("()!@#"),
  null,
);

// ----- diacritics & unicode -------------------------------------------------

// Diacritics are HANDLED at index time by the FTS5 tokenizer (remove_diacritics
// 2 in the migration). buildFtsMatchQuery itself just preserves them; the
// match comparison happens server-side. The point of this test is to confirm
// we don't strip Unicode letters during tokenization.
check(
  "diacritics preserved through tokenizer",
  buildFtsMatchQuery("naïve résumé"),
  `"naïve" "résumé"`,
);
check(
  "non-ASCII letters preserved",
  buildFtsMatchQuery("日本語 検索"),
  `"日本語" "検索"`,
);

// ----- identifiers ---------------------------------------------------------

// Underscores and hyphens stay inside tokens — agents often search for
// identifiers (function_name, my-component) and breaking on those would be
// surprising. The phrase quotes make the hyphenated form legal in the FTS5
// query language (unquoted, `my-component` is a syntax error — the query
// parser does NOT share unicode61's tokenization); inside the quotes,
// unicode61 splits the phrase into adjacent terms exactly as it did at
// index time, so the match works.
check(
  "underscore-joined identifier preserved",
  buildFtsMatchQuery("foo_bar"),
  `"foo_bar"`,
);
check(
  "hyphen-joined identifier quoted (unquoted would be an FTS5 syntax error)",
  buildFtsMatchQuery("my-component"),
  `"my-component"`,
);
check(
  "hyphen + digits quoted",
  buildFtsMatchQuery("covid-19"),
  `"covid-19"`,
);
check(
  "hyphenated prefix query",
  buildFtsMatchQuery("agent-web*"),
  `"agent-web"*`,
);
check(
  "identifiers mixed with words",
  buildFtsMatchQuery("the foo_bar function"),
  `"the" "foo_bar" "function"`,
);

// ----- edge cases ----------------------------------------------------------

// `*` alone has length 0 after stripping the suffix → dropped.
check("bare asterisk dropped", buildFtsMatchQuery("*"), null);
// Many `*`s in a row — the regex anchors `*` only as a suffix, so the inner
// `*`s act as separators. None of the resulting tokens are usable.
check("multiple asterisks → null", buildFtsMatchQuery("***"), null);
// A digit-only "word" qualifies — useful for years, version numbers, etc.
check("digits-only token", buildFtsMatchQuery("2026"), `"2026"`);
check(
  "mixed letters and digits",
  buildFtsMatchQuery("v1.2 release"),
  `"v1" "release"`,
  // `.` separates v1 from 2; the `2` token is one char so it drops out.
);

// ----- the indexed body is bounded (D1 refuses a value over 2,000,000 bytes) --

const utf8 = (t) => new TextEncoder().encode(t).length;
check("the bound sits under D1's 2 MB value limit with room for the row", FTS_BODY_MAX_BYTES < 2_000_000 - 100_000, true);
check("a small body is returned as is", ftsBodyText("hello wörld"), "hello wörld");
const exact = "a".repeat(FTS_BODY_MAX_BYTES);
check("a body exactly at the bound is untouched", ftsBodyText(exact) === exact, true);
const big = "a".repeat(FTS_BODY_MAX_BYTES + 5000);
check("an oversize ASCII body is cut to the bound", utf8(ftsBodyText(big)), FTS_BODY_MAX_BYTES);
check("...and is a prefix of the original", big.startsWith(ftsBodyText(big)), true);
// 3-byte characters, offset so the bound falls in the middle of one.
const cjk = "a" + "語".repeat(FTS_BODY_MAX_BYTES / 3 + 10);
const cutCjk = ftsBodyText(cjk);
check("a multi-byte body stays within the bound", utf8(cutCjk) <= FTS_BODY_MAX_BYTES, true);
check("...loses less than one character to the boundary", FTS_BODY_MAX_BYTES - utf8(cutCjk) < 3, true);
check("...never ends in half a character", cutCjk.includes("\uFFFD"), false);
check("...and is a prefix of the original", cjk.startsWith(cutCjk), true);
// 4-byte characters (surrogate pairs in UTF-16).
const emoji = "ab" + "😀".repeat(FTS_BODY_MAX_BYTES / 4 + 10);
const cutEmoji = ftsBodyText(emoji);
check("a surrogate-pair body is cut on a whole code point", cutEmoji.includes("\uFFFD") || !emoji.startsWith(cutEmoji), false);
check("...within the bound", utf8(cutEmoji) <= FTS_BODY_MAX_BYTES, true);
// Many short units whose UTF-8 form is within the bound must not be cut.
const twoByte = "é".repeat(FTS_BODY_MAX_BYTES / 2);
check("a body whose UTF-8 size equals the bound is untouched", ftsBodyText(twoByte) === twoByte, true);

// ----------------------------------------------------------------------------

if (fails > 0) {
  console.log(`\n${fails} test(s) FAILED`);
  process.exit(1);
} else {
  console.log("\nall search tests passed");
}
