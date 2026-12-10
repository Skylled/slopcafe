// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Content-origin capability tokens (QL-871, docs/design/content-domain-design.md
 * §6) — the bridge that lets a PRIVATE document, or an operator's view of a
 * historical version, render on the document's own cross-site origin, where
 * the operator's host-only session cookie can never follow.
 *
 * Pure. The app-origin shells (src/serve-shell.ts, `serveBySlug` in
 * src/serve.ts) mint; the content branch (src/serve-content.ts) verifies.
 *
 *   payload = base64url(JSON {pv: 1, s: "live" | "version", d: public_id, v: version_no, exp})
 *   token   = payload "." hmacSha256Hex(payload, capSigningKey)
 *   capSigningKey = hmacSha256Hex("awh-content-cap/v" + CAP_EPOCH, HMAC_PEPPER)
 *
 * Same discipline as src/session.ts: explicit `nowMs`/`pepper`/`epoch`, no
 * `Date.now()`, no env, the one `hmacSha256Hex` + `timingSafeEqual` from
 * auth.ts. The key is derived from `HMAC_PEPPER`, NOT `OPERATOR_TOKEN`: a token
 * is a read capability minted after the app origin has already authorized the
 * read, not an operator credential. Two invalidation levers: bump `CAP_EPOCH`,
 * or rotate `HMAC_PEPPER`.
 *
 * Verification order is no-oracle and bounded: total length cap → split → the
 * signature must be exactly 64 lowercase hex chars BEFORE any compare (so
 * `timingSafeEqual`, which loops max(len a, len b), does fixed work) → HMAC
 * check → only THEN decode and JSON.parse trusted bytes → field checks. Every
 * failure returns null; the caller maps null to the same opaque 404 as a
 * missing document.
 *
 * What a token does NOT grant: writes, operator authority, any other document
 * or version, or a bypass of `revoked_at` / `published_ver` — the caller still
 * runs the D1 gate after verifying. Never log a token (Workers Logs will still
 * record the `?t=` request URL inside the operator's own account; design §14).
 */

import { hmacSha256Hex, timingSafeEqual } from "./auth.js";
import { PUBLIC_ID_RE } from "./ids.js";

/** Payload structure version. */
export const CONTENT_CAP_PV = 1;
/** Default token life: the iframe loads once per shell render, so minutes are ample. */
export const CONTENT_CAP_TTL_MS = 5 * 60 * 1000;
/**
 * Upper bound on an accepted token's length. A real token is ~150 chars; the
 * cap bounds base64/JSON work on a hostile `?t=` before anything is decoded.
 */
export const CONTENT_CAP_MAX_LENGTH = 512;
/** Domain-separation label for the signing-key derivation. Wire format — keep stable. */
const SIGNING_LABEL_PREFIX = "awh-content-cap/v";

/** `"live"`: `/d/:id/raw` of a private doc. `"version"`: operator `/d/:id/v/:n/raw`. */
export type ContentCapScope = "live" | "version";

export type ContentCapPayload = {
  pv: 1;
  s: ContentCapScope;
  d: string;
  v: number;
  exp: number;
};

const SIG_RE = /^[0-9a-f]{64}$/;
const B64URL_RE = /^[A-Za-z0-9_-]+$/;

function base64UrlEncode(s: string): string {
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function base64UrlDecode(s: string): string {
  const padded = s + "=".repeat((4 - (s.length % 4)) % 4);
  return atob(padded.replace(/-/g, "+").replace(/_/g, "/"));
}

function isScope(s: unknown): s is ContentCapScope {
  return s === "live" || s === "version";
}

function isVersionNo(v: unknown): v is number {
  return typeof v === "number" && Number.isSafeInteger(v) && v >= 1;
}

/** capSigningKey = HMAC(message = "awh-content-cap/v{epoch}", key = HMAC_PEPPER). */
async function deriveCapSigningKey(pepper: string, epoch: string): Promise<string> {
  return hmacSha256Hex(`${SIGNING_LABEL_PREFIX}${epoch}`, pepper);
}

export type MintContentCapInput = {
  scope: ContentCapScope;
  publicId: string;
  version: number;
  nowMs: number;
  pepper: string | undefined;
  epoch: string;
  /** Defaults to `CONTENT_CAP_TTL_MS`. */
  ttlMs?: number;
};

/**
 * Mint a token, or null (fail closed) when the pepper is unset/empty or any
 * input is out of shape — a token that verify would refuse is never minted.
 */
export async function mintContentCap(input: MintContentCapInput): Promise<string | null> {
  const { scope, publicId, version, nowMs, pepper, epoch } = input;
  const ttlMs = input.ttlMs ?? CONTENT_CAP_TTL_MS;
  if (!pepper) return null;
  if (!isScope(scope)) return null;
  if (typeof publicId !== "string" || !PUBLIC_ID_RE.test(publicId)) return null;
  if (!isVersionNo(version)) return null;
  if (!Number.isFinite(nowMs) || !Number.isFinite(ttlMs) || ttlMs <= 0) return null;

  const payload: ContentCapPayload = { pv: CONTENT_CAP_PV, s: scope, d: publicId, v: version, exp: nowMs + ttlMs };
  const payloadB64 = base64UrlEncode(JSON.stringify(payload));
  const sig = await hmacSha256Hex(payloadB64, await deriveCapSigningKey(pepper, epoch));
  return `${payloadB64}.${sig}`;
}

export type VerifyContentCapInput = {
  /** The scope the ROUTE requires — a live token never opens `/v/:n/raw`, and vice versa. */
  scope: ContentCapScope;
  /** The `:id` from the request path; the token must name exactly this document. */
  publicId: string;
  /**
   * For `"version"` scope: the `:n` from the path, which `v` must equal. For
   * `"live"` it may be omitted — the caller then serves exactly the returned
   * payload's `v` (the version the shell authorized), never "whatever is current".
   */
  version?: number;
  nowMs: number;
  pepper: string | undefined;
  epoch: string;
};

/**
 * Verify a token against the route it arrived on. Returns the trusted payload,
 * or null on ANY failure: unset pepper, oversized or malformed token,
 * non-hex/wrong-length signature, bad HMAC, wrong `pv`, scope, document or
 * version, or expiry (valid strictly while `nowMs < exp`).
 */
export async function verifyContentCap(
  token: string | null | undefined,
  input: VerifyContentCapInput,
): Promise<ContentCapPayload | null> {
  const { scope, publicId, version, nowMs, pepper, epoch } = input;
  if (!pepper) return null;
  if (typeof token !== "string" || token.length === 0 || token.length > CONTENT_CAP_MAX_LENGTH) return null;
  if (!isScope(scope)) return null;
  if (typeof publicId !== "string" || !PUBLIC_ID_RE.test(publicId)) return null;
  if (version !== undefined && !isVersionNo(version)) return null;
  if (scope === "version" && version === undefined) return null;

  const dot = token.indexOf(".");
  if (dot <= 0 || dot !== token.lastIndexOf(".")) return null;
  const payloadB64 = token.slice(0, dot);
  const sig = token.slice(dot + 1);
  // Shape BEFORE compare: the signature length is public (64), so rejecting
  // anything else first keeps timingSafeEqual's loop bounded and fixed.
  if (!SIG_RE.test(sig)) return null;
  if (!B64URL_RE.test(payloadB64)) return null;

  const expected = await hmacSha256Hex(payloadB64, await deriveCapSigningKey(pepper, epoch));
  if (!timingSafeEqual(sig, expected)) return null;

  // Only signed bytes are decoded from here on.
  let parsed: unknown;
  try {
    parsed = JSON.parse(base64UrlDecode(payloadB64));
  } catch {
    return null;
  }
  if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed)) return null;
  const o = parsed as Record<string, unknown>;
  if (o.pv !== CONTENT_CAP_PV) return null;
  if (!isScope(o.s) || o.s !== scope) return null;
  if (typeof o.d !== "string" || o.d !== publicId) return null;
  if (!isVersionNo(o.v)) return null;
  if (version !== undefined && o.v !== version) return null;
  if (typeof o.exp !== "number" || !Number.isFinite(o.exp)) return null;
  if (!(nowMs < o.exp)) return null;
  return { pv: CONTENT_CAP_PV, s: o.s, d: o.d, v: o.v, exp: o.exp };
}
