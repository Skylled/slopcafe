// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

import 'package:slopcafe_cli/src/config.dart';
import 'package:slopcafe_cli/src/errors.dart';
import 'package:slopcafe_cli/src/format.dart';
import 'package:test/test.dart';

void main() {
  // The agent key reads and overwrites every document in the fleet, so a
  // plaintext base URL is refused outright rather than warned about. Loopback
  // is exempt because `wrangler dev` serves http on localhost.
  group('plaintext base URLs', () {
    void refuses(String url) {
      expect(
        () => assertUsableBaseUrl(url),
        throwsA(isA<CliException>()
            .having((e) => e.exitCode, 'exitCode', ExitCodes.usage)
            .having((e) => e.message, 'message', contains('plaintext'))),
        reason: url,
      );
    }

    void allows(String url) =>
        expect(() => assertUsableBaseUrl(url), returnsNormally, reason: url);

    test('refuses http to a public host', () {
      refuses('http://slopcafe.com');
      refuses('http://192.168.1.10:8787');
      refuses('http://internal.example:8080');
    });

    test('allows loopback http (wrangler dev)', () {
      allows('http://localhost:8787');
      allows('http://127.0.0.1:8787');
      allows('http://127.1.2.3:8787');
      allows('http://[::1]:8787');
    });

    test('allows https anywhere', () {
      allows('https://slopcafe.com');
      allows('https://internal.example:8443');
    });

    test('a lookalike loopback name is NOT exempt', () {
      // `*.localhost` is attacker-choosable and `notlocalhost` would pass a
      // suffix test — the match is exact for exactly this reason.
      refuses('http://evil.localhost');
      refuses('http://notlocalhost');
      refuses('http://localhost.evil.example');
    });
  });

  group('mergeConfig precedence', () {
    final file = ConfigFile(
      defaultProfile: 'prod',
      profiles: {
        'prod': ProfileEntry(base: 'https://file.example', key: 'awh_file'),
        'dev': ProfileEntry(base: 'http://localhost:8787', key: 'awh_dev'),
      },
    );

    test('flag beats env beats file', () {
      final c = mergeConfig(
        baseFlag: 'https://flag.example',
        keyFlag: 'awh_flag',
        env: {'SLOPCAFE_BASE': 'https://env.example', 'SLOPCAFE_KEY': 'awh_env'},
        file: file,
      );
      expect(c.baseUrl, 'https://flag.example');
      expect(c.key, 'awh_flag');
    });

    test('SLOPCAFE_* env beats AWH_* env beats file', () {
      final c = mergeConfig(
        env: {
          'SLOPCAFE_KEY': 'awh_sc',
          'AWH_KEY': 'awh_awh',
          'AWH_BASE': 'https://awh.example',
        },
        file: file,
      );
      expect(c.key, 'awh_sc'); // SLOPCAFE_ wins
      expect(c.baseUrl, 'https://awh.example'); // no SLOPCAFE_BASE → AWH_BASE
    });

    test('AWH_* env used when no SLOPCAFE_*', () {
      final c = mergeConfig(env: {'AWH_KEY': 'awh_awh'}, file: file);
      expect(c.key, 'awh_awh');
    });

    test('falls back to the selected profile from the file', () {
      final c = mergeConfig(env: const {}, file: file);
      expect(c.profile, 'prod'); // file default_profile
      expect(c.baseUrl, 'https://file.example');
      expect(c.key, 'awh_file');
    });

    test('--profile selects a different profile', () {
      final c = mergeConfig(profileFlag: 'dev', env: const {}, file: file);
      expect(c.profile, 'dev');
      expect(c.baseUrl, 'http://localhost:8787');
      expect(c.key, 'awh_dev');
    });

    test('SLOPCAFE_PROFILE env selects the profile', () {
      final c = mergeConfig(env: {'SLOPCAFE_PROFILE': 'dev'}, file: file);
      expect(c.profile, 'dev');
      expect(c.key, 'awh_dev');
    });

    test('no file, no env → default base, null key, "default" profile', () {
      final c = mergeConfig(env: const {}, file: null);
      expect(c.baseUrl, defaultBaseUrl);
      expect(c.key, isNull);
      expect(c.profile, 'default');
    });

    test('trailing slashes stripped from base', () {
      final c = mergeConfig(baseFlag: 'https://x.example///', env: const {});
      expect(c.baseUrl, 'https://x.example');
    });

    test('empty string key treated as unset', () {
      final c = mergeConfig(keyFlag: '', env: const {});
      expect(c.key, isNull);
    });
  });

  // Every pairing of where the key came from and where the base came from. The
  // three configured origins differ, so a key that shows up under a base it was
  // not configured for is a key on its way to the wrong server.
  group('a key is bound to the origin it was configured for', () {
    const flag = 'https://flag.example';
    const envB = 'https://env.example';
    const prof = 'https://profile.example';

    ResolvedConfig merge({
      required String key,
      bool flagBase = false,
      bool envBase = false,
      bool profileBase = false,
    }) =>
        mergeConfig(
          baseFlag: flagBase ? flag : null,
          keyFlag: key == 'flag' ? 'awh_k' : null,
          env: {
            if (envBase) 'SLOPCAFE_BASE': envB,
            if (key == 'env') 'SLOPCAFE_KEY': 'awh_k',
          },
          file: ConfigFile(profiles: {
            'default': ProfileEntry(
              base: profileBase ? prof : null,
              key: key == 'profile' ? 'awh_k' : null,
            ),
          }),
        );

    test('the full matrix', () {
      for (final f in [false, true]) {
        for (final e in [false, true]) {
          for (final p in [false, true]) {
            final base = f ? flag : e ? envB : p ? prof : defaultBaseUrl;
            for (final (key, configuredFor) in [
              ('flag', base),
              ('env', e ? envB : p ? prof : defaultBaseUrl),
              ('profile', p ? prof : defaultBaseUrl),
            ]) {
              final why = 'key: $key, base flag/env/profile: $f/$e/$p';
              final c =
                  merge(key: key, flagBase: f, envBase: e, profileBase: p);
              expect(c.baseUrl, base, reason: why);
              if (configuredFor == base) {
                expect(c.key, 'awh_k', reason: why);
                expect(c.withheldKey, isNull, reason: why);
              } else {
                expect(c.key, isNull, reason: why);
                expect(c.withheldKey!.configuredFor, configuredFor, reason: why);
                expect(c.withheldKey!.source,
                    key == 'env' ? 'environment' : 'profile', reason: why);
              }
            }
          }
        }
      }
    });

    test('--base naming the same origin keeps the key', () {
      for (final base in [
        'https://slopcafe.com/', 'https://SLOPCAFE.com', 'https://slopcafe.com:443', //
      ]) {
        final c = mergeConfig(baseFlag: base, env: {'AWH_KEY': 'awh_k'});
        expect(c.key, 'awh_k', reason: base);
      }
    });

    test('a different scheme, port or lookalike host does not', () {
      for (final base in [
        'http://slopcafe.com',
        'https://slopcafe.com:8443',
        'https://slopcafe.com.other.example',
        'https://slopcafe.com@other.example',
        'https://www.slopcafe.com',
        'slopcafe.com',
      ]) {
        final c = mergeConfig(baseFlag: base, env: {'AWH_KEY': 'awh_k'});
        expect(c.key, isNull, reason: base);
        expect(c.withheldKey, isNotNull, reason: base);
      }
    });

    test('AWH_BASE binds an environment key too', () {
      final env = {'AWH_BASE': envB, 'SLOPCAFE_KEY': 'awh_k'};
      expect(mergeConfig(env: env).key, 'awh_k');
      expect(mergeConfig(baseFlag: flag, env: env).key, isNull);
    });

    test('--profile brings its own base and key', () {
      final file = ConfigFile(profiles: {
        'dev': ProfileEntry(base: 'http://localhost:8787', key: 'awh_dev'),
      });
      expect(mergeConfig(profileFlag: 'dev', env: const {}, file: file).key,
          'awh_dev');
    });

    test('no key, or an empty one, is not a withheld key', () {
      expect(mergeConfig(baseFlag: flag, env: const {}).withheldKey, isNull);
      final c = mergeConfig(baseFlag: flag, env: const {
        'SLOPCAFE_KEY': '',
      }, file: ConfigFile(profiles: {'default': ProfileEntry(key: 'awh_k')}));
      expect((c.key, c.withheldKey), (null, null));
    });
  });

  group('configPathFor', () {
    test('honors XDG_CONFIG_HOME', () {
      expect(
        configPathFor({'XDG_CONFIG_HOME': '/cfg', 'HOME': '/home/u'}),
        '/cfg/slopcafe/config.json',
      );
    });
    test('falls back to HOME/.config', () {
      expect(
        configPathFor({'HOME': '/home/u'}),
        '/home/u/.config/slopcafe/config.json',
      );
    });
  });

  group('ConfigFile json round-trip', () {
    test('serializes and parses back', () {
      final f = ConfigFile(
        defaultProfile: 'prod',
        profiles: {'prod': ProfileEntry(base: 'https://b', key: 'awh_k')},
      );
      final back = ConfigFile.fromJson(f.toJson());
      expect(back.defaultProfile, 'prod');
      expect(back.profiles['prod']!.base, 'https://b');
      expect(back.profiles['prod']!.key, 'awh_k');
    });
  });

  group('redactKey', () {
    test('masks the secret half but keeps a recognizable head', () {
      final r = redactKey('awh_abc123.SUPERSECRETVALUE');
      expect(r, startsWith('awh_'));
      expect(r, isNot(contains('SUPERSECRET')));
      expect(r, contains('…'));
    });
    test('unset → marker', () {
      expect(redactKey(null), '(unset)');
      expect(redactKey(''), '(unset)');
    });
  });
}
