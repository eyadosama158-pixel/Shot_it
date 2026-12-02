import '../../../../data/models/product_model.dart';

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
  static const String all = 'All';

  final List<ProductModel> products;
  final List<ProductModel> featured;
  final List<ProductModel> newArrivals;
  final String selectedCategory;
  final String selectedBrand;
  final String selectedGender;
  final String selectedSilhouette;
  final String searchQuery;

  const ProductLoaded({
    required this.products,
    required this.featured,
    required this.newArrivals,
    this.selectedCategory = all,
    this.selectedBrand = all,
    this.selectedGender = all,
    this.selectedSilhouette = all,
    this.searchQuery = '',
  });

  List<ProductModel> get visibleProducts {
    final query = searchQuery.trim().toLowerCase();

    return products
        .where((product) {
          final matchesQuery =
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query) ||
              product.silhouette.toLowerCase().contains(query) ||
              product.color.toLowerCase().contains(query);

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
              matchesBrand &&
              matchesGender &&
              matchesSilhouette;
        })
        .toList(growable: false);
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

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedBrand != all ||
      selectedGender != all ||
      selectedSilhouette != all;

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
