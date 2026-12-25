// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// The CLI's **read envelope** — what `read`/`get` emit under `--json`.
///
/// Field names deliberately mirror the MCP `read_document` envelope
/// (`content` / `format` / `version` / `sanitizer_v` / `converter_v` /
/// `representation` / `public_id` / `slug`, plus the source-only
/// `unsanitized` / `source_format` / `source_sha256` / `stripped` /
/// `will_not_render` / `title` / `description` / `tags` / `status` /
/// `superseded_by`), so an agent that has read a document over the connector
/// recognises the CLI's answer without a second mental model.
///
/// **Honesty rule: a key appears only when its value is genuinely known.**
/// The rendered reads (`--as text`, `--as html`, `get`) come back as a *body*
/// with headers, not as a JSON document, so the per-document metadata MCP
/// carries (title/description/tags/status/…) simply isn't on the wire. We
/// deliberately do NOT fabricate those keys as `null` — `"title": null` would
/// assert "this document has no title", which is a different claim from "this
/// response didn't say". A caller that needs them fetches the listing row
/// (`slopcafe find <slug> --json`, `slopcafe list --slug <slug> --json`) or
/// reads `--as source`, whose JSON endpoint carries the lot. Enriching the
/// rendered envelope automatically would cost an extra round trip on every
/// read, which a body fetch should not silently pay.
///
/// `null` IS used where the server itself uses it to mean *not applicable*:
/// `converter_v` on a non-markdown read (no converter ran), exactly as
/// `src/mcp.ts` does — that keeps the shape stable across `--as` values.
library;

import '../api/api.dart';

/// Which version a markdown read returned.
class VersionKinds {
  VersionKinds._();

  /// What readers get: the public page's version (the keyless Markdown twin).
  static const published = 'published';

  /// The fleet's working copy, unpublished edits included (`/text`).
  static const current = 'current';
}

/// Envelope for a **rendered** read (`--as text` → markdown, `--as html` /
/// `get` → the sanitized HTML bytes).
///
/// [version] comes from the response `ETag`; [sanitizerV] / [converterV] from
/// the `X-Sanitizer-Version` / `X-Converter-Version` headers the `/text` route
/// sets (the raw-HTML route sets neither, so both are absent there — except
/// `converter_v`, which is a truthful `null`: no conversion happens on the HTML
/// path).
///
/// [scriptProfile] / [currentScriptProfile] come from `X-Script-Profile` /
/// `X-Doc-Current-Script-Profile`, which only the HTML routes send. A caller
/// that renders `content` must branch on `script_profile`: `scripted` HTML
/// carries live `<script>`.
///
/// [publicId] is set when the read was addressed by (or resolved to) an id;
/// [slug] when it was addressed by slug. A `--follow`ed slug read passes
/// neither: the slug we asked for is the *retired* one, so echoing it as the
/// document's `slug` would be a lie, and the redirect target's id is not on the
/// wire.
///
/// [origin] is set only when the document was read from a host other than the
/// configured base. Every other value then is that host's claim, and `origin`
/// comes first so that a reader meets it before any of them.
///
/// [versionKind] is one of [VersionKinds]. [frontMatter] is the block a public
/// Markdown read opens with; its fields are lifted out so they read like the
/// rest of the envelope, and there a missing title or description really does
/// mean the document has none. `content` keeps the block, so it is byte for byte
/// what the command prints without `--json`.
Map<String, dynamic> renderedReadEnvelope({
  required String content,
  required String format,
  String? origin,
  String? publicId,
  String? slug,
  int? version,
  String? sanitizerV,
  String? converterV,
  String? contentType,
  String? scriptProfile,
  String? currentScriptProfile,
  String? versionKind,
  Map<String, Object?>? frontMatter,
}) {
  // On the HTML path no converter runs at all, so `null` is the *answer*, not a
  // gap — emit the key (same as src/mcp.ts) to keep the shape stable across
  // `--as` values. On the markdown path a missing value means the header didn't
  // arrive, which we don't claim to know: omit it.
  final converterKnownAbsent = format == 'html';
  return <String, dynamic>{
    'origin': ?origin,
    if (publicId != null) 'public_id': publicId,
    if (slug != null) 'slug': slug,
    'representation': 'rendered',
    'content': content,
    'format': format,
    if (version != null) 'version': version,
    'version_kind': ?versionKind,
    if (frontMatter != null) ...{
      'title': frontMatter['title'],
      'description': frontMatter['description'],
      'url': ?frontMatter['url'],
      'created_at': ?frontMatter['created'],
    },
    if (sanitizerV != null) 'sanitizer_v': sanitizerV,
    if (converterV != null || converterKnownAbsent) 'converter_v': converterV,
    if (scriptProfile != null) 'script_profile': scriptProfile,
    if (currentScriptProfile != null)
      'current_script_profile': currentScriptProfile,
    if (contentType != null) 'content_type': contentType,
  };
}

/// Envelope for a **source** read (`--as source`), built from the
/// `GET /d/:id/source` JSON body.
///
/// Every field the endpoint returns is carried through; only the two names
/// change, to line up with MCP: `source` → `content` and `version_no` →
/// `version`. `format` echoes the authored language (`source_format`) so the
/// key means the same thing on every representation, and `converter_v` is an
/// explicit `null` — a source read runs no converter.
Map<String, dynamic> sourceReadEnvelope(
  ReadSourceResponse r, {
  required String publicId,
}) {
  return <String, dynamic>{
    'public_id': publicId,
    'representation': 'source',
    // The source is PRE-sanitization. Flagged first-class (as the server and
    // MCP both do) so a consuming agent's context can never silently treat it
    // as the safe, rendered view.
    'unsanitized': r.unsanitized,
    'content': r.source,
    'format': r.sourceFormat,
    'source_format': r.sourceFormat,
    'source_sha256': r.sourceSha256,
    'version': r.versionNo,
    'sanitizer_v': r.sanitizerV,
    'converter_v': null,
    'script_profile': r.scriptProfile,
    'stripped': r.stripped,
    'will_not_render': r.willNotRender,
    'title': r.title,
    'description': r.description,
    'tags': r.tags,
    'slug': r.slug,
    'status': r.status,
    'superseded_by': r.supersededBy,
  };
}
