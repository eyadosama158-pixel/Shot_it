import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductRepository {
  final ProductService _productService;

  List<ProductModel>? _cachedProducts;
  Future<List<ProductModel>>? _inFlightRequest;

  ProductRepository(this._productService);

  Future<List<ProductModel>> getAllProducts({bool forceRefresh = false}) {
    if (!forceRefresh) {
      final cached = _cachedProducts;
      if (cached != null) return Future.value(cached);

      final inFlight = _inFlightRequest;
      if (inFlight != null) return inFlight;
    }

    final request = _productService.fetchProducts().then((products) {
      final snapshot = List<ProductModel>.unmodifiable(products);
      _cachedProducts = snapshot;
      return snapshot;
    });

    _inFlightRequest = request;
    return request.whenComplete(() {
      if (identical(_inFlightRequest, request)) {
        _inFlightRequest = null;
      }
    });
  }

  Future<ProductModel?> getProductById(
    String id, {
    bool forceRefresh = false,
  }) async {
    final products = await getAllProducts(forceRefresh: forceRefresh);
    for (final product in products) {
      if (product.id == id) return product;
    }

    final product = await _productService.fetchProductById(id);
    if (product != null) {
      _cachedProducts = List<ProductModel>.unmodifiable([
        ...?(_cachedProducts),
        product,
      ]);
    }
    return product;
  }

  Future<List<ProductModel>> getFeaturedProducts() async {
    final products = await getAllProducts();
    return products.take(4).toList(growable: false);
  }

  Future<List<ProductModel>> getNewArrivals() async {
    final products = await getAllProducts();
    final sorted = [...products]
      ..sort((a, b) {
        final aDate = a.releasedDate;
        final bDate = b.releasedDate;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
    return sorted.take(4).toList(growable: false);
  }
}
