import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product_model.dart';
import '../../../data/repositories/cart_repository.dart';

class CartItem {
  final ProductModel product;
  final String size;
  final int quantity;

  const CartItem({
    required this.product,
    required this.size,
    required this.quantity,
  });

  double get unitPrice => product.price;

  double get subtotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      size: size,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CartState {
  final List<CartItem> items;

  const CartState({this.items = const []});

  int get itemCount => items.fold(0, (total, item) => total + item.quantity);

  double get subtotal =>
      items.fold(0.0, (total, item) => total + item.subtotal);

  double get deliveryFee => items.isEmpty ? 0.0 : 12.0;

  double get total => subtotal + deliveryFee;

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: items ?? this.items);
  }
}

class CartCubit extends Cubit<CartState> {
  final CartRepository _repository;

  CartCubit(this._repository) : super(const CartState());

  Future<void> loadForCurrentUser() async {
    final items = await _repository.loadForCurrentUser();
    emit(state.copyWith(items: items));
  }

  void clearInMemoryOnly() {
    emit(const CartState());
  }

  Future<void> _persist() async {
    await _repository.saveForCurrentUser(state.items);
  }

  Future<void> addItem({
    required ProductModel product,
    required String size,
    int quantity = 1,
  }) async {
    if (quantity <= 0) return;

    final updated = List<CartItem>.from(state.items);
    final index = updated.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index >= 0) {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + quantity,
      );
    } else {
      updated.add(CartItem(product: product, size: size, quantity: quantity));
    }

    emit(state.copyWith(items: updated));
    await _persist();
  }

  Future<void> incrementItem(int index) async {
    if (index < 0 || index >= state.items.length) return;

    final updated = List<CartItem>.from(state.items);
    updated[index] = updated[index].copyWith(
      quantity: updated[index].quantity + 1,
    );
    emit(state.copyWith(items: updated));
    await _persist();
  }

  Future<void> decrementItem(int index) async {
    if (index < 0 || index >= state.items.length) return;

    final current = state.items[index];
    if (current.quantity <= 1) return;

    final updated = List<CartItem>.from(state.items);
    updated[index] = current.copyWith(quantity: current.quantity - 1);
    emit(state.copyWith(items: updated));
    await _persist();
  }

  Future<void> removeItem(int index) async {
    if (index < 0 || index >= state.items.length) return;

    final updated = List<CartItem>.from(state.items)..removeAt(index);
    emit(state.copyWith(items: updated));
    await _persist();
  }

  Future<void> clear() async {
    emit(const CartState());
    await _repository.clearForCurrentUser();
  }
}
