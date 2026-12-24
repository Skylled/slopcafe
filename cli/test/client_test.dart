// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:slopcafe_cli/src/client.dart';
import 'package:slopcafe_cli/src/errors.dart';
import 'package:slopcafe_cli/src/format.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

/// A dio adapter that records the outgoing request and returns a canned
/// response — so we assert request *shape* with no network.
class _Capture implements HttpClientAdapter {
  _Capture({this.status = 200, this.json = const {}, this.headers = const {}});

  int status;
  Map<String, dynamic> json;
  Map<String, List<String>> headers;

  RequestOptions? last;
  List<int> body = const [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    if (requestStream != null) {
      body = await requestStream.fold<List<int>>([], (a, b) => a..addAll(b));
    }
    return ResponseBody.fromString(
      jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

SlopcafeClient _client(_Capture cap, {String? key = 'awh_test'}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://test.example',
      validateStatus: (_) => true,
      followRedirects: false,
    ),
  )..httpClientAdapter = cap;
  return SlopcafeClient(baseUrl: 'https://test.example', key: key, dio: dio);
}

Map<String, dynamic> _writeOk({int version = 1, bool unchanged = false}) => {
  'public_id': 'abcdefghijklmnopqrstuv',
  'url': 'https://test.example/d/abcdefghijklmnopqrstuv',
  'version': version,
  // Required since contract 2.1.0: false = the write stored something, true =
  // it was collapsed as identical to what the document already held.
  'unchanged': unchanged,
  'size_bytes': 5,
  'sanitizer_v': 'ammonia-test',
  'script_profile': 'static',
  'modified': false,
  'stripped': <String>[],
  'will_not_render': <String>[],
  'tags': <String>[],
  'source_sha256': null,
  'title': 'T',
  'description': null,
  'slug': null,
};

void main() {
  group('publish', () {
    test('shapes a byte-exact POST /d with metadata', () async {
      final cap = _Capture(status: 201, json: _writeOk());
      final client = _client(cap);
      final body = utf8.encode('# Hi\n\nbody\n');

      final res = await client.publish(
        body: body,
        format: DocFormat.markdown,
        metadata: const DocMetadata(title: 'My Title', slug: 'my-slug'),
      );

      expect(res.publicId, 'abcdefghijklmnopqrstuv');
      expect(cap.last!.method, 'POST');
      expect(cap.last!.path, '/d');
      final h = cap.last!.headers;
      expect(h['Authorization'], 'Bearer awh_test');
      expect(cap.last!.contentType, 'text/markdown');
      expect(h['X-Content-SHA256'], sha256.convert(body).toString());
      expect(h[Headers.contentLengthHeader], body.length);
      expect(h['X-Doc-Title'], 'My Title');
      expect(h['X-Doc-Slug'], 'my-slug');
      expect(h.containsKey('X-Doc-Description'), isFalse); // null → omitted
      expect(h.containsKey('X-Doc-Tags'), isFalse);
      expect(cap.body, body); // bytes sent verbatim
    });

    test('--no-integrity omits the sha header', () async {
      final cap = _Capture(status: 201, json: _writeOk());
      await _client(cap).publish(
        body: utf8.encode('x'),
        format: DocFormat.markdown,
        integrity: false,
      );
      expect(cap.last!.headers.containsKey('X-Content-SHA256'), isFalse);
    });

    test('empty tags list sends an explicit clear; null omits', () async {
      final cap = _Capture(status: 201, json: _writeOk());
      await _client(cap).publish(
        body: utf8.encode('x'),
        format: DocFormat.html,
        metadata: const DocMetadata(tags: []),
      );
      expect(cap.last!.headers['X-Doc-Tags'], '');
      expect(cap.last!.contentType, 'text/html');
    });

    test('non-ASCII metadata throws a usage error BEFORE any request', () async {
      final cap = _Capture(status: 201, json: _writeOk());
      expect(
        () => _client(cap).publish(
          body: utf8.encode('x'),
          format: DocFormat.markdown,
          metadata: const DocMetadata(title: 'Café'),
        ),
        throwsA(isA<CliException>().having((e) => e.exitCode, 'exitCode', ExitCodes.usage)),
      );
      expect(cap.last, isNull); // never hit the wire
    });
  });

  group('update', () {
    test('sends PUT with the If-Match header', () async {
      final cap = _Capture(status: 200, json: _writeOk(version: 2));
      final res = await _client(cap).update(
        publicId: 'abcdefghijklmnopqrstuv',
        body: utf8.encode('x'),
        format: DocFormat.markdown,
        ifMatch: '"v1"',
      );
      expect(res.version, 2);
      expect(cap.last!.method, 'PUT');
      expect(cap.last!.path, '/d/abcdefghijklmnopqrstuv');
      expect(cap.last!.headers['If-Match'], '"v1"');
    });
  });

  group('versionPointers', () {
    test('falls back to the ETag when no current-version header is sent', () async {
      // The fallback is the correct answer twice over — for a private document
      // (which always serves its current version) and for any server predating
      // the published/current split — so it must never become an error path.
      final cap = _Capture(status: 200, headers: {'etag': ['"v5"']});
      final p = await _client(cap).versionPointers('abcdefghijklmnopqrstuv');
      expect(p.current, 5);
      // No header, so there is nothing to compare the ETag against.
      expect(p.served, isNull);
      expect(cap.last!.method, 'HEAD');
      expect(cap.last!.path, '/d/abcdefghijklmnopqrstuv/raw');
    });

    test('prefers X-Doc-Current-Version over the served-version ETag', () async {
      // /raw's ETag now names the SERVED version: on a public document with a
      // staged write that is the published version, which lags the newest one.
      // Guarding it would 412 every update to such a document, single-writer or
      // not — so the preflight must read the header when it is there.
      final cap = _Capture(status: 200, headers: {
        'etag': ['"v4"'],
        'x-doc-current-version': ['7'],
      });
      final p = await _client(cap).versionPointers('abcdefghijklmnopqrstuv');
      expect(p.current, 7);
      // And it KEEPS the served number rather than discarding it — that is
      // what lets a write say "stored v7, readers still see v4".
      expect(p.served, 4);
    });

    test('names both version sources when neither is present', () async {
      final cap = _Capture(status: 200);
      expect(
        () => _client(cap).versionPointers('abcdefghijklmnopqrstuv'),
        throwsA(isA<CliException>().having(
          (e) => e.message,
          'message',
          allOf(contains('X-Doc-Current-Version'), contains('ETag')),
        )),
      );
    });

    test('parses a WEAK etag (Cloudflare weakens under gzip)', () async {
      // With Accept: */* present Cloudflare returns the tag but weakened to
      // `W/"v<n>"` when it gzips — parseVersionTag must still read it.
      final cap = _Capture(status: 200, headers: {'etag': ['W/"v7"']});
      expect((await _client(cap).versionPointers('abcdefghijklmnopqrstuv')).current, 7);
    });
  });

  group('default request headers', () {
    // Regression: `dart:io` sends no Accept header by default, and Cloudflare
    // then strips the strong ETag from /d/:id/raw — so `update --if-match auto`
    // failed with "no ETag" even single-writer. The client must send Accept:
    // */* on every request (exactly what curl/browsers send) to keep the tag.
    test('sends Accept: */* so Cloudflare keeps the ETag', () async {
      final cap = _Capture(status: 200, headers: {'etag': ['"v5"']});
      await _client(cap).versionPointers('abcdefghijklmnopqrstuv');
      expect(cap.last!.headers['Accept'], '*/*');
    });
  });

  group('reads', () {
    test('readText hits /text and returns body + version', () async {
      // For a text read the body is the markdown string itself.
      final dio = Dio(
        BaseOptions(baseUrl: 'https://test.example', validateStatus: (_) => true),
      )..httpClientAdapter = _StringBody('# Doc\n', 200, {'etag': ['"v3"']});
      final client = SlopcafeClient(baseUrl: 'https://test.example', key: 'awh_test', dio: dio);
      final r = await client.readText(publicId: 'abcdefghijklmnopqrstuv');
      expect(r.text, '# Doc\n');
      expect(r.version, 3);
    });

    test('readText captures the sanitizer/converter version headers', () async {
      // /text sets both policy tags; they feed the --json read envelope, so a
      // headless caller gets body + provenance without a second request.
      final dio = Dio(
        BaseOptions(baseUrl: 'https://test.example', validateStatus: (_) => true),
      )..httpClientAdapter = _StringBody('# Doc\n', 200, {
          'etag': ['"v3"'],
          'x-sanitizer-version': ['ammonia-v1.5'],
          'x-converter-version': ['md-v1.1'],
        });
      final client =
          SlopcafeClient(baseUrl: 'https://test.example', key: 'awh_test', dio: dio);
      final r = await client.readText(publicId: 'abcdefghijklmnopqrstuv');
      expect(r.sanitizerVersion, 'ammonia-v1.5');
      expect(r.converterVersion, 'md-v1.1');
    });

    test('a raw read reports no version tags (the route sets none)', () async {
      final dio = Dio(
        BaseOptions(baseUrl: 'https://test.example', validateStatus: (_) => true),
      )..httpClientAdapter = _StringBody('<p>x</p>', 200, {'etag': ['"v2"']});
      final client =
          SlopcafeClient(baseUrl: 'https://test.example', key: 'awh_test', dio: dio);
      final r = await client.readRaw(publicId: 'abcdefghijklmnopqrstuv');
      expect(r.version, 2);
      expect(r.sanitizerVersion, isNull);
      expect(r.converterVersion, isNull);
    });

    test('credentialed read with no key throws noPermission before the wire', () async {
      final cap = _Capture(status: 200);
      final client = _client(cap, key: null);
      expect(
        () => client.readText(publicId: 'abcdefghijklmnopqrstuv'),
        throwsA(isA<CliException>().having((e) => e.exitCode, 'exitCode', ExitCodes.noPermission)),
      );
      expect(cap.last, isNull);
    });
  });

  group('slug redirects', () {
    test('410 Gone on a slug read → "retired" message', () async {
      final cap = _Capture(status: 410, json: {'error': 'gone'});
      expect(
        () => _client(cap).readRaw(slug: 'old-name'),
        throwsA(isA<CliException>().having((e) => e.message, 'message', contains('retired'))),
      );
    });

    test('409 slug_redirected → "moved" + --follow hint, with target', () async {
      final cap = _Capture(status: 409, json: {
        'redirect_to': {'public_id': 'NEWID', 'slug': 'new-name'},
        'hint': 'opt in',
      });
      expect(
        () => _client(cap).readText(slug: 'old-name'),
        throwsA(isA<CliException>()
            .having((e) => e.message, 'message', contains('moved'))
            .having((e) => e.message, 'message', contains('--follow'))
            .having((e) => e.message, 'message', contains('new-name'))),
      );
    });

    test('--follow appends ?follow_redirects=true', () async {
      final cap = _Capture(status: 200, headers: {'etag': ['"v1"']});
      await _client(cap).readRaw(slug: 'old-name', followRedirects: true);
      expect(cap.last!.uri.queryParameters['follow_redirects'], 'true');
    });
  });

  group('error mapping', () {
    test('409 slug_taken → failure exit, code in message', () async {
      final cap = _Capture(status: 409, json: {'error': 'slug_taken', 'message': 'in use', 'slug': 's'});
      expect(
        () => _client(cap).publish(body: utf8.encode('x'), format: DocFormat.markdown),
        throwsA(isA<CliException>()
            .having((e) => e.exitCode, 'exitCode', ExitCodes.failure)
            .having((e) => e.message, 'message', contains('slug_taken'))),
      );
    });

    test('the typed envelope survives onto CliException (machine-readable)', () async {
      // The whole point of the --json error envelope: an agent must be able to
      // branch on the code and read the context field WITHOUT regexing prose.
      final cap = _Capture(status: 409, json: {'error': 'slug_taken', 'message': 'in use', 'slug': 'q3'});
      expect(
        () => _client(cap).publish(body: utf8.encode('x'), format: DocFormat.markdown),
        throwsA(isA<CliException>()
            .having((e) => e.errorCode, 'errorCode', 'slug_taken')
            .having((e) => e.status, 'status', 409)
            .having((e) => e.retryable, 'retryable', false)
            .having((e) => e.toJson()['slug'], 'envelope.slug', 'q3')
            // `message` in the envelope is the server's own sentence, not the
            // "… [code] (HTTP n)" prose annotation.
            .having((e) => e.toJson()['message'], 'envelope.message', 'in use')),
      );
    });

    test('503 → tempFail exit + retryable (ride out a Cloudflare/D1 flap)', () async {
      final cap = _Capture(status: 503, json: {'error': 'internal', 'message': 'upstream'});
      expect(
        () => _client(cap).publish(body: utf8.encode('x'), format: DocFormat.markdown),
        throwsA(isA<CliException>()
            .having((e) => e.exitCode, 'exitCode', ExitCodes.tempFail)
            .having((e) => e.retryable, 'retryable', true)),
      );
    });

    test('401 → noPermission exit', () async {
      final cap = _Capture(status: 401, json: {'error': 'unauthorized', 'message': 'nope'});
      expect(
        () => _client(cap).publish(body: utf8.encode('x'), format: DocFormat.markdown),
        throwsA(isA<CliException>().having((e) => e.exitCode, 'exitCode', ExitCodes.noPermission)),
      );
    });
  });

  group('discovery', () {
    test('listDocuments shapes GET /d with filters', () async {
      final cap = _Capture(json: {'documents': [], 'next_cursor': null});
      await _client(cap).listDocuments(
        slug: 'proj-x',
        tags: ['a', 'b'],
        status: 'active',
        limit: 10,
        cursor: 'abc',
      );
      expect(cap.last!.method, 'GET');
      expect(cap.last!.path, '/d');
      expect(cap.last!.headers['Authorization'], 'Bearer awh_test');
      final qp = cap.last!.queryParameters;
      expect(qp['slug'], 'proj-x');
      expect(qp['tag'], 'a,b'); // comma-joined
      expect(qp['status'], 'active');
      expect(qp['limit'], '10');
      expect(qp['cursor'], 'abc');
    });

    test('search shapes GET /d/search with q + mode', () async {
      final cap = _Capture(json: {'documents': []});
      await _client(cap).search(q: 'hello world', mode: 'keyword', limit: 5);
      expect(cap.last!.method, 'GET');
      expect(cap.last!.path, '/d/search');
      expect(cap.last!.queryParameters['q'], 'hello world');
      expect(cap.last!.queryParameters['mode'], 'keyword');
      expect(cap.last!.queryParameters['limit'], '5');
    });

    test('searchPack adds the context-pack knobs and decodes PackResponse',
        () async {
      // ?include_bodies=true switches the 200 shape from {documents} to the
      // PackResponse envelope — same envelope GET /d/pack returns.
      final cap = _Capture(json: {
        'pack': {
          'source': 'query',
          'query': 'onboarding',
          'root': null,
          'budget_bytes': 131072,
          'max_documents': 12,
          'used_bytes': 900,
        },
        'documents': <dynamic>[],
        'omitted': <dynamic>[],
      });
      final r = await _client(cap).searchPack(
        q: 'onboarding',
        mode: 'hybrid',
        tags: ['a', 'b'],
        limit: 20,
        budgetBytes: 131072,
        maxDocuments: 12,
        includeDeprecated: true,
      );
      expect(cap.last!.path, '/d/search');
      final qp = cap.last!.queryParameters;
      // The plain-search filters still ride along (shared request builder).
      expect(qp['q'], 'onboarding');
      expect(qp['mode'], 'hybrid');
      expect(qp['tag'], 'a,b');
      expect(qp['limit'], '20');
      // …plus the pack knobs, with the server's own param names.
      expect(qp['include_bodies'], 'true');
      expect(qp['budget_bytes'], '131072');
      expect(qp['max_documents'], '12');
      expect(qp['include_deprecated'], 'true');
      expect(r.pack.source, 'query');
      expect(r.pack.query, 'onboarding');
      expect(r.pack.root, isNull); // a query pack has no root document
    });

    test('searchPack omits knobs that were not asked for', () async {
      final cap = _Capture(json: {
        'pack': {
          'source': 'query',
          'query': 'x',
          'root': null,
          'budget_bytes': 65536,
          'max_documents': 8,
          'used_bytes': 0,
        },
        'documents': <dynamic>[],
        'omitted': <dynamic>[],
      });
      await _client(cap).searchPack(q: 'x');
      final qp = cap.last!.queryParameters;
      expect(qp['include_bodies'], 'true');
      // Absent knobs must not be sent — the server's own defaults apply.
      expect(qp.containsKey('budget_bytes'), isFalse);
      expect(qp.containsKey('max_documents'), isFalse);
      expect(qp.containsKey('include_deprecated'), isFalse);
    });

    test('loadPack shapes GET /d/pack and parses the envelope', () async {
      final cap = _Capture(json: {
        'pack': {
          'source': 'manifest',
          'query': null,
          'root': {
            'public_id': 'ABCDEFGHIJKLMNOPQRSTUV',
            'slug': 'pack-boot',
            'title': 'Boot pack',
            'content': '# Boot\n',
            'format': 'markdown',
          },
          'budget_bytes': 65536,
          'max_documents': 8,
          'used_bytes': 1234,
        },
        'documents': [],
        'omitted': [],
      });
      final r = await _client(cap).loadPack(
        from: 'pack-boot',
        budgetBytes: 131072,
        maxDocuments: 12,
        followRedirects: true,
      );
      expect(cap.last!.method, 'GET');
      expect(cap.last!.path, '/d/pack');
      expect(cap.last!.headers['Authorization'], 'Bearer awh_test');
      final qp = cap.last!.queryParameters;
      expect(qp['from'], 'pack-boot');
      expect(qp['budget_bytes'], '131072');
      expect(qp['max_documents'], '12');
      expect(qp['follow_redirects'], 'true');
      expect(qp.containsKey('include_deprecated'), isFalse); // default omitted
      expect(r.pack.source, 'manifest');
      expect(r.pack.root!.slug, 'pack-boot');
      expect(r.pack.usedBytes, 1234);
    });

    test('resolveDocId returns an unambiguous public_id WITHOUT a request', () async {
      final cap = _Capture(json: {'documents': []});
      // Mixed case can't be a slug, so the value is unambiguously an id.
      final id = await _client(cap).resolveDocId('Abcdefghijklmnopqrstuv');
      expect(id, 'Abcdefghijklmnopqrstuv');
      expect(cap.last, isNull); // no network for an already-resolved id
    });

    test('resolveDocId probes an ambiguous 22-char name as a slug FIRST', () async {
      // `zenyatta-shared-memory` is 22 lowercase chars — a well-formed
      // public_id and a well-formed slug. Live-slug wins (the server's own
      // GET /d/pack?from= order).
      final cap = _Capture(json: {
        'documents': [
          listingRow(
            publicId: 'ZZZZZZZZZZZZZZZZZZZZZZ',
            slug: 'zenyatta-shared-memory',
            currentVer: 2,
            title: null,
          )
        ],
        'next_cursor': null,
      });
      final id = await _client(cap).resolveDocId('zenyatta-shared-memory');
      expect(id, 'ZZZZZZZZZZZZZZZZZZZZZZ');
      expect(cap.last!.path, '/d');
      expect(cap.last!.queryParameters['slug'], 'zenyatta-shared-memory');
    });

    test('resolveDocId falls back to the id reading when the probe misses', () async {
      final cap = _Capture(json: {'documents': [], 'next_cursor': null});
      final id = await _client(cap).resolveDocId('lowercaseslugof22chars');
      expect(id, 'lowercaseslugof22chars'); // no live slug → treated as an id
      expect(cap.last!.queryParameters['slug'], 'lowercaseslugof22chars'); // probed
    });

    test('resolveDocId skips the probe keyless and under isId', () async {
      final cap = _Capture(json: {'documents': [], 'next_cursor': null});
      // Keyless: the probe is a credentialed GET — keep the assume-id guess.
      final keyless =
          await _client(cap, key: null).resolveDocId('zenyatta-shared-memory');
      expect(keyless, 'zenyatta-shared-memory');
      expect(cap.last, isNull);
      // Forced id: no second-guessing.
      final forced =
          await _client(cap).resolveDocId('zenyatta-shared-memory', isId: true);
      expect(forced, 'zenyatta-shared-memory');
      expect(cap.last, isNull);
    });

    test('resolveDocId resolves a slug via GET /d?slug=', () async {
      final cap = _Capture(json: {
        'documents': [
          // Public, so published_ver is non-null — the migration-0018
          // invariant the server guarantees at all four edges.
          listingRow(
            publicId: 'ABCDEFGHIJKLMNOPQRSTUV',
            slug: 'proj-x',
            currentVer: 3,
            visibility: 'public',
            publishedVer: 3,
            title: null,
          )
        ],
        'next_cursor': null,
      });
      final id = await _client(cap).resolveDocId('proj-x');
      expect(id, 'ABCDEFGHIJKLMNOPQRSTUV');
      expect(cap.last!.path, '/d');
      expect(cap.last!.queryParameters['slug'], 'proj-x');
    });

    test('resolveDocId throws notFound when the slug matches nothing', () async {
      // NOT ExitCodes.usage (64): "the document isn't there" must return the
      // same code whether the caller addressed it by slug (here) or by
      // public_id (where the server's 404 decides) — see ExitCodes.notFound.
      final cap = _Capture(json: {'documents': [], 'next_cursor': null});
      expect(
        () => _client(cap).resolveDocId('no-such-slug'),
        throwsA(isA<CliException>()
            .having((e) => e.exitCode, 'exitCode', ExitCodes.notFound)
            .having((e) => e.errorCode, 'errorCode', CliErrorCodes.notFound)),
      );
    });

    test('resolveDocId with isSlug forces resolution of an id-shaped value', () async {
      final cap = _Capture(json: {
        'documents': [
          listingRow(
            publicId: 'ZZZZZZZZZZZZZZZZZZZZZZ',
            slug: 'lowercaseslugof22chars',
            currentVer: 1,
            visibility: 'public',
            publishedVer: 1,
            title: null,
          )
        ],
        'next_cursor': null,
      });
      final id =
          await _client(cap).resolveDocId('lowercaseslugof22chars', isSlug: true);
      expect(id, 'ZZZZZZZZZZZZZZZZZZZZZZ');
      expect(cap.last!.queryParameters['slug'], 'lowercaseslugof22chars');
    });
  });
}

/// Adapter that returns a fixed string body (for byte/text reads).
class _StringBody implements HttpClientAdapter {
  _StringBody(this.text, this.status, this.headers);
  final String text;
  final int status;
  final Map<String, List<String>> headers;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString(text, status, headers: {
      Headers.contentTypeHeader: ['text/markdown'],
      ...headers,
    });
  }

  @override
  void close({bool force = false}) {}
}
