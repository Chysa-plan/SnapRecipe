import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Menampilkan foto resep dari Supabase Storage dengan fallback visual Sage & Cream.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.iconSize = 44,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final Widget content;

    if (url == null || url.isEmpty) {
      content = _buildPlaceholder();
    } else {
      content = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder: (_, __) => _buildPlaceholder(isLoading: true),
        errorWidget: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: content,
      ),
    );
  }

  Widget _buildPlaceholder({bool isLoading = false}) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.sageSoft, Color(0xFFF3EFE6)],
        ),
      ),
      child: Center(
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.sagePrimary,
                ),
              )
            : Icon(
                Icons.restaurant_menu_rounded,
                size: iconSize,
                color: AppColors.sagePrimary.withValues(alpha: 0.7),
              ),
      ),
    );
  }
}
