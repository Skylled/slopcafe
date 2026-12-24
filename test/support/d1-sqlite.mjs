// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * A minimal D1 over node:sqlite, with every migration in `migrations/` applied —
 * so a core whose behaviour IS its SQL (batch atomicity, conditional inserts,
 * recounted columns) can be tested against real SQLite in `npm test`, not only
 * through `wrangler dev`. Covers prepare/bind/first/all/run/batch; a batch is one
 * transaction and rolls back on error, as D1's does.
 */

import { readdirSync, readFileSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { fileURLToPath } from "node:url";

export function createD1() {
  const db = new DatabaseSync(":memory:");
  const dir = fileURLToPath(new URL("../../migrations/", import.meta.url));
  for (const f of readdirSync(dir).filter((n) => n.endsWith(".sql")).sort()) {
    db.exec(readFileSync(dir + f, "utf8"));
  }
  db.exec("pragma foreign_keys = on");

  const run = (sql, binds) => {
    const stmt = db.prepare(sql);
    // node:sqlite treats `?1` as a NAMED parameter; plain `?` is positional.
    const args = /\?\d/.test(sql)
      ? [Object.fromEntries(binds.map((v, i) => [`?${i + 1}`, v]))]
      : binds;
    const before = db.prepare("select total_changes() as n").get().n;
    const results = stmt.all(...args).map((r) => ({ ...r }));
    const changes = db.prepare("select total_changes() as n").get().n - before;
    return { success: true, results, meta: { changes } };
  };
  const statement = (sql, binds) => ({
    bind: (...b) => statement(sql, b),
    all: async () => run(sql, binds),
    run: async () => run(sql, binds),
    first: async (col) => {
      const row = run(sql, binds).results[0] ?? null;
      return row && col ? row[col] : row;
    },
    exec: () => run(sql, binds),
  });
  return {
    db,
    prepare: (sql) => statement(sql, []),
    batch: async (stmts) => {
      db.exec("begin");
      try {
        const out = stmts.map((s) => s.exec());
        db.exec("commit");
        return out;
      } catch (err) {
        db.exec("rollback");
        throw err;
      }
    },
  };
}
