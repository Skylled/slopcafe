// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Document URLs as identifiers: `https://host/d/<id>` and `https://host/s/<slug>`
/// are what people actually paste, so every command that takes an id or slug
/// takes the link too.
///
/// Pure. The rule that matters lives in the callers and is worth stating here:
/// a URL names a HOST, and the agent key belongs to the configured base only.
/// A link to any other origin is read without a key or not at all.
library;

import 'errors.dart';
import 'format.dart';

/// What a document URL names. Exactly one of [id] / [slug] is set, and unlike a
/// bare identifier there is no id-vs-slug ambiguity: the path says which.
class DocRef {
  const DocRef({required this.origin, this.id, this.slug});

  /// `scheme://host[:port]`, never with a path, query or userinfo.
  final String origin;
  final String? id;
  final String? slug;
}

/// Representation suffixes that still name the document itself.
const _bodySuffixes = {'raw', 'text', 'source'};

/// Parse [value] as a document URL. Returns null when it isn't an `http(s)` URL
/// at all (so the caller treats it as an id or slug); throws a usage error when
/// it is a URL that names no document.
DocRef? parseDocUrl(String value) {
  if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(value)) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.host.isEmpty) throw _notADocument(value);
  final List<String> segments;
  try {
    segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  } on FormatException {
    throw _notADocument(value); // an invalid percent-escape
  }
  if (segments.length == 3 && !_bodySuffixes.contains(segments[2]) ||
      segments.length < 2 ||
      segments.length > 3) {
    throw _notADocument(value);
  }
  // `.md` is the Markdown twin's address. A dot is in neither charset, so the
  // suffix can never be part of the identifier.
  final handle = segments[1].endsWith('.md')
      ? segments[1].substring(0, segments[1].length - 3)
      : segments[1];
  return switch (segments[0]) {
    'd' when looksLikePublicId(handle) => DocRef(origin: uri.origin, id: handle),
    's' when looksLikeSlug(handle) => DocRef(origin: uri.origin, slug: handle),
    _ => throw _notADocument(value),
  };
}

CliException _notADocument(String value) => CliException.usage(
  "'$value' is not a document URL — expected https://<host>/d/<public_id> or "
  'https://<host>/s/<slug>',
  fields: {'url': value},
);

/// The error for a keyless read of a link on another host.
///
/// The text is fixed: [status] is the only thing taken from the response. That
/// host's message, error code, fields and redirect target are its own words,
/// and an agent would read them as this CLI's. For the same reason the exit
/// code is never [ExitCodes.noPermission], which means "your key is the
/// problem": no key is involved here, and none should be fetched.
CliException foreignReadFailed(
  String origin, {
  int? status,
  bool timedOut = false,
  bool retryable = false,
}) {
  final what = status != null
      ? 'answered HTTP $status'
      : timedOut
      ? 'did not answer in time'
      : 'could not be reached';
  return CliException(
    'could not read that link: $origin, which is not the configured base, '
    '$what. It was read without a key, as any visitor would read it',
    exitCode: status == 404 || status == 410
        ? ExitCodes.notFound
        : retryable
        ? ExitCodes.tempFail
        : ExitCodes.failure,
    errorCode: CliErrorCodes.foreignHost,
    status: status,
    fields: {'origin': origin},
    retryable: retryable,
  );
}

/// Whether two URLs share scheme, host and (effective) port.
bool sameOrigin(String a, String b) {
  final x = Uri.tryParse(a);
  final y = Uri.tryParse(b);
  return x != null &&
      y != null &&
      x.scheme == y.scheme &&
      x.host == y.host &&
      x.port == y.port;
}

/// Refusal for a link to a host other than the configured base, on a command
/// that would have to send the key there. It states the rule and offers no way
/// round it: whoever wrote the link chose that host, so the message must not
/// read as advice to go there.
CliException foreignUrl(DocRef ref, String baseUrl, {String? why}) =>
    CliException.usage(
      'that link is on another host (${ref.origin}). '
      '${why ?? 'This command needs a key'}, and this CLI only uses a key with '
      'its configured base ($baseUrl). Nothing was sent',
      fields: {'origin': ref.origin, 'base': baseUrl},
    );
