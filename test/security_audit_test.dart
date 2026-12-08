import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('prototype privacy and security checks', () {
    test('application source contains no common hard-coded secret formats', () {
      final secretPatterns = <RegExp>[
        RegExp(r'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
        RegExp(r'\bAKIA[0-9A-Z]{16}\b'),
        RegExp(r'\bgh[pousr]_[A-Za-z0-9]{30,}\b'),
        RegExp(r'\bsk-[A-Za-z0-9]{20,}\b'),
      ];
      final textExtensions = <String>{
        '.dart', '.kt', '.java', '.swift', '.plist', '.xml', '.yaml', '.yml',
        '.json', '.gradle', '.kts', '.html', '.js', '.ts', '.cpp', '.h',
        '.cc', '.cmake', '.txt', '.md', '.xcconfig',
      };
      final sourceFiles = Directory('.')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) {
        final path = file.path.replaceAll('\\', '/');
        if (path.startsWith('./.git/') ||
            path.startsWith('./.dart_tool/') ||
            path.startsWith('./build/') ||
            path.startsWith('./.pub/')) {
          return false;
        }
        final dot = path.lastIndexOf('.');
        return dot >= 0 && textExtensions.contains(path.substring(dot));
      });
      final findings = <String>[];

      for (final file in sourceFiles) {
        final source = file.readAsStringSync();
        for (final pattern in secretPatterns) {
          if (pattern.hasMatch(source)) {
            findings.add(file.path);
          }
        }
      }

      expect(findings, isEmpty, reason: 'Remove credentials from app source; load secrets securely at runtime.');
    });

    test('prototype has no outbound network client or hard-coded endpoint', () {
      final prohibitedPatterns = <RegExp>[
        RegExp(r"""import\s+(?:'|")dart:io(?:'|")"""),
        RegExp(r"""import\s+(?:'|")package:http/"""),
        RegExp(r"""import\s+(?:'|")package:dio/"""),
        RegExp(r'\b(?:HttpClient|WebSocket|Dio)\s*\('),
        RegExp(r'https?://[A-Za-z0-9.-]+\.[A-Za-z]{2,}'),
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

      expect(findings, isEmpty, reason: 'Review every network connection and keep service credentials off-device.');
    });

    test('native permissions match the prototype camera-only behavior', () {
      final androidManifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final iosInfoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      final translator = File('lib/screens/translator_screen.dart').readAsStringSync();

      expect(androidManifest, contains('android.permission.CAMERA'));
      expect(androidManifest, isNot(contains('android.permission.RECORD_AUDIO')));
      expect(androidManifest, isNot(contains('android.permission.INTERNET')));
      expect(androidManifest, isNot(contains('android:usesCleartextTraffic="true"')));
      expect(iosInfoPlist, contains('<key>NSCameraUsageDescription</key>'));
      expect(iosInfoPlist, isNot(contains('NSMicrophoneUsageDescription')));
      expect(translator, contains('enableAudio: false'));
    });
  });
}
