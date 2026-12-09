import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';
import '../../core/theme/app_palette.dart';

class MainShellLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellLayout({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          border: Border(
            top: BorderSide(color: context.colors.outlineVariant, width: 1.0),
          ),
          boxShadow: AppDimensions.bottomNavShadow,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pageMargin,
          vertical: AppDimensions.gutterSm,
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                0,
                'Home',
                Icons.home_rounded,
                Icons.home_outlined,
              ),
              _buildNavItem(
                context,
                1,
                'Explore',
                Icons.grid_view_rounded,
                Icons.grid_view_outlined,
              ),
              _buildNavItem(
                context,
                2,
                'Profile',
                Icons.person_rounded,
                Icons.person_outline_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    String label,
    IconData activeIcon,
    IconData inactiveIcon,
  ) {
    final bool isSelected = navigationShell.currentIndex == index;
    final color = isSelected
        ? context.colors.primary
        : context.colors.onSurfaceVariant;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.gutterXs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              size: 24,
              color: color,
            ),
            const SizedBox(height: AppDimensions.gutterXs),
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: color,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
