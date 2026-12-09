import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/delivery_address_model.dart';
import '../../../data/models/order_record_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../logic/cubits/cart/cart_cubit.dart';

class OrderState {
  final bool placing;
  final String? error;
  final OrderRecordModel? lastPlaced;
  const OrderState({this.placing = false, this.error, this.lastPlaced});

  OrderState copyWith({
    bool? placing,
    String? error,
    OrderRecordModel? lastPlaced,
    bool clearError = false,
    bool clearLast = false,
  }) {
    return OrderState(
      placing: placing ?? this.placing,
      error: clearError ? null : (error ?? this.error),
      lastPlaced: clearLast ? null : (lastPlaced ?? this.lastPlaced),
    );
  }
}

class OrderCubit extends Cubit<OrderState> {
  final OrderRepository _repository;
  OrderCubit(this._repository) : super(const OrderState());

  Future<OrderRecordModel?> placeOrder({
    required List<CartItem> cartItems,
    required String phoneNumber,
    required DeliveryAddressModel address,
    required double subtotal,
    required double deliveryFee,
    required double totalAmount,
  }) async {
    if (state.placing) return null;
    emit(state.copyWith(placing: true, clearError: true));
    try {
      final order = await _repository.placeOrder(
        cartItems: cartItems,
        phoneNumber: phoneNumber,
        address: address,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        totalAmount: totalAmount,
      );
      emit(state.copyWith(placing: false, lastPlaced: order));
      return order;
    } catch (e) {
      emit(
        state.copyWith(
          placing: false,
          error: 'Failed to place order. Please try again.',
        ),
      );
      return null;
    }
  }
}
