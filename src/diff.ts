// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Pure, dependency-free, BOUNDED line diff → unified-diff text + stats.
 *
 * Backs every "what changed between two versions" surface (src/document-diff.ts).
 * The inputs are attacker-influenced (any agent key writes documents), and a
 * naive line diff is O(N·D) — quadratic on two large unrelated bodies — so
 * nothing here runs unbounded. The stages, cheapest first:
 *
 *   1. Character-level common prefix/suffix, cut back to line boundaries. O(n)
 *      with no allocation, so a one-line edit to a multi-megabyte body never
 *      gets as far as splitting it into lines.
 *   2. The differing region is size-checked (`maxChars`, `maxLines`). Over the
 *      cap → no diff is computed, `truncatedBy: ["input_too_large"]`.
 *   3. Lines present on only one side are dropped before the search. They can
 *      never be part of a common subsequence, so the result stays minimal, and
 *      a full rewrite (the common "huge edit distance" case) becomes trivial.
 *   4. Myers O(ND) on what is left, capped on edit distance (`maxEdits`) AND on
 *      total steps (`maxSteps` — a small distance over a long, repetitive input
 *      is still expensive). Over a cap → the region is reported as one
 *      remove-all/add-all block: correct, not minimal
 *      (`truncatedBy: ["too_many_changes"]`).
 *   5. Output is capped per line (`maxLineChars` — minified HTML is routinely
 *      ONE line) and in total (`maxOutputChars`).
 *
 * `truncated` therefore always means "do not treat this text as the complete or
 * minimal patch", and `truncatedBy` says why. It is never silent.
 */

export type DiffTruncation = "input_too_large" | "too_many_changes" | "long_lines" | "output_limit";

export type DiffOptions = {
  /** Unchanged lines shown around each change. */
  context?: number;
  /** Labels for the `---` / `+++` header lines. */
  fromLabel?: string;
  toLabel?: string;
  /** Cap on the size of ONE side's differing region, in characters / lines. */
  maxChars?: number;
  maxLines?: number;
  /** Cap on the edit distance the search will explore. */
  maxEdits?: number;
  /** Cap on total inner-loop steps of the search. */
  maxSteps?: number;
  /** Cap on the emitted text, in characters. */
  maxOutputChars?: number;
  /** Cap on one emitted line, in characters. */
  maxLineChars?: number;
};

export type DiffResult = {
  /** The two inputs are byte-for-byte the same text. */
  identical: boolean;
  /** Unified diff; `""` when identical or when `input_too_large`. */
  unified: string;
  /** Lines added / removed; null only when no diff was computed. */
  added: number | null;
  removed: number | null;
  truncated: boolean;
  truncatedBy: DiffTruncation[];
};

export const DIFF_DEFAULTS = {
  context: 3,
  fromLabel: "a",
  toLabel: "b",
  maxChars: 2_000_000,
  maxLines: 50_000,
  maxEdits: 1_000,
  maxSteps: 4_000_000,
  maxOutputChars: 256 * 1024,
  maxLineChars: 4_000,
} as const;

const NL = 10;

/** Split into lines that KEEP their terminator, so "a" and "a\n" differ. */
function splitLines(s: string): string[] {
  const out: string[] = [];
  let start = 0;
  for (;;) {
    const nl = s.indexOf("\n", start);
    if (nl === -1) break;
    out.push(s.slice(start, nl + 1));
    start = nl + 1;
  }
  if (start < s.length) out.push(s.slice(start));
  return out;
}

function countNewlines(s: string, start: number, end: number, stopAfter = Infinity): number {
  let n = 0;
  for (let i = s.indexOf("\n", start); i !== -1 && i < end; i = s.indexOf("\n", i + 1)) {
    if (++n > stopAfter) break;
  }
  return n;
}

/**
 * The differing region of both strings, on line boundaries and widened by
 * `context` lines each way. `line` is how many whole lines precede it (equal on
 * both sides, since everything before it is common).
 */
function differingRegion(a: string, b: string, context: number) {
  const min = Math.min(a.length, b.length);
  let p = 0;
  while (p < min && a.charCodeAt(p) === b.charCodeAt(p)) p++;
  let start = p === 0 ? 0 : a.lastIndexOf("\n", p - 1) + 1;

  let s = 0;
  const maxSuffix = min - start;
  while (s < maxSuffix && a.charCodeAt(a.length - 1 - s) === b.charCodeAt(b.length - 1 - s)) s++;
  // The suffix may begin mid-line; keep only its whole lines.
  const nl = s === 0 ? -1 : a.indexOf("\n", a.length - s);
  let tail = nl === -1 ? 0 : a.length - (nl + 1);

  for (let i = 0; i < context && start > 0; i++) {
    start = start < 2 ? 0 : a.lastIndexOf("\n", start - 2) + 1;
  }
  for (let i = 0; i < context && tail > 0; i++) {
    const next = a.indexOf("\n", a.length - tail);
    tail = next === -1 ? 0 : a.length - (next + 1);
  }
  return { start, endA: a.length - tail, endB: b.length - tail, line: countNewlines(a, 0, start) };
}

/**
 * Myers' greedy O(ND) over interned line ids. Marks matched positions in
 * `keepA` / `keepB` (through the index maps) and returns false when a cap was
 * hit, in which case nothing is marked.
 */
function markCommon(
  a: Int32Array,
  b: Int32Array,
  mapA: Int32Array,
  mapB: Int32Array,
  keepA: Uint8Array,
  keepB: Uint8Array,
  maxEdits: number,
  maxSteps: number,
): boolean {
  const n = a.length;
  const m = b.length;
  if (n === 0 || m === 0) return true;
  const limit = Math.min(n + m, maxEdits);
  const off = limit + 1;
  const v = new Int32Array(2 * limit + 3);
  const trace: Int32Array[] = []; // trace[d] = v[-d..d] BEFORE round d ran
  let steps = 0;

  for (let d = 0; d <= limit; d++) {
    trace.push(v.slice(off - d - 1, off + d + 2));
    for (let k = -d; k <= d; k += 2) {
      const down = k === -d || (k !== d && v[off + k - 1]! < v[off + k + 1]!);
      let x = down ? v[off + k + 1]! : v[off + k - 1]! + 1;
      let y = x - k;
      const from = x;
      while (x < n && y < m && a[x] === b[y]) {
        x++;
        y++;
      }
      steps += 1 + x - from;
      if (steps > maxSteps) return false;
      v[off + k] = x;
      if (x < n || y < m) continue;

      // Reached the end: walk the trace back, marking each diagonal run.
      let cx = n;
      let cy = m;
      for (let e = d; e >= 0; e--) {
        const t = trace[e]!;
        const o = e + 1; // index of diagonal 0 in this slice
        const ck = cx - cy;
        const wentDown = ck === -e || (ck !== e && t[o + ck - 1]! < t[o + ck + 1]!);
        const pk = wentDown ? ck + 1 : ck - 1;
        const px = e === 0 ? 0 : t[o + pk]!;
        const py = e === 0 ? 0 : px - pk;
        while (cx > px && cy > py) {
          cx--;
          cy--;
          keepA[mapA[cx]!] = 1;
          keepB[mapB[cy]!] = 1;
        }
        cx = px;
        cy = py;
      }
      return true;
    }
  }
  return false;
}

/** Elements whose text a Markdown rendering drops or rewrites. */
const KEEP_TEXT = new Set(["svg", "math", "caption", "title"]);

/**
 * The markup of SANITIZED HTML with its prose taken out: every tag with its
 * attributes, stylesheets in full, and one marker where a run of visible text
 * stands. Two versions with the same skeleton differ only in what their text
 * says. The marker matters: without it, text that moves into another element
 * would leave the skeleton unchanged. Text inside a drawing, a formula or a
 * table caption is kept, because Markdown doesn't show it as written.
 *
 * One pass, no regular expression and no parse. It relies on the serializer's
 * output (attributes double-quoted, `<` escaped in text), so never give it raw
 * input.
 */
export function markupSkeleton(html: string): string {
  const out: string[] = [];
  let keep = 0; // nesting inside KEEP_TEXT elements
  let i = 0;
  while (i < html.length) {
    if (html.charCodeAt(i) !== 60 /* < */) {
      const next = html.indexOf("<", i);
      const end = next === -1 ? html.length : next;
      if (keep > 0) out.push(html.slice(i, end));
      else {
        let j = i;
        while (j < end && html.charCodeAt(j) <= 32) j++;
        if (j < end) out.push("\u0001");
      }
      i = end;
      continue;
    }
    let end = i + 1;
    for (let quoted = false; end < html.length; end++) {
      const c = html.charCodeAt(end);
      if (c === 34 /* " */) quoted = !quoted;
      else if (c === 62 /* > */ && !quoted) break;
    }
    const closing = html.charCodeAt(i + 1) === 47; /* / */
    let n = closing ? i + 2 : i + 1;
    const nameStart = n;
    while (n < end && html.charCodeAt(n) > 32 && html.charCodeAt(n) !== 47) n++;
    const name = html.slice(nameStart, n).toLowerCase();
    if (KEEP_TEXT.has(name)) keep = closing ? Math.max(0, keep - 1) : keep + 1;
    end = Math.min(end + 1, html.length);
    if (name === "style" && !closing) {
      // CSS is raw text: a `<` in it is not a tag.
      const close = html.indexOf("</style", end);
      end = close === -1 ? html.length : close;
    }
    out.push(html.slice(i, end));
    i = end;
  }
  return out.join("");
}

/** Indices (and ids) of the lines whose id also occurs on the other side. */
function sharedOnly(ids: Int32Array, inOther: Uint8Array): { ids: Int32Array; map: Int32Array } {
  const map = new Int32Array(ids.length);
  let n = 0;
  for (let i = 0; i < ids.length; i++) if (inOther[ids[i]!]) map[n++] = i;
  const kept = map.slice(0, n);
  return { ids: kept.map((i) => ids[i]!), map: kept };
}

/** Cut without splitting a surrogate pair. */
function clip(s: string, max: number): string {
  if (s.length <= max) return s;
  const last = s.charCodeAt(max - 1);
  return s.slice(0, last >= 0xd800 && last <= 0xdbff ? max - 1 : max);
}

const range = (start: number, len: number) =>
  // Unified-diff convention: an empty range names the line BEFORE it.
  len === 1 ? `${start + 1}` : `${len === 0 ? start : start + 1},${len}`;

/** Diff two texts by line. See the module header for what is bounded and how. */
export function diffLines(a: string, b: string, options: DiffOptions = {}): DiffResult {
  const o = { ...DIFF_DEFAULTS, ...options };
  if (a === b) {
    return { identical: true, unified: "", added: 0, removed: 0, truncated: false, truncatedBy: [] };
  }

  const r = differingRegion(a, b, o.context);
  if (
    r.endA - r.start > o.maxChars ||
    r.endB - r.start > o.maxChars ||
    countNewlines(a, r.start, r.endA, o.maxLines) > o.maxLines ||
    countNewlines(b, r.start, r.endB, o.maxLines) > o.maxLines
  ) {
    return {
      identical: false,
      unified: "",
      added: null,
      removed: null,
      truncated: true,
      truncatedBy: ["input_too_large"],
    };
  }

  const la = splitLines(a.slice(r.start, r.endA));
  const lb = splitLines(b.slice(r.start, r.endB));
  const why = new Set<DiffTruncation>();

  // Intern lines to ints so the search compares numbers, not strings.
  const table = new Map<string, number>();
  const intern = (line: string) => {
    let id = table.get(line);
    if (id === undefined) table.set(line, (id = table.size));
    return id;
  };
  const ia = Int32Array.from(la, intern);
  const ib = Int32Array.from(lb, intern);
  const inA = new Uint8Array(table.size);
  const inB = new Uint8Array(table.size);
  for (const id of ia) inA[id] = 1;
  for (const id of ib) inB[id] = 1;

  const keepA = new Uint8Array(la.length);
  const keepB = new Uint8Array(lb.length);
  // Common leading/trailing lines (the context the region was widened by).
  let lead = 0;
  while (lead < ia.length && lead < ib.length && ia[lead] === ib[lead]) {
    keepA[lead] = keepB[lead] = 1;
    lead++;
  }
  let ea = ia.length;
  let eb = ib.length;
  while (ea > lead && eb > lead && ia[ea - 1] === ib[eb - 1]) keepA[--ea] = keepB[--eb] = 1;

  const sa = sharedOnly(ia.subarray(lead, ea), inB);
  const sb = sharedOnly(ib.subarray(lead, eb), inA);
  const found = markCommon(
    sa.ids,
    sb.ids,
    sa.map,
    sb.map,
    keepA.subarray(lead, ea),
    keepB.subarray(lead, eb),
    o.maxEdits,
    o.maxSteps,
  );
  if (!found) why.add("too_many_changes");

  // Changed runs: [aStart, aEnd, bStart, bEnd), removals before additions.
  const runs: Array<[number, number, number, number]> = [];
  let added = 0;
  let removed = 0;
  for (let i = 0, j = 0; i < la.length || j < lb.length; ) {
    if (i < la.length && j < lb.length && keepA[i] && keepB[j]) {
      i++;
      j++;
      continue;
    }
    const [i0, j0] = [i, j];
    while (i < la.length && !keepA[i]) i++;
    while (j < lb.length && !keepB[j]) j++;
    runs.push([i0, i, j0, j]);
    removed += i - i0;
    added += j - j0;
  }

  const out: string[] = [`--- ${o.fromLabel}\n+++ ${o.toLabel}\n`];
  let budget = o.maxOutputChars - out[0]!.length;
  const push = (text: string): boolean => {
    if (text.length > budget) {
      why.add("output_limit");
      out.push("\\ Diff cut here: output limit reached\n");
      return false;
    }
    budget -= text.length;
    out.push(text);
    return true;
  };
  const line = (sign: string, raw: string): boolean => {
    const ended = raw.charCodeAt(raw.length - 1) === NL;
    const body = ended ? raw.slice(0, -1) : raw;
    let shown = body;
    if (body.length > o.maxLineChars) {
      why.add("long_lines");
      shown = clip(body, o.maxLineChars);
      shown += ` … [line cut: ${body.length - shown.length} more characters]`;
    }
    return push(`${sign}${shown}\n${ended ? "" : "\\ No newline at end of file\n"}`);
  };

  emit: for (let h = 0; h < runs.length; ) {
    // One hunk = consecutive runs whose gap fits inside their shared context.
    let last = h;
    while (last + 1 < runs.length && runs[last + 1]![0] - runs[last]![1] <= 2 * o.context) last++;
    const pre = Math.min(o.context, runs[h]![0]);
    const post = Math.min(o.context, la.length - runs[last]![1]);
    const aStart = runs[h]![0] - pre;
    const bStart = runs[h]![2] - pre;
    const aLen = runs[last]![1] + post - aStart;
    const bLen = runs[last]![3] + post - bStart;
    if (!push(`@@ -${range(r.line + aStart, aLen)} +${range(r.line + bStart, bLen)} @@\n`)) break;
    let i = aStart;
    for (; h <= last; h++) {
      const [a0, a1, b0, b1] = runs[h]!;
      for (; i < a0; i++) if (!line(" ", la[i]!)) break emit;
      for (; i < a1; i++) if (!line("-", la[i]!)) break emit;
      for (let j = b0; j < b1; j++) if (!line("+", lb[j]!)) break emit;
    }
    for (const end = i + post; i < end; i++) if (!line(" ", la[i]!)) break emit;
  }

  return {
    identical: false,
    unified: out.join(""),
    added,
    removed,
    truncated: why.size > 0,
    truncatedBy: [...why],
  };
}
