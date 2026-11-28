import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/recipe_card.dart';
import '../../core/widgets/recipe_image.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/saved_provider.dart';
import '../recipe/recipe_detail_screen.dart';

/// Halaman Tersimpan yang menggabungkan sub-tab Bookmark dan Riwayat Masak.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  String _formatCookedAt(DateTime dt) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final pantry = context.watch<PantryProvider>();
    final saved = context.watch<SavedProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Tersimpan',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Bookmark'),
              Tab(text: 'Riwayat Masak'),
            ],
          ),
        ),
        body: RefreshIndicator(
          color: AppColors.sagePrimary,
          onRefresh: () => saved.loadSavedData(pantry.selectedIds),
          child: TabBarView(
            children: <Widget>[
              _BookmarksTab(saved: saved, pantryIds: pantry.selectedIds),
              _HistoryTab(
                saved: saved,
                pantryIds: pantry.selectedIds,
                formatDate: _formatCookedAt,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab({required this.saved, required this.pantryIds});

  final SavedProvider saved;
  final Set<String> pantryIds;

  @override
  Widget build(BuildContext context) {
    if (saved.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.sagePrimary),
      );
    }

    if (saved.bookmarkedRecipes.isEmpty) {
      return ListView(
        children: const <Widget>[
          EmptyStateView(
            icon: Icons.bookmark_border_rounded,
            title: 'Belum Ada Resep Favorit',
            subtitle:
                'Ketuk ikon bookmark pada resep yang kamu suka agar mudah ditemukan kembali.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: saved.bookmarkedRecipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final recipe = saved.bookmarkedRecipes[index];
        return RecipeCard(
          recipe: recipe,
          isBookmarked: true,
          onToggleBookmark: () => saved.toggleBookmark(recipe.id, pantryIds),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RecipeDetailScreen(
                  recipeId: recipe.id,
                  initialTitle: recipe.title,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.saved,
    required this.pantryIds,
    required this.formatDate,
  });

  final SavedProvider saved;
  final Set<String> pantryIds;
  final String Function(DateTime) formatDate;

  @override
  Widget build(BuildContext context) {
    if (saved.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.sagePrimary),
      );
    }

    if (saved.historyItems.isEmpty) {
      return ListView(
        children: const <Widget>[
          EmptyStateView(
            icon: Icons.history_rounded,
            title: 'Belum Ada Riwayat Masak',
            subtitle:
                'Setelah selesai memasak resep, tekan tombol "Selesai Memasak" untuk mencatat riwayatmu di sini.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: saved.historyItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = saved.historyItems[index];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RecipeDetailScreen(
                    recipeId: item.recipeId,
                    initialTitle: item.recipeTitle,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: <Widget>[
                  RecipeImage(
                    imageUrl: item.imageUrl,
                    width: 68,
                    height: 68,
                    borderRadius: BorderRadius.circular(12),
                    iconSize: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.recipeTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatDate(item.cookedAt),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus riwayat',
                    onPressed: () async {
                      final ok = await saved.deleteHistoryItem(item.id);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gagal menghapus riwayat masak.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
