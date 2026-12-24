// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Canned response bodies for the command-layer tests, in the **wire** shape
/// (`snake_case`, every required field present) rather than as model objects —
/// so the generated `fromJson` glue is exercised on the way in, exactly as it is
/// against the real server. If a contract re-pin drops a required field, these
/// stop decoding and the suite says so.
library;

/// A `WriteResponse` (POST /d, PUT /d/:id).
///
/// `unchanged` is REQUIRED by the contract (2.1.0) and defaults to `false` —
/// the shape of a write that actually stored something. Pass `true` to build
/// the collapsed no-op response the server returns when a re-write matches what
/// the document already holds; `version` is then the version already there,
/// not an incremented one.
Map<String, dynamic> writeOk({
  String publicId = 'ABCDEFGHIJKLMNOPQRSTUV',
  int version = 2,
  String? title = 'Q3 report',
  String? slug,
  bool unchanged = false,
  String scriptProfile = 'static',
  String visibility = 'private',
  int? publishedVersion,
}) =>
    {
      'public_id': publicId,
      'url': 'https://test.example/d/$publicId',
      'version': version,
      'unchanged': unchanged,
      'size_bytes': 42,
      'sanitizer_v': 'ammonia-v1.5',
      'script_profile': scriptProfile,
      'visibility': visibility,
      'published_version': publishedVersion,
      'modified': false,
      'stripped': <String>[],
      'will_not_render': <String>[],
      'tags': <String>[],
      'source_sha256': null,
      'title': title,
      'description': null,
      'slug': slug,
    };

/// One `DocumentListing` row.
///
/// `updated_at` is REQUIRED by the contract (migration 0017) — the change-feed
/// axis — so it is not optional here either. `publishedVer` defaults to null
/// ("nothing has ever been published"), which is the honest shape for the
/// default `visibility: 'private'` row; pass both to build a PUBLIC document
/// whose readers are behind its newest bytes (migration 0018).
Map<String, dynamic> listingRow({
  String publicId = 'ABCDEFGHIJKLMNOPQRSTUV',
  String? slug = 'q3-report',
  String? title = 'Q3 report',
  int currentVer = 3,
  String visibility = 'private',
  int? publishedVer,
  String updatedAt = '2026-01-01T00:00:00.000Z',
  String? currentVersionAt = '2026-01-01T00:00:00.000Z',
  String? publishedSourceSha256,
  String? currentScriptProfile = 'static',
  String? publishedScriptProfile,
  int notesForAgent = 0,
  int notesForOperator = 0,
}) =>
    {
      'public_id': publicId,
      'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': updatedAt,
      'created_by_kind': 'agent',
      'tags': <String>[],
      'status': 'active',
      'visibility': visibility,
      'current_ver': currentVer,
      'current_version_at': currentVersionAt,
      'published_ver': publishedVer,
      'published_source_sha256': publishedSourceSha256,
      'current_script_profile': currentScriptProfile,
      'published_script_profile': publishedScriptProfile,
      'open_notes_for_agent': notesForAgent,
      'open_notes_for_operator': notesForOperator,
      'last_note_at': null,
      'title': title,
      'slug': slug,
    };

/// A `ListDocumentsResponse` — `[]` is the "slug matches no live document" answer.
Map<String, dynamic> listOk([List<Map<String, dynamic>>? documents]) => {
      'documents': documents ?? [listingRow()],
      'next_cursor': null,
    };

/// A `ReadSourceResponse` (GET /d/:id/source).
Map<String, dynamic> sourceOk({
  String source = '# Q3\n\nWidget revenue.\n',
  String format = 'markdown',
  int version = 3,
  String? slug = 'q3-report',
  String scriptProfile = 'static',
}) =>
    {
      'source': source,
      'source_format': format,
      'version_no': version,
      'script_profile': scriptProfile,
      'sanitizer_v': 'ammonia-v1.5',
      'stripped': <String>[],
      'will_not_render': <String>[],
      'tags': <String>['finance'],
      'status': 'active',
      'unsanitized': true,
      'source_sha256': 'a' * 64,
      'title': 'Q3 report',
      'description': null,
      'slug': slug,
      'superseded_by': null,
    };

/// One `PackDocument` (a pack member body).
Map<String, dynamic> packMember({
  String publicId = 'MEMBERAAAAAAAAAAAAAAAA',
  String? slug = 'member-one',
  String content = '# Member\n\nbody\n',
}) =>
    {
      'public_id': publicId,
      'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z',
      'created_by_kind': 'agent',
      'tags': <String>[],
      'status': 'active',
      'visibility': 'private',
      'current_version_at': '2026-01-01T00:00:00.000Z',
      'published_ver': null,
      'published_source_sha256': null,
      'current_script_profile': 'static',
      'published_script_profile': null,
      'open_notes_for_agent': 0,
      'open_notes_for_operator': 0,
      'last_note_at': null,
      'content': content,
      'format': 'markdown',
      'converter_v': 'awh-md-v1',
      'version': 1,
      'title': 'Member one',
      'slug': slug,
    };

/// A `PackResponse` — the one envelope BOTH pack roots return (`GET /d/pack`
/// and `GET /d/search?include_bodies=true`).
Map<String, dynamic> packOk({
  String source = 'manifest',
  String? query,
  bool withRoot = true,
  List<Map<String, dynamic>>? documents,
  List<Map<String, dynamic>> omitted = const [],
  int usedBytes = 120,
  int budgetBytes = 65536,
  int maxDocuments = 8,
}) =>
    {
      'pack': {
        'source': source,
        'query': query,
        'root': withRoot
            ? {
                'public_id': 'ROOTAAAAAAAAAAAAAAAAAA',
                'slug': 'pack-boot',
                'title': 'Boot pack',
                'content': '# Boot\n',
                'format': 'markdown',
              }
            : null,
        'budget_bytes': budgetBytes,
        'max_documents': maxDocuments,
        'used_bytes': usedBytes,
      },
      'documents': documents ?? [packMember()],
      'omitted': omitted,
    };

/// A `HealthzResponse` (GET /healthz) — `service` is what `whoami` checks
/// before it will send the key anywhere.
Map<String, dynamic> healthzOk({
  String service = 'slopcafe',
  String originMode = 'single',
  String? originReason,
  bool documentScripts = false,
}) => {
      'ok': true,
      'service': service,
      'sanitizer_version': 'ammonia-v1.5',
      'storage_cap_bytes': 1073741824,
      'openapi': 'https://test.example/openapi.json',
      'docs': 'https://test.example/docs/http-api-quickstart',
      'mcp': 'https://test.example/mcp',
      'llms': 'https://test.example/llms.txt',
      'cors': {
        'enabled': false,
        'allowed_origin_count': 0,
        'request_origin': null,
        'request_origin_allowed': false,
      },
      'content_origin': {
        'mode': originMode,
        'reason': originReason,
        'app_origin': null,
        'content_origin': null,
        'document_scripts': documentScripts,
      },
      'd1': {'documents': 7, 'agents': 1},
      'r2': {'bucket_reachable': true, 'sample_object_count': 7},
    };

/// A contract error envelope: `error` + `message` plus whatever
/// discriminant-specific context the code carries (`slug` on `slug_taken`, …).
Map<String, dynamic> errorBody(
  String code,
  String message, [
  Map<String, dynamic> extra = const {},
]) =>
    {'error': code, 'message': message, ...extra};

/// A `SetDocumentTagsResponse` — the echo of what was actually STORED, which
/// may differ from what was sent (tags are sanitized, never rejected).
Map<String, dynamic> setTagsOk({
  String publicId = 'ABCDEFGHIJKLMNOPQRSTUV',
  List<String> tags = const ['a', 'b'],
}) =>
    {'public_id': publicId, 'tags': tags};

/// A `SetDocumentStatusResponse`.
Map<String, dynamic> setStatusOk({
  String publicId = 'ABCDEFGHIJKLMNOPQRSTUV',
  String status = 'deprecated',
  String? supersededBy,
}) =>
    {
      'public_id': publicId,
      'status': status,
      'superseded_by': supersededBy,
    };

/// One `DocumentNote`.
Map<String, dynamic> noteRow({
  String id = '5a0c4c1e-6f0e-4b62-9f0f-3f1a1c1f2b10',
  String via = 'operator',
  String? authorName,
  int version = 4,
  String body = 'Go with option B.',
  Object? data,
  String? resolves,
  String? resolvedAt,
  String? resolvedBy,
}) =>
    {
      'id': id,
      'created_at': '2026-12-24T09:12:03.221Z',
      'via': via,
      'author_kind': via == 'agent' ? 'agent' : 'operator',
      'author_id': via == 'agent' ? 'agent-1' : null,
      'author_name': authorName,
      'author_client_id': null,
      'version': version,
      'body': body,
      'data': data,
      'resolves': resolves,
      'resolved_at': resolvedAt,
      'resolved_by': resolvedBy,
    };

/// A `ListNotesResponse` (GET /d/:id/notes).
Map<String, dynamic> notesOk(
  List<Map<String, dynamic>> notes, {
  String state = 'open',
  String? nextCursor,
}) =>
    {
      'public_id': 'ABCDEFGHIJKLMNOPQRSTUV',
      'state': state,
      'open_notes_for_agent': 1,
      'open_notes_for_operator': 0,
      'notes_untrusted': true,
      'notes': notes,
      'next_cursor': nextCursor,
    };

/// An `AddNoteResponse` (POST /d/:id/notes).
Map<String, dynamic> addNoteOk(Map<String, dynamic> note) => {
      'public_id': 'ABCDEFGHIJKLMNOPQRSTUV',
      'open_notes_for_agent': 0,
      'open_notes_for_operator': 1,
      'note': note,
    };

/// A `DocumentDiffResponse` (GET /d/:id/diff). `unsanitized` is present on a
/// source comparison only, as on the wire.
Map<String, dynamic> diffOk({
  String representation = 'rendered',
  String format = 'markdown',
  int from = 3,
  int to = 5,
  String fromProfile = 'static',
  String toProfile = 'static',
  String toTitle = 'Report',
  String unified = '--- v3\n+++ v5\n@@ -1,3 +1,3 @@\n # Report\n \n-old\n+new\n',
  int? added = 1,
  int? removed = 1,
  bool identical = false,
  bool markupOnly = false,
  bool? unshownMarkup,
  List<String> truncatedBy = const [],
}) {
  Map<String, dynamic> side(int v, String profile, String title) => {
        'version': v,
        'title': title,
        'description': null,
        'source_format': 'markdown',
        'script_profile': profile,
        'sanitizer_v': 'ammonia-v1.8',
      };
  return {
    'public_id': 'ABCDEFGHIJKLMNOPQRSTUV',
    'representation': representation,
    'format': format,
    'from': side(from, fromProfile, 'Report'),
    'to': side(to, toProfile, toTitle),
    'current_version': 5,
    'published_version': 3,
    'converter_v': 'awh-md-v4',
    'tags': <String>[],
    'slug': null,
    'status': 'active',
    'superseded_by': null,
    'identical': identical,
    'markup_only': markupOnly,
    'unshown_markup': unshownMarkup ?? markupOnly,
    'unified': unified,
    'added': added,
    'removed': removed,
    'truncated': truncatedBy.isNotEmpty,
    'truncated_by': truncatedBy,
    if (representation == 'source') 'unsanitized': true,
  };
}
