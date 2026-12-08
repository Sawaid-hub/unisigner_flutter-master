import 'package:flutter_test/flutter_test.dart';
import 'package:unisigner_flutter/backend/backend_bootstrap.dart';
import 'package:unisigner_flutter/backend/backend_config.dart';

void main() {
  group('initializeBackend', () {
    test('keeps demo mode offline without initializing Supabase', () async {
      var initialized = false;

      final connected = await initializeBackend(
        config: const BackendConfig(url: '', publishableKey: ''),
        initialize: ({required url, required publishableKey}) async {
          initialized = true;
        },
      );

      expect(connected, isFalse);
      expect(initialized, isFalse);
    });

    test('passes normalized public configuration to Supabase', () async {
      String? initializedUrl;
      String? initializedKey;

      final connected = await initializeBackend(
        config: const BackendConfig(
          url: ' https://example.supabase.co ',
          publishableKey: ' public-key ',
        ),
        initialize: ({required url, required publishableKey}) async {
          initializedUrl = url;
          initializedKey = publishableKey;
        },
      );

      expect(connected, isTrue);
      expect(initializedUrl, 'https://example.supabase.co');
      expect(initializedKey, 'public-key');
    });

    test('rejects incomplete configuration before initialization', () async {
      var initialized = false;

      await expectLater(
        initializeBackend(
          config: const BackendConfig(
            url: 'https://example.supabase.co',
            publishableKey: '',
          ),
          initialize: ({required url, required publishableKey}) async {
            initialized = true;
          },
        ),
        throwsFormatException,
      );
      expect(initialized, isFalse);
    });
  });
}
