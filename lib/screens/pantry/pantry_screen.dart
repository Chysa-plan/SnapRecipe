import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/ingredient.dart';
import '../../providers/pantry_provider.dart';

/// Halaman pemilihan bahan makanan (Pantry / Kulkas Saya) dengan multi-select per kategori.
class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key, required this.onViewRecipes});

  final VoidCallback onViewRecipes;

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onToggleIngredient(String id) async {
    final ok = await context.read<PantryProvider>().toggleIngredient(id);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan perubahan kulkas. Periksa koneksi Anda.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pantry = context.watch<PantryProvider>();
    final textTheme = Theme.of(context).textTheme;
    final items = pantry.filteredIngredients;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kulkas Saya',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Pilih bahan yang tersedia di kulkas atau dapurmu.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                    pantry.setSearchQuery(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari bahan (mis. telur, kangkung, kecap)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              pantry.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      _CategoryChip(
                        label: 'Semua',
                        selected: pantry.selectedCategory == null,
                        onTap: () => pantry.setCategory(null),
                      ),
                      ...IngredientCategory.values.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _CategoryChip(
                            label: cat.label,
                            selected: pantry.selectedCategory == cat,
                            onTap: () => pantry.setCategory(cat),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.sagePrimary,
              onRefresh: () => pantry.loadPantry(),
              child: pantry.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.sagePrimary,
                      ),
                    )
                  : pantry.errorMessage != null
                      ? ListView(
                          children: <Widget>[
                            EmptyStateView(
                              icon: Icons.wifi_off_rounded,
                              title: 'Gagal Memuat Bahan',
                              subtitle: pantry.errorMessage!,
                              actionLabel: 'Coba Lagi',
                              onAction: () => pantry.loadPantry(),
                            ),
                          ],
                        )
                      : items.isEmpty
                          ? ListView(
                              children: <Widget>[
                                EmptyStateView(
                                  icon: Icons.inventory_2_outlined,
                                  title: 'Bahan Tidak Ditemukan',
                                  subtitle:
                                      'Tidak ada bahan yang cocok dengan filter atau pencarianmu.',
                                  actionLabel: 'Tampilkan Semua',
                                  onAction: () {
                                    _searchController.clear();
                                    setState(() {});
                                    pantry.setSearchQuery('');
                                    pantry.setCategory(null);
                                  },
                                ),
                              ],
                            )
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              children: _buildGroupedSections(
                                context,
                                items,
                                pantry.selectedIds,
                              ),
                            ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: const BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(top: BorderSide(color: AppColors.borderWarm)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${pantry.selectedCount} bahan terpilih',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text(
                          'Otomatis tersimpan di akunmu',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(176, 46),
                    ),
                    onPressed: widget.onViewRecipes,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('Cari Resep'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedSections(
    BuildContext context,
    List<Ingredient> items,
    Set<String> selectedIds,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final sections = <Widget>[];

    for (final category in IngredientCategory.values) {
      final categoryItems =
          items.where((item) => item.category == category).toList();
      if (categoryItems.isEmpty) continue;

      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 10),
          child: Text(
            category.label,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.sageDark,
            ),
          ),
        ),
      );

      sections.add(
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categoryItems.map((ingredient) {
            final isSelected = selectedIds.contains(ingredient.id);
            return FilterChip(
              selected: isSelected,
              onSelected: (_) => _onToggleIngredient(ingredient.id),
              label: Text(ingredient.name),
              selectedColor: AppColors.sagePrimary,
              backgroundColor: AppColors.surfaceWhite,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: isSelected
                    ? AppColors.sagePrimary
                    : AppColors.borderWarm,
              ),
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            );
          }).toList(),
        ),
      );

      sections.add(const SizedBox(height: 8));
    }

    return sections;
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.sageSoft,
      backgroundColor: AppColors.surfaceWhite,
      showCheckmark: false,
      side: BorderSide(
        color: selected ? AppColors.sagePrimary : AppColors.borderWarm,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? AppColors.sageDark : AppColors.textSecondary,
      ),
    );
  }
}
