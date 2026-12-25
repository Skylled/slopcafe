// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The Bearer byte fail-safe for scripted documents (QL-871; the "Path A" fix in
 * docs/audits/ql-871-flutter-audit.md). Pure — no D1, no R2, no Request-time
 * state beyond the headers — so `test/script-withhold.test.mjs` drives it
 * directly.
 *
 * THE PROBLEM. The credentialed byte reads (`GET /d/:id` and `/s/:slug` with
 * `Authorization`, `/d/:id/raw`, `/d/:id/v/:n/raw`) exist for API clients. Some
 * of those clients render what they get — a mobile app handing the string to
 * its own WebView, a script saving `page.html`. The CSP that neutralizes script
 * is a RESPONSE HEADER, so it is gone the moment the bytes are handed on as a
 * string. While every stored H was script-free by construction that did not
 * matter; a `scripted` version's H is not, and any agent may write one.
 *
 * THE RULE. A credentialed read of a `scripted` version gets a small static
 * placeholder unless the request says it understands scripted bytes
 * (`X-Accept-Script-Profile: scripted`). A client that never heard of scripted
 * documents is therefore safe without changing anything. It applies whatever
 * `ALLOW_DOCUMENT_SCRIPTS` says: the kill switch governs what OUR frames run,
 * and cannot reach bytes that have already left.
 *
 * NOT an access control — the caller is authorized to read the bytes and one
 * header away from them (and `/source` hands over the unsanitized original,
 * labelled). It is a default that fails safe.
 *
 * SCOPE: keyed on the `Authorization` header, not on the resolved principal. In
 * single-domain mode the viewer's own iframe loads `/raw` with no header (or
 * the operator cookie), under our CSP and sandbox; that load must keep getting
 * the real bytes, which render as inert markup there.
 */

import { etagForVersion, etagForWithheldVersion } from "./conditional.js";
import { escapeHtml } from "./html.js";

/** Request header a client sends to receive scripted bytes. */
export const ACCEPT_SCRIPT_PROFILE_HEADER = "x-accept-script-profile";

/**
 * Response headers of every app-origin byte response whose version is scripted
 * (placeholder, real bytes and 304 alike): the representation depends on both.
 * Static versions never vary, and their responses are unchanged.
 */
const SCRIPTED_VARY = "Authorization, X-Accept-Script-Profile";

/** Does the request opt in? A comma list is tolerated (`static, scripted`). */
export function acceptsScriptedBytes(headers: Headers): boolean {
  return (headers.get(ACCEPT_SCRIPT_PROFILE_HEADER) ?? "")
    .split(",")
    .some((v) => v.trim().toLowerCase() === "scripted");
}

export type ByteRepresentation = {
  /** Answer with `withheldPlaceholder` instead of the stored bytes. */
  withheld: boolean;
  /** The validator for THIS representation (see `etagForWithheldVersion`). */
  etag: string;
  /** Headers to add on both the 200 and the 304. Empty for a static version. */
  headers: Record<string, string>;
};

/** Which representation of a version this request gets. */
export function byteRepresentation(
  headers: Headers,
  profile: "static" | "scripted",
  versionNo: number,
): ByteRepresentation {
  if (profile !== "scripted") {
    return { withheld: false, etag: etagForVersion(versionNo), headers: {} };
  }
  if (!headers.has("authorization") || acceptsScriptedBytes(headers)) {
    return { withheld: false, etag: etagForVersion(versionNo), headers: { vary: SCRIPTED_VARY } };
  }
  return {
    withheld: true,
    etag: etagForWithheldVersion(versionNo),
    headers: { vary: SCRIPTED_VARY, "x-script-withheld": "1" },
  };
}

/**
 * The placeholder page. Script-free and self-contained; it carries nothing
 * author-controlled (no title, no author), so there is nothing in it to forge.
 * `viewerUrl` is absolute because a client that renders this from a string has
 * no base URL. The link has no `target`: the CSP `sandbox` on these responses
 * grants no popups, so `_blank` would be a dead click.
 */
export function withheldPlaceholder(viewerUrl: string): string {
  const href = escapeHtml(viewerUrl);
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Scripted document</title>
<style>
:root{color-scheme:light dark}
body{font:16px/1.5 system-ui,sans-serif;max-width:36rem;margin:3rem auto;padding:0 1rem}
code{font-size:.9em}
</style>
</head>
<body>
<h1>Scripted document</h1>
<p>This document contains interactive code, so its HTML was not included here. Open it in the viewer, which runs it in isolation:</p>
<p><a href="${href}">${href}</a></p>
<p>For API clients: to receive the stored HTML, scripts included, send <code>X-Accept-Script-Profile: scripted</code>. Only do that if you never render it outside an isolated origin. For the readable text, use <code>/d/&lt;public_id&gt;/text</code>.</p>
</body>
</html>
`;
}
