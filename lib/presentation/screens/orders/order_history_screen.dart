import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/models/order_record_model.dart';
import '../../../data/repositories/order_repository.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<OrderRecordModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<OrderRepository>().getMergedOrders();
  }

  void _reload() {
    setState(() {
      _future = context.read<OrderRepository>().getMergedOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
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
              context.go('/profile');
            }
          },
        ),
        title: Text('Order History', style: AppTypography.headlineSm),
        centerTitle: true,
      ),
      body: SafeArea(
        child: FutureBuilder<List<OrderRecordModel>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final orders = snapshot.data ?? const <OrderRecordModel>[];
            if (orders.isEmpty) return _buildEmptyState(context);

            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppDimensions.pageMargin),
                itemCount: orders.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppDimensions.gutterSm),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final date = _formatDate(order.createdAt);
                  final itemSummary = order.items.isEmpty
                      ? 'No items'
                      : order.items
                            .map((i) => '${i.productName} x${i.quantity}')
                            .take(2)
                            .join(', ');
                  final pending = order.syncStatus != 'synced';
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    onTap: () async {
                      await context.push(
                        '/order/${order.orderId}',
                        extra: order.toDisplayMap(),
                      );
                      if (mounted) _reload();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.gutterMd),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMd,
                        ),
                        border: Border.all(
                          color: context.colors.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: context.colors.primary.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: context.colors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.gutterMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order #${order.orderId}',
                                  style: AppTypography.titleMd,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    if (date.isNotEmpty) date,
                                    order.status,
                                    if (pending) 'Cloud sync pending',
                                  ].join(' • '),
                                  style: AppTypography.bodySm.copyWith(
                                    color: pending
                                        ? context.colors.error
                                        : context.colors.onSurfaceVariant,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  itemSummary,
                                  style: AppTypography.bodySm.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppDimensions.gutterSm),
                          Text(
                            '\$${order.totalAmount.toStringAsFixed(2)}',
                            style: AppTypography.titleMd.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.pageMargin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 40,
                color: context.colors.outline,
              ),
            ),
            const SizedBox(height: AppDimensions.gutterLg),
            Text('No orders yet', style: AppTypography.headlineSm),
            const SizedBox(height: AppDimensions.gutterXs),
            Text(
              'When you place an order, it will appear here.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.gutterXl),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
              ),
              child: Text(
                'Continue Shopping',
                style: AppTypography.labelLg.copyWith(
                  color: context.colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}
