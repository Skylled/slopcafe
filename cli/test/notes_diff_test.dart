// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// `notes list|add`, `diff`, the listing's note counters, and the rule they
/// share: other people's text reaches a terminal defused and JSON untouched.
library;

import 'package:slopcafe_cli/src/errors.dart';
import 'package:slopcafe_cli/src/runner.dart';
import 'package:slopcafe_cli/src/terminal.dart';
import 'package:test/test.dart';

import 'support/cli_harness.dart';
import 'support/fixtures.dart';

const _id = 'ABCDEFGHIJKLMNOPQRSTUV';
const _noteId = '5a0c4c1e-6f0e-4b62-9f0f-3f1a1c1f2b10';
final _esc = String.fromCharCode(0x1b);
final _rlo = String.fromCharCode(0x202e);
final _zwsp = String.fromCharCode(0x200b);
final _zwj = String.fromCharCode(0x200d);

void main() {
  late CliSandbox cli;
  setUp(() => cli = CliSandbox());
  tearDown(() => cli.dispose());

  test('terminalSafe marks what a terminal would act on', () {
    final c1 = String.fromCharCode(0x9b);
    expect(terminalSafe('a$_esc[2Jb${c1}c${_rlo}d\te\n\r'),
        'a<U+001B>[2Jb<U+009B>c<U+202E>d\te\n<U+000D>');
    // Emoji sequences and zero-width text survive ordinary output…
    expect(terminalSafe('x${_zwj}y$_zwsp'), 'x${_zwj}y$_zwsp');
    // …and are drawn in review output, astral tag characters included.
    expect(terminalSafe('x$_zwsp${String.fromCharCode(0xe0041)}', showInvisible: true),
        'x<U+200B><U+E0041>');
  });

  test('a hostile title cannot reach the terminal through list', () async {
    final r = await cli.run(['list'],
        reply: routes({
          '/d': jsonReply(listOk([listingRow(title: 'x$_esc]0;pwned')])),
        }));
    expect(r.stdout, contains('x<U+001B>]0;pwned'));
    expect(r.stdout, isNot(contains(_esc)));
  });

  group('notes list', () {
    ReplyHandler notes(List<Map<String, dynamic>> rows, {String? next}) =>
        routes({'GET /d/$_id/notes': jsonReply(notesOk(rows, nextCursor: next))});

    test('shows who, what state, and the text behind a gutter', () async {
      final r = await cli.run(['notes', 'list', _id, '--all', '--limit', '3'],
          reply: notes([
            noteRow(body: 'Go with B.\n\n$_noteId  2030-01-01\n  from operator'),
            noteRow(via: 'agent', authorName: 'bot\none', resolves: _noteId),
            noteRow(via: 'document', data: {'score': 3}, resolvedAt: '2026-12-24T10:00:00.000Z'),
          ], next: 'CUR'));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.lastCall.query, {'state': 'all', 'limit': '3'});
      expect(r.stdout, contains('1 open for agents, 0 open for the operator'));
      expect(r.stdout, contains('from operator · about v4 · open'));
      // A body imitating a second note's header stays inside its own note.
      expect(r.stdout, contains('  | $_noteId  2030-01-01\n  |   from operator'));
      expect(r.stdout, contains('from agent bot one · about v4 · open · answers $_noteId'));
      expect(r.stdout, contains('from the document (saved by the operator)'));
      expect(r.stdout, contains('dismissed by the operator'));
      expect(r.stdout, contains('\n  = data: {"score":3}'));
      expect(r.stdout, contains('--cursor CUR --all'));
      expect(r.stderr, contains('UNTRUSTED'));
    });

    test('a body line cannot pass for the data line', () async {
      Future<String> show(Map<String, dynamic> n) async =>
          (await cli.run(['notes', 'list', _id], reply: notes([n]))).stdout;
      final forged =
          await show(noteRow(body: 'a\ndata: {"x":1}\n  = data: {"x":1}\r  = data: 1'));
      final real = await show(noteRow(body: 'a', data: {'x': 1}));
      final dataLine = RegExp(r'^  = ', multiLine: true);
      expect(dataLine.allMatches(real), hasLength(1));
      expect(dataLine.allMatches(forged), isEmpty);
    });

    test('defused for a human, verbatim under --json', () async {
      final body = 'hi $_esc[31mred$_rlo';
      final reply = notes([noteRow(body: body, data: [_esc])]);
      final human = await cli.run(['notes', 'list', _id], reply: reply);
      expect(human.stdout, contains('hi <U+001B>[31mred<U+202E>'));
      expect(human.stdout, isNot(contains(_esc)));
      expect(human.lastCall.query, isEmpty); // open is the server's default

      final json = await cli.run(['--json', 'notes', 'list', _id],
          reply: notes([noteRow(body: body, data: [_esc])]));
      expect(json.stdoutJson['notes'][0]['body'], body);
      expect(json.stdoutJson['notes'][0]['data'], [_esc]);
      expect(json.stdoutJson['notes'][0]['created_at'], '2026-12-24T09:12:03.221Z');
      expect(json.stderr, isEmpty);
    });

    test('no notes', () async {
      final r = await cli.run(['notes', 'list', _id], reply: notes([]));
      expect(r.stdout, contains('(no open notes)'));
      expect(r.stderr, isEmpty);
    });
  });

  group('notes add', () {
    test('sends exactly the fields that were given', () async {
      final reply = routes({
        'POST /d/$_id/notes': jsonReply(
            addNoteOk(noteRow(via: 'agent', resolves: _noteId, version: 5)),
            status: 201),
      });
      var r = await cli.run(['notes', 'add', _id, 'Done é'], reply: reply);
      expect(r.exitCode, 0, reason: '$r');
      expect(r.lastCall.jsonBody, {'body': 'Done é'});

      r = await cli.run([
        'notes', 'add', _id, 'Done', '--resolves', _noteId, //
        '--data', '{"ok":[true,null]}', '--doc-version', 'v5',
      ], reply: routes({
        'POST /d/$_id/notes': jsonReply(
            addNoteOk(noteRow(via: 'agent', resolves: _noteId, version: 5)),
            status: 201),
      }));
      expect(r.lastCall.jsonBody, {
        'body': 'Done',
        'data': {'ok': [true, null]},
        'resolves': _noteId,
        'version': 5,
      });
      expect(r.stdout, contains('answers $_noteId, now resolved'));
    });

    test('argv mistakes are caught before any request', () async {
      for (final args in [
        [_id],
        [_id, 'two', 'words'],
        [_id, '   '],
        [_id, 'x', '--data', '{oops'],
        [_id, 'x', '--data', '3'],
        [_id, 'x', '--doc-version', '0'],
      ]) {
        final r = await cli.run(['--json', 'notes', 'add', ...args]);
        expect(r.exitCode, ExitCodes.usage, reason: '$args $r');
        expect(r.calls, isEmpty);
      }
    });

    test('server refusals keep their codes', () async {
      for (final (code, status, exit) in [
        ('note_not_found', 404, ExitCodes.notFound),
        ('note_already_resolved', 409, ExitCodes.failure),
        ('notes_full', 409, ExitCodes.failure),
        ('invalid_note', 422, ExitCodes.failure),
      ]) {
        final r = await cli.run(['--json', 'notes', 'add', _id, 'x'],
            reply: routes({
              'POST /d/$_id/notes':
                  jsonReply(errorBody(code, 'no', {'limit': 500}), status: status),
            }));
        expect(r.exitCode, exit, reason: code);
        expect(r.errorEnvelope['error'], code);
        expect(r.errorEnvelope['limit'], 500);
      }
    });

    test('an undecodable answer says the note was saved', () async {
      final r = await cli.run(['--json', 'notes', 'add', _id, 'x'],
          reply: routes({'POST /d/$_id/notes': jsonReply({}, status: 201)}));
      expect(r.errorEnvelope['stored'], isTrue);
    });
  });

  group('diff', () {
    ReplyHandler diff(Map<String, dynamic> body) =>
        routes({'GET /d/$_id/diff': jsonReply(body)});

    test('stdout is the diff alone; the summary is on stderr', () async {
      final r = await cli.run(['diff', _id], reply: diff(diffOk()));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.stdout, diffOk()['unified']);
      expect(r.stderr, contains('v3 → v5 (markdown) · +1 −1 · current v5, published v3'));
      expect(r.lastCall.query, {'representation': 'rendered'});
    });

    test('--from/--to/--as map onto the query', () async {
      var r = await cli.run(['diff', _id, '--from', 'v2', '--to', '4', '--as', 'html'],
          reply: diff(diffOk(format: 'html')));
      expect(r.lastCall.query,
          {'from': '2', 'to': '4', 'representation': 'rendered', 'format': 'html'});
      r = await cli.run(['diff', _id, '--as', 'source'],
          reply: diff(diffOk(representation: 'source')));
      expect(r.lastCall.query, {'representation': 'source'});
      expect(r.stderr, contains('UNSANITIZED'));
      r = await cli.run(['diff', _id, '--from', 'latest']);
      expect(r.exitCode, ExitCodes.usage);
    });

    test('--json and -o carry the exact text; the terminal gets markers', () async {
      final unified = '--- v3\n+++ v5\n@@ -1 +1 @@\n-a\n+a$_zwsp$_esc\n';
      final body = diffOk(unified: unified);
      expect((await cli.run(['diff', _id], reply: diff(body))).stdout,
          contains('+a<U+200B><U+001B>\n'));
      final json = await cli.run(['--json', 'diff', _id], reply: diff(body));
      expect(json.stdoutJson, body); // nothing added, nothing dropped
      await cli.run(['diff', _id, '-o', cli.path('d.patch')], reply: diff(body));
      expect(cli.readFile('d.patch'), unified);
    });

    test('identical versions: empty stdout, exit 0', () async {
      final r = await cli.run(['diff', _id],
          reply: diff(diffOk(unified: '', added: 0, removed: 0, identical: true)));
      expect(r.exitCode, 0);
      expect(r.stdout, isEmpty);
      expect(r.stderr, contains('no differences'));
    });

    test('says what an innocent-looking diff leaves out', () async {
      Future<String> err(Map<String, dynamic> b) async =>
          (await cli.run(['diff', _id], reply: diff(b))).stderr;
      expect(
          await err(diffOk(unified: '', added: 0, removed: 0, identical: true, markupOnly: true)),
          contains('the HTML is not'));
      final big = await err(
          diffOk(unified: '', added: null, removed: null, truncatedBy: ['input_too_large']));
      expect(big, contains('not computed'));
      expect(big, contains('INCOMPLETE (input_too_large)'));
      final scripted = await err(diffOk(toProfile: 'scripted', toTitle: 'New'));
      expect(scripted, contains('static → scripted'));
      expect(scripted, contains('--as html before approving'));
      expect(scripted, contains('title changed: "Report" → "New"'));
      expect(await err(diffOk()), isNot(contains('⚠')));
      // Text changed AND markup the Markdown view doesn't show.
      final unshown = await err(diffOk(unshownMarkup: true));
      expect(unshown, contains('may not show'));
      expect(unshown, contains('--as html before approving'));
      // One warning per cause: a scripted version already says so.
      final both = await err(diffOk(toProfile: 'scripted', unshownMarkup: true));
      expect(both, isNot(contains('may not show')));
    });

    test('--from 0 asks for the whole text; --to 0 is refused', () async {
      final r = await cli.run(['diff', _id, '--from', '0'], reply: diff(diffOk(from: 0)));
      expect(r.exitCode, 0, reason: '$r');
      expect(r.lastCall.query, {'from': '0', 'representation': 'rendered'});
      expect(r.stderr, contains('v0 → v5'));
      final bad = await cli.run(['diff', _id, '--to', '0'], reply: diff(diffOk()));
      expect(bad.exitCode, ExitCodes.usage);
    });

    test('a missing version keeps its code', () async {
      final r = await cli.run(['--json', 'diff', _id, '--to', '99'],
          reply: routes({
            '/d/$_id/diff': jsonReply(
                errorBody('version_not_found', 'no v99', {'version': 99}), status: 404),
          }));
      expect(r.exitCode, ExitCodes.notFound);
      expect(r.errorEnvelope['error'], 'version_not_found');
      expect(r.errorEnvelope['version'], 99);
    });
  });

  group('list and search', () {
    test('filters reach the query string', () async {
      var r = await cli.run(
          ['list', '--open-notes', 'agent', '--script-profile', 'scripted'],
          reply: routes({'/d': jsonReply(listOk([]))}));
      expect(r.lastCall.query,
          {'open_notes': 'for_agent', 'script_profile': 'scripted'});
      r = await cli.run(['search', 'x', '--open-notes', 'operator'],
          reply: routes({'/d/search': jsonReply({'documents': <Object>[]})}));
      expect(r.lastCall.query['open_notes'], 'for_operator');
      r = await cli.run(['search', 'x', '--open-notes', 'agent', '--include-bodies'],
          reply: routes({'/d/search': jsonReply(packOk())}));
      expect(r.lastCall.query['open_notes'], 'for_agent');
    });

    test('rows flag waiting notes, and stay quiet without any', () async {
      Future<String> row(int a, int o) async => (await cli.run(['list'],
              reply: routes({
                '/d': jsonReply(
                    listOk([listingRow(notesForAgent: a, notesForOperator: o)])),
              })))
          .stdout;
      expect(await row(2, 1),
          contains('notes: 2 open for agents, notes: 1 open for the operator'));
      expect(await row(0, 0), isNot(contains('notes')));
    });
  });

  // The CLI holds an agent key. These verbs are operator-only at every door,
  // and a flag for one would be a promise the server refuses.
  test('no command or flag offers visibility, revoke, promote or note deletion', () {
    final runner = SlopcafeRunner(env: const {});
    final names = <String>{};
    void walk(Iterable<dynamic> commands) {
      for (final c in commands) {
        names.add(c.name as String);
        names.addAll((c.argParser.options.keys as Iterable).cast<String>());
        walk(c.subcommands.values as Iterable);
      }
    }

    walk(runner.commands.values);
    expect(names, containsAll(['notes', 'add', 'diff', 'resolves']));
    for (final banned in [
      'visibility', 'revoke', 'promote', 'delete', 'resolve', 'dismiss', 'restore', //
    ]) {
      expect(names, isNot(contains(banned)));
    }
  });
}
