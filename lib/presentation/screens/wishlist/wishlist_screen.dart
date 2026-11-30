import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shot_it/core/constants/app_colors.dart';
import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/core/constants/app_typography.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Wishlist', style: AppTypography.headlineSm),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.pageMargin),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.favorite_border_rounded,
                  size: 64,
                  color: AppColors.outline,
                ),
                const SizedBox(height: AppDimensions.gutterLg),
                Text('Your wishlist is clean', style: AppTypography.headlineMd),
                const SizedBox(height: AppDimensions.gutterXs),
                Text(
                  'Tap the heart icon on any sneaker card to save drops for later.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: AppDimensions.gutterXl),
                ElevatedButton(
                  onPressed: () => context.go('/home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.gutterXl,
                      vertical: AppDimensions.gutterMd,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                    ),
                  ),
                  child: Text(
                    'Explore Sneakers',
                    style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
