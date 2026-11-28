import 'package:flutter_test/flutter_test.dart';
import 'package:snaprecipe/models/history_item.dart';
import 'package:snaprecipe/models/ingredient.dart';
import 'package:snaprecipe/models/recipe.dart';
import 'package:snaprecipe/models/user_profile.dart';

void main() {
  group('Ingredient model', () {
    test('parses category and falls back to pelengkap for unknown value', () {
      final protein = Ingredient.fromJson(<String, dynamic>{
        'id': 'ing-1',
        'name': 'Telur Ayam',
        'category': 'protein',
      });
      final unknown = Ingredient.fromJson(<String, dynamic>{
        'id': 'ing-2',
        'name': 'Lainnya',
        'category': 'tidak_dikenal',
      });

      expect(protein.category, IngredientCategory.protein);
      expect(protein.category.label, 'Protein');
      expect(unknown.category, IngredientCategory.pelengkap);
    });
  });

  group('RecipeMatch model', () {
    test('detects Mode Hemat Kos (<= 2 bahan utama) and Siap Masak', () {
      final hematKosReady = RecipeMatch.fromJson(<String, dynamic>{
        'id': 'rec-1',
        'title': 'Telur Dadar Krispi Anak Kos',
        'description': 'Menu cepat akhir bulan.',
        'image_url': null,
        'cook_time_minutes': 10,
        'servings': 1,
        'difficulty': 'mudah',
        'total_main': 2,
        'matched_main': 2,
        'missing_main': 0,
        'matched_optional': 1,
        'match_percentage': 100,
      });

      final regularPartial = RecipeMatch.fromJson(<String, dynamic>{
        'id': 'rec-2',
        'title': 'Ayam Tumis Saus Tiram',
        'description': 'Gurih manis.',
        'image_url': null,
        'cook_time_minutes': 20,
        'servings': 2,
        'difficulty': 'sedang',
        'total_main': 3,
        'matched_main': 2,
        'missing_main': 1,
        'matched_optional': 0,
        'match_percentage': 67,
      });

      expect(hematKosReady.isHematKos, isTrue);
      expect(hematKosReady.isReadyToCook, isTrue);
      expect(regularPartial.isHematKos, isFalse);
      expect(regularPartial.isReadyToCook, isFalse);
    });
  });

  group('RecipeDetail model', () {
    test('splits main vs optional ingredients and sorts steps ascending', () {
      final detail = RecipeDetail.fromJson(<String, dynamic>{
        'id': 'rec-1',
        'title': 'Nasi Goreng Kecap Hemat',
        'description': 'Simpel',
        'image_url': null,
        'cook_time_minutes': 12,
        'servings': 1,
        'difficulty': 'mudah',
        'recipe_ingredients': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'ri-1',
            'ingredient_id': 'ing-opt',
            'quantity_text': '1 butir',
            'is_optional': true,
            'ingredients': <String, dynamic>{
              'name': 'Telur Ayam',
              'category': 'protein',
            },
          },
          <String, dynamic>{
            'id': 'ri-2',
            'ingredient_id': 'ing-main',
            'quantity_text': '1 piring',
            'is_optional': false,
            'ingredients': <String, dynamic>{
              'name': 'Nasi Putih',
              'category': 'karbohidrat',
            },
          },
        ],
        'recipe_steps': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'st-2',
            'step_number': 2,
            'instruction': 'Tuang kecap manis.',
          },
          <String, dynamic>{
            'id': 'st-1',
            'step_number': 1,
            'instruction': 'Siapkan nasi dingin.',
          },
        ],
      });

      expect(detail.mainIngredients.length, 1);
      expect(detail.mainIngredients.first.ingredientName, 'Nasi Putih');
      expect(detail.optionalIngredients.length, 1);
      expect(detail.isHematKos, isTrue);
      expect(detail.steps.map((s) => s.stepNumber).toList(), <int>[1, 2]);
    });
  });

  group('CookingHistoryItem & UserProfile', () {
    test('parses history and builds user initials', () {
      final history = CookingHistoryItem.fromJson(<String, dynamic>{
        'id': 'hist-1',
        'recipe_id': 'rec-1',
        'cooked_at': '2026-11-26T05:30:00.000Z',
        'recipes': <String, dynamic>{
          'title': 'Tempe Orek Kecap Simpel',
          'image_url': null,
          'cook_time_minutes': 15,
        },
      });

      const profile = UserProfile(
        id: 'user-1',
        fullName: 'Budi Santoso',
        email: 'budi@example.com',
      );

      expect(history.recipeTitle, 'Tempe Orek Kecap Simpel');
      expect(history.cookTimeMinutes, 15);
      expect(profile.initials, 'BS');
    });
  });
}
