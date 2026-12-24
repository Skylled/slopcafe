// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Reading the **Markdown twin** (`GET /d/<id>.md`, `GET /s/<slug>.md`): the
/// public page as Markdown, served without a key. Pure helpers; the request is
/// `SlopcafeClient.readPublic`.
///
/// It is not `/text` under another name. The twin is what READERS get (the
/// published version); `/text` is what the fleet is working on (the current
/// version, unpublished edits included) and always needs a key.
library;

import 'dart:convert';

/// The front-matter block the server puts at the top of every twin, as a map of
/// `title`, `description`, `url`, `version`, `created`. Null when the body does
/// not open with one.
///
/// Not a YAML parser: the server writes one `key: <JSON scalar>` per line, and
/// anything that isn't that is skipped rather than guessed at. The first block
/// is always the server's, so a document can't supply its own.
///
/// This is also where a twin's version number comes from. Its `ETag` is an
/// opaque cache validator, not `"v<n>"`, and must not be read for one.
Map<String, Object?>? twinFrontMatter(String body) {
  final lines = const LineSplitter().convert(body);
  if (lines.isEmpty || lines.first != '---') return null;
  final end = lines.indexOf('---', 1);
  if (end < 0) return null;
  final out = <String, Object?>{};
  for (final line in lines.sublist(1, end)) {
    final colon = line.indexOf(': ');
    if (colon < 0) continue;
    try {
      out[line.substring(0, colon)] = jsonDecode(line.substring(colon + 2));
    } on FormatException {
      continue;
    }
  }
  return out;
}

/// The version a twin's front matter names, or null when it names none.
int? twinVersion(String body) {
  final v = twinFrontMatter(body)?['version'];
  return v is int ? v : null;
}
