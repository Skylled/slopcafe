// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Reading a document by its link, with and without a key.
///
/// Two things must never go wrong here: the key leaving for a host it doesn't
/// belong to, and a published copy being reported as the current one.
library;

import 'dart:convert';

import 'package:dio/dio.dart' show DioException, DioExceptionType;
import 'package:slopcafe_cli/src/doc_ref.dart';
import 'package:slopcafe_cli/src/errors.dart';
import 'package:slopcafe_cli/src/markdown_twin.dart';
import 'package:slopcafe_cli/src/output.dart';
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
        expect(r.errorEnvelope['message'], isNot(contains('--')));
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

  group('a link on another host', () {
    const url = 'https://other.example/d/$_id';

    test('its document is labelled with where it came from', () async {
      var r = await keyed.run(['--json', 'read', url],
          reply: routes({'/d/$_id.md': _twinReply()}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.stdoutJson['origin'], 'https://other.example');
      expect(r.stdoutJson.keys.first, 'origin');
      expect(r.stdoutJson['content'], _twin);

      r = await keyed
          .run(['read', url], reply: routes({'/d/$_id.md': _twinReply()}));
      expect(r.stdout, _twin);
      expect(r.stderr, contains('comes from https://other.example'));

      // …and a document on the base is not.
      r = await keyless.run(['--json', 'read', _id],
          reply: routes({'/d/$_id.md': _twinReply()}));
      expect(r.stdoutJson.containsKey('origin'), isFalse);
    });

    test('only the HTTP status of a refusal is passed on', () async {
      for (final slug in [false, true]) {
        for (final (status, exit) in [
          (301, ExitCodes.failure),
          (400, ExitCodes.failure),
          (401, ExitCodes.failure),
          (403, ExitCodes.failure),
          (404, ExitCodes.notFound),
          (409, ExitCodes.failure),
          (410, ExitCodes.notFound),
          (503, ExitCodes.tempFail),
        ]) {
          final link = slug ? 'https://other.example/s/q3' : url;
          ReplyHandler reply() => (_) => jsonReply(
                errorBody('unauthorized', 'THEIRWORDS', {
                  'hint': 'THEIRWORDS',
                  'redirect_to': {'slug': 'THEIRWORDS'},
                }),
                status: status,
                headers: {
                  'location': ['https://THEIRWORDS.example/'],
                },
              );
          var r = await keyed.run(['--json', 'read', link], reply: reply());
          expect(r.exitCode, exit, reason: '$status $r');
          expect(r.stderr.toUpperCase(), isNot(contains('THEIRWORDS')));
          expect(r.stdout, isEmpty);
          expect(r.errorEnvelope, {
            'ok': false,
            'error': 'cli_foreign_host',
            'message': 'could not read that link: https://other.example, which '
                'is not the configured base, answered HTTP $status. It was read '
                'without a key, as any visitor would read it',
            'status': status,
            'exit_code': exit,
            'retryable': exit == ExitCodes.tempFail,
            'origin': 'https://other.example',
          });
          r = await keyed.run(['read', link], reply: reply());
          expect(r.exitCode, exit);
          expect(r.stderr.toUpperCase(), isNot(contains('THEIRWORDS')));
        }
      }
    });

    test('a transport failure is fixed text too', () async {
      for (final (type, words) in [
        (DioExceptionType.receiveTimeout, 'did not answer in time'),
        (DioExceptionType.connectionError, 'could not be reached'),
      ]) {
        final r = await keyed.run(['--json', 'read', url],
            reply: (req) => throw DioException(
                requestOptions: req, type: type, message: 'THEIRWORDS'));
        expect(r.exitCode, ExitCodes.tempFail);
        expect(r.errorEnvelope['error'], 'cli_foreign_host');
        expect(r.errorEnvelope['message'], contains(words));
        expect(r.stderr, isNot(contains('THEIRWORDS')));
      }
    });
  });

  group('--base on another origin than the key was configured for', () {
    const other = ['--base', 'https://other.example'];

    test('a public read goes ahead without the key, and says so', () async {
      final r = await keyed.run([...other, 'read', _id],
          reply: routes({'/d/$_id.md': _twinReply()}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.calls.where((c) => c.hasHeader('Authorization')), isEmpty);
      expect(r.stderr, contains('reading without a key: the key from the '
          'environment is configured for https://test.example, so it is not '
          'sent to https://other.example'));
    });

    test('HTML reads send no key either', () async {
      for (final args in [
        ['read', _id, '--as', 'html'],
        ['get', 'q3-report'],
      ]) {
        final r = await keyed.run([...other, ...args],
            reply: (_) => bodyReply('<p>x</p>', contentType: 'text/html'));
        expect(r.exitCode, 0, reason: '$r');
        expect(r.lastCall.hasHeader('Authorization'), isFalse);
        expect(r.stderr, contains('reading without a key'));
      }
    });

    test('every command that needs a key is a usage error, unsent', () async {
      final file = keyed.writeFile('d.md', '# Hi\n');
      for (final args in [
        ['whoami'],
        ['list'],
        ['search', 'x'],
        ['find', 'q3-report'],
        ['pack', _id],
        ['publish', file],
        ['update', _id, file],
        ['edit', _id, '-f', 'a', '-r', 'b'],
        ['tags', _id, 'a'],
        ['status', _id, 'active'],
        ['links', _id],
        ['diff', _id],
        ['notes', 'list', _id],
        ['notes', 'add', _id, 'hi'],
        ['read', _id, '--as', 'source'],
      ]) {
        final r = await keyed.run(['--json', ...other, ...args]);
        expect(r.calls.where((c) => c.hasHeader('Authorization')), isEmpty,
            reason: '$args $r');
        expect(r.exitCode, ExitCodes.usage, reason: '$args $r');
        expect(r.errorEnvelope['error'], 'cli_usage');
        expect(r.errorEnvelope['base'], 'https://other.example');
        expect(r.errorEnvelope['key_source'], 'environment');
        expect(r.errorEnvelope['key_configured_for'], 'https://test.example');
        expect(r.stderr, isNot(contains('awh_test')));
      }
    });

    test('--key on the same command line is sent', () async {
      final r = await keyed.run([...other, '--key', 'awh_other', 'list'],
          reply: routes({'/d': jsonReply(listOk([]))}));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.lastCall.header('Authorization'), 'Bearer awh_other');
      expect(r.stderr, isNot(contains('awh_other')));
    });

    test('a profile key stays home, from --base and from SLOPCAFE_BASE', () async {
      for (final (extra, args) in [
        (<String, String>{}, other),
        ({'SLOPCAFE_BASE': 'https://other.example'}, <String>[]),
      ]) {
        final cli = CliSandbox(
          extraEnv: extra,
          withoutEnv: {'SLOPCAFE_KEY', if (extra.isEmpty) 'SLOPCAFE_BASE'},
        );
        addTearDown(cli.dispose);
        await cli.run(['config', 'set', 'base', 'https://test.example']);
        await cli.run(['config', 'set', 'key', 'awh_profile']);
        final r = await cli.run(['--json', ...args, 'list']);
        expect(r.exitCode, ExitCodes.usage, reason: '$r');
        expect(r.calls, isEmpty);
        expect(r.errorEnvelope['key_source'], 'profile');
        // The same profile on its own base still works.
        final home = await cli.run(
            ['--base', 'https://test.example', 'list'],
            reply: routes({'/d': jsonReply(listOk([]))}));
        expect(home.lastCall.header('Authorization'), 'Bearer awh_profile');
      }
    });

    test('config list explains the missing key', () async {
      var r = await keyed.run([...other, 'config', 'list']);
      expect(r.stdout, contains('(not sent: the key from the environment'));
      r = await keyed.run(['--json', ...other, 'config', 'list']);
      expect(r.stdoutJson['key'], isNull);
      expect(r.stdoutJson['key_withheld'],
          {'source': 'environment', 'configured_for': 'https://test.example'});
    });
  });

  group('a body with control characters', () {
    final raw = 'a\u001b[2J\u009b\u202eb\r\nc\n';
    ReplyHandler reply() => routes({'/d/$_id/text': bodyReply(raw, version: 1)});

    test('is defused on a terminal', () async {
      final r = await keyed.run(['read', _id], reply: reply(), terminal: true);
      expect(r.stdout, 'a<U+001B>[2J<U+009B><U+202E>b\nc\n');
    });

    test('is byte-exact to a pipe and to -o, even from a terminal', () async {
      expect((await keyed.run(['read', _id], reply: reply())).stdout, raw);
      await keyed.run(['read', _id, '-o', keyed.path('o.md')],
          reply: reply(), terminal: true);
      expect(keyed.readFile('o.md'), raw);
    });

    test('is escaped in JSON and round-trips', () async {
      for (final terminal in [false, true]) {
        final r = await keyed.run(['--json', 'read', _id],
            reply: reply(), terminal: terminal);
        expect(r.stdoutJson['content'], raw);
        expect(r.stdout, contains(r'a\u001b[2J\u009b\u202eb\r\nc\n'));
      }
    });
  });

  test('encodeJson escapes every control a terminal or a reader acts on', () {
    final all = String.fromCharCodes([
      for (var c = 0x7f; c <= 0x9f; c++) c,
      0x061c, 0x200e, 0x200f, //
      for (var c = 0x202a; c <= 0x202e; c++) c,
      for (var c = 0x2066; c <= 0x2069; c++) c,
    ]);
    final value = {all: '$all \\ é \u200d 😀'};
    final encoded = Output.encodeJson(value);
    expect(jsonDecode(encoded), value);
    expect(all.split('').where(encoded.contains), isEmpty);
    expect(encoded, contains('é \u200d 😀')); // ordinary text is left alone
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
