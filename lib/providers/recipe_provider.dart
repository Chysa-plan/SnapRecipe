import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';

/// Mengelola rekomendasi resep dari RPC `match_recipes` dan filter Mode Hemat Kos.
class RecipeProvider extends ChangeNotifier {
  RecipeProvider(this._recipeService);

  final RecipeService _recipeService;

  List<RecipeMatch> _recipes = <RecipeMatch>[];
  bool _hematKosOnly = false;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<RecipeMatch> get recipes => _recipes;
  bool get hematKosOnly => _hematKosOnly;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadRecommendations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recipes = await _recipeService.matchRecipes(
        hematKosOnly: _hematKosOnly,
        search: _searchQuery,
      );
    } catch (_) {
      _errorMessage =
          'Gagal memuat rekomendasi resep. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleHematKos() async {
    _hematKosOnly = !_hematKosOnly;
    await loadRecommendations();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await loadRecommendations();
  }

  Future<RecipeDetail> fetchDetail(String recipeId) {
    return _recipeService.fetchRecipeDetail(recipeId);
  }

  void clearSessionState() {
    _recipes = <RecipeMatch>[];
    _hematKosOnly = false;
    _searchQuery = '';
    _errorMessage = null;
    notifyListeners();
  }
}
