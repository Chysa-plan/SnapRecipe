import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ingredient.dart';

/// Layanan pembacaan master bahan dan sinkronisasi isi kulkas (`user_pantry`).
class PantryService {
  PantryService(this._client);

  final SupabaseClient _client;

  String get _userId {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Pengguna belum masuk.');
    }
    return uid;
  }

  Future<List<Ingredient>> fetchAllIngredients() async {
    final response = await _client
        .from('ingredients')
        .select('id, name, category')
        .order('name', ascending: true);

    return (response as List<dynamic>)
        .map((row) => Ingredient.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Set<String>> fetchUserPantryIds() async {
    final response = await _client
        .from('user_pantry')
        .select('ingredient_id')
        .eq('user_id', _userId);

    return (response as List<dynamic>)
        .map((row) => (row as Map<String, dynamic>)['ingredient_id'] as String)
        .toSet();
  }

  Future<void> addPantryItem(String ingredientId) async {
    await _client.from('user_pantry').upsert(<String, dynamic>{
      'user_id': _userId,
      'ingredient_id': ingredientId,
    });
  }

  Future<void> removePantryItem(String ingredientId) async {
    await _client
        .from('user_pantry')
        .delete()
        .eq('user_id', _userId)
        .eq('ingredient_id', ingredientId);
  }
}
