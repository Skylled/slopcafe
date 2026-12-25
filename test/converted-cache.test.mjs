// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

// The bounded store behind the Markdown twin (src/converted-cache.ts). That the
// twin consults it only after its access gate: test/surface-guards.test.mjs.

import { ConvertedCache } from "../src/converted-cache.ts";

let fails = 0;
function check(label, got, want) {
  const ok = JSON.stringify(got) === JSON.stringify(want);
  console.log(`${ok ? "ok  " : "FAIL"} ${label}`);
  if (!ok) {
    console.log(`  want: ${JSON.stringify(want)}`);
    console.log(`  got:  ${JSON.stringify(got)}`);
    fails++;
  }
}

// Each entry below: a one-letter key and nine characters, so 20 bytes.
const text = (c) => c.repeat(9);
const held = (cache) => ["a", "b", "c", "d"].filter((k) => cache.get(k) !== undefined);

{
  const c = new ConvertedCache(60);
  check("a miss", c.get("a"), undefined);
  for (const k of ["a", "b", "c"]) c.set(k, text(k));
  check("returns what was stored", c.get("a"), text("a"));
  check("counts keys and text", c.bytes, 60);
  // "a" was just read, so "b" is the oldest.
  c.set("d", text("d"));
  check("evicts the least recently used", held(c), ["a", "c", "d"]);
  check("stays inside the budget", c.bytes, 60);
}
{
  const c = new ConvertedCache(60);
  for (const k of ["a", "b"]) c.set(k, text(k));
  c.set("c", "x".repeat(30));
  check("an entry over the budget is not kept and evicts nothing", [held(c), c.bytes], [["a", "b"], 40]);
  c.set("c", "x".repeat(29));
  check("one that just fits replaces the rest", [held(c), c.bytes], [["c"], 60]);
}
{
  const c = new ConvertedCache(60);
  c.set("a", text("a"));
  c.set("a", "z");
  check("storing again replaces, and is counted once", [c.get("a"), c.bytes], ["z", 4]);
  c.set("a", "x".repeat(100));
  check("an update too large to keep leaves no stale entry", [c.get("a"), c.bytes], [undefined, 0]);
}
{
  const c = new ConvertedCache(60);
  c.set("a", "");
  check("empty text is a hit", c.get("a"), "");
}
{
  const c = new ConvertedCache(1000);
  let worst = 0;
  for (let i = 0; i < 5000; i++) {
    c.set(`k${i % 97}`, "x".repeat((i * 37) % 600));
    c.get(`k${(i * 7) % 97}`);
    worst = Math.max(worst, c.bytes);
  }
  check("never over the budget", worst <= 1000 && worst > 0, true);
}

if (fails > 0) {
  console.log(`\n${fails} converted-cache test(s) FAILED`);
  process.exit(1);
}
console.log("\nall converted-cache tests passed");
