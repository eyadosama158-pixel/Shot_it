import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/models/delivery_address_model.dart';
import '../../../logic/cubits/cart/cart_cubit.dart';
import '../../../logic/cubits/customer/customer_cubit.dart';
import '../../../logic/cubits/customer/customer_state.dart';
import '../../../logic/cubits/order/order_cubit.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalAmount;

  const CheckoutScreen({super.key, this.totalAmount = 0});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPayment = 0;
  DeliveryAddressModel? _deliveryAddress;
  final _phoneController = TextEditingController();
  bool _prefilled = false;
  bool _savingPhone = false;
  bool _savingAddress = false;
  String? _lastSyncedPhone;
  DeliveryAddressModel? _lastSyncedAddress;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _prefillFromProfile(CustomerState state) {
    final profile = state.profile;
    if (profile == null) return;

    final phone = profile.phoneNumber?.trim();
    if (phone != null && phone.isNotEmpty) {
      final local = _phoneController.text.trim();
      final canApplyPhone = local.isEmpty || local == (_lastSyncedPhone ?? '');
      if (canApplyPhone && local != phone) {
        _phoneController.text = phone;
      }
      _lastSyncedPhone = phone;
    }

    final addr = profile.deliveryAddress;
    if (addr != null) {
      final canApplyAddress =
          _deliveryAddress == null || _deliveryAddress == _lastSyncedAddress;
      if (canApplyAddress) {
        _deliveryAddress = addr;
      }
      _lastSyncedAddress = addr;
    }

    _prefilled = true;
  }

  Future<void> _chooseDeliveryLocation() async {
    final result = await context.push<DeliveryAddressModel>(
      '/location-picker',
      extra: _deliveryAddress,
    );
    if (!mounted || result == null) return;
    setState(() => _deliveryAddress = result);
  }

  Future<void> _savePhone() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnack('Enter a phone number first.');
      return;
    }
    setState(() => _savingPhone = true);
    final ok = await context.read<CustomerCubit>().savePhoneNumber(phone);
    if (!mounted) return;
    setState(() => _savingPhone = false);
    _showSnack(ok ? 'Phone number saved.' : 'Failed to save phone number.');
  }

  Future<void> _saveAddress() async {
    final address = _deliveryAddress;
    if (address == null) {
      _showSnack('Choose a delivery location first.');
      return;
    }
    setState(() => _savingAddress = true);
    final ok = await context.read<CustomerCubit>().saveDeliveryAddress(address);
    if (!mounted) return;
    setState(() => _savingAddress = false);
    _showSnack(
      ok ? 'Delivery address saved.' : 'Failed to save delivery address.',
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _handlePlaceOrder() async {
    final orderCubit = context.read<OrderCubit>();
    final cartCubit = context.read<CartCubit>();
    final cart = cartCubit.state;
    final address = _deliveryAddress;
    final phone = _phoneController.text.trim();

    if (orderCubit.state.placing) return;
    if (cart.items.isEmpty) {
      _showSnack('Your cart is empty.');
      return;
    }
    if (address == null) {
      _showSnack('Please choose your delivery location first.');
      return;
    }
    if (phone.isEmpty) {
      _showSnack('Please enter your phone number first.');
      return;
    }

    final order = await orderCubit.placeOrder(
      cartItems: List<CartItem>.from(cart.items),
      phoneNumber: phone,
      address: address,
      subtotal: cart.subtotal,
      deliveryFee: cart.deliveryFee,
      totalAmount: cart.total,
    );

    if (!mounted) return;
    if (order == null) {
      _showSnack(
        orderCubit.state.error ?? 'Failed to place order. Please try again.',
      );
      return;
    }

    // Local save succeeded (repository only returns after local upsert). Clear cart now.
    await cartCubit.clear();
    if (!mounted) return;

    if (order.syncStatus != 'synced') {
      _showSnack('Order saved locally. Cloud sync pending.');
    }

    context.go('/order/${order.orderId}', extra: order.toDisplayMap());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerCubit, CustomerState>(
      listenWhen: (p, c) => p.profile != c.profile || p.status != c.status,
      listener: (context, state) {
        final beforePhone = _phoneController.text;
        final beforeAddr = _deliveryAddress;
        _prefillFromProfile(state);
        if (mounted &&
            (beforePhone != _phoneController.text ||
                beforeAddr != _deliveryAddress)) {
          setState(() {});
        }
      },
      builder: (context, customerState) {
        if (!_prefilled && customerState.profile != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _prefilled) return;
            setState(() => _prefillFromProfile(customerState));
          });
        }

        return BlocBuilder<CartCubit, CartState>(
          builder: (context, cart) {
            final placing = context.watch<OrderCubit>().state.placing;
            return Scaffold(
              backgroundColor: context.colors.surface,
              appBar: AppBar(
                backgroundColor: context.colors.surface,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: context.colors.onSurface,
                  ),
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
                      Text('Order Summary', style: AppTypography.titleLg),
                      const SizedBox(height: AppDimensions.gutterSm),
                      if (cart.items.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppDimensions.gutterMd),
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMd,
                            ),
                            border: Border.all(
                              color: context.colors.outlineVariant,
                            ),
                          ),
                          child: Text(
                            'Your cart is empty.',
                            style: AppTypography.bodyMd,
                          ),
                        )
                      else
                        ...cart.items.map(
                          (item) => Container(
                            margin: const EdgeInsets.only(
                              bottom: AppDimensions.gutterSm,
                            ),
                            padding: const EdgeInsets.all(
                              AppDimensions.gutterMd,
                            ),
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.brand,
                                        style: AppTypography.labelSm.copyWith(
                                          color: context.colors.primary,
                                        ),
                                      ),
                                      Text(
                                        item.product.name,
                                        style: AppTypography.titleMd,
                                      ),
                                      Text(
                                        'Size: US ${item.size} • Qty: ${item.quantity}',
                                        style: AppTypography.bodySm.copyWith(
                                          color:
                                              context.colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '\$${item.subtotal.toStringAsFixed(2)}',
                                  style: AppTypography.titleMd.copyWith(
                                    color: context.colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: AppDimensions.gutterLg),

                      Text('Delivery Address', style: AppTypography.titleLg),
                      const SizedBox(height: AppDimensions.gutterSm),
                      _buildDeliveryLocationCard(),
                      const SizedBox(height: AppDimensions.gutterSm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _savingAddress ? null : _saveAddress,
                          icon: _savingAddress
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(
                            _savingAddress ? 'Saving...' : 'Save address',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.gutterSm),
                      _buildPhoneCard(),
                      const SizedBox(height: AppDimensions.gutterSm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _savingPhone ? null : _savePhone,
                          icon: _savingPhone
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(
                            _savingPhone ? 'Saving...' : 'Save phone',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.gutterLg),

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

                      Container(
                        padding: const EdgeInsets.all(AppDimensions.gutterMd),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMd,
                          ),
                        ),
                        child: Column(
                          children: [
                            _summaryRow('Subtotal', cart.subtotal),
                            const SizedBox(height: AppDimensions.gutterXs),
                            _summaryRow('Delivery', cart.deliveryFee),
                            Divider(color: context.colors.outlineVariant),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Payment',
                                  style: AppTypography.titleMd,
                                ),
                                Text(
                                  '\$${cart.total.toStringAsFixed(2)}',
                                  style: AppTypography.headlineMd.copyWith(
                                    color: context.colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.gutterXl),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: placing ? null : _handlePlaceOrder,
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
                          child: placing
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: context.colors.onPrimary,
                                  ),
                                )
                              : Text(
                                  'Place Order (\$${cart.total.toStringAsFixed(2)})',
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
          },
        );
      },
    );
  }

  Widget _summaryRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMd),
        Text('\$${value.toStringAsFixed(2)}', style: AppTypography.titleMd),
      ],
    );
  }

  Widget _buildDeliveryLocationCard() {
    final address = _deliveryAddress;
    final hasAddress = address != null;
    final unitLine = address?.unitDetailsLine ?? '';
    final region = [address?.city, address?.area]
        .where((part) => part != null && part.trim().isNotEmpty)
        .cast<String>()
        .join(', ');

    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      onTap: _chooseDeliveryLocation,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.gutterMd),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: hasAddress
                ? context.colors.primary
                : context.colors.outlineVariant,
            width: hasAddress ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: BorderRadius.circular(
                  AppDimensions.radiusDefault,
                ),
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: context.colors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppDimensions.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasAddress
                        ? 'Delivery Location'
                        : 'Choose Delivery Location',
                    style: AppTypography.titleMd,
                  ),
                  const SizedBox(height: 2),
                  if (!hasAddress)
                    Text(
                      'Pin your exact delivery spot on the map.',
                      style: AppTypography.bodySm.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    )
                  else ...[
                    Text(address.fullAddress, style: AppTypography.bodySm),
                    if (unitLine.isNotEmpty)
                      Text(
                        unitLine,
                        style: AppTypography.bodySm.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    if (region.isNotEmpty)
                      Text(
                        region,
                        style: AppTypography.bodySm.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.gutterSm),
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Row(
                children: [
                  Text(
                    hasAddress ? 'Change' : 'Select',
                    style: AppTypography.labelMd.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: context.colors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.gutterMd),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: TextField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        style: AppTypography.bodyMd,
        decoration: InputDecoration(
          labelText: 'Phone Number',
          labelStyle: AppTypography.labelMd,
          prefixIcon: Icon(
            Icons.phone_outlined,
            size: 18,
            color: context.colors.outline,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
          border: InputBorder.none,
          isDense: true,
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
      onTap: () => setState(() => _selectedPayment = index),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.gutterMd),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primaryContainer.withValues(alpha: 0.3)
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: isSelected
                ? context.colors.primary
                : context.colors.outlineVariant,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppDimensions.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMd),
                  Text(
                    subtitle,
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: context.colors.primary)
            else
              Icon(Icons.circle_outlined, color: context.colors.outlineVariant),
          ],
        ),
      ),
    );
  }
}
