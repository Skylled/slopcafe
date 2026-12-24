// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * A small least-recently-used store for converted document text, one per
 * isolate and lost with it. It saves repeat readers of one document the
 * conversion; it is NOT an access layer. Callers decide who may read, and which
 * version, before they look here (src/serve-markdown.ts).
 *
 * The key must name bytes that never change. `versions.r2_key` does: it is
 * minted per write attempt. A document id plus version number does NOT, because
 * a corpus restore can put other bytes under the same number (src/backup.ts).
 */
export class ConvertedCache {
  // A Map iterates in insertion order, so its first key is the oldest.
  readonly #entries = new Map<string, string>();
  readonly #maxBytes: number;
  #bytes = 0;

  constructor(maxBytes: number) {
    this.#maxBytes = maxBytes;
  }

  get bytes(): number {
    return this.#bytes;
  }

  get(key: string): string | undefined {
    const text = this.#entries.get(key);
    if (text !== undefined) {
      this.#entries.delete(key);
      this.#entries.set(key, text);
    }
    return text;
  }

  /** Text too large for the whole budget is not kept, and evicts nothing. */
  set(key: string, text: string): void {
    this.#drop(key);
    const size = entryBytes(key, text);
    if (size > this.#maxBytes) return;
    this.#entries.set(key, text);
    this.#bytes += size;
    for (const oldest of this.#entries.keys()) {
      if (this.#bytes <= this.#maxBytes) break;
      this.#drop(oldest);
    }
  }

  #drop(key: string): void {
    const text = this.#entries.get(key);
    if (text === undefined) return;
    this.#entries.delete(key);
    this.#bytes -= entryBytes(key, text);
  }
}

/** Two bytes per UTF-16 unit: the most a JavaScript string takes. */
function entryBytes(key: string, text: string): number {
  return 2 * (key.length + text.length);
}
