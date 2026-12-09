import 'package:flutter_test/flutter_test.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/logic/cubits/product/product_categories.dart';
import 'package:shot_it/logic/cubits/product/product_sort_option.dart';
import 'package:shot_it/logic/cubits/product/product_state.dart';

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

ProductLoaded _loaded(List<ProductModel> products) {
  return ProductLoaded(
    products: products,
    featured: const [],
    newArrivals: const [],
  );
}

void main() {
  final jordan = _product(
    id: '1',
    name: 'Air Jordan 1 Chicago',
    brand: 'Nike',
    price: 200,
    silhouette: 'Air Jordan 1',
    released: '01-15-2020',
  );
  final yeezy = _product(
    id: '2',
    name: 'Yeezy Boost 350',
    brand: 'Adidas',
    price: 220,
    silhouette: 'Yeezy Boost 350',
    released: '06-01-2023',
    gender: ['men', 'women'],
  );
  final dunk = _product(
    id: '3',
    name: 'Dunk Low Court Purple',
    brand: 'Nike',
    price: 100,
    silhouette: 'Dunk Low',
    released: '12-10-2023',
  );
  final travis = _product(
    id: '4',
    name: 'Travis Scott x Air Jordan 1',
    brand: 'Nike',
    price: 0,
    silhouette: 'Air Jordan 1',
    released: '',
  );
  final chuck = _product(
    id: '5',
    name: 'Converse Chuck 70',
    brand: 'Converse',
    price: 150,
    silhouette: 'Converse Chuck 70',
    released: 'not-a-date',
    gender: ['women'],
  );
  final catalog = [jordan, yeezy, dunk, travis, chuck];

  group('releasedDate parsing', () {
    test('parses the API MM-DD-YYYY format', () {
      expect(jordan.releasedDate, DateTime(2020, 1, 15));
    });

    test('parses ISO dates', () {
      final product = _product(
        id: 'x',
        name: 'x',
        brand: 'x',
        price: 1,
        released: '2023-11-20',
      );
      expect(product.releasedDate, DateTime(2023, 11, 20));
    });

    test('returns null for missing or invalid dates', () {
      expect(travis.releasedDate, isNull);
      expect(chuck.releasedDate, isNull);
    });
  });

  group('sorting', () {
    test('recommended preserves the original order', () {
      final result = _loaded(catalog).visibleProducts;
      expect(result.map((p) => p.id), ['1', '2', '3', '4', '5']);
    });

    test('price low to high sorts ascending and keeps missing prices last', () {
      final state = _loaded(catalog)
          .copyWith(sortOption: ProductSortOption.priceLowToHigh);
      final result = state.visibleProducts;
      expect(result.map((p) => p.id), ['3', '5', '1', '2', '4']);
    });

    test(
      'price high to low sorts descending and keeps missing prices last',
      () {
        final state = _loaded(catalog)
            .copyWith(sortOption: ProductSortOption.priceHighToLow);
        final result = state.visibleProducts;
        expect(result.map((p) => p.id), ['2', '1', '5', '3', '4']);
      },
    );

    test('newest first sorts by release date and keeps invalid dates last', () {
      final state = _loaded(catalog)
          .copyWith(sortOption: ProductSortOption.newestFirst);
      final result = state.visibleProducts;
      expect(result.map((p) => p.id), ['3', '2', '1', '5', '4']);
    });

    test('oldest first sorts by release date and keeps invalid dates last', () {
      final state = _loaded(catalog)
          .copyWith(sortOption: ProductSortOption.oldestFirst);
      final result = state.visibleProducts;
      expect(result.map((p) => p.id), ['1', '2', '3', '5', '4']);
    });

    test('name A to Z and Z to A', () {
      final ascending = _loaded(catalog)
          .copyWith(sortOption: ProductSortOption.nameAscending);
      final descending = _loaded(catalog)
          .copyWith(sortOption: ProductSortOption.nameDescending);

      expect(ascending.visibleProducts.map((p) => p.id), [
        '1',
        '5',
        '3',
        '4',
        '2',
      ]);
      expect(descending.visibleProducts.map((p) => p.id), [
        '2',
        '4',
        '3',
        '5',
        '1',
      ]);
    });

    test('sorting never mutates the original list or duplicates products', () {
      final originalIds = catalog.map((p) => p.id).toList();
      final state = _loaded(catalog)
          .copyWith(sortOption: ProductSortOption.priceLowToHigh);
      final result = state.visibleProducts;

      expect(catalog.map((p) => p.id), originalIds);
      expect(result.length, catalog.length);
      expect(result.map((p) => p.id).toSet().length, catalog.length);
    });

    test('identical names and prices are all retained', () {
      final a = _product(id: 'a', name: 'Same Shoe', brand: 'Nike', price: 100);
      final b = _product(id: 'b', name: 'Same Shoe', brand: 'Nike', price: 100);
      final state = _loaded([a, b])
          .copyWith(sortOption: ProductSortOption.nameAscending);

      expect(state.visibleProducts.length, 2);
    });
  });

  group('category filtering', () {
    test('basketball matches Air Jordan silhouettes', () {
      final state = _loaded(catalog).copyWith(selectedCategory: 'Basketball');
      expect(state.visibleProducts.map((p) => p.id), ['1', '4']);
    });

    test('running matches Boost silhouettes', () {
      final state = _loaded(catalog).copyWith(selectedCategory: 'Running');
      expect(state.visibleProducts.map((p) => p.id), ['2']);
    });

    test('court classics matches court silhouettes', () {
      final state = _loaded(catalog)
          .copyWith(selectedCategory: 'Court Classics');
      expect(state.visibleProducts.map((p) => p.id), ['3', '5']);
    });

    test('limited editions matches collaboration names', () {
      final state = _loaded(catalog)
          .copyWith(selectedCategory: 'Limited Editions');
      expect(state.visibleProducts.map((p) => p.id), ['4']);
    });

    test('unknown categories degrade to an empty result', () {
      final state = _loaded(catalog).copyWith(selectedCategory: 'Skiing');
      expect(state.visibleProducts, isEmpty);
    });

    test('category list contains the displayed category names', () {
      expect(
        ProductCategories.options,
        containsAll(<String>[
          'All',
          'Running',
          'Basketball',
          'Lifestyle',
          'Training & Gym',
          'Court Classics',
          'Limited Editions',
        ]),
      );
    });
  });

  group('combined filtering', () {
    test('brand, category, gender and search query all apply', () {
      final state = _loaded(catalog).copyWith(
        selectedBrand: 'Nike',
        selectedCategory: 'Basketball',
        selectedGender: 'men',
        searchQuery: 'jordan',
        sortOption: ProductSortOption.priceLowToHigh,
      );

      expect(state.visibleProducts.map((p) => p.id), ['1', '4']);
    });

    test('gender filter keeps other filters intact', () {
      final state = _loaded(catalog)
          .copyWith(
            selectedBrand: 'Nike',
            selectedCategory: 'Basketball',
            selectedGender: 'men',
          )
          .copyWith(selectedGender: 'women');

      expect(state.selectedBrand, 'Nike');
      expect(state.selectedCategory, 'Basketball');
      expect(state.visibleProducts, isEmpty);
    });

    test('search combines with sorting', () {
      final state = _loaded(catalog).copyWith(
        searchQuery: 'nike',
        sortOption: ProductSortOption.priceLowToHigh,
      );
      final result = state.visibleProducts;
      expect(result.map((p) => p.id), ['3', '1', '4']);
      expect(result.length, 3);
    });

    test('clearing one filter leaves the others untouched', () {
      final state = _loaded(catalog)
          .copyWith(
            selectedBrand: 'Nike',
            selectedCategory: 'Basketball',
            selectedGender: 'men',
          )
          .copyWith(selectedBrand: ProductLoaded.all);

      expect(state.selectedBrand, ProductLoaded.all);
      expect(state.selectedCategory, 'Basketball');
      expect(state.selectedGender, 'men');
    });

    test('hasActiveFilters tracks category, brand, gender and search', () {
      expect(_loaded(catalog).hasActiveFilters, isFalse);
      expect(
        _loaded(catalog)
            .copyWith(selectedCategory: 'Basketball')
            .hasActiveFilters,
        isTrue,
      );
      expect(
        _loaded(catalog).copyWith(selectedBrand: 'Nike').hasActiveFilters,
        isTrue,
      );
      expect(
        _loaded(catalog).copyWith(selectedGender: 'men').hasActiveFilters,
        isTrue,
      );
      expect(
        _loaded(catalog).copyWith(searchQuery: 'jordan').hasActiveFilters,
        isTrue,
      );
    });
  });
}
