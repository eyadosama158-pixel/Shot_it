import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/models/order_record_model.dart';
import '../../../data/repositories/order_repository.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic>? orderData;

  const OrderDetailsScreen({super.key, required this.orderId, this.orderData});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late Future<OrderRecordModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<OrderRecordModel?> _load() async {
    final extra = widget.orderData;
    if (extra != null) {
      try {
        return OrderRecordModel.fromMap(extra, fallbackId: widget.orderId);
      } catch (_) {}
    }
    return context.read<OrderRepository>().getOrderById(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OrderRecordModel?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: context.colors.surface,
            appBar: _appBar(context),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final order = snapshot.data;
        if (order == null) {
          return Scaffold(
            backgroundColor: context.colors.surface,
            appBar: _appBar(context),
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.pageMargin),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 40,
                        color: context.colors.outline,
                      ),
                      const SizedBox(height: AppDimensions.gutterMd),
                      Text('Order not found', style: AppTypography.headlineSm),
                      const SizedBox(height: AppDimensions.gutterXs),
                      Text(
                        'This order could not be loaded.',
                        style: AppTypography.bodySm.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return _scaffold(context, order);
      },
    );
  }

  PreferredSizeWidget _appBar(BuildContext context) {
    return AppBar(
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
      title: Text('Order Details', style: AppTypography.headlineSm),
      centerTitle: true,
    );
  }

  Widget _scaffold(BuildContext context, OrderRecordModel order) {
    final address = order.deliveryAddress;
    final pending = order.syncStatus != 'synced';
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: _appBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.gutterMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.gutterLg),
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: context.colors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Order ID: ${order.orderId}',
                            style: AppTypography.monoSm,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.gutterSm,
                            vertical: AppDimensions.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.primary,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusFull,
                            ),
                          ),
                          child: Text(
                            order.status,
                            style: AppTypography.labelSm.copyWith(
                              color: context.colors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.gutterSm),
                    Text(
                      _formatDate(order.createdAt),
                      style: AppTypography.bodySm.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (pending) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Cloud sync pending',
                        style: AppTypography.bodySm.copyWith(
                          color: context.colors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXl),
              Text('Ordered Items', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppDimensions.gutterSm,
                  ),
                  child: _infoCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productName,
                                style: AppTypography.titleMd,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (item.selectedSize.isNotEmpty)
                                    'Size: US ${item.selectedSize}',
                                  'Qty: ${item.quantity}',
                                  'Unit: \$${item.unitPrice.toStringAsFixed(2)}',
                                ].join(' • '),
                                style: AppTypography.bodySm.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${item.itemTotal.toStringAsFixed(2)}',
                          style: AppTypography.titleMd.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (order.items.isEmpty)
                _infoCard(
                  child: Text(
                    'No item details available for this order.',
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),

              const SizedBox(height: AppDimensions.gutterLg),
              Text('Delivery Address', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              _infoCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 20,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: AppDimensions.gutterSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address?.fullAddress.isNotEmpty == true
                                ? address!.fullAddress
                                : 'No delivery address available.',
                            style: AppTypography.bodySm,
                          ),
                          if ((address?.unitDetailsLine ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                address!.unitDetailsLine,
                                style: AppTypography.bodySm.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          if ((address?.deliveryInstructions ?? '')
                              .trim()
                              .isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                address!.deliveryInstructions!,
                                style: AppTypography.bodySm.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          if (order.phoneNumber.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                order.phoneNumber,
                                style: AppTypography.bodySm.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.gutterXl),
              Text('Payment Summary', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              _infoCard(
                child: Column(
                  children: [
                    _row('Subtotal', order.subtotal),
                    const SizedBox(height: AppDimensions.gutterXs),
                    _row('Delivery', order.deliveryFee),
                    Divider(color: context.colors.outlineVariant),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Amount', style: AppTypography.titleLg),
                        Text(
                          '\$${order.totalAmount.toStringAsFixed(2)}',
                          style: AppTypography.headlineMd.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.section),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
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
                    elevation: 4,
                  ),
                  child: Text(
                    'Continue Shopping',
                    style: AppTypography.labelLg.copyWith(
                      color: context.colors.onPrimary,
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

  Widget _row(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMd),
        Text('\$${value.toStringAsFixed(2)}', style: AppTypography.titleMd),
      ],
    );
  }

  Widget _infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.gutterMd),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: child,
    );
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
