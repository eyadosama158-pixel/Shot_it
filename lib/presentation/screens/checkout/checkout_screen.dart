import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalAmount;

  const CheckoutScreen({
    super.key,
    this.totalAmount = 325.00,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPayment = 0; // 0: Apple/Google Pay, 1: Card, 2: Cash on Delivery
  final _addressController = TextEditingController(text: '742 Evergreen Terrace, Springfield');
  final _cityController = TextEditingController(text: 'Springfield');
  final _phoneController = TextEditingController(text: '+1 (555) 019-2834');

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handlePlaceOrder() {
    // Generate order ID and navigate to Order Details
    final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    context.push('/order/$orderId', extra: {
      'orderId': orderId,
      'total': widget.totalAmount,
      'address': _addressController.text,
      'status': 'Confirmed',
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text('Checkout', style: AppTypography.headlineSm),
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
              // Shipping Address Section
              Text('Shipping Address', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              Container(
                padding: const EdgeInsets.all(AppDimensions.gutterMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _addressController,
                      style: AppTypography.bodyMd,
                      decoration: InputDecoration(
                        labelText: 'Street Address',
                        labelStyle: AppTypography.labelMd,
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                    const Divider(color: AppColors.outlineVariant),
                    TextField(
                      controller: _cityController,
                      style: AppTypography.bodyMd,
                      decoration: InputDecoration(
                        labelText: 'City / Region',
                        labelStyle: AppTypography.labelMd,
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                    const Divider(color: AppColors.outlineVariant),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: AppTypography.bodyMd,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        labelStyle: AppTypography.labelMd,
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXl),

              // Payment Method Section
              Text('Payment Method', style: AppTypography.titleLg),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildPaymentOption(
                index: 0,
                title: 'Digital Wallet',
                subtitle: 'Google Pay / Apple Pay',
                icon: Icons.account_balance_wallet_rounded,
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildPaymentOption(
                index: 1,
                title: 'Credit / Debit Card',
                subtitle: 'Visa, Mastercard ending in 4242',
                icon: Icons.credit_card_rounded,
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              _buildPaymentOption(
                index: 2,
                title: 'Cash on Delivery',
                subtitle: 'Pay when your sneakers arrive',
                icon: Icons.local_atm_rounded,
              ),
              const SizedBox(height: AppDimensions.gutterXl),

              // Order Summary Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.gutterMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Payment', style: AppTypography.titleMd),
                        Text(
                          '\$${widget.totalAmount.toStringAsFixed(2)}',
                          style: AppTypography.headlineMd.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.security_rounded, size: 14, color: AppColors.outline),
                        const SizedBox(width: 4),
                        Text(
                          'Encrypted & Secure 256-bit checkout',
                          style: AppTypography.bodySm.copyWith(color: AppColors.outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXl),

              // Place Order CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handlePlaceOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: AppDimensions.gutterMd),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    'Place Order (\$${widget.totalAmount.toStringAsFixed(2)})',
                    style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedPayment == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.gutterMd),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer.withValues(alpha: 0.3) : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant),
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
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : AppColors.outline,
            ),
          ],
        ),
      ),
    );
  }
}

