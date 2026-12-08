import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/cart/cart_cubit.dart';
import '../../widgets/product_image_placeholder.dart';

class ShoppingCartScreen extends StatelessWidget {
  const ShoppingCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.onSurface,
              ),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
            ),
            title: Text('Shopping Cart', style: AppTypography.headlineSm),
            centerTitle: true,
          ),
          body: SafeArea(
            child: cart.items.isEmpty
                ? _buildEmptyState(context)
                : Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.pageMargin,
                            vertical: AppDimensions.gutterMd,
                          ),
                          itemCount: cart.items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppDimensions.gutterMd),
                          itemBuilder: (context, index) {
                            final item = cart.items[index];
                            return Container(
                              padding: const EdgeInsets.all(
                                AppDimensions.gutterMd,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMd,
                                ),
                                border: Border.all(
                                  color: AppColors.outlineVariant.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Sneaker Placeholder
                                  const ProductImagePlaceholder(
                                    width: 72,
                                    height: 72,
                                    borderRadius: AppDimensions.radiusDefault,
                                    iconSize: 32,
                                  ),
                                  const SizedBox(width: AppDimensions.gutterMd),
                                  // Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.brand,
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.product.name,
                                          style: AppTypography.titleMd,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Size: US ${item.size}',
                                          style: AppTypography.bodySm.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '\$${item.subtotal.toStringAsFixed(2)}',
                                          style: AppTypography.titleMd.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Quantity Controls
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20,
                                          color: AppColors.error,
                                        ),
                                        onPressed: () {
                                          context.read<CartCubit>().removeItem(
                                            index,
                                          );
                                        },
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            AppDimensions.radiusFull,
                                          ),
                                          border: Border.all(
                                            color: AppColors.outlineVariant,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppDimensions.gutterSm,
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                context
                                                    .read<CartCubit>()
                                                    .decrementItem(index);
                                              },
                                              child: const Icon(
                                                Icons.remove,
                                                size: 16,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                              child: Text(
                                                '${item.quantity}',
                                                style: AppTypography.titleMd,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                context
                                                    .read<CartCubit>()
                                                    .incrementItem(index);
                                              },
                                              child: const Icon(
                                                Icons.add,
                                                size: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      // Bottom Summary & Checkout Button
                      Container(
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          border: Border(
                            top: BorderSide(color: AppColors.outlineVariant),
                          ),
                        ),
                        padding: const EdgeInsets.all(AppDimensions.pageMargin),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Subtotal', style: AppTypography.bodyMd),
                                Text(
                                  '\$${cart.subtotal.toStringAsFixed(2)}',
                                  style: AppTypography.titleMd,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.gutterXs),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Delivery', style: AppTypography.bodyMd),
                                Text(
                                  '\$${cart.deliveryFee.toStringAsFixed(2)}',
                                  style: AppTypography.titleMd,
                                ),
                              ],
                            ),
                            const Divider(
                              height: AppDimensions.gutterLg,
                              color: AppColors.outlineVariant,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Total', style: AppTypography.headlineSm),
                                Text(
                                  '\$${cart.total.toStringAsFixed(2)}',
                                  style: AppTypography.headlineMd.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.gutterMd),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => context.push(
                                  '/checkout',
                                  extra: cart.total,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppDimensions.gutterMd,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusFull,
                                    ),
                                  ),
                                  elevation: 4,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Proceed to Checkout',
                                      style: AppTypography.labelLg.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: AppDimensions.gutterSm,
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: AppColors.onPrimary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: AppColors.outline,
          ),
          const SizedBox(height: AppDimensions.gutterLg),
          Text('Your cart is empty', style: AppTypography.headlineMd),
          const SizedBox(height: AppDimensions.gutterXs),
          Text(
            'Explore our collection and add your next pair.',
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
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
    );
  }
}
