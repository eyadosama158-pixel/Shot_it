import 'package:flutter_bloc/flutter_bloc.dart';

class CartState {
  final int itemCount;
  const CartState({this.itemCount = 2}); // 2 items as shown in Stitch header badge

  CartState copyWith({int? itemCount}) {
    return CartState(itemCount: itemCount ?? this.itemCount);
  }
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState(itemCount: 2));

  void addItem() {
    emit(state.copyWith(itemCount: state.itemCount + 1));
  }
}
