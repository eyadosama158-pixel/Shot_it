import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../widgets/running_shoe_monogram.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.gutterXl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Skip Action & Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const RunningShoeMonogram(size: 28),
                      const SizedBox(width: AppDimensions.gutterSm),
                      RichText(
                        text: TextSpan(
                          style: AppTypography.headlineSm,
                          children: [
                            const TextSpan(text: 'Shot '),
                            TextSpan(
                              text: 'it',
                              style: TextStyle(color: context.colors.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => context.go('/home'),
                    child: Text(
                      'Skip',
                      style: AppTypography.labelLg.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),

              // Hero Visual (Neutral Placeholder)
              Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusXl,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            bottom: -32,
                            right: -32,
                            child: Container(
                              width: 176,
                              height: 176,
                              decoration: BoxDecoration(
                                color: context.colors.secondaryContainer,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 24,
                            left: 24,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: context.colors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          // Stylized neutral icon centerpiece
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: context.colors.surface,
                              shape: BoxShape.circle,
                              boxShadow: AppDimensions.elevatedCardShadow,
                            ),
                            child: Icon(
                              Icons.directions_run_rounded,
                              size: 64,
                              color: context.colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.gutterXl),
                  Text(
                    'Step Into Every Drop',
                    textAlign: TextAlign.center,
                    style: AppTypography.displayLgMobile,
                  ),
                  const SizedBox(height: AppDimensions.gutterSm),
                  Text(
                    'Discover authentic performance runners, court classics, and limited releases tailored to your stride.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyLg.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.gutterXl),
                  // Step Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 28,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.gutterSm),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.colors.outlineVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.gutterSm),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.colors.outlineVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Blue Navigation Buttons
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () => context.go('/home'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: context.colors.surfaceContainerLow,
                        side: BorderSide(color: context.colors.outlineVariant),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.gutterMd,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                        ),
                      ),
                      child: Text(
                        'Explore',
                        style: AppTypography.labelLg.copyWith(
                          color: context.colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.gutterMd),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => context.go('/login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.primary,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.gutterMd,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                        ),
                        elevation: 0,
                        shadowColor: Colors.transparent,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Get Started',
                            style: AppTypography.labelLg.copyWith(
                              color: context.colors.onPrimary,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.gutterSm),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: context.colors.onPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
