// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Reading a document by its link, with and without a key.
///
/// Two things must never go wrong here: the key leaving for a host it doesn't
/// belong to, and a published copy being reported as the current one.
library;

import 'package:slopcafe_cli/src/doc_ref.dart';
import 'package:slopcafe_cli/src/errors.dart';
import 'package:slopcafe_cli/src/markdown_twin.dart';
import 'package:test/test.dart';

import 'support/cli_harness.dart';
import 'support/fixtures.dart';

const _id = 'ABCDEFGHIJKLMNOPQRSTUV';
const _twin = '---\n'
    'title: "Q3: the \\"real\\" report"\n'
    'url: "https://test.example/s/q3-report"\n'
    'version: 2\n'
    'created: "2026-08-01T09:30:00.000Z"\n'
    '---\n\n# Q3\n';

/// The twin's ETag is opaque to the CLI. This one is baited with other version
/// numbers (an id can contain `-v7-`): the answer has to come from the body.
dynamic _twinReply() => bodyReply(
      _twin,
      converterV: 'awh-md-v4',
      sanitizerV: 'ammonia-v1.8',
      headers: {
        'etag': ['"md1-abc-v7-defghijklmnopq-v2-awh-md-v4"'],
        'x-script-profile': ['static'],
      },
    );

dynamic _notFound() =>
    jsonReply(errorBody('not_found', 'no such document'), status: 404);

void main() {
  late CliSandbox keyed;
  late CliSandbox keyless;
  setUp(() {
    keyed = CliSandbox();
    keyless = CliSandbox(extraEnv: {'SLOPCAFE_KEY': ''});
  });
  tearDown(() {
    keyed.dispose();
    keyless.dispose();
  });

  group('parseDocUrl', () {
    test('accepts the forms people paste', () {
      for (final suffix in ['', '/', '.md', '/raw', '/text', '?t=x#y']) {
        final r = parseDocUrl('https://Host.example/d/$_id$suffix')!;
        expect((r.origin, r.id, r.slug), ('https://host.example', _id, null));
      }
      final s = parseDocUrl('http://localhost:8787/s/q3-report.md')!;
      expect((s.origin, s.id, s.slug), ('http://localhost:8787', null, 'q3-report'));
      // The path decides, even for a name that is both shapes.
      expect(parseDocUrl('https://h.example/s/zenyatta-shared-memory')!.slug,
          'zenyatta-shared-memory');
    });

    test('is not a URL → null; a URL naming no document → usage error', () {
      expect(parseDocUrl(_id), isNull);
      expect(parseDocUrl('q3-report'), isNull);
      for (final bad in [
        'https://h.example/',
        'https://h.example/d/not-an-id',
        'https://h.example/s/Bad%20Slug',
        'https://h.example/s/%ZZ',
        'https://h.example/d/$_id/v/3',
        'https://h.example/d/$_id/manage',
        'https://h.example/docs/http-api',
        'https:///d/$_id',
      ]) {
        expect(
          () => parseDocUrl(bad),
          throwsA(isA<CliException>()
              .having((e) => e.exitCode, 'exitCode', ExitCodes.usage)),
          reason: bad,
        );
      }
    });

    test('userinfo cannot dress up another host as the base', () {
      final r = parseDocUrl('https://test.example@evil.example/d/$_id')!;
      expect(r.origin, 'https://evil.example');
      expect(sameOrigin(r.origin, 'https://test.example'), isFalse);
      expect(sameOrigin('https://a.example', 'https://a.example:443/'), isTrue);
      expect(sameOrigin('https://a.example', 'http://a.example'), isFalse);
      expect(sameOrigin('https://a.example.evil', 'https://a.example'), isFalse);
    });
  });

  test('twinFrontMatter reads only the leading block', () {
    expect(twinFrontMatter(_twin), {
      'title': 'Q3: the "real" report',
      'url': 'https://test.example/s/q3-report',
      'version': 2,
      'created': '2026-08-01T09:30:00.000Z',
    });
    expect(twinFrontMatter('# no block\n'), isNull);
    expect(twinFrontMatter('---\nunterminated: 1\n'), isNull);
    expect(twinFrontMatter('---\nodd line\nx: not json\n---\n'), isEmpty);
  });

  group('without a key', () {
    test('a link, an id and a slug all read the public page', () async {
      for (final (ident, path) in [
        ('https://test.example/d/$_id', '/d/$_id.md'),
        ('https://test.example/s/q3-report', '/s/q3-report.md'),
        (_id, '/d/$_id.md'),
        ('q3-report', '/s/q3-report.md'),
      ]) {
        final r = await keyless.run(['read', ident],
            reply: routes({'GET $path': _twinReply()}));
        expect(r.exitCode, 0, reason: '$r');
        expect(r.stdout, _twin);
        expect(r.stderr, contains('PUBLISHED version (v2)'));
        expect(r.lastCall.hasHeader('Authorization'), isFalse);
      }
    });

    test('--json says which version it is and lifts the front matter', () async {
      final r = await keyless.run(['--json', 'read', 'q3-report'],
          reply: routes({'/s/q3-report.md': _twinReply()}));
      expect(r.stdoutJson, {
        'slug': 'q3-report',
        'representation': 'rendered',
        'content': _twin,
        'format': 'markdown',
        'version': 2,
        'version_kind': 'published',
        'title': 'Q3: the "real" report',
        'description': null,
        'url': 'https://test.example/s/q3-report',
        'created_at': '2026-08-01T09:30:00.000Z',
        'sanitizer_v': 'ammonia-v1.8',
        'converter_v': 'awh-md-v4',
        'script_profile': 'static',
        'content_type': 'text/markdown; charset=utf-8',
      });
    });

    test('a 404 says it may be private, without claiming to know', () async {
      final r = await keyless.run(['--json', 'read', _id],
          reply: routes({'/d/$_id.md': _notFound()}));
      expect(r.exitCode, ExitCodes.notFound);
      expect(r.errorEnvelope['error'], 'not_found');
      expect(r.errorEnvelope['message'], contains('may be private'));
      expect(r.errorEnvelope['public_id'], _id);
    });

    test('a 22-char name tries the slug, then the id', () async {
      const name = 'zenyatta-shared-memory';
      var r = await keyless
          .run(['read', name], reply: routes({'/s/$name.md': _twinReply()}));
      expect(r.exitCode, 0, reason: '$r');
      r = await keyless.run(['--json', 'read', name],
          reply: routes({'/s/$name.md': _notFound(), '/d/$name.md': _twinReply()}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.stdoutJson['public_id'], name);
      // A retired slug is an answer, not a reason to guess again.
      r = await keyless.run(['read', name],
          reply: routes({'/s/$name.md': jsonReply({}, status: 410)}));
      expect(r.exitCode, ExitCodes.notFound);
      expect(r.calls, hasLength(1));
    });

    test('--as source still needs a key', () async {
      final r = await keyless.run(['--json', 'read', _id, '--as', 'source']);
      expect(r.exitCode, ExitCodes.noPermission);
      expect(r.calls, isEmpty);
    });
  });

  group('with a key', () {
    test('a link on the base is the credentialed CURRENT read', () async {
      final r = await keyed.run(['--json', 'read', 'https://test.example/d/$_id.md'],
          reply: routes({'/d/$_id/text': bodyReply('# Q3\n', version: 5)}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.lastCall.header('Authorization'), 'Bearer awh_test');
      expect(r.stdoutJson['version'], 5);
      expect(r.stdoutJson['version_kind'], 'current');
      expect(r.stdoutJson.containsKey('title'), isFalse);
    });

    test('--public reads the published page and sends no key', () async {
      final r = await keyed.run(['read', _id, '--public'],
          reply: routes({'/d/$_id.md': _twinReply()}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.lastCall.hasHeader('Authorization'), isFalse);
      expect(r.stdout, _twin);
    });

    test('--public with another representation is a usage error', () async {
      final r = await keyed.run(['read', _id, '--public', '--as', 'html']);
      expect(r.exitCode, ExitCodes.usage);
      expect(r.calls, isEmpty);
    });

    test('a link to ANOTHER host never receives the key', () async {
      final r = await keyed.run(['read', 'https://other.example/d/$_id'],
          reply: routes({'/d/$_id.md': _twinReply()}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.calls, hasLength(1));
      expect(r.lastCall.request.uri.toString(), 'https://other.example/d/$_id.md');
      expect(r.lastCall.hasHeader('Authorization'), isFalse);
    });

    test('a command that needs the key refuses a link to another host', () async {
      final file = keyed.writeFile('d.md', '# Hi\n');
      const url = 'https://other.example/d/$_id';
      for (final args in [
        ['read', url, '--as', 'source'],
        ['read', url, '--as', 'html'],
        ['update', url, file],
        ['edit', url, '-f', 'a', '-r', 'b'],
        ['tags', url, 'a'],
        ['status', url, 'active'],
        ['links', url],
        ['pack', url],
        ['diff', url],
        ['notes', 'list', url],
        ['notes', 'add', url, 'hi'],
      ]) {
        final r = await keyed.run(['--json', ...args]);
        expect(r.exitCode, ExitCodes.usage, reason: '$args $r');
        expect(r.errorEnvelope['origin'], 'https://other.example');
        expect(r.calls, isEmpty);
      }
    });

    test('a slug link resolves for id-only routes', () async {
      final r = await keyed.run(
          ['notes', 'list', 'https://test.example/s/q3-report'],
          reply: routes({
            '/d': jsonReply(listOk()),
            '/d/$_id/notes': jsonReply(notesOk([])),
          }));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.callTo('/d')!.query['slug'], 'q3-report');
    });
  });

  test('a redirect is reported, never followed', () async {
    final r = await keyed.run(['--json', 'read', _id],
        reply: routes({
          '/d/$_id/text': bodyReply('', status: 301, headers: {
            'location': ['https://elsewhere.example/d/$_id/text'],
          }),
        }));
    expect(r.exitCode, 1);
    expect(r.calls, hasLength(1));
    expect(r.errorEnvelope['location'], 'https://elsewhere.example/d/$_id/text');
  });
}
