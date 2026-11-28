import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/recipe_image.dart';
import '../../models/recipe.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/saved_provider.dart';

/// Halaman detail resep: foto, bahan utama/opsional, langkah ber-checkbox, dan tombol Selesai Memasak.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
    required this.initialTitle,
  });

  final String recipeId;
  final String initialTitle;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  RecipeDetail? _detail;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isSavingCooked = false;
  final Set<int> _completedSteps = <int>{};

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail =
          await context.read<RecipeProvider>().fetchDetail(widget.recipeId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat detail resep. Periksa koneksi Anda.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleFinishCooking() async {
    if (_isSavingCooked) return;
    setState(() {
      _isSavingCooked = true;
    });

    final ok = await context.read<SavedProvider>().markAsCooked(widget.recipeId);
    if (!mounted) return;

    setState(() {
      _isSavingCooked = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Selamat menikmati! Resep dicatat ke Riwayat Masak.'
              : 'Gagal mencatat riwayat masak. Coba lagi.',
        ),
        backgroundColor: ok ? AppColors.successGreen : AppColors.errorRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pantryIds = context.watch<PantryProvider>().selectedIds;
    final saved = context.watch<SavedProvider>();
    final isBookmarked = saved.isBookmarked(widget.recipeId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _detail?.title ?? widget.initialTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: isBookmarked ? 'Hapus bookmark' : 'Simpan resep',
            onPressed: () => saved.toggleBookmark(widget.recipeId, pantryIds),
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked
                  ? AppColors.terracottaAccent
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.sagePrimary),
            )
          : _errorMessage != null || _detail == null
              ? EmptyStateView(
                  icon: Icons.wifi_off_rounded,
                  title: 'Gagal Memuat Resep',
                  subtitle: _errorMessage ?? 'Data resep tidak tersedia.',
                  actionLabel: 'Coba Lagi',
                  onAction: _loadDetail,
                )
              : Column(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            AspectRatio(
                              aspectRatio: 16 / 10,
                              child: RecipeImage(
                                imageUrl: _detail!.imageUrl,
                                width: double.infinity,
                                borderRadius: BorderRadius.circular(18),
                                iconSize: 56,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _detail!.title,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (_detail!.description.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                _detail!.description,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                _InfoBadge(
                                  icon: Icons.schedule_rounded,
                                  label: '${_detail!.cookTimeMinutes} menit',
                                ),
                                _InfoBadge(
                                  icon: Icons.people_outline_rounded,
                                  label: '${_detail!.servings} porsi',
                                ),
                                _InfoBadge(
                                  icon: Icons.speed_rounded,
                                  label: _capitalize(_detail!.difficulty),
                                ),
                                if (_detail!.isHematKos)
                                  const _InfoBadge(
                                    icon: Icons.savings_outlined,
                                    label: 'Mode Hemat Kos',
                                    highlight: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildIngredientSection(
                              context,
                              title: 'Bahan Utama',
                              items: _detail!.mainIngredients,
                              pantryIds: pantryIds,
                            ),
                            if (_detail!.optionalIngredients.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 18),
                              _buildIngredientSection(
                                context,
                                title: 'Bahan Opsional / Pelengkap',
                                items: _detail!.optionalIngredients,
                                pantryIds: pantryIds,
                              ),
                            ],
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Langkah Memasak',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${_completedSteps.length}/${_detail!.steps.length} selesai',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.sagePrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _detail!.steps.isEmpty
                                    ? 0
                                    : _completedSteps.length /
                                        _detail!.steps.length,
                                minHeight: 6,
                                backgroundColor: AppColors.sageSoft,
                                color: AppColors.sagePrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._detail!.steps.map((step) {
                              final checked =
                                  _completedSteps.contains(step.stepNumber);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  color: checked
                                      ? AppColors.sageSoft.withValues(alpha: 0.65)
                                      : AppColors.surfaceWhite,
                                  child: CheckboxListTile(
                                    value: checked,
                                    activeColor: AppColors.sagePrimary,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    onChanged: (value) {
                                      setState(() {
                                        if (value == true) {
                                          _completedSteps.add(step.stepNumber);
                                        } else {
                                          _completedSteps
                                              .remove(step.stepNumber);
                                        }
                                      });
                                    },
                                    title: Text(
                                      'Langkah ${step.stepNumber}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.sageDark,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        step.instruction,
                                        style: TextStyle(
                                          fontSize: 14,
                                          height: 1.45,
                                          color: checked
                                              ? AppColors.textSecondary
                                              : AppColors.textPrimary,
                                          decoration: checked
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceWhite,
                        border: Border(
                          top: BorderSide(color: AppColors.borderWarm),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: FilledButton.icon(
                          onPressed:
                              _isSavingCooked ? null : _handleFinishCooking,
                          icon: _isSavingCooked
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('Selesai Memasak'),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildIngredientSection(
    BuildContext context, {
    required String title,
    required List<RecipeIngredient> items,
    required Set<String> pantryIds,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: AppColors.borderWarm),
            itemBuilder: (context, index) {
              final item = items[index];
              final available = pantryIds.contains(item.ingredientId);
              return ListTile(
                dense: true,
                leading: Icon(
                  available
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: available
                      ? AppColors.successGreen
                      : AppColors.textSecondary,
                ),
                title: Text(
                  item.ingredientName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  available ? 'Tersedia di kulkasmu' : 'Belum ada di kulkas',
                  style: TextStyle(
                    fontSize: 12,
                    color: available
                        ? AppColors.successGreen
                        : AppColors.textSecondary,
                  ),
                ),
                trailing: Text(
                  item.quantityText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _capitalize(String raw) {
    if (raw.isEmpty) return raw;
    return '${raw[0].toUpperCase()}${raw.substring(1)}';
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: highlight ? AppColors.terracottaSoft : AppColors.sageSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 16,
            color: highlight ? AppColors.terracottaAccent : AppColors.sageDark,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color:
                  highlight ? AppColors.terracottaAccent : AppColors.sageDark,
            ),
          ),
        ],
      ),
    );
  }
}
