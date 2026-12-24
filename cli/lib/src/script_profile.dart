// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Everything the CLI knows about **script profiles**, in one place: the header
/// names, the two values, and the wording of what it tells the user.
///
/// Every version of a document is `static` (no script can survive in it) or
/// `scripted` (its HTML carries live inline `<script>`). The server isolates a
/// scripted document when it *serves* it to a browser, using response headers —
/// and headers do not follow bytes into a file. So the moment the CLI writes
/// scripted HTML somewhere, that isolation is gone, and saying so is the CLI's
/// job.
///
/// Pure on purpose (strings in, strings out): the commands own the streams.
library;

/// Profile values as they appear on the wire.
class ScriptProfiles {
  ScriptProfiles._();

  static const static_ = 'static';
  static const scripted = 'scripted';

  static const values = [static_, scripted];
}

/// Header names, request and response.
class ScriptProfileHeaders {
  ScriptProfileHeaders._();

  /// Request, on a write: the profile to store this version under. Omitted, an
  /// update INHERITS the current version's profile.
  static const docProfile = 'X-Doc-Script-Profile';

  /// Request, on an HTML read: `scripted` opts into receiving live script.
  static const accept = 'X-Accept-Script-Profile';

  /// Response: the profile of the version whose bytes these are.
  static const served = 'x-script-profile';

  /// Response, credentialed only: the CURRENT version's profile — what an
  /// update that omits [docProfile] would inherit. Differs from [served] only
  /// on a public document with unpublished work.
  static const current = 'x-doc-current-script-profile';

  /// Response: present when the body is a placeholder standing in for a
  /// scripted version's HTML, because the request did not send [accept].
  static const withheld = 'x-script-withheld';
}

/// The stderr warning for HTML about to leave the CLI, or null when it carries
/// no live script (or an older server didn't say).
String? liveScriptWarning(String? servedProfile, {String? outPath}) {
  if (servedProfile != ScriptProfiles.scripted) return null;
  final where = outPath ?? 'this HTML';
  return '$where contains LIVE <script> (script profile: scripted). Opened '
      'from disk or injected into a page it runs without the isolation the '
      'server applies — open the document at its URL instead';
}

/// What to tell the user about the profile a write was stored under.
///
/// Reports what the server **said it did**, never a prediction: whether an
/// agent key may write scripted versions, and whether an omitted profile
/// inherits, are server policy that has changed between releases.
///
/// [requested] is `--script-profile` (null = omitted); [previous] is the
/// version being replaced, when a preflight or source read happened to reveal
/// it; [stored] is the response's `script_profile`.
({String? warning, String? note}) writeProfileReport({
  required String? requested,
  required String? previous,
  required String stored,
  required int version,
  bool unchanged = false,
}) {
  if (requested != null && requested != stored) {
    return (
      warning: requested == ScriptProfiles.scripted
          ? 'asked for --script-profile scripted, but v$version is stored as '
                '$stored — any scripts in it are stripped. This server ignores the '
                'flag or does not take scripted writes from an agent key'
          : 'asked for --script-profile $requested, but v$version is stored as '
                '$stored and may contain live <script> — this server ignored '
                'the flag',
      note: null,
    );
  }
  if (requested != null || unchanged) return (warning: null, note: null);
  if (stored == ScriptProfiles.scripted) {
    return (
      warning: null,
      note:
          'script profile: scripted, inherited from the previous version — '
          'pass --script-profile static when the content derives from '
          'untrusted input',
    );
  }
  if (previous == ScriptProfiles.scripted) {
    return (
      warning:
          'the previous version was scripted; v$version is stored as $stored, '
          'so its scripts are gone (the scripted version stays in history, '
          'and an operator can restore it)',
      note: null,
    );
  }
  return (warning: null, note: null);
}
