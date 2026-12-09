import 'package:flutter_test/flutter_test.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/data/repositories/product_repository.dart';
import 'package:shot_it/data/services/product_service.dart';
import 'package:shot_it/logic/cubits/product/product_cubit.dart';

class _FakeProductService implements ProductService {
  _FakeProductService(this.products);

  List<ProductModel> products;
  int fetchCount = 0;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    fetchCount++;
    return products;
  }

  @override
  Future<ProductModel?> fetchProductById(String id) async {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }
}

ProductModel _product({
  required String id,
  required String name,
  required String brand,
  required double price,
  String silhouette = '',
  String released = '',
  List<String> gender = const ['men'],
}) {
  return ProductModel(
    id: id,
    name: name,
    brand: brand,
    price: price,
    silhouette: silhouette,
    released: released,
    gender: gender,
  );
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late List<ProductModel> catalog;
  late _FakeProductService service;
  late ProductCubit cubit;

  setUp(() {
    catalog = [
      _product(
        id: '1',
        name: 'Air Jordan 1',
        brand: 'Nike',
        price: 200,
        silhouette: 'Air Jordan 1',
        released: '01-15-2020',
      ),
      _product(
        id: '2',
        name: 'Yeezy Boost 350',
        brand: 'Adidas',
        price: 220,
        silhouette: 'Yeezy Boost 350',
        released: '06-01-2023',
      ),
      _product(
        id: '3',
        name: 'Dunk Low',
        brand: 'Nike',
        price: 100,
        silhouette: 'Dunk Low',
        released: '12-10-2023',
      ),
      _product(
        id: '4',
        name: 'Travis Scott x Air Jordan 1',
        brand: 'Nike',
        price: 0,
        silhouette: 'Air Jordan 1',
      ),
    ];
    service = _FakeProductService(catalog);
    cubit = ProductCubit(ProductRepository(service));
  });

  tearDown(() => cubit.close());

  test(
    'loads products and applies filters locally without new requests',
    () async {
      await cubit.loadProducts();
      expect(service.fetchCount, 1);

      cubit.selectCategory('Basketball');
      cubit.filterByBrand('Nike');
      cubit.setSortOption(ProductSortOption.priceLowToHigh);

      final state = cubit.state as ProductLoaded;
      expect(state.visibleProducts.map((p) => p.id), ['1', '4']);
      expect(service.fetchCount, 1);
    },
  );

  test('filters survive a forced refresh', () async {
    await cubit.loadProducts();
    cubit.selectCategory('Basketball');
    cubit.filterByBrand('Nike');
    cubit.setSortOption(ProductSortOption.priceLowToHigh);

    await cubit.loadProducts(forceRefresh: true);

    final state = cubit.state as ProductLoaded;
    expect(state.selectedCategory, 'Basketball');
    expect(state.selectedBrand, 'Nike');
    expect(state.sortOption, ProductSortOption.priceLowToHigh);
    expect(service.fetchCount, 2);
  });

  test('applyCategory resets the other filters', () async {
    await cubit.loadProducts();
    cubit.filterByBrand('Adidas');
    cubit.searchProducts('yeezy');
    cubit.setSortOption(ProductSortOption.nameDescending);

    cubit.applyCategory('Basketball');

    final state = cubit.state as ProductLoaded;
    expect(state.selectedCategory, 'Basketball');
    expect(state.selectedBrand, ProductLoaded.all);
    expect(state.searchQuery, '');
    expect(state.sortOption, ProductSortOption.recommended);
  });

  test('clearFilters restores the default state', () async {
    await cubit.loadProducts();
    cubit.selectCategory('Basketball');
    cubit.filterByBrand('Nike');
    cubit.filterByGender('men');
    cubit.searchProducts('jordan');
    cubit.setSortOption(ProductSortOption.priceHighToLow);

    cubit.clearFilters();

    final state = cubit.state as ProductLoaded;
    expect(state.hasActiveFilters, isFalse);
    expect(state.hasCustomSort, isFalse);
    expect(state.visibleProducts.length, catalog.length);
  });

  test(
    'a filter applied before loading is kept after products arrive',
    () async {
      cubit.selectCategory('Basketball');
      await cubit.loadProducts();
      await _settle();

      final state = cubit.state as ProductLoaded;
      expect(state.selectedCategory, 'Basketball');
      expect(state.visibleProducts.map((p) => p.id), ['1', '4']);
    },
  );
}
