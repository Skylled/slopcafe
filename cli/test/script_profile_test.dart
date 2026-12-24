// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Scripted documents, end to end through the command layer.
///
/// Two kinds of server appear here and both must keep working: one that
/// returns a scripted version's HTML verbatim and ignores the profile request
/// headers, and one that withholds the HTML behind `X-Script-Withheld` unless
/// the request opts in. The recurring assertion is that stdout is never
/// touched by anything but the payload.
library;

import 'package:slopcafe_cli/src/script_profile.dart';
import 'package:test/test.dart';

import 'support/cli_harness.dart';
import 'support/fixtures.dart';

const _id = 'ABCDEFGHIJKLMNOPQRSTUV';
const _html = '<p>hi</p><script>alert(1)</script>';

/// `GET /d/:id/raw` answering with [body] under [served].
ReplyHandler _raw({
  String body = _html,
  String? served = 'scripted',
  String? current,
  bool withheld = false,
}) => routes({
  '/d/$_id/raw': bodyReply(
    body,
    contentType: 'text/html; charset=utf-8',
    version: 5,
    headers: {
      if (served != null) 'x-script-profile': [served],
      if (current != null) 'x-doc-current-script-profile': [current],
      if (withheld) 'x-script-withheld': ['1'],
    },
  ),
});

/// The two requests behind `update --if-match auto`.
ReplyHandler _update({String? currentProfile, required String stored}) =>
    routes({
      'HEAD /d/$_id/raw': bodyReply(
        '',
        version: 1,
        headers: {
          'x-doc-current-version': ['1'],
          if (currentProfile != null)
            'x-doc-current-script-profile': [currentProfile],
        },
      ),
      'PUT /d/$_id': jsonReply(writeOk(scriptProfile: stored)),
    });

void main() {
  late CliSandbox cli;
  setUp(() => cli = CliSandbox());
  tearDown(() => cli.dispose());

  group('reading scripted HTML', () {
    test(
      'a server that returns the bytes: stdout exact, stderr warns',
      () async {
        final r = await cli.run(['read', _id, '--as', 'html'], reply: _raw());
        expect(r.exitCode, 0, reason: '$r');
        expect(r.stdout, _html);
        expect(r.stderr, contains('LIVE <script>'));
        expect(r.lastCall.hasHeader('X-Accept-Script-Profile'), isFalse);
      },
    );

    test('-o names the file in the warning', () async {
      final out = cli.path('page.html');
      final r = await cli.run([
        'read',
        _id,
        '--as',
        'html',
        '-o',
        out,
      ], reply: _raw());
      expect(cli.readFile('page.html'), _html);
      expect(r.stderr, contains('$out contains LIVE <script>'));
    });

    test('static, or a server that does not say, draws no warning', () async {
      for (final served in ['static', null]) {
        final r = await cli.run([
          'read',
          _id,
          '--as',
          'html',
        ], reply: _raw(served: served));
        expect(r.stdout, _html);
        expect(r.stderr, isEmpty, reason: 'served=$served: $r');
      }
    });

    test('--json carries both profiles, and still one object', () async {
      final r = await cli.run([
        '--json',
        'read',
        _id,
        '--as',
        'html',
      ], reply: _raw(served: 'scripted', current: 'static'));
      expect(r.stdoutJson['script_profile'], 'scripted');
      expect(r.stdoutJson['current_script_profile'], 'static');
      expect(r.stderr, contains('LIVE <script>'));
    });

    test(
      '--json omits the profiles when the server did not send them',
      () async {
        final r = await cli.run([
          '--json',
          'read',
          _id,
          '--as',
          'html',
        ], reply: _raw(served: null));
        expect(r.stdoutJson, isNot(contains('script_profile')));
        expect(r.stdoutJson, isNot(contains('current_script_profile')));
      },
    );

    test('--accept-scripted opts in; the warning stays', () async {
      final r = await cli.run([
        'read',
        _id,
        '--as',
        'html',
        '--accept-scripted',
      ], reply: _raw());
      expect(r.lastCall.header('X-Accept-Script-Profile'), 'scripted');
      expect(r.stdout, _html);
      expect(r.stderr, contains('LIVE <script>'));
    });

    test('--accept-scripted without --as html is a usage error', () async {
      final r = await cli.run(['read', _id, '--accept-scripted']);
      expect(r.exitCode, 64);
      expect(r.calls, isEmpty);
    });

    test('get takes the same flag', () async {
      final r = await cli.run(
        ['get', 'my-doc', '--accept-scripted'],
        reply: routes({
          '/s/my-doc': bodyReply(
            _html,
            contentType: 'text/html',
            headers: {
              'x-script-profile': ['scripted'],
            },
          ),
        }),
      );
      expect(r.lastCall.header('X-Accept-Script-Profile'), 'scripted');
      expect(r.stdout, _html);
      expect(r.stderr, contains('LIVE <script>'));
    });
  });

  group('a withheld placeholder', () {
    test('is an error, never a saved file', () async {
      final r = await cli.run([
        'read',
        _id,
        '--as',
        'html',
        '-o',
        cli.path('page.html'),
      ], reply: _raw(body: '<p>placeholder</p>', withheld: true));
      expect(r.exitCode, 1);
      expect(cli.exists('page.html'), isFalse);
      expect(r.stdout, isEmpty);
      expect(r.stderr, contains('--accept-scripted'));
      expect(r.stderr, contains('https://test.example/d/$_id'));
    });

    test('has its own code in the JSON envelope', () async {
      final r = await cli.run([
        '--json',
        'read',
        _id,
        '--as',
        'html',
      ], reply: _raw(body: '<p>placeholder</p>', withheld: true));
      expect(r.stdout, isEmpty);
      final e = r.errorEnvelope;
      expect(e['error'], 'cli_script_withheld');
      expect(e['retryable'], isFalse);
      expect(e['script_profile'], 'scripted');
      expect(e['version'], 5);
      expect(e['public_id'], _id);
    });

    test('does not suggest a flag that was already passed', () async {
      final r = await cli.run([
        'read',
        _id,
        '--as',
        'html',
        '--accept-scripted',
      ], reply: _raw(withheld: true));
      expect(r.exitCode, 1);
      expect(r.stderr, contains('even though --accept-scripted'));
      expect(r.stderr, isNot(contains('re-run with')));
    });
  });

  group('--script-profile', () {
    test('publish sends the header, and only when asked', () async {
      final file = cli.writeFile('a.html', _html);
      final reply = routes({
        'POST /d': jsonReply(writeOk(scriptProfile: 'scripted'), status: 201),
      });
      final asked = await cli.run([
        'publish',
        file,
        '--script-profile',
        'scripted',
      ], reply: reply);
      expect(asked.exitCode, 0, reason: '$asked');
      expect(asked.lastCall.header('X-Doc-Script-Profile'), 'scripted');
      expect(asked.stdout, contains('profile scripted'));
      expect(asked.stderr, isEmpty);
    });

    test('omitting it sends no header', () async {
      final r = await cli.run([
        'publish',
        cli.writeFile('a.md', '# a'),
      ], reply: routes({'POST /d': jsonReply(writeOk(), status: 201)}));
      expect(r.lastCall.hasHeader('X-Doc-Script-Profile'), isFalse);
      expect(r.stderr, isEmpty);
    });

    test('an unknown value never reaches the wire', () async {
      final r = await cli.run([
        'publish',
        cli.writeFile('a.md', '# a'),
        '--script-profile',
        'live',
      ]);
      expect(r.exitCode, 64);
      expect(r.calls, isEmpty);
    });

    test('a server that ignores it is reported, not believed', () async {
      final r = await cli.run([
        '--json',
        'publish',
        cli.writeFile('a.html', _html),
        '--script-profile',
        'scripted',
      ], reply: routes({'POST /d': jsonReply(writeOk(), status: 201)}));
      expect(r.exitCode, 0); // the document IS stored
      expect(r.stdoutJson['script_profile'], 'static');
      expect(r.stderr, contains('stored as static'));
    });

    test('edit sends it on the republish', () async {
      final r = await cli.run(
        [
          'edit',
          _id,
          '--find',
          'Widget',
          '--replace',
          'Gadget',
          '--script-profile',
          'static',
        ],
        reply: routes({
          '/d/$_id/source': jsonReply(sourceOk(scriptProfile: 'scripted')),
          'PUT /d/$_id': jsonReply(writeOk()),
        }),
      );
      expect(r.callTo('/d/$_id')!.header('X-Doc-Script-Profile'), 'static');
      // Going static was asked for, so it is not a surprise worth a warning.
      expect(r.stderr, isEmpty, reason: '$r');
    });
  });

  group('an omitted profile on update', () {
    late String file;
    setUp(() => file = cli.writeFile('a.md', '# a'));

    test('dropped scripts are a warning', () async {
      final r = await cli.run([
        'update',
        _id,
        file,
      ], reply: _update(currentProfile: 'scripted', stored: 'static'));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.stderr, contains('its scripts are gone'));
    });

    test('inherited scripts are a note pointing at static', () async {
      final r = await cli.run([
        'update',
        _id,
        file,
      ], reply: _update(currentProfile: 'scripted', stored: 'scripted'));
      expect(r.stderr, contains('inherited'));
      expect(r.stderr, contains('--script-profile static'));
    });

    test('an ordinary static update says nothing', () async {
      for (final current in ['static', null]) {
        final r = await cli.run([
          'update',
          _id,
          file,
        ], reply: _update(currentProfile: current, stored: 'static'));
        expect(r.stderr, isEmpty, reason: '$r');
      }
    });

    test('edit learns the old profile from the source read', () async {
      final r = await cli.run(
        ['edit', _id, '--find', 'Widget', '--replace', 'Gadget'],
        reply: routes({
          '/d/$_id/source': jsonReply(sourceOk(scriptProfile: 'scripted')),
          'PUT /d/$_id': jsonReply(writeOk()),
        }),
      );
      expect(r.stderr, contains('its scripts are gone'));
    });
  });

  test('a collapsed write reports no inheritance', () {
    final r = writeProfileReport(
      requested: null,
      previous: 'scripted',
      stored: 'scripted',
      version: 3,
      unchanged: true,
    );
    expect(r.note, isNull);
    expect(r.warning, isNull);
  });

  group('listings', () {
    Future<String> list(Map<String, dynamic> row) async => (await cli.run(
      ['list'],
      reply: routes({
        '/d': jsonReply(listOk([row])),
      }),
    )).stdout;

    test('flag scripted, stay silent on static', () async {
      expect(
        await list(listingRow(currentScriptProfile: 'scripted')),
        contains('[private, scripted]'),
      );
      expect(await list(listingRow()), contains('[private]'));
    });

    test(
      'name the served profile only when publishing would change it',
      () async {
        Future<String> public(String current, String published) => list(
          listingRow(
            visibility: 'public',
            publishedVer: 2,
            currentScriptProfile: current,
            publishedScriptProfile: published,
          ),
        );
        expect(
          await public('scripted', 'static'),
          contains('[scripted, readers see v2 (static)]'),
        );
        expect(
          await public('static', 'scripted'),
          contains('[readers see v2 (scripted)]'),
        );
        expect(await public('static', 'static'), contains('[readers see v2]'));
      },
    );

    test('--json passes both fields through', () async {
      final r = await cli.run(
        ['--json', 'list'],
        reply: routes({
          '/d': jsonReply(
            listOk([listingRow(currentScriptProfile: 'scripted')]),
          ),
        }),
      );
      final row = (r.stdoutJson['documents'] as List).single as Map;
      expect(row['current_script_profile'], 'scripted');
      expect(row.containsKey('published_script_profile'), isTrue);
    });
  });

  test('read --as source reports the profile in both formats', () async {
    // Built per run: a canned reply's body stream can be read only once.
    ReplyHandler reply() => routes({
      '/d/$_id/source': jsonReply(sourceOk(scriptProfile: 'scripted')),
    });
    final human = await cli.run([
      'read',
      _id,
      '--as',
      'source',
    ], reply: reply());
    expect(human.stderr, contains('profile scripted'));
    final json = await cli.run([
      '--json',
      'read',
      _id,
      '--as',
      'source',
    ], reply: reply());
    expect(json.stdoutJson['script_profile'], 'scripted');
  });

  test('health says whether scripted documents run', () async {
    final r = await cli.run(
      ['health'],
      reply: routes({
        '/healthz': jsonReply(
          healthzOk(originMode: 'multi', documentScripts: true),
        ),
      }),
    );
    expect(r.stdout, contains('document origins: multi · scripts on'));
  });

  group('without a key', () {
    // An empty value reads as unset, which is how the stub key is removed.
    late CliSandbox keyless;
    setUp(() => keyless = CliSandbox(extraEnv: {'SLOPCAFE_KEY': ''}));
    tearDown(() => keyless.dispose());

    test('a 404 on --as html names the missing key', () async {
      final r = await keyless.run(
        ['read', _id, '--as', 'html'],
        reply: routes({
          '/d/$_id/raw': bodyReply(
            'not found',
            status: 404,
            contentType: 'text/plain',
          ),
        }),
      );
      expect(r.calls.single.hasHeader('Authorization'), isFalse);
      expect(r.exitCode, 66);
      expect(r.stderr, contains('SLOPCAFE_KEY'));
    });

    test('a slug read warns that it got the viewer page', () async {
      final r = await keyless.run(
        ['get', 'my-doc'],
        reply: routes({
          '/s/my-doc': bodyReply('<iframe>', contentType: 'text/html'),
        }),
      );
      expect(r.exitCode, 0);
      expect(r.stdout, '<iframe>');
      expect(r.stderr, contains('viewer page'));
    });
  });

  test('a 404 WITH a key does not blame the key', () async {
    final r = await cli.run(
      ['read', _id, '--as', 'html'],
      reply: routes({
        '/d/$_id/raw': bodyReply(
          'not found',
          status: 404,
          contentType: 'text/plain',
        ),
      }),
    );
    expect(r.exitCode, 66);
    expect(r.stderr, isNot(contains('SLOPCAFE_KEY')));
  });

  test('a write whose answer fails to decode says it was stored', () async {
    // An older server omits a field this contract requires. Retrying a publish
    // on that error would create a second document.
    final old = writeOk(version: 1)..remove('script_profile');
    final r = await cli.run([
      '--json',
      'publish',
      cli.writeFile('a.md', '# a'),
    ], reply: routes({'POST /d': jsonReply(old, status: 201)}));
    expect(r.exitCode, 1);
    final e = r.errorEnvelope;
    expect(e['error'], 'cli_bad_response');
    expect(e['stored'], isTrue);
    expect(e['public_id'], _id);
    expect(e['message'], contains('SUCCEEDED'));
  });
}
