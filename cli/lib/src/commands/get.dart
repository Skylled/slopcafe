// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import '../command_base.dart';
import '../errors.dart';

/// `slopcafe get <slug>` — resolve a slug and emit the rendered HTML bytes.
/// A convenience alias for `read --slug <slug> --as html`, and it honors
/// `--json` (the read envelope) and `-o` the same way, so the two commands are
/// interchangeable for a headless caller rather than differing by which flags
/// they happen to respect.
class GetCommand extends SlopcafeCommand {
  GetCommand() {
    argParser
      ..addOption('output',
          abbr: 'o', help: 'Write the body to a file instead of stdout.')
      ..addFlag('follow',
          negatable: false,
          help: 'If the slug was retired and now redirects, follow it.')
      ..addFlag('accept-scripted',
          negatable: false,
          help: 'Accept a scripted document\'s HTML, live <script> included. '
              'Without it a server may withhold those bytes.');
  }

  @override
  String get name => 'get';

  @override
  String get description =>
      'Fetch a document by slug (GET /s/:slug) — the rendered HTML bytes.';

  @override
  String get invocation => 'slopcafe get <slug> [-o file]';

  @override
  Future<int> run() async {
    final rest = argResults!.rest;
    if (rest.length != 1) {
      throw CliException.usage('expected exactly one <slug>');
    }
    final slug = rest.single;
    final followed = argResults!['follow'] as bool;
    final outPath = argResults!['output'] as String?;
    final client = buildClient();
    try {
      warnIfKeyWithheld(client);
      final r = await client.readRaw(
        slug: slug,
        followRedirects: followed,
        acceptScripted: argResults!['accept-scripted'] as bool,
      );
      emitRendered(r, format: 'html', slug: slug, followed: followed,
          keyless: client.key == null, outPath: outPath);
      return ExitCodes.ok;
    } finally {
      client.close();
    }
  }
}
