import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/product/product_cubit.dart';
import '../../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  final String? initialCategory;

  const SearchScreen({super.key, this.initialCategory});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final cubit = context.read<ProductCubit>();
    await cubit.loadProducts();
    if (!mounted) return;

    final category = widget.initialCategory?.trim();
    if (category != null && category.isNotEmpty) {
      if (_searchController.text.isNotEmpty) {
        _searchController.clear();
        setState(() {
          _searchQuery = '';
        });
      }
      cubit.applyCategory(category, resetOtherFilters: true);
      return;
    }

    final state = cubit.state;
    if (state is ProductLoaded && state.searchQuery.isNotEmpty) {
      _searchController.text = state.searchQuery;
      setState(() {
        _searchQuery = state.searchQuery;
      });
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
    context.read<ProductCubit>().clearFilters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(),
            Expanded(
              child: BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  return Column(
                    children: [
                      _buildFilters(state),
                      const SizedBox(height: AppDimensions.gutterLg),
                      Expanded(child: _buildResults(state)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.pageMargin,
        right: AppDimensions.pageMargin,
        top: AppDimensions.gutterLg,
        bottom: AppDimensions.gutterMd,
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: context.colors.onSurface,
            ),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.gutterLg,
                vertical: AppDimensions.gutterXs,
              ),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                border: Border.all(color: context.colors.outlineVariant),
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: context.colors.outline,
                  ),
                  const SizedBox(width: AppDimensions.gutterSm),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: AppTypography.bodyMd,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                        context.read<ProductCubit>().searchProducts(val);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search sneakers, brands...',
                        hintStyle: AppTypography.bodyMd.copyWith(
                          color: context.colors.outline,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                        context.read<ProductCubit>().searchProducts('');
                      },
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: context.colors.outline,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ProductState state) {
    final loaded = state is ProductLoaded ? state : null;
    final sortOptions = ProductSortOption.values;
    final selectedSort = loaded?.sortOption ?? ProductSortOption.recommended;

    return Column(
      children: [
        _buildFilterRow(
          label: 'Category',
          values: loaded?.availableCategories ?? ProductCategories.options,
          selected: loaded?.selectedCategory ?? ProductLoaded.all,
          onSelected: (value) {
            context.read<ProductCubit>().selectCategory(value);
          },
        ),
        const SizedBox(height: AppDimensions.gutterSm),
        _buildFilterRow(
          label: 'Brand',
          values: loaded?.availableBrands ?? const [ProductLoaded.all],
          selected: loaded?.selectedBrand ?? ProductLoaded.all,
          onSelected: (value) {
            context.read<ProductCubit>().filterByBrand(value);
          },
        ),
        const SizedBox(height: AppDimensions.gutterSm),
        _buildFilterRow(
          label: 'Gender',
          values: loaded?.availableGenders ?? const [ProductLoaded.all],
          selected: loaded?.selectedGender ?? ProductLoaded.all,
          labelFor: _formatGender,
          onSelected: (value) {
            context.read<ProductCubit>().filterByGender(value);
          },
        ),
        const SizedBox(height: AppDimensions.gutterSm),
        _buildFilterRow(
          label: 'Silhouette',
          values: loaded?.availableSilhouettes ?? const [ProductLoaded.all],
          selected: loaded?.selectedSilhouette ?? ProductLoaded.all,
          onSelected: (value) {
            context.read<ProductCubit>().filterBySilhouette(value);
          },
        ),
        const SizedBox(height: AppDimensions.gutterSm),
        _buildFilterRow(
          label: 'Sort',
          values: sortOptions.map((option) => option.label).toList(),
          selected: selectedSort.label,
          onSelected: (value) {
            final option = sortOptions.firstWhere(
              (option) => option.label == value,
              orElse: () => ProductSortOption.recommended,
            );
            context.read<ProductCubit>().setSortOption(option);
          },
        ),
        if (loaded != null && (loaded.hasActiveFilters || loaded.hasCustomSort))
          Padding(
            padding: const EdgeInsets.only(
              left: AppDimensions.pageMargin,
              right: AppDimensions.pageMargin,
              top: AppDimensions.gutterSm,
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _clearAllFilters,
                child: Text(
                  'Clear all',
                  style: AppTypography.labelMd.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterRow({
    required String label,
    required List<String> values,
    required String selected,
    required ValueChanged<String> onSelected,
    String Function(String value)? labelFor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppDimensions.pageMargin,
            bottom: AppDimensions.gutterXs,
          ),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pageMargin,
            ),
            itemCount: values.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppDimensions.gutterSm),
            itemBuilder: (context, index) {
              final value = values[index];
              final isSelected = value == selected;
              return GestureDetector(
                onTap: () => onSelected(value),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.gutterLg,
                    vertical: AppDimensions.gutterSm,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.primary
                        : context.colors.surfaceContainerLow,
                    border: isSelected
                        ? null
                        : Border.all(color: context.colors.outlineVariant),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      labelFor?.call(value) ?? value,
                      style: AppTypography.labelMd.copyWith(
                        color: isSelected
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResults(ProductState state) {
    if (state is ProductLoading || state is ProductInitial) {
      return Center(
        child: CircularProgressIndicator(color: context.colors.primary),
      );
    }

    if (state is ProductError) {
      return _buildMessage(
        icon: Icons.cloud_off_outlined,
        title: 'Unable to load sneakers',
        message: state.message,
        iconColor: context.colors.error,
        showRetry: true,
      );
    }

    if (state is ProductLoaded) {
      final products = state.visibleProducts;
      if (products.isEmpty) {
        return _buildMessage(
          icon: Icons.inventory_2_outlined,
          title: 'No products available',
          message: state.hasActiveFilters
              ? 'No sneakers match your selection at this time.'
              : 'Check back soon for new drops.',
        );
      }

      return GridView.builder(
        padding: const EdgeInsets.only(
          left: AppDimensions.pageMargin,
          right: AppDimensions.pageMargin,
          bottom: AppDimensions.gutterLg,
        ),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: AppDimensions.gutterMd,
          mainAxisSpacing: AppDimensions.gutterMd,
        ),
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () => context.push('/product/${product.id}', extra: product),
          );
        },
      );
    }

    return _buildMessage(
      icon: Icons.inventory_2_outlined,
      title: 'No products available',
      message: 'Check back soon for new drops.',
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
    Color? iconColor,
    bool showRetry = false,
  }) {
    final resolvedIconColor = iconColor ?? context.colors.outline;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pageMargin,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: resolvedIconColor),
            const SizedBox(height: AppDimensions.gutterMd),
            Text(
              title,
              style: AppTypography.titleLg,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.gutterXs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (showRetry) ...[
              const SizedBox(height: AppDimensions.gutterMd),
              TextButton(
                onPressed: () => context.read<ProductCubit>().loadProducts(
                  forceRefresh: true,
                ),
                child: Text(
                  'Try again',
                  style: AppTypography.labelMd.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatGender(String value) {
    if (value == ProductLoaded.all || value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}
