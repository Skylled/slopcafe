// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * GET /d/:public_id/diff?from=&to=&representation=&format= — what changed
 * between two versions, as JSON (`DocumentDiffResponse` in src/contract.ts).
 *
 * Credentialed like `/text`, `/source` and `/links` (`requireReader`: operator ≥
 * agent, never anonymous), and the check runs before anything else. That gate is
 * also what makes `version_not_found` safe to emit here: to an anonymous caller
 * "live document, no such version" would be an existence oracle.
 *
 * Status codes (JSON envelope on every one):
 *   200  the diff (possibly empty)
 *   400  bad_request — malformed from/to (`from=0` is the empty document), unknown representation/format
 *   401  anonymous / bad credential
 *   404  not_found (opaque) | version_not_found (body carries `version`)
 *   409  source_unavailable (body carries `version`)
 */

import { jsonError } from "./admin-response.js";
import type { DocumentDiffResponse } from "./contract.js";
import { diffDocumentCore, EMPTY_VERSION } from "./document-diff.js";
import type { Env } from "./env.js";
import { PUBLIC_ID_RE } from "./ids.js";
import { COMMON_HEADERS, idShapeHint, notFoundJson, requireReader } from "./serve-policy.js";

/** A version query parameter: absent → null, malformed → undefined. */
export function parseVersionParam(value: string | null): number | null | undefined {
  if (value === null) return null;
  const n = /^[1-9][0-9]*$/.test(value) ? Number(value) : NaN;
  return Number.isSafeInteger(n) ? n : undefined;
}

/** A diff's `from`: as above, and `0` names the empty document. */
export function parseBaseParam(value: string | null): number | null | undefined {
  return value === "0" ? EMPTY_VERSION : parseVersionParam(value);
}

function diffError(status: number, code: string, message: string, extra?: Record<string, unknown>): Response {
  const res = jsonError(status, code, message, extra);
  for (const [k, v] of Object.entries(COMMON_HEADERS)) res.headers.set(k, v);
  return res;
}

export async function serveDiff(publicId: string, req: Request, env: Env): Promise<Response> {
  const denied = await requireReader(req, env, "valid agent key or operator credentials required");
  if (denied) return denied;
  if (!PUBLIC_ID_RE.test(publicId)) return notFoundJson(idShapeHint(publicId, () => null));

  const q = new URL(req.url).searchParams;
  const from = parseBaseParam(q.get("from"));
  const to = parseVersionParam(q.get("to"));
  if (from === undefined || to === undefined) {
    return diffError(400, "bad_request", "`from` and `to` must be positive integer version numbers (`from` may also be 0, an empty document)");
  }
  const representation = q.get("representation") ?? "rendered";
  if (representation !== "rendered" && representation !== "source") {
    return diffError(400, "bad_request", "`representation` must be `rendered` or `source`");
  }
  const format = q.get("format") ?? "markdown";
  if (format !== "markdown" && format !== "html") {
    return diffError(400, "bad_request", "`format` must be `markdown` or `html`");
  }

  const result = await diffDocumentCore(env, publicId, { from, to, representation, format });
  if (!result.ok) {
    switch (result.code) {
      case "not_found":
        return notFoundJson();
      case "version_not_found":
        return diffError(404, result.code, `this document has no version ${result.version}`, {
          version: result.version,
        });
      case "source_unavailable":
        return diffError(
          409,
          result.code,
          `version ${result.version} has no retained source; compare representation=rendered instead`,
          { version: result.version },
        );
    }
  }
  const { ok: _ok, ...wire } = result;
  const body: DocumentDiffResponse = representation === "source" ? { ...wire, unsanitized: true } : wire;
  return new Response(JSON.stringify(body), {
    status: 200,
    headers: { "content-type": "application/json; charset=utf-8", ...COMMON_HEADERS },
  });
}
