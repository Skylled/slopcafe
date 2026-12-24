// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// Coverage for src/diff.ts — the bounded line diff behind GET /d/:id/diff, MCP
// read_document `diff_from`, and the operator review page. Three properties:
//   1. CORRECT: applying the emitted patch to `a` yields `b` (checked by a tiny
//      strict patch applier over fixed and seeded-random inputs), and minimal
//      (checked against a brute-force LCS).
//   2. BOUNDED: adversarial inputs finish fast because a cap fires.
//   3. LOUD: whenever a cap fires, `truncated` is true and says why.

import { diffLines, markupSkeleton } from "../src/diff.ts";

let fails = 0;
function check(label, cond, detail) {
  if (cond) console.log(`ok   ${label}`);
  else {
    console.log(`FAIL ${label}${detail === undefined ? "" : `\n  ${detail}`}`);
    fails++;
  }
}
const eq = (label, got, want) =>
  check(label, JSON.stringify(got) === JSON.stringify(want), `want ${JSON.stringify(want)}\n  got  ${JSON.stringify(got)}`);

const split = (s) => s.match(/[^\n]*\n|[^\n]+$/g) ?? [];

/** Strict applier: context and removals must match `a` at the stated lines. */
function applyPatch(a, patch) {
  if (patch === "") return a;
  const src = split(a);
  const out = [];
  let i = 0;
  const lines = patch.split("\n").slice(2, -1);
  let want = null;
  let seen = null;
  const verify = () => {
    if (want && (want[0] !== seen[0] || want[1] !== seen[1])) throw new Error(`hunk length ${want} vs ${seen}`);
  };
  for (let n = 0; n < lines.length; n++) {
    const l = lines[n];
    const h = /^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@$/.exec(l);
    if (h) {
      verify();
      want = [Number(h[2] ?? 1), Number(h[4] ?? 1)];
      seen = [0, 0];
      const start = want[0] === 0 ? Number(h[1]) : Number(h[1]) - 1;
      while (i < start) out.push(src[i++]);
      if ((want[1] === 0 ? Number(h[3]) : Number(h[3]) - 1) !== out.length) throw new Error("new start");
      continue;
    }
    const noeol = lines[n + 1] === "\\ No newline at end of file";
    const text = l.slice(1) + (noeol ? "" : "\n");
    if (noeol) n++;
    if (l[0] !== "+") {
      if (src[i] !== text) throw new Error(`mismatch at ${i}: ${JSON.stringify(src[i])} vs ${JSON.stringify(text)}`);
      i++;
      seen[0]++;
    }
    if (l[0] !== "-") {
      out.push(text);
      seen[1]++;
    }
  }
  verify();
  while (i < src.length) out.push(src[i++]);
  return out.join("");
}

function lcs(a, b) {
  const x = split(a), y = split(b);
  const t = Array.from({ length: x.length + 1 }, () => new Array(y.length + 1).fill(0));
  for (let i = 1; i <= x.length; i++)
    for (let j = 1; j <= y.length; j++)
      t[i][j] = x[i - 1] === y[j - 1] ? t[i - 1][j - 1] + 1 : Math.max(t[i - 1][j], t[i][j - 1]);
  return t[x.length][y.length];
}

// ----- basics ----------------------------------------------------------------
eq("identical → empty, not an error", diffLines("a\nb\n", "a\nb\n"), {
  identical: true, unified: "", added: 0, removed: 0, truncated: false, truncatedBy: [],
});
eq("both empty is identical", diffLines("", "").identical, true);

const base = Array.from({ length: 20 }, (_, i) => `line ${i + 1}`).join("\n") + "\n";
const one = diffLines(base, base.replace("line 10\n", "line ten\n"), { fromLabel: "v1", toLabel: "v2" });
eq(
  "one changed line → one hunk, 3 lines of context, right numbers",
  one.unified,
  "--- v1\n+++ v2\n@@ -7,7 +7,7 @@\n line 7\n line 8\n line 9\n-line 10\n+line ten\n line 11\n line 12\n line 13\n",
);
eq("…and stats", [one.added, one.removed, one.truncated], [1, 1, false]);
eq(
  "context is configurable",
  diffLines(base, base.replace("line 10\n", "line ten\n"), { context: 0 }).unified,
  "--- a\n+++ b\n@@ -10 +10 @@\n-line 10\n+line ten\n",
);
const hunks = (s) => (s.match(/^@@ /gm) ?? []).length;
eq("distant changes → separate hunks", hunks(diffLines(base, base.replace("line 2\n", "x\n").replace("line 18\n", "y\n")).unified), 2);
eq("near changes share a hunk", hunks(diffLines(base, base.replace("line 8\n", "x\n").replace("line 12\n", "y\n")).unified), 1);
eq("insert into empty", diffLines("", "a\n").unified, "--- a\n+++ b\n@@ -0,0 +1 @@\n+a\n");
eq("delete everything", diffLines("a\n", "").unified, "--- a\n+++ b\n@@ -1 +0,0 @@\n-a\n");
eq(
  "a trailing-newline-only change is visible",
  diffLines("a\n", "a").unified,
  "--- a\n+++ b\n@@ -1 +1 @@\n-a\n+a\n\\ No newline at end of file\n",
);
check("a CRLF change is a change", diffLines("a\r\n", "a\n").added === 1);

// ----- correctness + minimality over seeded random inputs ---------------------
let seed = 12345;
const rnd = (n) => ((seed = (Math.imul(seed, 1103515245) + 12345) & 0x7fffffff) >>> 8) % n;
let bad = 0;
for (let t = 0; t < 1500; t++) {
  const mk = () => {
    let s = "";
    for (let i = rnd(14); i > 0; i--) s += "abcde"[rnd(5)] + (rnd(8) === 0 ? "" : "\n");
    return s;
  };
  // A common head/tail exercises the region trimming and its line offsets.
  const head = "h\n".repeat(rnd(6)), tail = rnd(2) ? "\n" + "t\n".repeat(rnd(6)) : "";
  const a = head + mk() + tail, b = head + mk() + tail;
  const d = diffLines(a, b, { context: rnd(4) });
  try {
    const common = lcs(a, b);
    if (applyPatch(a, d.unified) !== b) throw new Error("wrong result");
    if (d.removed !== split(a).length - common || d.added !== split(b).length - common) throw new Error("not minimal");
  } catch (e) {
    if (bad++ === 0) console.log(`  ${e.message}\n  a=${JSON.stringify(a)} b=${JSON.stringify(b)}\n${d.unified}`);
  }
}
eq("1500 random pairs: patch applies, and is minimal", bad, 0);

// ----- bounds ----------------------------------------------------------------
const timed = (f) => {
  const t = performance.now();
  const r = f();
  return [r, performance.now() - t];
};

// Two unrelated bodies: every line unique, so the search has nothing to do.
const many = (p, n) => Array.from({ length: n }, (_, i) => `${p}${i}\n`).join("");
{
  const [d, ms] = timed(() => diffLines(many("a", 20000), many("b", 20000), { maxOutputChars: 1e9 }));
  eq("a full rewrite is exact, not degraded", [d.added, d.removed, d.truncated], [20000, 20000, false]);
  check(`…and fast (${ms.toFixed(0)} ms)`, ms < 1500);
}
// Same lines, shuffled: the worst case for edit distance.
{
  const x = Array.from({ length: 20000 }, (_, i) => `l${i}\n`);
  const y = [...x];
  for (let i = y.length - 1; i > 0; i--) {
    const j = rnd(i + 1);
    [y[i], y[j]] = [y[j], y[i]];
  }
  const [d, ms] = timed(() => diffLines(x.join(""), y.join(""), { maxOutputChars: 1e9 }));
  eq("edit-distance cap fires and says so", [d.truncated, d.truncatedBy], [true, ["too_many_changes"]]);
  check(`…quickly (${ms.toFixed(0)} ms)`, ms < 1500);
  eq("…and the coarse block is still a CORRECT patch", applyPatch(x.join(""), d.unified) === y.join(""), true);
}
// Periodic input: small distance, long snakes on every diagonal.
{
  const x = "a\nb\n".repeat(20000);
  const [d, ms] = timed(() => diffLines("c\n" + x + "d\n", "b\n" + x + "a\na\n", { maxSteps: 10000 }));
  eq("step cap fires independently of the edit cap", d.truncatedBy.includes("too_many_changes"), true);
  check(`…quickly (${ms.toFixed(0)} ms)`, ms < 1500);
}
{
  const [d, ms] = timed(() => diffLines("x\n".repeat(60000), "y\n".repeat(60000)));
  eq("line cap → input_too_large, no text, null stats", d, {
    identical: false, unified: "", added: null, removed: null, truncated: true, truncatedBy: ["input_too_large"],
  });
  check(`…quickly (${ms.toFixed(0)} ms)`, ms < 1500);
}
eq("char cap → input_too_large", diffLines("x".repeat(50), "y", { maxChars: 40 }).truncatedBy, ["input_too_large"]);
// The caps apply to the DIFFERING region, so a small edit to a huge body is exact.
{
  const big = many("line ", 400000);
  const [d, ms] = timed(() => diffLines(big, big.replace("line 200000\n", "changed\n")));
  eq("a one-line edit to a multi-MB body is exact", [d.added, d.removed, d.truncated], [1, 1, false]);
  check("…with the true line number", d.unified.includes("@@ -199998,7 +199998,7 @@"));
  check(`…and fast (${ms.toFixed(0)} ms)`, ms < 1500);
}
{
  const d = diffLines("p" + "x".repeat(100), "q" + "x".repeat(100), { maxLineChars: 10 });
  eq("long lines are clipped, loudly", [d.truncated, d.truncatedBy], [true, ["long_lines"]]);
  check("…with the omitted size in place", d.unified.includes("-pxxxxxxxxx … [line cut: 91 more characters]\n"));
  check("…showing BOTH sides", d.unified.includes("+qxxxxxxxxx …"));
}
check("clipping never splits a surrogate pair", diffLines("ab😀cd", "x", { maxLineChars: 3 }).unified.includes("-ab … [line cut: 4 more"));
{
  const d = diffLines(many("a", 100), many("b", 100), { maxOutputChars: 200 });
  eq("output cap fires", [d.truncated, d.truncatedBy], [true, ["output_limit"]]);
  check("…text stays near the cap", d.unified.length <= 200 + 40, d.unified.length);
  check("…ends with a marker", d.unified.endsWith("\\ Diff cut here: output limit reached\n"));
  eq("…stats still cover the WHOLE diff", [d.added, d.removed], [100, 100]);
}

// --- markupSkeleton: what is left of sanitized HTML without its prose ---
{
  const k = markupSkeleton;
  const same = (label, a, b, want) => eq(`skeleton: ${label}`, k(a) === k(b), want);
  same("a wording change is not markup", "<p>teh cat</p>\n<p>x</p>", "<p>the cat sat</p><p>y</p>", true);
  same("an attribute is", "<p>a</p>", '<p style="display:none">a</p>', false);
  same("so is an attribute's value", '<p class="a">x</p>', '<p class="b">x</p>', false);
  same("text moving into an existing element", "<div></div>x", "<div>x</div>", false);
  same("stylesheet text, even past a tag inside it", "<style>/* <p> */a{}</style>x", "<style>/* <p> */b{}</style>x", false);
  same("text inside a drawing", "<svg><text>1</text></svg>x", "<svg><text>2</text></svg>x", false);
  same("…and prose after it is prose again", "<svg><text>1</text></svg><p>x</p>", "<svg><text>1</text></svg><p>y</p>", true);
  same("a > inside an attribute doesn't end the tag", '<p title="a>b">x</p>', '<p title="a>c">x</p>', false);
  eq("skeleton: a cut-off tag ends the scan", [k("<p"), k('<p title="'), k("<style>a"), k("")], ["<p", '<p title="', "<style>a", ""]);
  const t = performance.now();
  for (const s of ["<", '<p title="', "<svg>", "<style>", "x<p>"]) k(s.repeat(500_000));
  check("skeleton: hostile inputs stay linear", performance.now() - t < 5000, performance.now() - t);
}

if (fails) {
  console.error(`\n${fails} check(s) failed`);
  process.exit(1);
}
console.log("\nall diff checks passed");
