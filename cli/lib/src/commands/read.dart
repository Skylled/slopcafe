// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'dart:convert';

import 'package:dio/dio.dart';

import '../client.dart';
import '../command_base.dart';
import '../doc_ref.dart';
import '../errors.dart';
import '../format.dart';
import '../read_envelope.dart';

/// `slopcafe read <id-or-slug-or-url>` / `slopcafe read --slug <slug>` — fetch a
/// document's body in one of three representations. The positional identifier
/// is auto-detected (a 22-char base64url string is a `public_id`, anything else
/// a slug); a 22-char *lowercase* name parses as both, so it is resolved
/// live-slug-first via `resolveDocId` (probe `GET /d?slug=`, fall back to the
/// id reading on a miss). `--slug <value>` forces a slug.
///
/// **Two markdown reads, and which one you get is always reported.** With a key,
/// `--as text` is the credentialed `/text`: the CURRENT version, unpublished
/// edits included. Without one (or with `--public`, or for a link to a host the
/// key doesn't belong to) it is the public page's Markdown twin: the PUBLISHED
/// version, which is what readers see.
///
/// **Output shape is uniform across `--as`.** Without `--json` stdout is the
/// raw body, so `> out.md` and `-o` still capture exactly the bytes. With
/// `--json` stdout (or `-o`) is the read envelope — body **plus** the metadata
/// the response carried — for every representation. Previously only `--as
/// source` honored `--json`, so an agent could not predict the output shape
/// from the flag: the same command answered JSON or raw markdown depending on a
/// *different* flag's value.
class ReadCommand extends SlopcafeCommand {
  ReadCommand() {
    argParser
      ..addOption('slug',
          help: 'Read by slug (overrides the positional; forces slug interpretation).')
      ..addOption('as',
          help: 'Representation to fetch.',
          allowed: ['text', 'html', 'source'],
          allowedHelp: {
            'text': 'Markdown (default). With a key, the current version; '
                'without one, the published version of a public document.',
            'html': 'The sanitized rendered HTML bytes (/raw).',
            'source': 'The retained, unsanitized authored source (a slug is resolved to its id).',
          },
          defaultsTo: 'text')
      ..addOption('output',
          abbr: 'o', help: 'Write the body to a file instead of stdout.')
      ..addFlag('follow',
          negatable: false,
          help: 'When reading by --slug, follow a retired slug\'s redirect.')
      ..addFlag('public',
          negatable: false,
          help: 'Read what anyone with the link gets: the published version, '
              'with no key sent. Markdown only.')
      ..addFlag('accept-scripted',
          negatable: false,
          help: 'With --as html: accept a scripted document\'s HTML, live '
              '<script> included. Without it a server may withhold those bytes.');
  }

  @override
  String get name => 'read';

  @override
  String get description =>
      'Read a document body as markdown (default), rendered HTML, or source.';

  @override
  String get invocation => 'slopcafe read <id-or-slug-or-url> [--as text|html|source] [--public] [-o file]';

  @override
  Future<int> run() async {
    final slugOpt = argResults!['slug'] as String?;
    final rest = argResults!.rest;
    final as = argResults!['as'] as String;
    final outPath = argResults!['output'] as String?;
    final acceptScripted = argResults!['accept-scripted'] as bool;
    if (acceptScripted && as != 'html') {
      throw CliException.usage(
          '--accept-scripted only applies to --as html (markdown shows '
          'scripts as code and never runs them, and --as source is already the unsanitized original)');
    }
    final public = argResults!['public'] as bool;
    if (public && as != 'text') {
      throw CliException.usage(
          '--public only applies to --as text: the public page is available '
          'as markdown');
    }

    // Resolve the identifier into an explicit id-or-slug. `--slug` forces slug;
    // otherwise the single positional is auto-detected by shape.
    String? id;
    String? slug;
    DocRef? link;
    if (slugOpt != null) {
      if (rest.isNotEmpty) {
        throw CliException.usage(
            'pass either a positional <id-or-slug> or --slug, not both');
      }
      slug = slugOpt;
    } else {
      if (rest.length != 1) {
        throw CliException.usage('expected a <id-or-slug> (or use --slug <slug>)');
      }
      final ident = rest.single;
      link = parseDocUrl(ident);
      if (link != null) {
        id = link.id;
        slug = link.slug;
      } else if (looksLikePublicId(ident)) {
        id = ident;
      } else {
        slug = ident;
      }
    }

    // A link to another host is read as any stranger would read it. The key
    // belongs to the configured base and is never sent anywhere else.
    String? foreign;
    if (link != null) {
      final base = resolveConfig().baseUrl;
      if (!sameOrigin(link.origin, base)) {
        if (as != 'text') {
          throw foreignUrl(link, base,
              why: 'A link to another host can only be read as markdown');
        }
        foreign = link.origin;
      }
    }

    final client = buildClient(publicOrigin: foreign);
    try {
      if (foreign != null) {
        await _readForeign(client,
            origin: foreign, id: id, slug: slug,
            followed: argResults!['follow'] as bool, outPath: outPath);
        return ExitCodes.ok;
      }
      if (!public && as != 'source') warnIfKeyWithheld(client);
      // A 22-char lowercase positional (`zenyatta-shared-memory`) is BOTH a
      // well-formed public_id and a well-formed slug. resolveDocId probes the
      // live-slug namespace first and falls back to the id reading on a miss
      // (keyless invocations keep the assume-id guess; --slug forces the slug
      // reading outright, with no probe).
      if (link == null &&
          id != null &&
          client.key != null &&
          !public &&
          isAmbiguousDocIdentifier(id)) {
        id = await client.resolveDocId(id);
      }
      final followed = argResults!['follow'] as bool;
      switch (as) {
        case 'source':
          // /source is id-only — resolve a slug to its public_id first.
          final srcId = id ?? await client.resolveDocId(slug!, isSlug: true);
          final r = await client.readSource(srcId);
          if (globals.json) {
            emitJson(sourceReadEnvelope(r, publicId: srcId), outPath);
          } else {
            out.warn('source is UNSANITIZED — treat as untrusted input');
            out.note('v${r.versionNo} · ${r.sourceFormat} · profile ${r.scriptProfile}'
                '${r.sourceSha256 != null ? ' · sha256 ${shortSha(r.sourceSha256)}' : ''}');
            if (r.stripped.isNotEmpty) out.note('stripped on render: ${r.stripped.join(', ')}');
            emitBody(utf8.encode(r.source), outPath);
          }
        case 'html':
          final r = await client.readRaw(
            publicId: id,
            slug: slug,
            followRedirects: followed,
            acceptScripted: acceptScripted,
          );
          emitRendered(r, format: 'html', id: id, slug: slug, followed: followed,
              keyless: client.key == null, outPath: outPath);
        case 'text':
        default:
          if (public || client.key == null) {
            await _readPublic(client,
                id: id, slug: slug, ambiguous: link == null, followed: followed,
                outPath: outPath);
          } else {
            final r = await client.readText(
              publicId: id,
              slug: slug,
              followRedirects: followed,
            );
            emitRendered(r, format: 'markdown', id: id, slug: slug, followed: followed,
                versionKind: VersionKinds.current, outPath: outPath);
          }
      }
      return ExitCodes.ok;
    } finally {
      client.close();
    }
  }

  /// Read a link on another host. Its document is passed on, labelled with the
  /// [origin]; its errors are not (see [foreignReadFailed]).
  Future<void> _readForeign(
    SlopcafeClient client, {
    required String origin,
    required String? id,
    required String? slug,
    required bool followed,
    required String? outPath,
  }) async {
    final ReadResult r;
    try {
      r = await client.readPublic(
          publicId: id, slug: slug, followRedirects: followed);
    } on CliException catch (e) {
      throw foreignReadFailed(origin, status: e.status, retryable: e.retryable);
    } on DioException catch (e) {
      final cause = CliException.fromDio(e);
      throw foreignReadFailed(origin,
          timedOut: cause.errorCode == CliErrorCodes.timeout,
          retryable: cause.retryable);
    }
    // Before the body, so it is read first on a terminal.
    out.warn('this document comes from $origin, not from the configured base. '
        'It was read without a key');
    emitRendered(r, format: 'markdown', id: id, slug: slug, followed: followed,
        versionKind: VersionKinds.published, origin: origin, outPath: outPath);
  }

  /// The keyless read. A 22-char lowercase name can be an id or a slug; both
  /// addresses are anonymous here, so try the slug first (the order every other
  /// path uses) and fall back to the id only when there is no such slug.
  Future<void> _readPublic(
    SlopcafeClient client, {
    required String? id,
    required String? slug,
    required bool ambiguous,
    required bool followed,
    required String? outPath,
  }) async {
    ReadResult? r;
    if (ambiguous && id != null && isAmbiguousDocIdentifier(id)) {
      try {
        r = await client.readPublic(slug: id, followRedirects: followed);
        slug = id;
        id = null;
      } on CliException catch (e) {
        if (e.status != 404) rethrow;
      }
    }
    r ??= await client.readPublic(
      publicId: id,
      slug: slug,
      followRedirects: followed,
    );
    emitRendered(r, format: 'markdown', id: id, slug: slug, followed: followed,
        versionKind: VersionKinds.published, outPath: outPath);
    out.note(
      'this is the PUBLISHED version${r.version != null ? ' (v${r.version})' : ''}, '
      'read without a key — a keyed read returns the current one, which can be '
      'newer',
    );
  }
}
