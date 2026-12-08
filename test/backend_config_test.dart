import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unisigner_flutter/backend/backend_config.dart';

void main() {
  group('BackendConfig', () {
    test('allows demo mode when both values are empty', () {
      const config = BackendConfig(url: '', publishableKey: '  ');

      expect(config.isDemoMode, isTrue);
      expect(config.isConfigured, isFalse);
      expect(config.validate, returnsNormally);
    });

    test('accepts a complete HTTPS configuration and trims whitespace', () {
      const config = BackendConfig(
        url: ' https://example.supabase.co ',
        publishableKey: ' public-key ',
      );

      expect(config.isConfigured, isTrue);
      expect(config.normalizedUrl, 'https://example.supabase.co');
      expect(config.normalizedPublishableKey, 'public-key');
      expect(config.validate, returnsNormally);
    });

    test('rejects a partial configuration', () {
      const config = BackendConfig(
        url: 'https://example.supabase.co',
        publishableKey: '',
      );

      expect(config.validate, throwsFormatException);
    });

    test('rejects a URL without an HTTP scheme and host', () {
      const config = BackendConfig(
        url: 'example.supabase.co',
        publishableKey: 'public-key',
      );

      expect(config.validate, throwsFormatException);
    });

    test('allows plain HTTP only for a local backend', () {
      const localConfig = BackendConfig(
        url: 'http://127.0.0.1:54321',
        publishableKey: 'local-key',
      );
      const remoteConfig = BackendConfig(
        url: 'http://api.example.com',
        publishableKey: 'public-key',
      );

      expect(localConfig.validate, returnsNormally);
      expect(remoteConfig.validate, throwsFormatException);
    });

    test('rejects URL credentials, query parameters, and fragments', () {
      const credentialUrl = BackendConfig(
        url: 'https://user:password@example.supabase.co',
        publishableKey: 'public-key',
      );
      const queryUrl = BackendConfig(
        url: 'https://example.supabase.co?key=value',
        publishableKey: 'public-key',
      );
      const fragmentUrl = BackendConfig(
        url: 'https://example.supabase.co#fragment',
        publishableKey: 'public-key',
      );

      expect(credentialUrl.validate, throwsFormatException);
      expect(queryUrl.validate, throwsFormatException);
      expect(fragmentUrl.validate, throwsFormatException);
    });

    test('rejects modern secret and legacy service-role keys', () {
      String legacyTokenFor(String role) {
        final payload = base64Url
            .encode(utf8.encode(jsonEncode({'role': role})))
            .replaceAll('=', '');
        return 'eyJheader.$payload.signature';
      }

      const modernSecret = BackendConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_secret_example-secret',
      );
      final legacyServiceRole = BackendConfig(
        url: 'https://example.supabase.co',
        publishableKey: legacyTokenFor('service_role'),
      );
      final legacyAnon = BackendConfig(
        url: 'https://example.supabase.co',
        publishableKey: legacyTokenFor('anon'),
      );

      expect(modernSecret.validate, throwsFormatException);
      expect(legacyServiceRole.validate, throwsFormatException);
      expect(legacyAnon.validate, returnsNormally);
    });
  });
}
