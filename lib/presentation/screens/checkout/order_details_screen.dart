import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../widgets/product_image_placeholder.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic>? orderData;

  const OrderDetailsScreen({super.key, required this.orderId, this.orderData});

  @override
  Widget build(BuildContext context) {
    final status = orderData?['status'] ?? 'Delivered';
    final total = orderData?['total'] ?? 325.00;
    final address =
        orderData?['address'] ?? '742 Evergreen Terrace, Springfield';
    final phone = orderData?['phone'] as String? ?? '+1 (555) 019-2834';
    final deliveryData = orderData?['deliveryAddress'];
    final unitLine = _unitLine(deliveryData);
    final instructions = _instructions(deliveryData);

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
        title: Text('Order Details', style: AppTypography.headlineSm),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.gutterMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Status Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.gutterLg),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Order ID: $orderId', style: AppTypography.monoSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.gutterSm,
                            vertical: AppDimensions.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusFull,
                            ),
                          ),
                          child: Text(
                            status as String,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.gutterSm),
                    Text(
                      'Expected delivery in 2-3 business days',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXl),

              // Ordered Sneaker Items
              Text('Ordered Items', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildSneakerOrderItem(
                name: 'Aero Pulse X1',
                brand: 'Nike',
                size: '9',
                price: 165.00,
                qty: 1,
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildSneakerOrderItem(
                name: 'Court Glide Pro',
                brand: 'Adidas',
                size: '8.5',
                price: 148.00,
                qty: 1,
              ),
              const SizedBox(height: AppDimensions.gutterXl),

              // Delivery Information
              Text('Delivery Address', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.gutterMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppDimensions.gutterSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jordan Mercer', style: AppTypography.titleMd),
                          const SizedBox(height: 2),
                          Text(
                            address as String,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          if (unitLine.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              unitLine,
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (instructions.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              instructions,
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 2),
                          Text(
                            phone,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXl),

              // Payment Summary
              Text('Payment Summary', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              Container(
                padding: const EdgeInsets.all(AppDimensions.gutterMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: AppTypography.bodyMd),
                        Text('\$313.00', style: AppTypography.titleMd),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.gutterXs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Delivery', style: AppTypography.bodyMd),
                        Text('\$12.00', style: AppTypography.titleMd),
                      ],
                    ),
                    const Divider(color: AppColors.outlineVariant),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Amount', style: AppTypography.titleLg),
                        Text(
                          '\$${(total as double).toStringAsFixed(2)}',
                          style: AppTypography.headlineMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.section),

              // Return Home CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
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
                  child: Text(
                    'Continue Shopping',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSneakerOrderItem({
    required String name,
    required String brand,
    required String size,
    required double price,
    required int qty,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          const ProductImagePlaceholder(
            width: 56,
            height: 56,
            borderRadius: AppDimensions.radiusDefault,
            iconSize: 26,
          ),
          const SizedBox(width: AppDimensions.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(name, style: AppTypography.titleMd),
                Text('Size: US $size · Qty: $qty', style: AppTypography.bodySm),
              ],
            ),
          ),
          Text(
            '\$${price.toStringAsFixed(2)}',
            style: AppTypography.titleMd.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  String _unitLine(dynamic deliveryData) {
    if (deliveryData is! Map) return '';
    final parts = <String>[];
    final building = _value(deliveryData['building']);
    final apartment = _value(deliveryData['apartment']);
    final floor = _value(deliveryData['floor']);
    final landmark = _value(deliveryData['landmark']);
    if (building != null) parts.add('Bldg $building');
    if (apartment != null) parts.add('Apt $apartment');
    if (floor != null) parts.add('Floor $floor');
    if (landmark != null) parts.add('Near $landmark');
    return parts.join(' · ');
  }

  String _instructions(dynamic deliveryData) {
    if (deliveryData is! Map) return '';
    return _value(deliveryData['deliveryInstructions']) ?? '';
  }

  String? _value(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
