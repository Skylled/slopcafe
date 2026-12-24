// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'dart:convert';
import 'dart:io';

import 'doc_ref.dart';
import 'errors.dart';
import 'format.dart';

/// The on-disk config: a default profile name plus a map of named profiles,
/// each holding a `base` and/or `key`. Stored as JSON at
/// `$XDG_CONFIG_HOME/slopcafe/config.json` (or `~/.config/slopcafe/config.json`).
///
/// ```json
/// { "default_profile": "prod",
///   "profiles": { "prod": { "base": "https://slopcafe.com", "key": "awh_…" } } }
/// ```
class ConfigFile {
  ConfigFile({this.defaultProfile, Map<String, ProfileEntry>? profiles})
    : profiles = profiles ?? {};

  final String? defaultProfile;
  final Map<String, ProfileEntry> profiles;

  factory ConfigFile.fromJson(Map<String, dynamic> json) {
    final rawProfiles = json['profiles'];
    final profiles = <String, ProfileEntry>{};
    if (rawProfiles is Map) {
      rawProfiles.forEach((name, value) {
        if (value is Map) {
          profiles['$name'] = ProfileEntry(
            base: value['base'] as String?,
            key: value['key'] as String?,
          );
        }
      });
    }
    return ConfigFile(
      defaultProfile: json['default_profile'] as String?,
      profiles: profiles,
    );
  }

  Map<String, dynamic> toJson() => {
    if (defaultProfile != null) 'default_profile': defaultProfile,
    'profiles': {
      for (final e in profiles.entries) e.key: e.value.toJson(),
    },
  };
}

/// One profile's stored settings.
class ProfileEntry {
  ProfileEntry({this.base, this.key});

  final String? base;
  final String? key;

  Map<String, dynamic> toJson() => {
    if (base != null) 'base': base,
    if (key != null) 'key': key,
  };
}

/// The effective settings for a single invocation, after merging flags, env,
/// and the config file.
class ResolvedConfig {
  ResolvedConfig({
    required this.baseUrl,
    required this.key,
    required this.profile,
    this.withheldKey,
  });

  final String baseUrl;

  /// The key to send to [baseUrl], or null when there is none for it.
  final String? key;

  /// Set when a key is configured but belongs to another origin than [baseUrl],
  /// so [key] is null.
  final WithheldKey? withheldKey;

  /// The profile name that was consulted (for diagnostics / `config` output).
  final String profile;
}

/// A configured key that is not sent, because it was configured for another
/// origin than the base in effect. Never holds the key itself.
class WithheldKey {
  const WithheldKey({
    required this.source,
    required this.configuredFor,
    required this.baseUrl,
  });

  /// Where the key came from: `environment` or `profile`.
  final String source;

  /// The origin the key was configured for.
  final String configuredFor;

  /// The base in effect, which the key was not sent to.
  final String baseUrl;

  /// What happened, as a clause for messages.
  String get reason =>
      'the key from the $source is configured for $configuredFor, so it is '
      'not sent to $baseUrl';

  Map<String, dynamic> get fields => {
    'base': baseUrl,
    'key_source': source,
    'key_configured_for': configuredFor,
  };
}

/// Pure precedence merge — the single source of truth for "what wins". No I/O,
/// so it is exhaustively unit-tested.
///
/// Precedence, highest first:
///   1. explicit flag (`--base` / `--key` / `--profile`)
///   2. `SLOPCAFE_BASE` / `SLOPCAFE_KEY` / `SLOPCAFE_PROFILE` env
///   3. `AWH_BASE` / `AWH_KEY` env (compat with the repo's existing scripts)
///   4. the selected config-file profile
///   5. built-in default ([defaultBaseUrl]); the key has no default.
///
/// The active profile is itself resolved by precedence (flag → env → file's
/// `default_profile` → `"default"`), then that profile's stored values feed the
/// base/key fallback.
///
/// **A key is bound to the origin it was configured for**, and is withheld when
/// the base in effect is on any other origin. That origin is the base that
/// applies when only the key's own source, and the sources below it, are
/// consulted:
///
/// | key from      | configured for                                      |
/// |---------------|-----------------------------------------------------|
/// | `--key`       | whatever base is in effect (never withheld)          |
/// | environment   | the environment's base → the profile's → the default |
/// | profile       | that profile's base → the default                    |
///
/// So redirecting one invocation, with `--base` or with a base in the
/// environment over a profile's key, cannot carry a stored key along.
ResolvedConfig mergeConfig({
  String? baseFlag,
  String? keyFlag,
  String? profileFlag,
  required Map<String, String> env,
  ConfigFile? file,
}) {
  final profile =
      profileFlag ??
      env['SLOPCAFE_PROFILE'] ??
      file?.defaultProfile ??
      'default';
  final entry = file?.profiles[profile];

  final profileBase = entry?.base ?? defaultBaseUrl;
  final envBase = env['SLOPCAFE_BASE'] ?? env['AWH_BASE'] ?? profileBase;
  final baseUrl = _normalizeBase(baseFlag ?? envBase);

  final envKey = env['SLOPCAFE_KEY'] ?? env['AWH_KEY'];
  // An empty key is an explicit "no key" and still shadows the sources below.
  final (String? key, String? source, String keyBase) = keyFlag != null
      ? (keyFlag, null, baseUrl)
      : envKey != null
      ? (envKey, 'environment', envBase)
      : (entry?.key, 'profile', profileBase);
  final hasKey = key != null && key.isNotEmpty;
  final withheld =
      hasKey && source != null && !sameOrigin(_normalizeBase(keyBase), baseUrl);

  return ResolvedConfig(
    baseUrl: baseUrl,
    key: hasKey && !withheld ? key : null,
    profile: profile,
    withheldKey: withheld
        ? WithheldKey(
            source: source,
            configuredFor: _displayOrigin(keyBase),
            baseUrl: baseUrl,
          )
        : null,
  );
}

/// The origin of [base] for a message, or [base] itself when it has none (a
/// schemeless value, which [assertUsableBaseUrl] would refuse).
String _displayOrigin(String base) {
  final uri = Uri.tryParse(_normalizeBase(base));
  final web = uri != null && (uri.isScheme('https') || uri.isScheme('http'));
  return web && uri.host.isNotEmpty ? uri.origin : base;
}

/// Fail fast on a base URL that can never work, instead of letting it surface
/// as a confusing transport error deep in a request. A schemeless value
/// (`slopcafe.com`, from `slopcafe config set base slopcafe.com`) is the common
/// mistake: dio prefixes it, `Uri.parse` yields a *relative* URI, and the
/// adapter throws a generic connection error that names no cause.
///
/// Called from `buildClient()`, not from [mergeConfig], so the `config`
/// commands still run (and can fix it) when the stored value is bad.
void assertUsableBaseUrl(String baseUrl) {
  final uri = Uri.tryParse(baseUrl);
  final ok =
      uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty;
  if (!ok) {
    throw CliException(
      'base URL "$baseUrl" is not an absolute http(s) URL — set one with '
      '--base, SLOPCAFE_BASE/AWH_BASE, or `slopcafe config set base <url>` '
      '(e.g. $defaultBaseUrl)',
      exitCode: ExitCodes.usage,
      errorCode: CliErrorCodes.badBaseUrl,
      fields: {'base': baseUrl},
    );
  }
  if (uri.scheme == 'http' && !_isLoopbackHost(uri.host)) {
    // The key this CLI carries reads and overwrites EVERY document in the
    // fleet, so putting it on the wire in cleartext is not a shrug. It is
    // refused rather than warned about because there is no legitimate case
    // here: the service is built on Cloudflare, which terminates https for
    // free, and nothing in the CLI ever follows a redirect that could
    // downgrade a request it started on https (`followRedirects: false`).
    //
    // Loopback stays allowed — `wrangler dev` serves plain http on localhost,
    // and the same reasoning is why the Worker's own `isSecureRequest` omits
    // `Secure` on loopback http and sets it everywhere else.
    //
    // FORKERS: this is the one line to relax if you genuinely run an internal
    // plaintext deployment. Prefer an https tunnel first.
    throw CliException(
      'refusing to use base URL "$baseUrl": it would send your agent key over '
      'plaintext http to "${uri.host}". That key reads and overwrites every '
      'document in the fleet. Use https (Cloudflare terminates it for free), '
      'or a loopback address for local development.',
      exitCode: ExitCodes.usage,
      errorCode: CliErrorCodes.badBaseUrl,
      fields: {'base': baseUrl, 'host': uri.host},
    );
  }
}

/// Loopback by EXACT match, deliberately — not a suffix test.
///
/// `*.localhost` resolves to loopback on some systems but is attacker-choosable
/// as a name, and a suffix check would also admit `notlocalhost`. The Worker's
/// own secure-cookie gate takes the same exact-match stance for the same reason.
bool _isLoopbackHost(String host) {
  final h = host.toLowerCase();
  if (h == 'localhost' || h == '::1' || h == '[::1]') return true;
  // The whole 127.0.0.0/8 block, which is what a loopback IPv4 literal means.
  final v4 = RegExp(r'^127\.\d{1,3}\.\d{1,3}\.\d{1,3}$');
  return v4.hasMatch(h);
}

String _normalizeBase(String base) {
  var b = base.trim();
  while (b.endsWith('/')) {
    b = b.substring(0, b.length - 1);
  }
  return b;
}

/// The config-file path, honoring `$XDG_CONFIG_HOME`, then `$HOME`. Pure given
/// its [env] (so it is testable); the impure default reads `Platform`.
String configPathFor(Map<String, String> env) {
  final xdg = env['XDG_CONFIG_HOME'];
  final home = env['HOME'] ?? env['USERPROFILE'] ?? '.';
  final base = (xdg != null && xdg.isNotEmpty) ? xdg : '$home/.config';
  return '$base/slopcafe/config.json';
}

/// Default config path using the real environment.
String defaultConfigPath() => configPathFor(Platform.environment);

/// Load + parse the config file, or null if it doesn't exist. Throws
/// [FormatException] on malformed JSON (the caller surfaces it).
ConfigFile? loadConfigFile(String path) {
  final f = File(path);
  if (!f.existsSync()) return null;
  final json = jsonDecode(f.readAsStringSync());
  if (json is! Map<String, dynamic>) {
    throw const FormatException('config root must be a JSON object');
  }
  return ConfigFile.fromJson(json);
}

/// Persist the config file with owner-only permissions, since it can hold an
/// agent key. The **directory** is locked to 0700 *before* the file is written:
/// that closes the brief window in which the file's own mode is still the
/// umask default (0644) — another user can't traverse a 0700 directory to read
/// it, even for that instant. The file is then pinned to 0600.
void saveConfigFile(String path, ConfigFile config) {
  final f = File(path);
  final dir = f.parent;
  dir.createSync(recursive: true);
  if (!Platform.isWindows) {
    Process.runSync('chmod', ['700', dir.path]);
  }
  f.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(config.toJson())}\n',
  );
  if (!Platform.isWindows) {
    Process.runSync('chmod', ['600', path]);
  }
}

/// Redact a secret for display: keep the `awh_<prefix>` head, mask the rest.
String redactKey(String? key) {
  if (key == null || key.isEmpty) return '(unset)';
  if (key.length <= 12) return '${key.substring(0, key.length.clamp(0, 4))}…';
  return '${key.substring(0, 12)}…${key.substring(key.length - 2)}';
}
