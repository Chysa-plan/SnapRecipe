import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/recipe_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/saved_provider.dart';
import '../recipe/recipe_detail_screen.dart';

/// Halaman beranda berisi rekomendasi resep otomatis dan filter Mode Hemat Kos.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key, required this.onOpenPantry});

  final VoidCallback onOpenPantry;

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onToggleBookmark(String recipeId) async {
    final pantryIds = context.read<PantryProvider>().selectedIds;
    final ok = await context
        .read<SavedProvider>()
        .toggleBookmark(recipeId, pantryIds);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui bookmark. Coba lagi sebentar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pantry = context.watch<PantryProvider>();
    final recipeProvider = context.watch<RecipeProvider>();
    final saved = context.watch<SavedProvider>();
    final textTheme = Theme.of(context).textTheme;

    final firstName =
        (auth.profile?.fullName.split(' ').first ?? 'Sobat').trim();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.sagePrimary,
          onRefresh: () => recipeProvider.loadRecommendations(),
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Halo, $firstName!',
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Mau masak apa dari isi kulkas hari ini?',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.kitchen_rounded,
                              size: 16,
                              color: AppColors.sageDark,
                            ),
                            label: Text(
                              '${pantry.selectedCount} bahan',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.sageDark,
                              ),
                            ),
                            backgroundColor: AppColors.sageSoft,
                            side: BorderSide.none,
                            onPressed: widget.onOpenPantry,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) =>
                            recipeProvider.setSearchQuery(value),
                        onChanged: (value) {
                          setState(() {});
                          if (value.isEmpty) {
                            recipeProvider.setSearchQuery('');
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari resep (mis. telur, nasi goreng)...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                    recipeProvider.setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          FilterChip(
                            selected: recipeProvider.hematKosOnly,
                            onSelected: (_) => recipeProvider.toggleHematKos(),
                            avatar: Icon(
                              Icons.savings_outlined,
                              size: 18,
                              color: recipeProvider.hematKosOnly
                                  ? Colors.white
                                  : AppColors.terracottaAccent,
                            ),
                            label: const Text('Mode Hemat Kos (1–2 Bahan)'),
                            selectedColor: AppColors.terracottaAccent,
                            backgroundColor: AppColors.surfaceWhite,
                            checkmarkColor: Colors.white,
                            showCheckmark: false,
                            side: BorderSide(
                              color: recipeProvider.hematKosOnly
                                  ? AppColors.terracottaAccent
                                  : AppColors.borderWarm,
                            ),
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: recipeProvider.hematKosOnly
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (pantry.selectedCount == 0 && !recipeProvider.isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.sageSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.tips_and_updates_outlined,
                            color: AppColors.sageDark,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Kulkasmu masih kosong. Pilih bahan yang kamu punya agar rekomendasi makin akurat!',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.sageDark,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onOpenPantry,
                            child: const Text(
                              'Isi Kulkas',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (recipeProvider.isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.sagePrimary,
                    ),
                  ),
                )
              else if (recipeProvider.errorMessage != null)
                SliverFillRemaining(
                  child: EmptyStateView(
                    icon: Icons.wifi_off_rounded,
                    title: 'Terjadi Gangguan',
                    subtitle: recipeProvider.errorMessage!,
                    actionLabel: 'Coba Lagi',
                    onAction: () => recipeProvider.loadRecommendations(),
                  ),
                )
              else if (recipeProvider.recipes.isEmpty)
                SliverFillRemaining(
                  child: EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Resep Tidak Ditemukan',
                    subtitle: recipeProvider.hematKosOnly
                        ? 'Tidak ada resep Mode Hemat Kos yang sesuai pencarianmu.'
                        : 'Coba ubah kata kunci pencarian atau pilih bahan di tab Kulkas.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      setState(() {});
                      if (recipeProvider.hematKosOnly) {
                        recipeProvider.toggleHematKos();
                      } else {
                        recipeProvider.setSearchQuery('');
                      }
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  sliver: SliverList.separated(
                    itemCount: recipeProvider.recipes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final recipe = recipeProvider.recipes[index];
                      return RecipeCard(
                        recipe: recipe,
                        isBookmarked: saved.isBookmarked(recipe.id),
                        onToggleBookmark: () => _onToggleBookmark(recipe.id),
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
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
