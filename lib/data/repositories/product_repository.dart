import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductRepository {
  final ProductService _productService;

  ProductRepository(this._productService);

  Future<List<ProductModel>> getFeaturedProducts() async {
    final all = await _productService.fetchProducts();
    // In Stitch design: Product 1 (Aero Pulse) and Product 2 (Court Glide)
    return all.where((p) => p.badge == null).toList();
  }

  Future<List<ProductModel>> getNewArrivals() async {
    final all = await _productService.fetchProducts();
    // In Stitch design: Product 3 (Velocity Carbon) and Product 4 (Street Flux Low)
    return all.where((p) => p.badge == 'New').toList();
  }

  Future<List<ProductModel>> getAllProducts() async {
    return _productService.fetchProducts();
  }
}
