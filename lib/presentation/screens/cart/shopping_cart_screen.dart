import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/cart/cart_cubit.dart';
import '../../widgets/product_image_placeholder.dart';

class ShoppingCartScreen extends StatefulWidget {
  const ShoppingCartScreen({super.key});

  @override
  State<ShoppingCartScreen> createState() => _ShoppingCartScreenState();
}

class _ShoppingCartScreenState extends State<ShoppingCartScreen> {
  // Mock cart items conforming to the Stitch design
  late List<Map<String, dynamic>> _cartItems;

  @override
  void initState() {
    super.initState();
    _cartItems = [
      {
        'id': 'prod_1',
        'name': 'Aero Pulse X1',
        'brand': 'Nike',
        'price': 165.00,
        'size': '9',
        'quantity': 1,
      },
      {
        'id': 'prod_2',
        'name': 'Court Glide Pro',
        'brand': 'Adidas',
        'price': 148.00,
        'size': '8.5',
        'quantity': 1,
      },
    ];
  }

  double get _subtotal {
    return _cartItems.fold(
      0.0,
      (sum, item) => sum + (item['price'] as double) * (item['quantity'] as int),
    );
  }

  double get _deliveryFee => _cartItems.isEmpty ? 0.0 : 12.0;

  double get _total => _subtotal + _deliveryFee;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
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
        child: _cartItems.isEmpty
            ? Center(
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
                      'Explore our collection and add your favorite pairs.',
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
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.pageMargin,
                        vertical: AppDimensions.gutterMd,
                      ),
                      itemCount: _cartItems.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppDimensions.gutterMd),
                      itemBuilder: (context, index) {
                        final item = _cartItems[index];
                        return Container(
                          padding: const EdgeInsets.all(AppDimensions.gutterMd),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                            border: Border.all(
                              color: AppColors.outlineVariant.withValues(alpha: 0.6),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['brand'] as String,
                                      style: AppTypography.labelSm.copyWith(color: AppColors.primary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['name'] as String,
                                      style: AppTypography.titleMd,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Size: US ${item['size']}',
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${(item['price'] as double).toStringAsFixed(2)}',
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
                                    icon: const Icon(Icons.delete_outline_rounded,
                                        size: 20, color: AppColors.error),
                                    onPressed: () {
                                      setState(() {
                                        _cartItems.removeAt(index);
                                      });
                                    },
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                      border: Border.all(color: AppColors.outlineVariant),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimensions.gutterSm,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            if ((item['quantity'] as int) > 1) {
                                              setState(() {
                                                item['quantity'] = (item['quantity'] as int) - 1;
                                              });
                                            }
                                          },
                                          child: const Icon(Icons.remove, size: 16),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          child: Text(
                                            '${item['quantity']}',
                                            style: AppTypography.titleMd,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              item['quantity'] = (item['quantity'] as int) + 1;
                                            });
                                            context.read<CartCubit>().addItem();
                                          },
                                          child: const Icon(Icons.add, size: 16),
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
                      border: Border(top: BorderSide(color: AppColors.outlineVariant)),
                    ),
                    padding: const EdgeInsets.all(AppDimensions.pageMargin),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Subtotal', style: AppTypography.bodyMd),
                            Text('\$${_subtotal.toStringAsFixed(2)}', style: AppTypography.titleMd),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.gutterXs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Delivery', style: AppTypography.bodyMd),
                            Text('\$${_deliveryFee.toStringAsFixed(2)}', style: AppTypography.titleMd),
                          ],
                        ),
                        const Divider(height: AppDimensions.gutterLg, color: AppColors.outlineVariant),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total', style: AppTypography.headlineSm),
                            Text(
                              '\$${_total.toStringAsFixed(2)}',
                              style: AppTypography.headlineMd.copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.gutterMd),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => context.push('/checkout', extra: _total),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: AppDimensions.gutterMd),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                              ),
                              elevation: 4,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Proceed to Checkout',
                                  style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
                                ),
                                const SizedBox(width: AppDimensions.gutterSm),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 18, color: AppColors.onPrimary),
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
  }
}

