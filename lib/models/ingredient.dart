/// Kategori bahan makanan di pantry SnapRecipe.
enum IngredientCategory {
  protein('protein', 'Protein'),
  karbohidrat('karbohidrat', 'Karbohidrat'),
  sayuran('sayuran', 'Sayuran'),
  bumbu('bumbu', 'Bumbu'),
  pelengkap('pelengkap', 'Pelengkap');

  const IngredientCategory(this.value, this.label);

  final String value;
  final String label;

  static IngredientCategory fromString(String raw) {
    return IngredientCategory.values.firstWhere(
      (cat) => cat.value == raw.toLowerCase().trim(),
      orElse: () => IngredientCategory.pelengkap,
    );
  }
}

/// Representasi master bahan makanan dari tabel `ingredients`.
class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
  });

  final String id;
  final String name;
  final IngredientCategory category;

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: IngredientCategory.fromString(
        (json['category'] as String?) ?? 'pelengkap',
      ),
    );
  }
}
