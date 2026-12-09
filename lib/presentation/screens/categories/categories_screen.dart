import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../widgets/product_image_placeholder.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {
        'name': 'Running',
        'count': '48 models',
        'icon': Icons.directions_run_rounded,
      },
      {
        'name': 'Basketball',
        'count': '32 models',
        'icon': Icons.sports_basketball_rounded,
      },
      {
        'name': 'Lifestyle',
        'count': '64 models',
        'icon': Icons.skateboarding_rounded,
      },
      {
        'name': 'Training & Gym',
        'count': '26 models',
        'icon': Icons.fitness_center_rounded,
      },
      {
        'name': 'Court Classics',
        'count': '18 models',
        'icon': Icons.sports_tennis_rounded,
      },
      {
        'name': 'Limited Editions',
        'count': '12 drops',
        'icon': Icons.bolt_rounded,
      },
    ];

    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.colors.onSurface),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text('Categories', style: AppTypography.headlineSm),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.gutterLg,
          ),
          itemCount: categories.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppDimensions.gutterMd),
          itemBuilder: (context, index) {
            final cat = categories[index];
            return GestureDetector(
              onTap: () =>
                  context.push('/search', extra: cat['name'] as String),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.gutterMd),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: context.colors.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    ProductImagePlaceholder(
                      width: 56,
                      height: 56,
                      borderRadius: AppDimensions.radiusDefault,
                      icon: cat['icon'] as IconData,
                      iconSize: 28,
                    ),
                    const SizedBox(width: AppDimensions.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat['name'] as String,
                            style: AppTypography.titleLg,
                          ),
                          const SizedBox(height: AppDimensions.gutterXs),
                          Text(
                            cat['count'] as String,
                            style: AppTypography.bodySm.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: context.colors.outline,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
