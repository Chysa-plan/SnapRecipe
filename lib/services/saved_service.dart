import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/history_item.dart';
import '../models/recipe.dart';

/// Layanan pengelolaan `bookmarks` dan `cooking_history` pengguna.
class SavedService {
  SavedService(this._client);

  final SupabaseClient _client;

  String get _userId {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Pengguna belum masuk.');
    }
    return uid;
  }

  Future<List<RecipeMatch>> fetchBookmarks(Set<String> pantryIds) async {
    final response = await _client
        .from('bookmarks')
        .select('''
          recipe_id,
          created_at,
          recipes(
            id,
            title,
            description,
            image_url,
            cook_time_minutes,
            servings,
            difficulty,
            recipe_ingredients(ingredient_id, is_optional)
          )
        ''')
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    final results = <RecipeMatch>[];
    for (final raw in response as List<dynamic>) {
      final row = raw as Map<String, dynamic>;
      final recipeMap = row['recipes'] as Map<String, dynamic>?;
      if (recipeMap == null) continue;

      final ingredients =
          (recipeMap['recipe_ingredients'] as List<dynamic>?) ?? <dynamic>[];
      int totalMain = 0;
      int matchedMain = 0;
      int matchedOptional = 0;

      for (final ingRaw in ingredients) {
        final ing = ingRaw as Map<String, dynamic>;
        final isOptional = (ing['is_optional'] as bool?) ?? false;
        final ingredientId = ing['ingredient_id'] as String;
        final owned = pantryIds.contains(ingredientId);

        if (isOptional) {
          if (owned) matchedOptional++;
        } else {
          totalMain++;
          if (owned) matchedMain++;
        }
      }

      final missingMain = totalMain - matchedMain;
      final matchPercentage = totalMain == 0
          ? 0
          : ((matchedMain / totalMain) * 100).round();

      results.add(
        RecipeMatch(
          id: recipeMap['id'] as String,
          title: recipeMap['title'] as String,
          description: (recipeMap['description'] as String?) ?? '',
          imageUrl: recipeMap['image_url'] as String?,
          cookTimeMinutes:
              (recipeMap['cook_time_minutes'] as num?)?.toInt() ?? 15,
          servings: (recipeMap['servings'] as num?)?.toInt() ?? 1,
          difficulty: (recipeMap['difficulty'] as String?) ?? 'mudah',
          totalMain: totalMain,
          matchedMain: matchedMain,
          missingMain: missingMain < 0 ? 0 : missingMain,
          matchedOptional: matchedOptional,
          matchPercentage: matchPercentage,
        ),
      );
    }
    return results;
  }

  Future<void> addBookmark(String recipeId) async {
    await _client.from('bookmarks').upsert(<String, dynamic>{
      'user_id': _userId,
      'recipe_id': recipeId,
    });
  }

  Future<void> removeBookmark(String recipeId) async {
    await _client
        .from('bookmarks')
        .delete()
        .eq('user_id', _userId)
        .eq('recipe_id', recipeId);
  }

  Future<List<CookingHistoryItem>> fetchHistory() async {
    final response = await _client
        .from('cooking_history')
        .select('''
          id,
          recipe_id,
          cooked_at,
          recipes(title, image_url, cook_time_minutes)
        ''')
        .eq('user_id', _userId)
        .order('cooked_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => CookingHistoryItem.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<void> recordCooking(String recipeId) async {
    await _client.from('cooking_history').insert(<String, dynamic>{
      'user_id': _userId,
      'recipe_id': recipeId,
    });
  }

  Future<void> deleteHistoryItem(String historyId) async {
    await _client
        .from('cooking_history')
        .delete()
        .eq('id', historyId)
        .eq('user_id', _userId);
  }
}
