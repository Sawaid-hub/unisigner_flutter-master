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
