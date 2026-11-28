import 'package:flutter/foundation.dart';

import '../models/history_item.dart';
import '../models/recipe.dart';
import '../services/saved_service.dart';

/// Mengelola resep Bookmark dan Riwayat Memasak (`cooking_history`).
class SavedProvider extends ChangeNotifier {
  SavedProvider(this._savedService);

  final SavedService _savedService;

  List<RecipeMatch> _bookmarkedRecipes = <RecipeMatch>[];
  Set<String> _bookmarkedIds = <String>{};
  List<CookingHistoryItem> _historyItems = <CookingHistoryItem>[];
  bool _isLoading = false;
  String? _errorMessage;

  List<RecipeMatch> get bookmarkedRecipes => _bookmarkedRecipes;
  Set<String> get bookmarkedIds => _bookmarkedIds;
  List<CookingHistoryItem> get historyItems => _historyItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isBookmarked(String recipeId) => _bookmarkedIds.contains(recipeId);

  Future<void> loadSavedData(Set<String> pantryIds) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _savedService.fetchBookmarks(pantryIds),
        _savedService.fetchHistory(),
      ]);
      _bookmarkedRecipes = results[0] as List<RecipeMatch>;
      _bookmarkedIds = _bookmarkedRecipes.map((e) => e.id).toSet();
      _historyItems = results[1] as List<CookingHistoryItem>;
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar tersimpan dan riwayat masak.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleBookmark(String recipeId, Set<String> pantryIds) async {
    final wasBookmarked = _bookmarkedIds.contains(recipeId);
    final updatedIds = Set<String>.from(_bookmarkedIds);
    if (wasBookmarked) {
      updatedIds.remove(recipeId);
    } else {
      updatedIds.add(recipeId);
    }
    _bookmarkedIds = updatedIds;
    notifyListeners();

    try {
      if (wasBookmarked) {
        await _savedService.removeBookmark(recipeId);
      } else {
        await _savedService.addBookmark(recipeId);
      }
      _bookmarkedRecipes = await _savedService.fetchBookmarks(pantryIds);
      _bookmarkedIds = _bookmarkedRecipes.map((e) => e.id).toSet();
      notifyListeners();
      return true;
    } catch (_) {
      final reverted = Set<String>.from(_bookmarkedIds);
      if (wasBookmarked) {
        reverted.add(recipeId);
      } else {
        reverted.remove(recipeId);
      }
      _bookmarkedIds = reverted;
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAsCooked(String recipeId) async {
    try {
      await _savedService.recordCooking(recipeId);
      _historyItems = await _savedService.fetchHistory();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteHistoryItem(String historyId) async {
    final previous = List<CookingHistoryItem>.from(_historyItems);
    _historyItems = _historyItems.where((e) => e.id != historyId).toList();
    notifyListeners();

    try {
      await _savedService.deleteHistoryItem(historyId);
      return true;
    } catch (_) {
      _historyItems = previous;
      notifyListeners();
      return false;
    }
  }

  void clearSessionState() {
    _bookmarkedRecipes = <RecipeMatch>[];
    _bookmarkedIds = <String>{};
    _historyItems = <CookingHistoryItem>[];
    _errorMessage = null;
    notifyListeners();
  }
}
