import 'package:flutter/foundation.dart';

import '../models/ingredient.dart';
import '../services/pantry_service.dart';

/// Mengelola daftar master bahan dan isi kulkas (`user_pantry`) pengguna.
class PantryProvider extends ChangeNotifier {
  PantryProvider(this._pantryService);

  final PantryService _pantryService;

  List<Ingredient> _allIngredients = <Ingredient>[];
  Set<String> _selectedIds = <String>{};
  IngredientCategory? _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Ingredient> get allIngredients => _allIngredients;
  Set<String> get selectedIds => _selectedIds;
  IngredientCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedCount => _selectedIds.length;

  /// Daftar bahan terfilter berdasarkan kategori dan kata kunci pencarian.
  List<Ingredient> get filteredIngredients {
    final query = _searchQuery.trim().toLowerCase();
    return _allIngredients.where((item) {
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      final matchesSearch =
          query.isEmpty || item.name.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> loadPantry() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _pantryService.fetchAllIngredients(),
        _pantryService.fetchUserPantryIds(),
      ]);
      _allIngredients = results[0] as List<Ingredient>;
      _selectedIds = results[1] as Set<String>;
    } catch (_) {
      _errorMessage = 'Gagal memuat data bahan kulkas. Tarik ke bawah untuk mencoba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(IngredientCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Menambah atau menghapus bahan dari kulkas dengan pembaruan optimistik.
  Future<bool> toggleIngredient(String ingredientId) async {
    final wasSelected = _selectedIds.contains(ingredientId);
    final updated = Set<String>.from(_selectedIds);
    if (wasSelected) {
      updated.remove(ingredientId);
    } else {
      updated.add(ingredientId);
    }
    _selectedIds = updated;
    notifyListeners();

    try {
      if (wasSelected) {
        await _pantryService.removePantryItem(ingredientId);
      } else {
        await _pantryService.addPantryItem(ingredientId);
      }
      return true;
    } catch (_) {
      // Kembalikan state jika permintaan ke Supabase gagal.
      final reverted = Set<String>.from(_selectedIds);
      if (wasSelected) {
        reverted.add(ingredientId);
      } else {
        reverted.remove(ingredientId);
      }
      _selectedIds = reverted;
      notifyListeners();
      return false;
    }
  }

  void clearSessionState() {
    _selectedIds = <String>{};
    _selectedCategory = null;
    _searchQuery = '';
    _errorMessage = null;
    notifyListeners();
  }
}
