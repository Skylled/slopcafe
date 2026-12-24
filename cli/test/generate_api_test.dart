// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Generator-level tests: does `tool/generate_api.dart` map a schema shape to
/// the right Dart type?
///
/// They exist because the failure they guard is silent everywhere else. When
/// the contract re-spelled its nullables (3.0.2), an un-taught generator kept
/// running, the models kept compiling — as `required dynamic` — and only typed
/// access at runtime would have noticed.
library;

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../tool/generate_api.dart';

/// Generate a one-class spec and return the source with whitespace collapsed,
/// so assertions don't depend on where the formatter would wrap a line.
String _generate(
  Map<String, dynamic> properties, {
  List<String>? required,
  Map<String, dynamic> extraSchemas = const {},
  Set<String> dynamicProps = const {},
}) {
  final gen = ApiGenerator(
    {
      'Thing': {
        'type': 'object',
        'properties': properties,
        'required': required ?? properties.keys.toList(),
      },
      ...extraSchemas,
    },
    'test',
    dynamicProps: dynamicProps,
  )..run();
  return gen.modelsSource().replaceAll(RegExp(r'\s+'), ' ');
}

Map<String, dynamic> _nullable(Object type, [Map<String, dynamic>? more]) => {
  'type': [type, 'null'],
  ...?more,
};

void main() {
  test('a property that would shadow a name freezed calls is renamed', () {
    // `identical` arrived with the diff route; the models stopped compiling.
    expect(
      _generate({
        'identical': {'type': 'boolean'},
      }),
      contains("(name: 'identical') required bool identicalValue"),
    );
  });

  group('type: [T, "null"] resolves like the anyOf spelling', () {
    test('every primitive', () {
      final src = _generate({
        'title': _nullable('string', {'description': 'x'}),
        'revoked_at': _nullable('string'),
        'current_ver': _nullable('number'),
        'expires_in': _nullable('integer'),
        'score': _nullable('number'),
        'flag': _nullable('boolean'),
        'kind': _nullable('string', {
          'enum': ['a', 'b', null],
        }),
      });
      expect(src, contains("(name: 'title') String? title,"));
      expect(src, contains("(name: 'revoked_at') DateTime? revokedAt,"));
      expect(src, contains("(name: 'current_ver') int? currentVer,"));
      expect(src, contains("(name: 'expires_in') int? expiresIn,"));
      expect(src, contains("(name: 'score') double? score,"));
      expect(src, contains("(name: 'flag') bool? flag,"));
      expect(src, contains("(name: 'kind') String? kind,"));
      expect(src, isNot(contains('dynamic ')));
      expect(src, isNot(contains('required')));
    });

    test('arrays, nullable items, and inline objects', () {
      final src = _generate({
        'tags': _nullable('array', {
          'items': {'type': 'string'},
        }),
        'holes': {'type': 'array', 'items': _nullable('string')},
        'inner': _nullable('object', {
          'properties': {'n': _nullable('number')},
          'required': ['n'],
        }),
      });
      expect(src, contains("(name: 'tags') List<String>? tags,"));
      expect(src, contains("(name: 'holes') required List<String?> holes,"));
      expect(src, contains("(name: 'inner') ThingInner? inner,"));
      expect(src, contains("(name: 'n') int? n,"));
    });

    test('order and a one-element list do not matter', () {
      final src = _generate({
        'a': {
          'type': ['null', 'string'],
        },
        'b': {
          'type': ['string'],
        },
      });
      expect(src, contains("(name: 'a') String? a,"));
      expect(src, contains("(name: 'b') required String b,"));
    });
  });

  test('anyOf nullables still resolve, including \$ref and enum', () {
    final src = _generate(
      {
        'at_enum': {
          'anyOf': [
            {
              'type': 'string',
              'enum': ['a'],
            },
            {'type': 'null'},
          ],
        },
        'root': {
          'anyOf': [
            {r'$ref': '#/components/schemas/Root'},
            {'type': 'null'},
          ],
        },
      },
      extraSchemas: {
        'Root': {
          'type': 'object',
          'properties': {
            'x': {'type': 'string'},
          },
          'required': ['x'],
        },
      },
    );
    expect(src, contains("(name: 'at_enum') String? atEnum,"));
    expect(src, contains("(name: 'root') Root? root,"));
  });

  test('an optional non-nullable property is nullable in Dart', () {
    final src = _generate({
      'reason': {'type': 'string'},
    }, required: []);
    expect(src, contains("(name: 'reason') String? reason,"));
  });

  group('an unmappable shape', () {
    final union = {
      'type': ['string', 'number', 'null'],
    };

    test('aborts the run, naming the field', () {
      expect(
        () => _generate({'odd': union}),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('Thing.odd'),
          ),
        ),
      );
    });

    test('is dynamic when explicitly allowlisted', () {
      expect(
        _generate({'odd': union}, dynamicProps: {'Thing.odd'}),
        contains("(name: 'odd') dynamic odd,"),
      );
    });
  });

  // The real spec, not a miniature: the fields whose types the CLI (and its
  // null checks) actually depend on.
  test('the pinned spec keeps DocumentListing typed', () {
    final spec =
        jsonDecode(File('tool/openapi.json').readAsStringSync())
            as Map<String, dynamic>;
    final gen = ApiGenerator(
      ((spec['components'] as Map)['schemas'] as Map).cast<String, dynamic>(),
      'test',
    )..run();
    final src = gen.modelsSource();
    final listing = src
        .substring(src.indexOf('class DocumentListing '))
        .split('= _DocumentListing;')
        .first;
    expect(listing, contains("(name: 'revoked_at') DateTime? revokedAt,"));
    expect(listing, contains("(name: 'current_ver') int? currentVer,"));
    expect(listing, contains("(name: 'published_ver') int? publishedVer,"));
    expect(listing, contains("(name: 'updated_at') required DateTime"));
    expect(
      listing,
      contains("(name: 'current_script_profile') String? currentScriptProfile"),
    );
    expect(listing, isNot(contains('dynamic')));
    // Object-or-array by contract, so untyped on purpose; the rest of a note is
    // not.
    final note = src
        .substring(src.indexOf('class DocumentNote '))
        .split('= _DocumentNote;')
        .first;
    expect('dynamic'.allMatches(note), hasLength(1));
    expect(note, contains("(name: 'data') dynamic data"));
  });
}
