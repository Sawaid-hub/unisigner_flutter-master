import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_config.dart';

typedef SupabaseBackendInitializer =
    Future<void> Function({
      required String url,
      required String publishableKey,
    });

Future<void> initializeBackend({
  BackendConfig config = BackendConfig.fromEnvironment,
  SupabaseBackendInitializer? initialize,
}) async {
  config.validate();

  final initializeClient = initialize ?? _initializeSupabase;
  await initializeClient(
    url: config.normalizedUrl,
    publishableKey: config.normalizedPublishableKey,
  );
}

Future<void> _initializeSupabase({
  required String url,
  required String publishableKey,
}) => Supabase.initialize(url: url, publishableKey: publishableKey);
