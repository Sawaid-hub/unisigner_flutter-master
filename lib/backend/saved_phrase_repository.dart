import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/types.dart';

abstract interface class SavedPhraseStore {
  Future<List<SavedPhrase>> listMine();
  Future<SavedPhrase> create(String phrase, String category);
  Future<SavedPhrase> setFavorite(String id, bool isFavorite);
  Future<void> delete(String id);
}

/// Supabase implementation for the current user's saved phrases.
///
/// Queries include the user's ID and the database also enforces ownership with
/// RLS. This keeps authorization safe even if client-side code is changed.
class SavedPhraseRepository implements SavedPhraseStore {
  SavedPhraseRepository(this._client);

  final SupabaseClient _client;

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Sign in before using saved phrases.');
    }
    return userId;
  }

  @override
  Future<List<SavedPhrase>> listMine() async {
    final userId = _requireUserId();
    final rows = await _client
        .from('saved_phrases')
        .select('id, phrase, category, is_favorite')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<SavedPhrase> create(String phrase, String category) async {
    final userId = _requireUserId();
    final normalizedPhrase = SavedPhraseInput.validatePhrase(phrase);
    final normalizedCategory = SavedPhraseInput.normalizeCategory(category);
    final row = await _client
        .from('saved_phrases')
        .insert({
          'user_id': userId,
          'phrase': normalizedPhrase,
          'category': normalizedCategory,
          'is_favorite': false,
        })
        .select('id, phrase, category, is_favorite')
        .single();
    return _fromRow(row);
  }

  @override
  Future<SavedPhrase> setFavorite(String id, bool isFavorite) async {
    final userId = _requireUserId();
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw const FormatException('Saved phrase ID is required.');
    }
    final row = await _client
        .from('saved_phrases')
        .update({'is_favorite': isFavorite})
        .eq('id', normalizedId)
        .eq('user_id', userId)
        .select('id, phrase, category, is_favorite')
        .single();
    return _fromRow(row);
  }

  @override
  Future<void> delete(String id) async {
    final userId = _requireUserId();
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw const FormatException('Saved phrase ID is required.');
    }
    await _client
        .from('saved_phrases')
        .delete()
        .eq('id', normalizedId)
        .eq('user_id', userId);
  }

  static SavedPhrase _fromRow(Map<String, dynamic> row) => SavedPhrase(
    id: row['id'] as String,
    phrase: row['phrase'] as String,
    category: row['category'] as String,
    isFavorite: row['is_favorite'] as bool? ?? false,
  );
}

class SavedPhraseInput {
  SavedPhraseInput._();

  static String validatePhrase(String phrase) {
    final normalized = phrase.trim();
    if (normalized.isEmpty || normalized.length > 1000) {
      throw const FormatException('Phrase must be 1 to 1000 characters.');
    }
    return normalized;
  }

  static String normalizeCategory(String category) {
    final normalized = category.trim();
    if (normalized.length > 100) {
      throw const FormatException('Category must be 100 characters or fewer.');
    }
    return normalized.isEmpty ? 'General' : normalized;
  }
}
