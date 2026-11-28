import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/recipe.dart';

/// Layanan pencocokan resep (RPC `match_recipes`) dan pengambilan detail resep.
class RecipeService {
  RecipeService(this._client);

  final SupabaseClient _client;

  Future<List<RecipeMatch>> matchRecipes({
    required bool hematKosOnly,
    String? search,
  }) async {
    final cleanedSearch =
        (search != null && search.trim().isNotEmpty) ? search.trim() : null;

    final response = await _client.rpc(
      'match_recipes',
      params: <String, dynamic>{
        'p_hemat_kos': hematKosOnly,
        'p_search': cleanedSearch,
      },
    );

    return (response as List<dynamic>)
        .map((row) => RecipeMatch.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<RecipeDetail> fetchRecipeDetail(String recipeId) async {
    final response = await _client
        .from('recipes')
        .select('''
          id,
          title,
          description,
          image_url,
          cook_time_minutes,
          servings,
          difficulty,
          recipe_ingredients(
            id,
            ingredient_id,
            quantity_text,
            is_optional,
            ingredients(name, category)
          ),
          recipe_steps(
            id,
            step_number,
            instruction
          )
        ''')
        .eq('id', recipeId)
        .single();

    return RecipeDetail.fromJson(response);
  }
}
