enum ProductSortOption {
  recommended,
  priceLowToHigh,
  priceHighToLow,
  newestFirst,
  oldestFirst,
  nameAscending,
  nameDescending,
}

extension ProductSortOptionX on ProductSortOption {
  String get label {
    switch (this) {
      case ProductSortOption.recommended:
        return 'Recommended';
      case ProductSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case ProductSortOption.priceHighToLow:
        return 'Price: High to Low';
      case ProductSortOption.newestFirst:
        return 'Newest First';
      case ProductSortOption.oldestFirst:
        return 'Oldest First';
      case ProductSortOption.nameAscending:
        return 'Name: A to Z';
      case ProductSortOption.nameDescending:
        return 'Name: Z to A';
    }
  }
}
