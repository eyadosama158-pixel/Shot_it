import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Customer Profile', style: AppTypography.headlineSm),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.onSurface),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.gutterMd,
          ),
          child: Column(
            children: [
              // Neutral Avatar & Customer Info
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.person_rounded,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_rounded, size: 16, color: AppColors.onPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.gutterMd),
                    Text('Jordan Mercer', style: AppTypography.headlineSm),
                    const SizedBox(height: 2),
                    Text(
                      'jordan@shotit.store',
                      style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppDimensions.gutterSm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.gutterMd,
                        vertical: AppDimensions.gutterXs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Text(
                        'VIP Sneakerhead Club',
                        style: AppTypography.labelSm.copyWith(color: AppColors.onSecondaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.section),

              // Statistics summary
              Row(
                children: [
                  _buildStatItem('Orders', '14', Icons.local_shipping_outlined),
                  const SizedBox(width: AppDimensions.gutterSm),
                  _buildStatItem('Wishlist', '6', Icons.favorite_border_rounded),
                  const SizedBox(width: AppDimensions.gutterSm),
                  _buildStatItem('Reward Pts', '420', Icons.stars_rounded),
                ],
              ),
              const SizedBox(height: AppDimensions.section),

              // Menu options
              _buildMenuItem(
                icon: Icons.receipt_long_rounded,
                title: 'Order History',
                subtitle: 'Track past orders and delivery status',
                onTap: () => context.push('/order/ORD-948102'),
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildMenuItem(
                icon: Icons.location_on_outlined,
                title: 'Shipping Addresses',
                subtitle: 'Manage default delivery locations',
                onTap: () {},
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildMenuItem(
                icon: Icons.credit_card_outlined,
                title: 'Payment Methods',
                subtitle: 'Stored cards and digital wallets',
                onTap: () {},
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildMenuItem(
                icon: Icons.notifications_none_rounded,
                title: 'Drop Notifications',
                subtitle: 'Alerts for limited release sneakers',
                onTap: () {},
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildMenuItem(
                icon: Icons.logout_rounded,
                title: 'Sign Out',
                subtitle: 'Log out from this device',
                iconColor: AppColors.error,
                onTap: () => context.go('/login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildStatItem(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.gutterMd,
          horizontal: AppDimensions.gutterSm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: AppDimensions.gutterXs),
            Text(value, style: AppTypography.headlineSm),
            Text(label, style: AppTypography.bodySm),
          ],
        ),
      ),
    );
  }

  static Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.gutterMd),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: AppDimensions.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMd),
                  Text(
                    subtitle,
                    style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.outline),
          ],
        ),
      ),
    );
  }
}
