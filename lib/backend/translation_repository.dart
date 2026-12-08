import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/types.dart';

class UserPreferences {
  const UserPreferences({
    this.darkMode = false,
    this.saveTranslationHistory = false,
    this.shareAnalytics = false,
  });

  final bool darkMode;
  final bool saveTranslationHistory;
  final bool shareAnalytics;

  factory UserPreferences.fromRow(Map<String, dynamic>? row) {
    if (row == null) return const UserPreferences();
    return UserPreferences(
      darkMode: row['dark_mode'] as bool? ?? false,
      saveTranslationHistory: row['save_translation_history'] as bool? ?? false,
      shareAnalytics: row['share_analytics'] as bool? ?? false,
    );
  }
}

abstract interface class UserPreferencesStore {
  Future<UserPreferences?> getMine();
  Future<void> setDarkMode(bool value);
  Future<void> setSaveTranslationHistory(bool value);
  Future<void> setShareAnalytics(bool value);
}

class UserPreferencesRepository implements UserPreferencesStore {
  UserPreferencesRepository(this._client);

  final SupabaseClient _client;

  String _requireUserId() {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw StateError('Sign in before saving preferences.');
    return id;
  }

  @override
  Future<UserPreferences?> getMine() async {
    if (_client.auth.currentUser == null) return null;
    final row = await _client
        .from('user_preferences')
        .select('dark_mode, save_translation_history, share_analytics')
        .maybeSingle();
    return row == null ? null : UserPreferences.fromRow(row);
  }

  @override
  Future<void> setDarkMode(bool value) => _setPreference('dark_mode', value);

  @override
  Future<void> setSaveTranslationHistory(bool value) =>
      _setPreference('save_translation_history', value);

  @override
  Future<void> setShareAnalytics(bool value) =>
      _setPreference('share_analytics', value);

  Future<void> _setPreference(String column, bool value) async {
    final userId = _requireUserId();
    await _client.from('user_preferences').upsert({
      'user_id': userId,
      column: value,
    }, onConflict: 'user_id');
  }
}

abstract interface class TranslationHistoryStore {
  Future<List<Message>> listMine();
  Future<void> create(Message message);
  Future<void> clearMine();
}

/// Stores translation text and mode only. Camera frames and source media are
/// deliberately not included in the database payload.
class TranslationHistoryRepository implements TranslationHistoryStore {
  TranslationHistoryRepository(this._client);

  final SupabaseClient _client;

  String _requireUserId() {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw StateError('Sign in before using translation history.');
    }
    return id;
  }

  @override
  Future<List<Message>> listMine() async {
    final userId = _requireUserId();
    final rows = await _client
        .from('translation_history')
        .select('id, result_text, language_code, source_mode, created_at')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<void> create(Message message) async {
    final userId = _requireUserId();
    final result = TranslationHistoryInput.validateResult(message.translation);
    await _client.from('translation_history').insert({
      'user_id': userId,
      'result_text': result,
      'language_code': message.language.name,
      'source_mode': message.mode.name,
    });
  }

  @override
  Future<void> clearMine() async {
    final userId = _requireUserId();
    await _client.from('translation_history').delete().eq('user_id', userId);
  }

  static Message _fromRow(Map<String, dynamic> row) {
    final languageCode = row['language_code'] as String? ?? 'psl';
    final language = SignLanguage.values.where(
      (item) => item.name == languageCode,
    );
    final modeName = row['source_mode'] as String?;
    final mode = TranslationMode.values.where((item) => item.name == modeName);
    return Message(
      id: row['id'] as String,
      type: modeName == TranslationMode.deafToHearing.name ? 'sign' : 'text',
      content: '',
      translation: row['result_text'] as String,
      timestamp: DateTime.parse(row['created_at'] as String),
      mode: mode.isEmpty ? TranslationMode.deafToHearing : mode.first,
      language: language.isEmpty ? SignLanguage.psl : language.first,
    );
  }
}

class TranslationHistoryInput {
  TranslationHistoryInput._();

  static String validateResult(String value) {
    final result = value.trim();
    if (result.isEmpty || result.length > 1000) {
      throw const FormatException('Translation must be 1 to 1000 characters.');
    }
    return result;
  }
}
