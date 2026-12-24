// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/**
 * The review rule for scripted versions (QL-871) — the ONE definition of which
 * script gets a document's own origin.
 *
 *   A scripted version renders LIVE only if the operator stands behind it: it is
 *   the version they published (`published_ver`), or they wrote it. Any other
 *   scripted version renders as a PREVIEW, exactly as `/d/:id/v/:n` does:
 *   script runs, on an opaque origin, with no saved data and no viewer bridge.
 *
 * Why it exists: a private document serves `current_ver` (src/served-version.ts),
 * and any agent key may write one. Publication protects anonymous readers; this
 * protects the operator, whose browser holds what earlier versions saved and
 * whose viewer can save a response in their name.
 *
 * Two callers, which must not drift: the shell (`scriptedFrameFor`,
 * src/serve-shell.ts) decides what it offers the frame, and the content origin
 * (src/serve-content.ts) decides what the bytes are allowed, from its own read
 * of the row. A capability token says which version may be READ, never that it
 * was reviewed.
 *
 * It says nothing about whether script runs at all; that is `scriptsActiveFor`
 * (src/content-origin.ts), asked first. A leaf module with no imports.
 */
export function isReviewedVersion(v: {
  version_no: number;
  /** `versions.author_kind`: who wrote THIS version, never who created the document. */
  author_kind: string | null;
  /** `documents.published_ver`; null when nothing was ever published. */
  published_ver: number | null;
}): boolean {
  return v.author_kind === "operator" || (typeof v.published_ver === "number" && v.published_ver === v.version_no);
}
