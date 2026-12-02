import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/services/product_service.dart';
import 'product_state.dart';

export 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _productRepository;

  List<ProductModel> _products = const [];
  bool _hasLoadedProducts = false;
  bool _isLoading = false;

  ProductCubit(this._productRepository) : super(const ProductInitial());

  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (_isLoading) return;

    if (!forceRefresh && _hasLoadedProducts) {
      if (state is! ProductLoaded) _emitLoaded(_products);
      return;
    }

    final previous = state is ProductLoaded ? state as ProductLoaded : null;
    _isLoading = true;
    emit(const ProductLoading());

    try {
      final products = await _productRepository.getAllProducts(
        forceRefresh: forceRefresh,
      );
      _products = products;
      _hasLoadedProducts = true;
      _emitLoaded(products, previous: previous);
    } catch (error) {
      emit(ProductError(_messageFor(error)));
    } finally {
      _isLoading = false;
    }
  }

  Future<ProductModel?> getProductById(String id) async {
    ProductModel? findCached() {
      for (final product in _products) {
        if (product.id == id) return product;
      }
      return null;
    }

    final cached = findCached();
    if (cached != null) return cached;

    await loadProducts();

    final loaded = findCached();
    if (loaded != null) return loaded;

    return _productRepository.getProductById(id);
  }

  void selectCategory(String category) {
    _updateLoaded((current) => current.copyWith(selectedCategory: category));
  }

  void searchProducts(String query) {
    _updateLoaded((current) => current.copyWith(searchQuery: query));
  }

  void filterByBrand(String brand) {
    _updateLoaded((current) => current.copyWith(selectedBrand: brand));
  }

  void filterByGender(String gender) {
    _updateLoaded((current) => current.copyWith(selectedGender: gender));
  }

  void filterBySilhouette(String silhouette) {
    _updateLoaded(
      (current) => current.copyWith(selectedSilhouette: silhouette),
    );
  }

  void clearFilters() {
    _updateLoaded(
      (current) => current.copyWith(
        selectedBrand: ProductLoaded.all,
        selectedGender: ProductLoaded.all,
        selectedSilhouette: ProductLoaded.all,
        searchQuery: '',
      ),
    );
  }

  void toggleFavorite(String productId) {
    ProductModel toggle(ProductModel product) {
      if (product.id == productId) {
        return product.copyWith(isFavorite: !product.isFavorite);
      }
      return product;
    }

    _products = _products.map(toggle).toList(growable: false);
    _updateLoaded(
      (current) => current.copyWith(
        products: current.products.map(toggle).toList(growable: false),
        featured: current.featured.map(toggle).toList(growable: false),
        newArrivals: current.newArrivals.map(toggle).toList(growable: false),
      ),
    );
  }

  void _updateLoaded(ProductLoaded Function(ProductLoaded) update) {
    final current = state;
    if (current is ProductLoaded) {
      emit(update(current));
      return;
    }

    if (!_hasLoadedProducts) {
      loadProducts().then((_) {
        final loaded = state;
        if (loaded is ProductLoaded) emit(update(loaded));
      });
      return;
    }

    _emitLoaded(_products);
    final loaded = state;
    if (loaded is ProductLoaded) emit(update(loaded));
  }

  void _emitLoaded(List<ProductModel> products, {ProductLoaded? previous}) {
    final featured = products.take(4).toList(growable: false);
    final featuredIds = featured.map((product) => product.id).toSet();
    final sortedByRelease = [...products]
      ..sort((a, b) {
        final aDate = a.releasedDate;
        final bDate = b.releasedDate;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });

    var newArrivals = sortedByRelease
        .where((product) => !featuredIds.contains(product.id))
        .take(4)
        .toList(growable: false);
    if (newArrivals.isEmpty) {
      newArrivals = products.take(4).toList(growable: false);
    }

    emit(
      ProductLoaded(
        products: products,
        featured: featured,
        newArrivals: newArrivals,
        selectedCategory: previous?.selectedCategory ?? ProductLoaded.all,
        selectedBrand: previous?.selectedBrand ?? ProductLoaded.all,
        selectedGender: previous?.selectedGender ?? ProductLoaded.all,
        selectedSilhouette: previous?.selectedSilhouette ?? ProductLoaded.all,
        searchQuery: previous?.searchQuery ?? '',
      ),
    );
  }

  String _messageFor(Object error) {
    if (error is ProductServiceException) return error.message;
    return 'Unable to load sneakers. Please try again.';
  }
}
