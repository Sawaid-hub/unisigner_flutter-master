import 'dart:convert';

class BackendConfig {
  const BackendConfig({required this.url, required this.publishableKey});

  static const fromEnvironment = BackendConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  final String url;
  final String publishableKey;

  String get normalizedUrl => url.trim();
  String get normalizedPublishableKey => publishableKey.trim();

  bool get hasAnyConfiguration =>
      normalizedUrl.isNotEmpty || normalizedPublishableKey.isNotEmpty;

  bool get isConfigured =>
      normalizedUrl.isNotEmpty && normalizedPublishableKey.isNotEmpty;

  bool get isDemoMode => !hasAnyConfiguration;

  void validate() {
    if (!hasAnyConfiguration) return;

    if (!isConfigured) {
      throw const FormatException(
        'Set both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY, or leave both unset to run in demo mode.',
      );
    }

    if (_isPrivilegedKey(normalizedPublishableKey)) {
      throw const FormatException(
        'SUPABASE_PUBLISHABLE_KEY must be a publishable or legacy anon key, never a secret or service-role key.',
      );
    }

    final uri = Uri.tryParse(normalizedUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw const FormatException(
        'SUPABASE_URL must be a valid http or https URL.',
      );
    }

    final localHosts = {'localhost', '127.0.0.1', '::1'};
    if ((uri.scheme == 'http' && !localHosts.contains(uri.host)) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'Use HTTPS for remote backends, and do not include credentials, query parameters, or fragments in SUPABASE_URL.',
      );
    }
  }

  static bool _isPrivilegedKey(String key) {
    if (key.startsWith('sb_secret_')) return true;

    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final decodedPayload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return decodedPayload is Map && decodedPayload['role'] == 'service_role';
    } on FormatException {
      return false;
    }
  }
}
