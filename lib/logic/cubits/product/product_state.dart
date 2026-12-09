import '../../../../data/models/product_model.dart';
import 'product_categories.dart';
import 'product_sort_option.dart';

abstract class ProductState {
  const ProductState();
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductError extends ProductState {
  final String message;

  const ProductError(this.message);
}

class ProductLoaded extends ProductState {
  static const String all = ProductCategories.all;

  final List<ProductModel> products;
  final List<ProductModel> featured;
  final List<ProductModel> newArrivals;
  final String selectedCategory;
  final String selectedBrand;
  final String selectedGender;
  final String selectedSilhouette;
  final String searchQuery;
  final ProductSortOption sortOption;

  const ProductLoaded({
    required this.products,
    required this.featured,
    required this.newArrivals,
    this.selectedCategory = all,
    this.selectedBrand = all,
    this.selectedGender = all,
    this.selectedSilhouette = all,
    this.searchQuery = '',
    this.sortOption = ProductSortOption.recommended,
  });

  /// Derives the products currently visible to the user from the original
  /// product list. The original [products] list is never mutated.
  List<ProductModel> get visibleProducts {
    final query = searchQuery.trim().toLowerCase();

    final filtered = products
        .where((product) {
          final matchesQuery =
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query) ||
              product.silhouette.toLowerCase().contains(query) ||
              product.color.toLowerCase().contains(query);

          final matchesCategory = ProductCategories.matches(
            product,
            selectedCategory,
          );

          final matchesBrand =
              selectedBrand == all ||
              product.brand.toLowerCase() == selectedBrand.toLowerCase();

          final matchesGender =
              selectedGender == all ||
              product.gender.any(
                (gender) =>
                    gender.toLowerCase() == selectedGender.toLowerCase(),
              );

          final matchesSilhouette =
              selectedSilhouette == all ||
              product.silhouette.toLowerCase() ==
                  selectedSilhouette.toLowerCase();

          return matchesQuery &&
              matchesCategory &&
              matchesBrand &&
              matchesGender &&
              matchesSilhouette;
        })
        .toList(growable: false);

    return _applySorting(filtered);
  }

  List<ProductModel> _applySorting(List<ProductModel> items) {
    if (sortOption == ProductSortOption.recommended || items.length < 2) {
      return items;
    }

    final sorted = [...items];

    switch (sortOption) {
      case ProductSortOption.recommended:
        break;
      case ProductSortOption.priceLowToHigh:
        sorted.sort((a, b) => _comparePrice(a, b, ascending: true));
        break;
      case ProductSortOption.priceHighToLow:
        sorted.sort((a, b) => _comparePrice(a, b, ascending: false));
        break;
      case ProductSortOption.newestFirst:
        sorted.sort((a, b) => _compareReleased(a, b, newestFirst: true));
        break;
      case ProductSortOption.oldestFirst:
        sorted.sort((a, b) => _compareReleased(a, b, newestFirst: false));
        break;
      case ProductSortOption.nameAscending:
        sorted.sort(_compareName);
        break;
      case ProductSortOption.nameDescending:
        sorted.sort((a, b) => _compareName(b, a));
        break;
    }

    return sorted;
  }

  int _comparePrice(ProductModel a, ProductModel b, {required bool ascending}) {
    final aMissing = a.price <= 0;
    final bMissing = b.price <= 0;

    // Missing/unknown prices are always pushed to the end.
    if (aMissing != bMissing) return aMissing ? 1 : -1;

    if (!aMissing) {
      final comparison = a.price.compareTo(b.price);
      if (comparison != 0) return ascending ? comparison : -comparison;
    }

    return _compareName(a, b);
  }

  int _compareReleased(
    ProductModel a,
    ProductModel b, {
    required bool newestFirst,
  }) {
    final aDate = a.releasedDate;
    final bDate = b.releasedDate;

    // Missing/invalid release dates are always pushed to the end.
    if (aDate == null && bDate == null) return _compareName(a, b);
    if (aDate == null) return 1;
    if (bDate == null) return -1;

    final comparison = aDate.compareTo(bDate);
    if (comparison != 0) return newestFirst ? -comparison : comparison;

    return _compareName(a, b);
  }

  int _compareName(ProductModel a, ProductModel b) {
    final comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (comparison != 0) return comparison;
    return a.id.compareTo(b.id);
  }

  List<String> get availableBrands =>
      _options(products.map((product) => product.brand));

  List<String> get availableGenders => _options(
    products
        .expand((product) => product.gender)
        .map((gender) => gender.toLowerCase()),
  );

  List<String> get availableSilhouettes =>
      _options(products.map((product) => product.silhouette));

  List<String> get availableCategories => ProductCategories.options;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategory != all ||
      selectedBrand != all ||
      selectedGender != all ||
      selectedSilhouette != all;

  bool get hasCustomSort => sortOption != ProductSortOption.recommended;

  ProductModel? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  ProductLoaded copyWith({
    List<ProductModel>? products,
    List<ProductModel>? featured,
    List<ProductModel>? newArrivals,
    String? selectedCategory,
    String? selectedBrand,
    String? selectedGender,
    String? selectedSilhouette,
    String? searchQuery,
    ProductSortOption? sortOption,
  }) {
    return ProductLoaded(
      products: products ?? this.products,
      featured: featured ?? this.featured,
      newArrivals: newArrivals ?? this.newArrivals,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedBrand: selectedBrand ?? this.selectedBrand,
      selectedGender: selectedGender ?? this.selectedGender,
      selectedSilhouette: selectedSilhouette ?? this.selectedSilhouette,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  static List<String> _options(Iterable<String> values) {
    final unique = <String>{};
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) unique.add(trimmed);
    }

    final sorted = unique.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return [all, ...sorted];
  }
}
