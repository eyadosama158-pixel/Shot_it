import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> featured;
  final List<ProductModel> newArrivals;
  final String selectedCategory;

  ProductLoaded({
    required this.featured,
    required this.newArrivals,
    this.selectedCategory = 'All',
  });

  ProductLoaded copyWith({
    List<ProductModel>? featured,
    List<ProductModel>? newArrivals,
    String? selectedCategory,
  }) {
    return ProductLoaded(
      featured: featured ?? this.featured,
      newArrivals: newArrivals ?? this.newArrivals,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _productRepository;

  ProductCubit(this._productRepository) : super(ProductInitial());

  Future<void> loadProducts() async {
    emit(ProductLoading());
    try {
      final featured = await _productRepository.getFeaturedProducts();
      final newArrivals = await _productRepository.getNewArrivals();
      emit(ProductLoaded(
        featured: featured,
        newArrivals: newArrivals,
        selectedCategory: 'All',
      ));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  void selectCategory(String category) {
    if (state is ProductLoaded) {
      final current = state as ProductLoaded;
      emit(current.copyWith(selectedCategory: category));
    }
  }

  void toggleFavorite(String productId) {
    if (state is ProductLoaded) {
      final current = state as ProductLoaded;
      final updatedFeatured = current.featured.map((p) {
        if (p.id == productId) {
          return p.copyWith(isFavorite: !p.isFavorite);
        }
        return p;
      }).toList();

      final updatedNewArrivals = current.newArrivals.map((p) {
        if (p.id == productId) {
          return p.copyWith(isFavorite: !p.isFavorite);
        }
        return p;
      }).toList();

      emit(current.copyWith(
        featured: updatedFeatured,
        newArrivals: updatedNewArrivals,
      ));
    }
  }
}
