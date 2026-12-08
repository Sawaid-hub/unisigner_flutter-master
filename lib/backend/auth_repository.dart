import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication operations used by the app.
///
/// Keeping these calls out of widgets makes auth behavior easier to reuse and
/// test. The repository does not hold or log passwords.
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    AuthInput.validateEmail(email);
    AuthInput.validatePassword(password);

    final name = displayName?.trim();
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: name == null || name.isEmpty ? null : {'display_name': name},
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    AuthInput.validateEmail(email);
    AuthInput.validatePassword(password);
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  /// Permanently deletes the signed-in account through a server-side function.
  /// The function derives the account ID from the verified session; no account
  /// ID or privileged key is sent by the app.
  Future<void> deleteAccount() async {
    if (_client.auth.currentUser == null) {
      throw StateError('Sign in before deleting your account.');
    }

    await _client.functions.invoke('delete-account');
    // Deletion invalidates the remote session. Clear this device's local
    // session explicitly so the app returns to the signed-out state.
    await _client.auth.signOut();
  }

  Future<void> sendPasswordReset(String email, {String? redirectTo}) {
    AuthInput.validateEmail(email);
    return _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: redirectTo,
    );
  }

  Future<UserResponse> changePassword({
    required String newPassword,
    String? currentPassword,
  }) async {
    AuthInput.validatePassword(newPassword);
    final email = _client.auth.currentUser?.email;
    if (currentPassword != null &&
        currentPassword.isNotEmpty &&
        email != null) {
      await _client.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
    }
    return _client.auth.updateUser(UserAttributes(password: newPassword));
  }
}

/// Profile queries are scoped to the signed-in user and rely on database RLS
/// as the final access-control boundary.
class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>?> getMyProfile() async {
    if (_client.auth.currentUser == null) return null;
    return _client.from('profiles').select().maybeSingle();
  }

  Future<Map<String, dynamic>> updateMyDisplayName(String displayName) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in before updating your profile.');

    final normalizedName = ProfileInput.validateDisplayName(displayName);

    return _client
        .from('profiles')
        .update({'display_name': normalizedName})
        .eq('id', user.id)
        .select()
        .single();
  }

  Future<String> uploadMyAvatar(
    Uint8List bytes, {
    required String contentType,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Sign in before changing your picture.');
    const supportedTypes = {'image/jpeg', 'image/png', 'image/webp'};
    if (!supportedTypes.contains(contentType) || bytes.isEmpty) {
      throw const FormatException('Choose a JPEG, PNG, or WebP image.');
    }
    final path = '${user.id}/avatar';
    await _client.storage.from('avatars').uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: true),
    );
    final publicUrl = _client.storage.from('avatars').getPublicUrl(path);
    final avatarUrl = '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';
    await _client.auth.updateUser(
      UserAttributes(data: {'avatar_url': avatarUrl}),
    );
    return avatarUrl;
  }
}

class ProfileInput {
  ProfileInput._();

  static String validateDisplayName(String displayName) {
    final normalizedName = displayName.trim();
    if (normalizedName.isEmpty || normalizedName.length > 80) {
      throw const FormatException('Display name must be 1 to 80 characters.');
    }
    return normalizedName;
  }
}

/// Local checks provide clear feedback before sending credentials to Supabase.
class AuthInput {
  AuthInput._();

  static void validateEmail(String email) {
    final value = email.trim();
    final at = value.indexOf('@');
    if (at < 1 || at == value.length - 1 || value.contains(' ')) {
      throw const FormatException('Enter a valid email address.');
    }
  }

  static void validatePassword(String password) {
    if (password.length < 8) {
      throw const FormatException('Password must be at least 8 characters.');
    }
  }
}
