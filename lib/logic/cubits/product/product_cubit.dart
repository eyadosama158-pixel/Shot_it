import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/services/product_service.dart';
import 'product_sort_option.dart';
import 'product_state.dart';

export 'product_categories.dart';
export 'product_sort_option.dart';
export 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _productRepository;

  List<ProductModel> _products = const [];
  bool _hasLoadedProducts = false;
  Future<void>? _loadFuture;

  ProductCubit(this._productRepository) : super(const ProductInitial());

  Future<void> loadProducts({bool forceRefresh = false}) {
    // Never run two loads at once; await the in-flight request instead so a
    // slower response can not overwrite a newer state.
    final inFlight = _loadFuture;
    if (inFlight != null) return inFlight;

    if (!forceRefresh && _hasLoadedProducts) {
      if (state is! ProductLoaded) _emitLoaded(_products);
      return Future.value();
    }

    final previous = state is ProductLoaded ? state as ProductLoaded : null;
    final future = _performLoad(forceRefresh: forceRefresh, previous: previous);
    _loadFuture = future;

    return future.whenComplete(() {
      if (identical(_loadFuture, future)) {
        _loadFuture = null;
      }
    });
  }

  Future<void> _performLoad({
    required bool forceRefresh,
    ProductLoaded? previous,
  }) async {
    emit(const ProductLoading());

    try {
      final products = await _productRepository.getAllProducts(
        forceRefresh: forceRefresh,
      );
      _products = _dedupeById(products);
      _hasLoadedProducts = true;
      _emitLoaded(_products, previous: previous);
    } catch (error) {
      emit(ProductError(_messageFor(error)));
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
    final target = category.trim().isEmpty ? ProductLoaded.all : category;
    _updateLoaded((current) => current.copyWith(selectedCategory: target));
  }

  /// Applies a category coming from another screen (for example the Explore
  /// grid) and, when requested, starts from a clean filter state.
  void applyCategory(String category, {bool resetOtherFilters = true}) {
    final target = category.trim().isEmpty ? ProductLoaded.all : category;

    _updateLoaded((current) {
      if (!resetOtherFilters) {
        return current.copyWith(selectedCategory: target);
      }

      return current.copyWith(
        selectedCategory: target,
        selectedBrand: ProductLoaded.all,
        selectedGender: ProductLoaded.all,
        selectedSilhouette: ProductLoaded.all,
        searchQuery: '',
        sortOption: ProductSortOption.recommended,
      );
    });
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

  void setSortOption(ProductSortOption option) {
    _updateLoaded((current) => current.copyWith(sortOption: option));
  }

  void clearFilters() {
    _updateLoaded(
      (current) => current.copyWith(
        selectedCategory: ProductLoaded.all,
        selectedBrand: ProductLoaded.all,
        selectedGender: ProductLoaded.all,
        selectedSilhouette: ProductLoaded.all,
        searchQuery: '',
        sortOption: ProductSortOption.recommended,
      ),
    );
  }

  void _updateLoaded(ProductLoaded Function(ProductLoaded) update) {
    final current = state;
    if (current is ProductLoaded) {
      emit(update(current));
      return;
    }

    loadProducts().then((_) {
      final loaded = state;
      if (loaded is ProductLoaded) emit(update(loaded));
    });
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
        sortOption: previous?.sortOption ?? ProductSortOption.recommended,
      ),
    );
  }

  List<ProductModel> _dedupeById(List<ProductModel> products) {
    final seen = <String>{};
    final unique = <ProductModel>[];

    for (final product in products) {
      if (seen.add(product.id)) unique.add(product);
    }

    return List<ProductModel>.unmodifiable(unique);
  }

  String _messageFor(Object error) {
    if (error is ProductServiceException) return error.message;
    return 'Unable to load sneakers. Please try again.';
  }
}
