/// Catatan riwayat memasak dari tabel `cooking_history`.
class CookingHistoryItem {
  const CookingHistoryItem({
    required this.id,
    required this.recipeId,
    required this.recipeTitle,
    required this.imageUrl,
    required this.cookTimeMinutes,
    required this.cookedAt,
  });

  final String id;
  final String recipeId;
  final String recipeTitle;
  final String? imageUrl;
  final int cookTimeMinutes;
  final DateTime cookedAt;

  factory CookingHistoryItem.fromJson(Map<String, dynamic> json) {
    final recipeMap = json['recipes'] as Map<String, dynamic>?;
    return CookingHistoryItem(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      recipeTitle: (recipeMap?['title'] as String?) ?? 'Resep',
      imageUrl: recipeMap?['image_url'] as String?,
      cookTimeMinutes:
          (recipeMap?['cook_time_minutes'] as num?)?.toInt() ?? 15,
      cookedAt: DateTime.parse(json['cooked_at'] as String).toLocal(),
    );
  }
}
