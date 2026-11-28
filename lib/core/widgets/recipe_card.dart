import 'package:flutter/material.dart';

import '../../models/recipe.dart';
import '../theme/app_theme.dart';
import 'recipe_image.dart';

/// Kartu resep responsif untuk Beranda dan halaman Bookmark.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final RecipeMatch recipe;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: RecipeImage(
                    imageUrl: recipe.imageUrl,
                    width: double.infinity,
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _MatchStatusPill(recipe: recipe),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: AppColors.surfaceWhite.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: isBookmarked
                          ? 'Hapus dari favorit'
                          : 'Simpan resep',
                      onPressed: onToggleBookmark,
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isBookmarked
                            ? AppColors.terracottaAccent
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (recipe.isHematKos)
                  Positioned(
                    bottom: 10,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.terracottaAccent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.savings_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Hemat Kos',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (recipe.description.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: <Widget>[
                      _MetaItem(
                        icon: Icons.schedule_rounded,
                        label: '${recipe.cookTimeMinutes} menit',
                      ),
                      _MetaItem(
                        icon: Icons.people_outline_rounded,
                        label: '${recipe.servings} porsi',
                      ),
                      _MetaItem(
                        icon: Icons.checklist_rounded,
                        label:
                            '${recipe.matchedMain}/${recipe.totalMain} bahan utama',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchStatusPill extends StatelessWidget {
  const _MatchStatusPill({required this.recipe});

  final RecipeMatch recipe;

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final Color textColor;
    final String label;

    if (recipe.isReadyToCook) {
      bgColor = AppColors.successGreen;
      textColor = Colors.white;
      label = 'Siap Masak 100%';
    } else if (recipe.matchedMain > 0) {
      bgColor = AppColors.surfaceWhite.withValues(alpha: 0.94);
      textColor = AppColors.textPrimary;
      label = 'Cocok ${recipe.matchPercentage}% • Kurang ${recipe.missingMain}';
    } else {
      bgColor = AppColors.surfaceWhite.withValues(alpha: 0.94);
      textColor = AppColors.textSecondary;
      label = 'Butuh ${recipe.totalMain} bahan utama';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: AppColors.sagePrimary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
