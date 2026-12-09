import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

/// Product image surface with a designed fallback for missing or failed images.
class ProductImagePlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;
  final IconData icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final String? imageUrl;

  const ProductImagePlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12.0,
    this.iconSize = 36.0,
    this.icon = Icons.directions_run_rounded,
    this.backgroundColor,
    this.iconColor,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null || url.isEmpty
          ? _buildFallback(context)
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              placeholder: (_, _) => Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colors.primary,
                  ),
                ),
              ),
              errorWidget: (_, _, _) => _buildFallback(context),
            ),
    );
  }

  Widget _buildFallback(BuildContext context) {
    return Center(
      child: Container(
        width: iconSize * 1.5,
        height: iconSize * 1.5,
        decoration: BoxDecoration(
          color: context.colors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.colors.deepNavy.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: iconColor ?? context.colors.primary,
        ),
      ),
    );
  }
}
