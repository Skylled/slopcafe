// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'package:args/args.dart';

import '../../api/api.dart';
import '../client.dart';
import '../output.dart';
import '../script_profile.dart';

/// Register the optional document-metadata flags shared by `publish`, `update`
/// and `edit`. Mirrors the backend's `X-Doc-*` headers.
void addMetadataFlags(ArgParser p) {
  p
    ..addOption('title', help: 'Document title (X-Doc-Title). '
        'Pass "" to clear / re-derive from the content H1.')
    ..addOption('description',
        help: 'Short description (X-Doc-Description). Pass "" to clear.')
    ..addOption('tags',
        help: 'Comma-separated tags (X-Doc-Tags). Pass "" to clear.')
    ..addOption('slug',
        help: 'Unique handle (X-Doc-Slug). Pass "" to drop the slug.')
    ..addOption('script-profile',
        allowed: ScriptProfiles.values,
        allowedHelp: {
          ScriptProfiles.static_: 'Strip all scripts.',
          ScriptProfiles.scripted: 'Keep inline <script> (the server may refuse).',
        },
        help: 'Script profile to store this version under (X-Doc-Script-Profile). '
            'Omitted: static on publish; on update/edit it INHERITS the current '
            'version\'s — pass static when the content derives from untrusted input.');
}

/// Parse the metadata flags into a [DocMetadata]. A flag that was **not passed**
/// stays `null` (omitted → publish: unset, update: inherit); a flag passed as
/// `""` becomes an explicit empty value (clear); `--tags` splits on commas.
DocMetadata parseMetadata(ArgResults r) {
  List<String>? tags;
  if (r.wasParsed('tags')) {
    final raw = (r['tags'] as String?) ?? '';
    tags = raw
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }
  return DocMetadata(
    title: r['title'] as String?,
    description: r['description'] as String?,
    tags: tags,
    slug: r['slug'] as String?,
    scriptProfile: r['script-profile'] as String?,
  );
}

/// Report the script profile a write ended up with, on stderr — see
/// [writeProfileReport]. [previous] is the replaced version's profile, when
/// known.
void reportWriteProfile(
  Output out,
  ArgResults args,
  WriteResponse r, {
  String? previous,
}) {
  final report = writeProfileReport(
    requested: args['script-profile'] as String?,
    previous: previous,
    stored: r.scriptProfile,
    version: r.version,
    unchanged: r.unchanged,
  );
  if (report.warning != null) out.warn(report.warning!);
  if (report.note != null) out.note(report.note!);
}

/// Say so when a write landed behind the publication gate.
///
/// `✓ updated → v7` followed by the document's URL reads as "that URL now shows
/// v7". On a public document it doesn't until an operator promotes v7, and the
/// response states both halves (`visibility`, `published_version`).
///
/// It names no promote verb on purpose: promotion is operator-only at every
/// door, so the CLI points at where an operator does it instead of implying a
/// flag it will never have.
void reportPublication(Output out, WriteResponse r) {
  if (r.visibility != 'public' || r.publishedVersion == r.version) return;
  final served = r.publishedVersion != null
      ? 'readers still see v${r.publishedVersion}'
      : 'nothing is published yet';
  out.warn(
    'stored as v${r.version}, but $served at ${r.url} — publishing a stored '
    'version is operator-only (an operator promotes it on the document\'s '
    '/manage page)',
  );
}
