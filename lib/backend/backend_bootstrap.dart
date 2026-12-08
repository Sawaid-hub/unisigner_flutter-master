import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_config.dart';

typedef SupabaseBackendInitializer =
    Future<void> Function({
      required String url,
      required String publishableKey,
    });

Future<bool> initializeBackend({
  BackendConfig config = BackendConfig.fromEnvironment,
  SupabaseBackendInitializer? initialize,
}) async {
  config.validate();
  if (config.isDemoMode) return false;

  final initializeClient = initialize ?? _initializeSupabase;
  await initializeClient(
    url: config.normalizedUrl,
    publishableKey: config.normalizedPublishableKey,
  );
  return true;
}

Future<void> _initializeSupabase({
  required String url,
  required String publishableKey,
}) => Supabase.initialize(url: url, publishableKey: publishableKey);
