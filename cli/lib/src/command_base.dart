// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:dio/dio.dart';

import 'client.dart';
import 'config.dart';
import 'doc_ref.dart';
import 'errors.dart';
import 'markdown_twin.dart';
import 'output.dart';
import 'paths.dart';
import 'read_envelope.dart';
import 'script_profile.dart';

/// Implemented by the runner so commands can reach the (injectable) process
/// environment without a hard dependency on the runner type. Keeping it an
/// interface lets tests drive a command with a stub environment.
abstract class HasEnv {
  Map<String, String> get env;
}

/// Implemented by the runner so a command's **transport and output streams** can
/// be supplied from outside the process defaults. Every getter answering `null`
/// (what production does) is exactly the pre-seam behavior: open a real socket,
/// write to the real `stdout`/`stderr`.
///
/// It exists for testability, and deliberately so: the command layer is where
/// every `--json` / `-o` / exit-code decision is actually made, and without this
/// seam none of it could be exercised without hitting the network and the real
/// process streams. Keeping the seam on the *runner* (rather than, say, a
/// mutable static) means a test constructs its own runner and nothing global
/// changes — two suites can run concurrently without stepping on each other.
abstract class HasCommandIo {
  /// A pre-built transport for [SlopcafeCommand.buildClient], or `null` to open
  /// a real one. The client applies its own headers and timeout budgets to an
  /// injected Dio (see [SlopcafeClient]), so both paths behave identically.
  Dio? get dio;

  /// Where a command's primary result goes (`null` = the process `stdout`).
  IOSink? get stdoutSink;

  /// Where notes/warnings/errors go (`null` = the process `stderr`).
  IOSink? get stderrSink;

  /// Whether [stdoutSink] stands for a terminal (`null` = ask the process
  /// `stdout`, or "no" when a sink was supplied).
  bool? get stdoutIsTerminal;
}

/// Shared base for every CLI command: exposes the parsed global options, an
/// [Output] sink, the resolved config, and a ready-built [SlopcafeClient].
abstract class SlopcafeCommand extends Command<int> {
  /// The global options (`--json/--quiet/--verbose/--no-color/--timeout`).
  /// Parsed by [GlobalOptions.fromResults] — the same mapping the runner
  /// stashes for the top-level error handler, so the two can't diverge.
  GlobalOptions get globals => GlobalOptions.fromResults(globalResults);

  Output get out => Output(
        globals,
        stdoutSink: _io?.stdoutSink,
        stderrSink: _io?.stderrSink,
        stdoutIsTerminal: _io?.stdoutIsTerminal,
      );

  /// The runner's IO seam, or null when the command is driven by something that
  /// doesn't offer one (then every stream is the process default).
  HasCommandIo? get _io => runner is HasCommandIo ? runner as HasCommandIo : null;

  /// The process environment (overridable for tests).
  Map<String, String> get env =>
      runner is HasEnv ? (runner as HasEnv).env : Platform.environment;

  /// Merge flags + env + config file into the effective settings.
  ResolvedConfig resolveConfig() {
    final g = globalResults;
    final path = configPathFor(env);
    ConfigFile? file;
    try {
      file = loadConfigFile(path);
    } on FormatException catch (e) {
      throw CliException.usage('malformed config at $path: ${e.message}');
    }
    return mergeConfig(
      baseFlag: g?['base'] as String?,
      keyFlag: g?['key'] as String?,
      profileFlag: g?['profile'] as String?,
      env: env,
      file: file,
    );
  }

  /// Build a client from the resolved config. The caller is responsible for
  /// `close()`ing it (the top-level `bin` does so in a finally).
  ///
  /// The base URL is validated here rather than in [resolveConfig] on purpose:
  /// `slopcafe config list` / `config set` must keep working on a broken base,
  /// since fixing it is exactly what the operator is there to do.
  ///
  /// [publicOrigin] builds a KEYLESS client for another host, for reading a
  /// public link that isn't on the configured base. The key is dropped here, not
  /// left to the caller to withhold.
  SlopcafeClient buildClient({String? publicOrigin}) {
    if (publicOrigin != null) {
      out.detail('base: $publicOrigin (from the URL)  key: not sent');
      return SlopcafeClient(
        baseUrl: publicOrigin,
        timeout: globals.timeout,
        dio: _io?.dio,
      );
    }
    final c = resolveConfig();
    assertUsableBaseUrl(c.baseUrl);
    out.detail('base: ${c.baseUrl}  profile: ${c.profile}  '
        'key: ${c.withheldKey == null ? redactKey(c.key) : 'not sent (${c.withheldKey!.reason})'}');
    return SlopcafeClient(
      baseUrl: c.baseUrl,
      key: c.key,
      withheldKey: c.withheldKey,
      timeout: globals.timeout,
      // Null in production → the client opens its own transport.
      dio: _io?.dio,
    );
  }

  /// The path-confinement root for file arguments (see paths.dart):
  /// `SLOPCAFE_PATH_ROOT` if set, else the working directory, canonicalized.
  /// There is deliberately no off-switch — the commented plumbing below is the
  /// re-add seam (with the flag in runner.dart and the checks in paths.dart).
  String? get pathRoot => resolvePathRoot(
        env: env,
        // unsafeFlag: globalResults?['unsafe-paths'] as bool? ?? false,
      );

  /// Read body bytes from a file path, or from stdin when [path] is `-`.
  /// File paths are confined to [pathRoot] (symlinks resolved), so a sandboxed
  /// agent can't upload arbitrary local files.
  Future<List<int>> readInput(String path) async {
    if (path == '-') {
      final bytes = <int>[];
      await for (final chunk in stdin) {
        bytes.addAll(chunk);
      }
      return bytes;
    }
    return File(guardInputPath(path, root: pathRoot)).readAsBytesSync();
  }

  /// Warn that a read is going ahead keyless because the configured key belongs
  /// to another origin. Without this, the caller would get the published version
  /// where it expected the current one and not know why.
  void warnIfKeyWithheld(SlopcafeClient client) {
    final withheld = client.withheldKey;
    if (withheld != null) out.warn('reading without a key: ${withheld.reason}');
  }

  /// Write a read result to `-o <file>` if given, else to stdout. File paths
  /// are confined to [pathRoot], like [readInput]. A file or a pipe gets the
  /// exact bytes; a terminal gets them defused (see [Output.body]).
  void emitBody(List<int> body, String? outPath) {
    if (outPath == null) {
      out.body(body);
    } else {
      File(guardOutputPath(outPath, root: pathRoot)).writeAsBytesSync(body);
      out.note('wrote ${body.length} bytes to $outPath');
    }
  }

  /// Emit a machine-readable [json] object through the **same** sink as a body:
  /// `-o <file>` when given, else stdout.
  ///
  /// This exists because `Output.result` always writes to stdout, which made
  /// `-o` a silent no-op in `--json` mode on the two commands that have both
  /// (`read --as source`, `pack`) — the agent's next step then read a file that
  /// was never written, with exit 0 and no warning. Any command with an `-o`
  /// flag must route its JSON branch here, not through `out.result`.
  ///
  /// The trailing newline matches `Output.result`'s `writeln`, so the file and
  /// the stdout form are byte-identical.
  void emitJson(Object? json, String? outPath) =>
      emitBody(utf8.encode('${Output.encodeJson(json)}\n'), outPath);

  /// Emit a rendered read (`read --as text|html`, `get`): the raw bytes
  /// normally, the read envelope under `--json` — both through the `-o`-aware
  /// path. Shared so `get` stays `read --slug … --as html` by another name.
  ///
  /// A [followed] **slug** read omits `slug` from the envelope: the name we
  /// asked for may be the *retired* one, so echoing it as the served document's
  /// own slug would be a lie (and the target's `public_id` isn't on the wire to
  /// use instead). An id read can't redirect, so its `public_id` always stands.
  ///
  /// Scripted HTML draws a stderr warning in both modes and even after an
  /// explicit `--accept-scripted`: the flag says the caller wants the bytes,
  /// not that whoever later opens the file knows what is in it.
  ///
  /// [keyless] marks a read that sent no key. `GET /s/:slug` answers such a
  /// request as it answers a browser — with the viewer page, whose iframe loads
  /// the document — so a keyless slug read is not the document at all.
  ///
  /// [versionKind] says which version a markdown read is of: `published` for the
  /// public page, `current` for the credentialed working copy. HTML reads leave
  /// it out, because the response doesn't say.
  ///
  /// [origin] is set when the document came from a host other than the
  /// configured base; it labels the envelope.
  void emitRendered(
    ReadResult r, {
    required String format,
    String? id,
    String? slug,
    required bool followed,
    bool keyless = false,
    String? versionKind,
    String? origin,
    required String? outPath,
  }) {
    final front = versionKind == VersionKinds.published
        ? twinFrontMatter(r.text)
        : null;
    out.detail(r.version != null ? 'version v${r.version}' : 'version unknown');
    if (globals.json) {
      emitJson(
        renderedReadEnvelope(
          content: r.text,
          format: format,
          origin: origin,
          publicId: id,
          slug: followed ? null : slug,
          version: r.version,
          sanitizerV: r.sanitizerVersion,
          converterV: r.converterVersion,
          contentType: r.contentType,
          scriptProfile: r.scriptProfile,
          currentScriptProfile: r.currentScriptProfile,
          versionKind: versionKind,
          frontMatter: front,
        ),
        outPath,
      );
    } else {
      emitBody(r.body, outPath);
    }
    if (format == 'html') {
      if (keyless && slug != null) {
        out.warn(
          'no key was sent, so the server returned the viewer page for '
          '/s/$slug, not the document\'s own HTML — set --key or SLOPCAFE_KEY, or '
          'read it as markdown (`slopcafe read`), which needs no key',
        );
      }
      final warning = liveScriptWarning(r.scriptProfile, outPath: outPath);
      if (warning != null) out.warn(warning);
    }
  }

  /// Parse a document-version option (`3` or `v3`), or null when not passed.
  /// [allowZero] also takes `0`, which a diff reads as the empty document.
  int? versionOption(String name, {bool allowZero = false}) {
    final raw = argResults![name] as String?;
    if (raw == null) return null;
    final m = RegExp(r'^v?(0|[1-9]\d{0,8})$').firstMatch(raw.trim());
    if (m == null || (m[1] == '0' && !allowZero)) {
      throw CliException.usage('--$name must be a version number (3 or v3)');
    }
    return int.parse(m[1]!);
  }

  /// Turn a pasted document URL into the id or slug it names, for a command
  /// whose identifier is resolved by the server. Anything else passes through.
  String localIdentifier(String identifier, SlopcafeClient client) {
    final ref = parseDocUrl(identifier);
    if (ref == null) return identifier;
    if (!sameOrigin(ref.origin, client.baseUrl)) {
      throw foreignUrl(ref, client.baseUrl);
    }
    return ref.id ?? ref.slug!;
  }

  /// Parse an integer-valued option, or null when it wasn't passed. Shared so
  /// every numeric knob (`--limit`, `--budget`, `--max-docs`) reports the same
  /// usage error with the same exit code instead of each command rolling its
  /// own.
  int? intOption(String name) {
    final raw = argResults![name] as String?;
    if (raw == null || raw.isEmpty) return null;
    final n = int.tryParse(raw);
    if (n == null) throw CliException.usage('--$name must be an integer');
    return n;
  }

  /// A short sha256 head for human display.
  String shortSha(String? sha) =>
      (sha == null || sha.length < 8) ? (sha ?? '—') : sha.substring(0, 12);
}
