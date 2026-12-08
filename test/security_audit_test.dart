import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('prototype privacy and security checks', () {
    test('legacy JWT secret scan distinguishes service role from anon', () {
      String tokenFor(String role) {
        final payload = base64Url
            .encode(utf8.encode(jsonEncode({'role': role})))
            .replaceAll('=', '');
        return 'eyJheader.$payload.signature';
      }

      expect(_jwtContainsPrivilegedRole(tokenFor('service_role')), isTrue);
      expect(_jwtContainsPrivilegedRole(tokenFor('anon')), isFalse);
    });

    test('repository text contains no common hard-coded secret formats', () {
      final secretPatterns = <RegExp>[
        RegExp(r'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
        RegExp(r'\bAKIA[0-9A-Z]{16}\b'),
        RegExp(r'\bgh[pousr]_[A-Za-z0-9]{30,}\b'),
        RegExp(r'\bsk-[A-Za-z0-9]{20,}\b'),
        RegExp(r'\bsb_secret_[A-Za-z0-9_-]{20,}\b'),
        RegExp(r'\beyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\b'),
      ];
      final textExtensions = <String>{
        '.dart',
        '.kt',
        '.java',
        '.swift',
        '.plist',
        '.xml',
        '.yaml',
        '.yml',
        '.json',
        '.jsonc',
        '.gradle',
        '.kts',
        '.html',
        '.js',
        '.ts',
        '.cpp',
        '.h',
        '.cc',
        '.cmake',
        '.txt',
        '.md',
        '.xcconfig',
        '.sql',
        '.toml',
        '.env',
        '.local',
        '.properties',
        '.conf',
        '.example',
      };
      final sourceFiles = Directory('.')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) {
            final path = file.path.replaceAll('\\', '/');
            if (path.startsWith('./.git/') ||
                path.startsWith('./.dart_tool/') ||
                path.startsWith('./build/') ||
                path.startsWith('./.pub/') ||
                path.contains('/node_modules/')) {
              return false;
            }
            final basename = path.split('/').last;
            final dot = path.lastIndexOf('.');
            final isEnvironmentFile =
                basename == '.env' || basename.startsWith('.env.');
            return isEnvironmentFile ||
                (dot >= 0 && textExtensions.contains(path.substring(dot)));
          });
      final findings = <String>[];

      for (final file in sourceFiles) {
        final source = file.readAsStringSync();
        for (final pattern in secretPatterns) {
          if (pattern.hasMatch(source)) {
            final matches = pattern.allMatches(source);
            final containsPrivilegedCredential = matches.any((match) {
              final value = match.group(0)!;
              if (value.startsWith('eyJ')) {
                return _jwtContainsPrivilegedRole(value);
              }
              return true;
            });
            if (containsPrivilegedCredential) findings.add(file.path);
          }
        }
      }

      expect(
        findings,
        isEmpty,
        reason:
            'Remove credentials from app source; load secrets securely at runtime.',
      );
    });

    test(
      'backend access uses configured Supabase client without raw HTTP clients',
      () {
        final prohibitedPatterns = <RegExp>[
          RegExp(r"""import\s+(?:'|")dart:io(?:'|")"""),
          RegExp(r"""import\s+(?:'|")package:http/"""),
          RegExp(r"""import\s+(?:'|")package:dio/"""),
          RegExp(r'\b(?:HttpClient|WebSocket|Dio)\s*\('),
        ];
        final dartFiles = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'));
        final findings = <String>[];

        for (final file in dartFiles) {
          final source = file.readAsStringSync();
          if (prohibitedPatterns.any((pattern) => pattern.hasMatch(source))) {
            findings.add(file.path);
          }
        }

        expect(
          findings,
          isEmpty,
          reason: 'Keep app network access in the backend client layer.',
        );

        final config = File(
          'lib/backend/backend_config.dart',
        ).readAsStringSync();
        final bootstrap = File(
          'lib/backend/backend_bootstrap.dart',
        ).readAsStringSync();
        expect(config, contains("String.fromEnvironment('SUPABASE_URL')"));
        expect(
          config,
          contains("String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY')"),
        );
        expect(bootstrap, contains('Supabase.initialize('));
      },
    );

    test('translation history inserts require recorded user opt-in', () {
      final migration = File(
        'supabase/migrations/20261208000100_backend_foundation.sql',
      ).readAsStringSync();
      expect(migration, contains('Users can create history when opted in'));
      expect(migration, contains('and save_translation_history'));
      expect(
        migration,
        isNot(contains('Users can update their own translation history')),
      );
    });

    test('every app table enables row-level security', () {
      final migration = File(
        'supabase/migrations/20261208000100_backend_foundation.sql',
      ).readAsStringSync();
      for (final table in [
        'profiles',
        'user_preferences',
        'signs',
        'saved_phrases',
        'translation_history',
      ]) {
        expect(
          migration,
          contains('alter table public.$table enable row level security;'),
          reason: '$table must have row-level security enabled',
        );
      }
    });

    test('private app records cascade with account deletion', () {
      final migration = File(
        'supabase/migrations/20261208000100_backend_foundation.sql',
      ).readAsStringSync();

      for (final tableDefinition in [
        RegExp(
          r'id uuid primary key references auth\.users \(id\) on delete cascade',
        ),
        RegExp(
          r'user_id uuid primary key references auth\.users \(id\) on delete cascade',
        ),
        RegExp(
          r'user_id uuid not null references auth\.users \(id\) on delete cascade',
        ),
      ]) {
        expect(tableDefinition.hasMatch(migration), isTrue);
      }
      for (final table in ['saved_phrases', 'translation_history']) {
        expect(
          RegExp(
            'create table public\\.$table \\(.*?user_id uuid not null references auth\\.users \\(id\\) on delete cascade',
            dotAll: true,
          ).hasMatch(migration),
          isTrue,
          reason: '$table must be removed with its owning account',
        );
      }
    });

    test('local secrets files are excluded from version control', () {
      final gitignore = File('.gitignore').readAsStringSync();
      expect(gitignore, contains('.env'));
      expect(gitignore, contains('!.env.example'));
      expect(gitignore, contains('supabase/.temp/'));
      expect(gitignore, contains('/node_modules/'));
    });

    test('anonymous dictionary reads are limited to published signs', () {
      final migration = File(
        'supabase/migrations/20261208000100_backend_foundation.sql',
      ).readAsStringSync();
      expect(
        migration,
        contains('grant select on public.signs to anon, authenticated;'),
      );
      expect(migration, contains('Anyone can read published signs'));
      expect(
        migration,
        contains('on public.signs for select to anon, authenticated'),
      );
      expect(migration, contains('using (published)'));
    });

    test('account deletion requires a verified user and server-side admin', () {
      final function = File(
        'supabase/functions/delete-account/index.ts',
      ).readAsStringSync();
      final config = File('supabase/config.toml').readAsStringSync();

      expect(function, contains("withSupabase({ auth: 'user' }"));
      expect(function, contains('ctx.userClaims?.id'));
      expect(
        function,
        contains('ctx.supabaseAdmin.auth.admin.deleteUser(userId)'),
      );
      expect(function, isNot(contains('request.json')));
      expect(function, isNot(contains('service_role')));
      expect(config, contains('[functions.delete-account]'));
      expect(config, contains('verify_jwt = true'));
    });

    test('native permissions match the prototype camera-only behavior', () {
      final androidManifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final iosInfoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      final translator = File(
        'lib/screens/translator_screen.dart',
      ).readAsStringSync();

      expect(androidManifest, contains('android.permission.CAMERA'));
      expect(
        androidManifest,
        isNot(contains('android.permission.RECORD_AUDIO')),
      );
      expect(androidManifest, contains('android.permission.INTERNET'));
      expect(
        androidManifest,
        isNot(contains('android:usesCleartextTraffic="true"')),
      );
      expect(iosInfoPlist, contains('<key>NSCameraUsageDescription</key>'));
      expect(iosInfoPlist, isNot(contains('NSMicrophoneUsageDescription')));
      expect(translator, contains('enableAudio: false'));
    });
  });
}

bool _jwtContainsPrivilegedRole(String token) {
  try {
    final payload = token.split('.')[1];
    final decoded = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(payload))),
    );
    return decoded is Map && decoded['role'] == 'service_role';
  } on FormatException {
    return false;
  }
}
