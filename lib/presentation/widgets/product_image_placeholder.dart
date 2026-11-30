import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Clean temporary product placeholder complying strictly with the rule:
/// "DO NOT ADD OR DISPLAY ANY PRODUCT IMAGES IN THE FLUTTER IMPLEMENTATION.
/// Instead, use clean temporary product placeholders:
/// - Rounded containers
/// - Neutral background colors
/// - Simple sneaker-related icons when appropriate
/// - Consistent dimensions and spacing"
class ProductImagePlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const ProductImagePlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12.0,
    this.iconSize = 36.0,
    this.icon = Icons.directions_run_rounded,
    this.backgroundColor = AppColors.surfaceContainerLow,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Center(
        child: Container(
          width: iconSize * 1.5,
          height: iconSize * 1.5,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.deepNavy.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
