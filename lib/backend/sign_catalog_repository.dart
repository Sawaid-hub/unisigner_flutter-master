import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/types.dart';

abstract interface class SignCatalogStore {
  Future<List<SignEntry>> listPublished(String languageCode);
}

/// Reads reviewed, published dictionary items. Draft signs are never exposed
/// to the app client.
class SignCatalogRepository implements SignCatalogStore {
  SignCatalogRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<SignEntry>> listPublished(String languageCode) async {
    final language = languageCode.trim().toLowerCase();
    if (language.isEmpty || language.length > 12) {
      throw const FormatException('A valid sign language code is required.');
    }
    final rows = await _client
        .from('signs')
        .select('id, term, category, difficulty, description, media_path')
        .eq('language_code', language)
        .eq('published', true)
        .order('term');
    return rows.map(SignEntry.fromRow).toList(growable: false);
  }
}

abstract interface class SignFavoriteStore {
  Future<Set<String>> listMine();
  Future<void> setFavorite(String signId, bool isFavorite);
}

class SignFavoriteRepository implements SignFavoriteStore {
  SignFavoriteRepository(this._client);

  final SupabaseClient _client;

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw StateError('Sign in to save sign favorites.');
    return userId;
  }

  @override
  Future<Set<String>> listMine() async {
    final userId = _requireUserId();
    final rows = await _client
        .from('sign_favorites')
        .select('sign_id')
        .eq('user_id', userId);
    return rows.map((row) => row['sign_id'] as String).toSet();
  }

  @override
  Future<void> setFavorite(String signId, bool isFavorite) async {
    final userId = _requireUserId();
    final normalizedId = signId.trim();
    if (normalizedId.isEmpty) {
      throw const FormatException('Sign ID is required.');
    }
    if (isFavorite) {
      await _client.from('sign_favorites').upsert(
        {'user_id': userId, 'sign_id': normalizedId},
        onConflict: 'user_id,sign_id',
        ignoreDuplicates: true,
      );
    } else {
      await _client
          .from('sign_favorites')
          .delete()
          .eq('user_id', userId)
          .eq('sign_id', normalizedId);
    }
  }
}
