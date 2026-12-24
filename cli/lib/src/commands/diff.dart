// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'dart:convert';

import '../../api/api.dart';
import '../command_base.dart';
import '../errors.dart';
import '../script_profile.dart';
import '../terminal.dart';

/// `slopcafe diff <id-or-slug>` — what changed between two versions
/// (`GET /d/:id/diff`).
///
/// stdout is the unified diff and nothing else; the summary and every caveat go
/// to stderr. Two versions that don't differ print an empty stdout and still
/// exit 0: unlike `diff(1)`, a non-zero exit here always means the command
/// failed.
///
/// The printed diff marks control and invisible characters (`<U+200B>`): this
/// is the view someone approves a change from, so nothing in it may be hidden.
/// `-o` and `--json` carry the server's exact text.
class DiffCommand extends SlopcafeCommand {
  DiffCommand() {
    argParser
      ..addOption('from',
          valueHelp: 'version',
          help: 'Compare from this version. Default: the published version when '
              'it is older than --to, else the version before --to. 0 compares '
              'with an empty document, which shows all of --to.')
      ..addOption('to',
          valueHelp: 'version',
          help: 'Compare to this version. Default: the current version.')
      ..addOption('as',
          help: 'What to compare.',
          allowed: ['text', 'html', 'source'],
          allowedHelp: {
            'text': 'The documents as markdown (default). Leaves out styling.',
            'html': 'The sanitized HTML.',
            'source': 'The retained, unsanitized authored source.',
          },
          defaultsTo: 'text')
      ..addOption('output',
          abbr: 'o', help: 'Write the diff to a file instead of stdout.');
  }

  @override
  String get name => 'diff';

  @override
  String get description =>
      'Show what changed between two versions of a document, as a unified diff.';

  @override
  String get invocation =>
      'slopcafe diff <id-or-slug> [--from N] [--to M] [--as text|html|source] [-o file]';

  @override
  Future<int> run() async {
    final rest = argResults!.rest;
    if (rest.length != 1) {
      throw CliException.usage('expected exactly one <id-or-slug>');
    }
    final from = versionOption('from', allowZero: true);
    final to = versionOption('to');
    final as = argResults!['as'] as String;
    final outPath = argResults!['output'] as String?;

    final client = buildClient();
    try {
      final r = await client.diff(
        await client.resolveDocId(rest.single),
        from: from,
        to: to,
        representation: as == 'source' ? 'source' : 'rendered',
        format: as == 'html' ? 'html' : null,
      );
      if (globals.json) {
        // `unsanitized` is absent, not null, on a rendered comparison.
        emitJson(
          r.toJson()..removeWhere((k, v) => k == 'unsanitized' && v == null),
          outPath,
        );
        return ExitCodes.ok;
      }
      if (r.unsanitized ?? false) {
        out.warn('source is UNSANITIZED — treat as untrusted input');
      }
      out.note(_summary(r));
      if (outPath != null) {
        emitBody(utf8.encode(r.unified), outPath);
      } else {
        out.content(_render(r.unified));
      }
      for (final w in diffCaveats(r)) {
        out.warn(w);
      }
      return ExitCodes.ok;
    } finally {
      client.close();
    }
  }

  String _summary(DocumentDiffResponse r) {
    final counts = r.added == null
        ? 'not computed'
        : r.identicalValue
        ? 'no differences'
        : '+${r.added} −${r.removed}';
    final published = r.publishedVersion != null
        ? 'published v${r.publishedVersion}'
        : 'nothing published';
    return 'v${r.from.version} → v${r.to.version} (${r.representation == 'source' ? 'source' : r.format})'
        ' · $counts · current v${r.currentVersion}, $published';
  }

  /// The first character of a unified-diff line decides what it is, so this
  /// can't be fooled by content: every content line carries its own sign.
  String _render(String unified) {
    if (unified.isEmpty) return '';
    final lines = terminalSafe(unified, showInvisible: true).split('\n');
    return [
      for (final (i, l) in lines.indexed)
        if (i < 2 && (l.startsWith('---') || l.startsWith('+++')))
          out.paint(l, '1')
        else
          switch (l.isEmpty ? '' : l[0]) {
            '+' => out.paint(l, '32'),
            '-' => out.paint(l, '31'),
            '@' => out.paint(l, '36'),
            _ => l,
          },
    ].join('\n');
  }
}

/// What the diff text alone doesn't tell you. Each of these is a way to read
/// "nothing much changed" out of a comparison that does not say so.
List<String> diffCaveats(DocumentDiffResponse r) {
  final from = r.from;
  final to = r.to;
  final scriptedMarkdown = to.scriptProfile == ScriptProfiles.scripted &&
      r.format == 'markdown' &&
      r.representation != 'source' &&
      !r.markupOnly;
  final caveats = <String>[
    if (r.truncated)
      'this diff is INCOMPLETE (${r.truncatedBy.join(', ')})'
          '${r.added == null ? ' — the versions were too large to compare' : ''}',
    if (r.markupOnly)
      'the text is identical but the HTML is not — see it with --as html',
    if (from.title != to.title)
      'title changed: "${from.title ?? ''}" → "${to.title ?? ''}"',
    if (from.description != to.description) 'description changed',
    if (from.scriptProfile != to.scriptProfile)
      'script profile changed: ${from.scriptProfile} → ${to.scriptProfile}',
    if (scriptedMarkdown)
      'v${to.version} is scripted, and the markdown view leaves out large '
          'scripts and all styling — check --as html before approving it',
    if (r.unshownMarkup && !r.markupOnly && !scriptedMarkdown)
      'the HTML also changed in styling, attributes or structure that this '
          'view may not show — check --as html before approving it',
  ];
  return caveats;
}
