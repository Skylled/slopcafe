// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * Per-document content origins (QL-871, docs/design/content-domain-design.md
 * §4.1 + §5) — the CONFIG LADDER and the keyed DNS-label helper.
 *
 * Pure (no D1/R2/WASM). Landed in implementation PR 1; PR 2 wires it into the
 * request path: `withContentOrigin` (src/serve-content.ts) dispatches on
 * `contentOriginConfig` + `parseContentHost`, and the shells build their iframe
 * URLs with `rawSrc` / `versionRawSrc`. A deployment that sets none of the
 * variables below behaves byte-identically to one predating the module.
 *
 * ── The ladder (§5) ─────────────────────────────────────────────────────────
 *   1. `CONTENT_ORIGIN` unset/empty → `mode: "single"`. Single-domain,
 *      static-only — today's behavior. `ALLOW_DOCUMENT_SCRIPTS` is inert.
 *   2. `CONTENT_ORIGIN` set AND valid, with a valid DISTINCT `APP_ORIGIN` and a
 *      usable `ORIGIN_LABEL_KEY` → `mode: "multi"`: every document gets its own
 *      origin `<docOriginLabel(public_id)>.<content host>`. Still static.
 *   3. `ALLOW_DOCUMENT_SCRIPTS=true` on top of rung 2 → scripts ELIGIBLE
 *      (`allowDocumentScripts`). Never true below rung 2.
 *
 * `CONTENT_ORIGIN` set but unusable (bad shape, missing/short label key, bad
 * or non-distinct `APP_ORIGIN`) → `mode: "invalid"`, logged with a value-free
 * reason. `invalid` is deliberately NOT folded into `single`: in production the
 * wildcard route may already be sending `*.<content host>` traffic to this
 * Worker, and a silent fall-back to single-domain dispatch would hand those
 * hosts the whole app surface. The dispatcher (src/serve-content.ts) treats
 * `invalid` as "serve no content host": only an exact, parseable `APP_ORIGIN`
 * host reaches the (single-domain) app stack, everything else is an opaque
 * 404, and scripts are never enabled.
 *
 * ── Single-reader discipline ────────────────────────────────────────────────
 * Same rule as `storageCapBytes` / `corsAllowedOrigins` / `homepagePublicId`:
 * these `[vars]` and the `ORIGIN_LABEL_KEY` secret are read HERE and nowhere
 * else, so no two consumers can disagree about what a bad value means.
 * `ORIGIN_LABEL_KEY` is never logged — only `"missing"` / `"too_short"`.
 *
 * ── `ORIGIN_LABEL_KEY` is PERMANENT ─────────────────────────────────────────
 * Rotating or losing it moves every document to a new origin and orphans all
 * saved `localStorage`/`IndexedDB` state. It is a dedicated secret, distinct
 * from `HMAC_PEPPER` and `OPERATOR_TOKEN`, so rotating either of those never
 * moves an origin. Back it up with the disaster-recovery secrets.
 *
 * Imports: `cors.ts` (its strict `normalizeOrigin`, so both modules agree on
 * what an origin is), `auth.ts` (`hmacSha256Hex`, the one HMAC copy) and
 * `ids.ts` (`PUBLIC_ID_RE`). No D1/R2/WASM — runs under the strip-types runner.
 */

import { hmacSha256Hex } from "./auth.js";
import { normalizeOrigin } from "./cors.js";
import type { Env } from "./env.js";
import { PUBLIC_ID_RE } from "./ids.js";

/** Domain-separation prefix for the label HMAC. Wire format: changing it moves every origin. */
export const DOC_ORIGIN_LABEL_PREFIX = "awh-doc-origin/v1:";
/** Shape of a document origin label: 128 bits as 26 lowercase RFC 4648 base32 chars. */
export const DOC_ORIGIN_LABEL_RE = /^[a-z2-7]{26}$/;
/**
 * Minimum `ORIGIN_LABEL_KEY` length, in characters. The design asks for ≥32
 * bytes of entropy; `openssl rand -base64 48` (the repo's documented recipe)
 * gives 64. A key can never be rotated, so a weak one is refused up front —
 * before any document origin is born from it — rather than lived with forever.
 */
export const MIN_ORIGIN_LABEL_KEY_LENGTH = 32;

/** A canonical http(s) origin, split into the parts the helpers need. */
export type ParsedOrigin = {
  /** Canonical serialization, e.g. `https://slopcafe.tech` (no trailing slash). */
  origin: string;
  /** `"https:"` or `"http:"`. */
  protocol: "https:" | "http:";
  /** Lowercase hostname, no port. */
  hostname: string;
  /** Explicit non-default port as a string, or `""`. */
  port: string;
  /** `hostname` plus `:port` when non-default — what `URL.host` gives. */
  host: string;
};

export type ContentOriginConfigError =
  | "bad_content_origin" // not a canonical http(s) origin (path, query, userinfo, …)
  | "content_origin_ip_literal" // an IP literal can't take a subdomain label
  | "content_origin_trailing_dot"
  | "content_origin_insecure" // http: on a non-loopback host
  | "missing_app_origin"
  | "bad_app_origin"
  | "app_origin_insecure"
  | "same_origin" // APP_ORIGIN === CONTENT_ORIGIN
  | "same_site" // production hosts sharing a registrable domain (heuristic below)
  | "missing_label_key"
  | "short_label_key";

export type ContentOriginConfig =
  | { mode: "single" }
  | { mode: "invalid"; reason: ContentOriginConfigError }
  | {
      mode: "multi";
      appOrigin: ParsedOrigin;
      contentOrigin: ParsedOrigin;
      /** The ORIGIN_LABEL_KEY secret. Never log it. */
      labelKey: string;
    };

const LOOPBACK_HOSTNAMES = new Set(["localhost", "127.0.0.1", "[::1]"]);
const IPV4_RE = /^\d{1,3}(?:\.\d{1,3}){3}$/;
/**
 * LDH hostname (letters, digits, hyphen; dot-separated; IDNs arrive here
 * already Punycoded by `new URL`). The WHATWG parser happily accepts `*`, `_`
 * and friends in a host, so `https://*.example.com` would otherwise pass
 * `normalizeOrigin` — and a content base with a wildcard in it is nonsense.
 */
const LDH_HOSTNAME_RE = /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)*$/;

function isLoopbackHostname(hostname: string): boolean {
  return LOOPBACK_HOSTNAMES.has(hostname) || /^127\.\d{1,3}\.\d{1,3}\.\d{1,3}$/.test(hostname);
}

function isIpLiteral(hostname: string): boolean {
  return hostname.startsWith("[") || IPV4_RE.test(hostname);
}

/**
 * Parse a configured origin through `normalizeOrigin` (cors.ts — scheme + host
 * + optional port; no path, query, fragment, userinfo or wildcard), then split
 * it. Null when it isn't a canonical http(s) origin.
 */
export function parseOrigin(value: string | null | undefined): ParsedOrigin | null {
  const normalized = normalizeOrigin(value);
  if (!normalized) return null;
  const u = new URL(normalized);
  if (u.protocol !== "https:" && u.protocol !== "http:") return null;
  return {
    origin: u.origin,
    protocol: u.protocol,
    hostname: u.hostname,
    port: u.port,
    host: u.host,
  };
}

/**
 * The last two DNS labels of a hostname — a CONSERVATIVE stand-in for the
 * registrable domain (no Public Suffix List in a Worker). For the real targets
 * (`slopcafe.com` vs `slopcafe.tech`) it is exact. Under a multi-label public
 * suffix it over-matches (`a.example.co.uk` and `b.other.co.uk` both give
 * `co.uk`), which REJECTS a valid pair — the fail-closed direction: a false
 * "same site" refuses to start; a false "distinct" would put every document
 * origin same-site with the app.
 */
function registrableApprox(hostname: string): string {
  return hostname.split(".").slice(-2).join(".");
}

/**
 * The config-ladder reader. Pure apart from a value-free `console.error` on a
 * misconfiguration (never the label key; the origins are public [vars]).
 */
export function contentOriginConfig(env: Env): ContentOriginConfig {
  const rawContent = env.CONTENT_ORIGIN?.trim() ?? "";
  if (rawContent === "") return { mode: "single" };

  // Per-isolate memo (PR 2): the dispatcher and the shells call this several
  // times per request, and an `invalid` config would otherwise log once per
  // call. Keyed on the exact inputs, so a different env (tests, a redeploy)
  // recomputes — and re-logs — rather than reusing a stale verdict.
  const app = env.APP_ORIGIN;
  const key = env.ORIGIN_LABEL_KEY;
  if (memo && memo.content === env.CONTENT_ORIGIN && memo.app === app && memo.key === key) return memo.config;
  const config = computeContentOriginConfig(env, rawContent);
  memo = { content: env.CONTENT_ORIGIN, app, key, config };
  return config;
}

let memo: {
  content: string | undefined;
  app: string | undefined;
  key: string | undefined;
  config: ContentOriginConfig;
} | null = null;

function computeContentOriginConfig(env: Env, rawContent: string): ContentOriginConfig {
  const fail = (reason: ContentOriginConfigError): ContentOriginConfig => {
    console.error("content_origin.misconfigured", { reason });
    return { mode: "invalid", reason };
  };

  const content = parseOrigin(rawContent);
  if (!content) return fail("bad_content_origin");
  if (isIpLiteral(content.hostname)) return fail("content_origin_ip_literal");
  if (content.hostname.endsWith(".")) return fail("content_origin_trailing_dot");
  if (!LDH_HOSTNAME_RE.test(content.hostname)) return fail("bad_content_origin");
  if (content.protocol !== "https:" && !isLoopbackHostname(content.hostname)) {
    return fail("content_origin_insecure");
  }

  const rawApp = env.APP_ORIGIN?.trim() ?? "";
  if (rawApp === "") return fail("missing_app_origin");
  const app = parseOrigin(rawApp);
  if (!app || app.hostname.endsWith(".")) return fail("bad_app_origin");
  if (!LDH_HOSTNAME_RE.test(app.hostname) && !isLoopbackHostname(app.hostname)) {
    return fail("bad_app_origin");
  }
  if (app.protocol !== "https:" && !isLoopbackHostname(app.hostname)) {
    return fail("app_origin_insecure");
  }
  if (app.origin === content.origin) return fail("same_origin");
  // Distinct registrable domains whenever either side is a real (non-loopback)
  // host. This also rejects either host being a subdomain of the other. The
  // loopback dev pair the design prescribes — APP_ORIGIN http://127.0.0.1:8787
  // + CONTENT_ORIGIN http://localhost:8787 — skips the check (both loopback).
  if (!(isLoopbackHostname(app.hostname) && isLoopbackHostname(content.hostname))) {
    if (registrableApprox(app.hostname) === registrableApprox(content.hostname)) {
      return fail("same_site");
    }
  }

  const labelKey = env.ORIGIN_LABEL_KEY ?? "";
  if (labelKey === "") return fail("missing_label_key");
  if (labelKey.length < MIN_ORIGIN_LABEL_KEY_LENGTH) return fail("short_label_key");

  return { mode: "multi", appOrigin: app, contentOrigin: content, labelKey };
}

/** The app origin when the ladder is at rung 2+, else null. */
export function appOrigin(env: Env): ParsedOrigin | null {
  const c = contentOriginConfig(env);
  return c.mode === "multi" ? c.appOrigin : null;
}

/** The BASE content origin (no document label) when the ladder is at rung 2+, else null. */
export function contentOrigin(env: Env): ParsedOrigin | null {
  const c = contentOriginConfig(env);
  return c.mode === "multi" ? c.contentOrigin : null;
}

/**
 * Rung 3. True ONLY when `ALLOW_DOCUMENT_SCRIPTS` is exactly `"true"` (after
 * trim, case-insensitive) AND the ladder is at rung 2. Any other value — and
 * any value at all in single-domain or invalid mode — is false: a single-domain
 * deploy has no isolated origin to run a script on and must refuse.
 */
export function allowDocumentScripts(env: Env): boolean {
  const raw = env.ALLOW_DOCUMENT_SCRIPTS?.trim().toLowerCase() ?? "";
  if (raw !== "true") return false;
  if (contentOriginConfig(env).mode !== "multi") {
    console.error("content_origin.scripts_refused", { reason: "no_content_origin" });
    return false;
  }
  return true;
}

/**
 * The one message behind the `scripts_disabled` refusal (HTTP 409 and the MCP
 * tool error alike), so the three write doors give the same next step.
 */
export const SCRIPTS_DISABLED_MESSAGE =
  "this deployment does not run scripted documents, so a scripted version was refused and nothing " +
  "was stored. Send the profile as \"static\" to store a static version (an update that leaves the " +
  "profile out inherits \"scripted\" from a scripted document); only the operator can enable document " +
  "scripts (CONTENT_ORIGIN + ALLOW_DOCUMENT_SCRIPTS)";

/**
 * Whether a version with this stored profile RUNS as scripted right now (QL-871
 * PR 4a): rung 3 is on AND the profile is `scripted`. The one predicate every
 * render site (content `/raw`, the shells, the interstitial) asks, so the kill
 * switch and the single-domain refusal live in exactly one place: with rung 3
 * off a stored scripted version renders under the static sandbox and CSP.
 */
export function scriptsActiveFor(env: Env, profile: string | null | undefined): boolean {
  return profile === "scripted" && allowDocumentScripts(env);
}

/**
 * The content-capability signing epoch (a rotation counter, NOT a secret).
 * Bumping it invalidates every outstanding content cap at once. Defaults to
 * `"1"`; surrounding whitespace is ignored and an empty value means the default.
 */
export function capEpoch(env: Env): string {
  const raw = env.CAP_EPOCH?.trim() ?? "";
  return raw === "" ? "1" : raw;
}

// ── the keyed DNS label (§4.1) ───────────────────────────────────────────────

const BASE32_ALPHABET = "abcdefghijklmnopqrstuvwxyz234567";

/** RFC 4648 base32, lowercase, unpadded. 16 bytes → 26 chars (2 zero pad bits). */
export function base32Lower(bytes: Uint8Array): string {
  let out = "";
  let buffer = 0;
  let bits = 0;
  for (const b of bytes) {
    buffer = (buffer << 8) | b;
    bits += 8;
    while (bits >= 5) {
      out += BASE32_ALPHABET[(buffer >>> (bits - 5)) & 31];
      bits -= 5;
    }
    buffer &= (1 << bits) - 1; // keep only the unconsumed bits (bounded int)
  }
  if (bits > 0) out += BASE32_ALPHABET[(buffer << (5 - bits)) & 31];
  return out;
}

function hexToBytes(hex: string): Uint8Array {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  return out;
}

/**
 * The document's origin label:
 *   base32Lower(HMAC-SHA256(labelKey, "awh-doc-origin/v1:" + publicId)[0..16))
 * → always `/^[a-z2-7]{26}$/`: a valid RFC 1123 label (no uppercase, `_`, `-`
 * or `xn--`), covered by a first-level wildcard certificate, stable for the
 * document's life, and ONE-WAY — DNS or SNI logs never reveal the `public_id`
 * (which is the whole read capability of an unlisted public document).
 *
 * Null (fail closed) for an empty key or a `publicId` failing `PUBLIC_ID_RE`.
 * The content branch never inverts a label: it recomputes this from the path's
 * id and constant-time-compares against the Host label before touching D1.
 */
export async function docOriginLabel(publicId: string, labelKey: string): Promise<string | null> {
  if (!labelKey) return null;
  if (typeof publicId !== "string" || !PUBLIC_ID_RE.test(publicId)) return null;
  const hex = await hmacSha256Hex(DOC_ORIGIN_LABEL_PREFIX + publicId, labelKey);
  return base32Lower(hexToBytes(hex).slice(0, 16));
}

/**
 * The full origin a document's bytes are served from — e.g.
 * `https://<label>.slopcafe.tech`, or `http://<label>.localhost:8787` in dev.
 * Null unless the ladder is at rung 2 (and for a malformed `publicId`).
 */
export async function docOrigin(env: Env, publicId: string): Promise<string | null> {
  const c = contentOriginConfig(env);
  if (c.mode !== "multi") return null;
  const label = await docOriginLabel(publicId, c.labelKey);
  if (!label) return null;
  return `${c.contentOrigin.protocol}//${label}.${c.contentOrigin.host}`;
}

// ── Host classification (for the dispatcher in src/serve-content.ts) ──────────

export type ContentHost = { kind: "doc"; label: string } | { kind: "apex" };

const DEFAULT_PORT: Record<ParsedOrigin["protocol"], string> = { "https:": "443", "http:": "80" };

/**
 * Classify a request host against the configured content origin:
 *   `<26-char label>.<content hostname>[:port]` → `{kind:"doc", label}`
 *   `<content hostname>[:port]` (the bare apex)  → `{kind:"apex"}`
 *   anything else, or the ladder below rung 2    → null
 *
 * Lowercase-then-match, mirroring `new URL()` host normalization: ASCII is
 * case-folded and an explicit DEFAULT port for the content scheme is dropped,
 * so `X.SLOPCAFE.TECH:443` matches like `x.slopcafe.tech`. Everything else is
 * exact — a trailing dot, a second label (`a.b.slopcafe.tech`), `www.`, a label
 * of the wrong length or alphabet, a different port, userinfo, or any
 * non-printable / non-ASCII byte is rejected. (Non-ASCII is refused BEFORE
 * case-folding because `toLowerCase()` maps a few non-ASCII letters onto ASCII
 * ones — U+212A KELVIN SIGN becomes `k` — which would let a spoofed host
 * normalize into a valid label.)
 *
 * The returned label is only SHAPE-checked. The caller must still bind it to
 * the path: `timingSafeEqual(label, await docOriginLabel(pathId, key))`.
 */
export function parseContentHost(host: string | null | undefined, env: Env): ContentHost | null {
  if (typeof host !== "string" || host === "") return null;
  const c = contentOriginConfig(env);
  if (c.mode !== "multi") return null;
  if (!/^[\x21-\x7e]+$/.test(host)) return null;

  const m = /^([^:@/\\[\]]+)(?::(\d{1,5}))?$/.exec(host.toLowerCase());
  if (!m) return null;
  const hostname = m[1];
  let port = m[2] ?? "";
  if (port === DEFAULT_PORT[c.contentOrigin.protocol]) port = "";
  if (port !== c.contentOrigin.port) return null;

  const base = c.contentOrigin.hostname;
  if (hostname === base) return { kind: "apex" };
  const suffix = `.${base}`;
  if (!hostname.endsWith(suffix)) return null;
  const label = hostname.slice(0, -suffix.length);
  if (!DOC_ORIGIN_LABEL_RE.test(label)) return null;
  return { kind: "doc", label };
}

// ── iframe URL builders (PR 2) ──────────────────────────────────────────────

/**
 * Where a shell's iframe loads a document's bytes from, plus the exact origin
 * its CSP `frame-src` must name.
 *
 *   - rung 2 (`multi`): `src` is absolute on the document's own origin
 *     (`https://<label>.slopcafe.tech/d/:id/raw[?t=…]`) and `frameOrigin` is
 *     that origin — the shell CSP names it EXACTLY, never a wildcard.
 *   - `single` and `invalid`: `src` is today's same-origin relative path and
 *     `frameOrigin` is null, which the shell maps to the unchanged `SHELL_CSP`
 *     (`frame-src 'self'`). Single-domain stays byte-identical.
 *
 * `token` (a content capability, src/content-cap.ts) is appended as `?t=` only
 * in multi mode; the same-origin path never carries one. Callers pass a
 * `PUBLIC_ID_RE`-checked id — the result is interpolated into HTML unescaped,
 * like every other id-derived URL in the shells. A token is base64url + "." +
 * hex, so it is attribute- and URL-safe as is; it is still percent-encoded.
 */
export type DocFrame = { src: string; frameOrigin: string | null };

async function frameFor(env: Env, publicId: string, path: string, token: string | null | undefined): Promise<DocFrame> {
  const origin = await docOrigin(env, publicId);
  if (!origin) return { src: path, frameOrigin: null };
  const query = token ? `?t=${encodeURIComponent(token)}` : "";
  return { src: `${origin}${path}${query}`, frameOrigin: origin };
}

/** The live document's iframe target: `/d/:id/raw` (see `DocFrame`). */
export function rawSrc(env: Env, publicId: string, token?: string | null): Promise<DocFrame> {
  return frameFor(env, publicId, `/d/${publicId}/raw`, token);
}

/** A historical version's iframe target: `/d/:id/v/:n/raw` (see `DocFrame`). */
export function versionRawSrc(env: Env, publicId: string, versionNo: number, token?: string | null): Promise<DocFrame> {
  return frameFor(env, publicId, `/d/${publicId}/v/${versionNo}/raw`, token);
}

/** True only at rung 2+ — the one predicate the app-origin surfaces branch on. */
export function isMultiOrigin(env: Env): boolean {
  return contentOriginConfig(env).mode === "multi";
}
