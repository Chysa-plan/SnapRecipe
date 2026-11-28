import 'ingredient.dart';

/// Ringkasan resep hasil pencocokan RPC `match_recipes`.
class RecipeMatch {
  const RecipeMatch({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.totalMain,
    required this.matchedMain,
    required this.missingMain,
    required this.matchedOptional,
    required this.matchPercentage,
  });

  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty;
  final int totalMain;
  final int matchedMain;
  final int missingMain;
  final int matchedOptional;
  final int matchPercentage;

  /// Mode Hemat Kos: resep dengan maksimal 2 bahan utama.
  bool get isHematKos => totalMain > 0 && totalMain <= 2;

  /// Resep siap dimasak jika seluruh bahan utama tersedia di kulkas.
  bool get isReadyToCook => totalMain > 0 && missingMain == 0;

  factory RecipeMatch.fromJson(Map<String, dynamic> json) {
    return RecipeMatch(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      imageUrl: json['image_url'] as String?,
      cookTimeMinutes: (json['cook_time_minutes'] as num?)?.toInt() ?? 15,
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      difficulty: (json['difficulty'] as String?) ?? 'mudah',
      totalMain: (json['total_main'] as num?)?.toInt() ?? 0,
      matchedMain: (json['matched_main'] as num?)?.toInt() ?? 0,
      missingMain: (json['missing_main'] as num?)?.toInt() ?? 0,
      matchedOptional: (json['matched_optional'] as num?)?.toInt() ?? 0,
      matchPercentage: (json['match_percentage'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Bahan yang dibutuhkan dalam satu resep beserta takaran dan status opsional.
class RecipeIngredient {
  const RecipeIngredient({
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.category,
    required this.quantityText,
    required this.isOptional,
  });

  final String id;
  final String ingredientId;
  final String ingredientName;
  final IngredientCategory category;
  final String quantityText;
  final bool isOptional;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    final ingredientMap = json['ingredients'] as Map<String, dynamic>?;
    return RecipeIngredient(
      id: json['id'] as String,
      ingredientId: json['ingredient_id'] as String,
      ingredientName: (ingredientMap?['name'] as String?) ?? 'Bahan',
      category: IngredientCategory.fromString(
        (ingredientMap?['category'] as String?) ?? 'pelengkap',
      ),
      quantityText: (json['quantity_text'] as String?) ?? '',
      isOptional: (json['is_optional'] as bool?) ?? false,
    );
  }
}

/// Satu langkah instruksi memasak.
class RecipeStep {
  const RecipeStep({
    required this.id,
    required this.stepNumber,
    required this.instruction,
  });

  final String id;
  final int stepNumber;
  final String instruction;

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      id: json['id'] as String,
      stepNumber: (json['step_number'] as num).toInt(),
      instruction: json['instruction'] as String,
    );
  }
}

/// Detail lengkap resep untuk halaman panduan memasak.
class RecipeDetail {
  const RecipeDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;

  List<RecipeIngredient> get mainIngredients =>
      ingredients.where((item) => !item.isOptional).toList();

  List<RecipeIngredient> get optionalIngredients =>
      ingredients.where((item) => item.isOptional).toList();

  bool get isHematKos =>
      mainIngredients.isNotEmpty && mainIngredients.length <= 2;

  factory RecipeDetail.fromJson(Map<String, dynamic> json) {
    final rawIngredients =
        (json['recipe_ingredients'] as List<dynamic>?) ?? <dynamic>[];
    final rawSteps = (json['recipe_steps'] as List<dynamic>?) ?? <dynamic>[];

    final parsedIngredients = rawIngredients
        .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) {
        if (a.isOptional != b.isOptional) {
          return a.isOptional ? 1 : -1;
        }
        return a.ingredientName.compareTo(b.ingredientName);
      });

    final parsedSteps = rawSteps
        .map((e) => RecipeStep.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.stepNumber.compareTo(b.stepNumber));

    return RecipeDetail(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      imageUrl: json['image_url'] as String?,
      cookTimeMinutes: (json['cook_time_minutes'] as num?)?.toInt() ?? 15,
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      difficulty: (json['difficulty'] as String?) ?? 'mudah',
      ingredients: parsedIngredients,
      steps: parsedSteps,
    );
  }
}
