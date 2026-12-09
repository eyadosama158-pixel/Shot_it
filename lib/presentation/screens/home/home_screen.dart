import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/core/constants/app_typography.dart';
import 'package:shot_it/core/theme/app_palette.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/logic/cubits/cart/cart_cubit.dart';
import 'package:shot_it/logic/cubits/product/product_cubit.dart';
import 'package:shot_it/logic/cubits/theme/theme_cubit.dart';
import 'package:shot_it/presentation/widgets/product_card.dart';
import 'package:shot_it/presentation/widgets/running_shoe_monogram.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductCubit>().loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.primary,
          onRefresh: () async {
            await context.read<ProductCubit>().loadProducts(forceRefresh: true);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: AppDimensions.gutterLg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.pageMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchBar(),
                      const SizedBox(height: AppDimensions.section),
                      _buildPromoBanner(),
                      const SizedBox(height: AppDimensions.section),
                      _buildPopularBrands(),
                      const SizedBox(height: AppDimensions.section),
                      _buildCategoryChips(),
                      const SizedBox(height: AppDimensions.section),
                      _buildFeaturedSneakers(),
                      const SizedBox(height: AppDimensions.section),
                      _buildNewArrivals(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getGreetingPrefix() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  String _getFirstName(User? user) {
    final displayName = user?.displayName?.trim();
    if (displayName == null || displayName.isEmpty) {
      return 'User';
    }
    return displayName.split(RegExp(r'\s+')).first;
  }

  // 1. App Bar Header
  Widget _buildHeader() {
    return Container(
      color: context.colors.surface,
      padding: const EdgeInsets.only(
        left: AppDimensions.pageMargin,
        right: AppDimensions.pageMargin,
        top: AppDimensions.gutterLg,
        bottom: AppDimensions.gutterMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  border: Border.all(color: context.colors.outlineVariant),
                  shape: BoxShape.circle,
                ),
                child: const Center(child: RunningShoeMonogram(size: 24)),
              ),
              const SizedBox(width: AppDimensions.gutterMd),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StreamBuilder<User?>(
                    stream: FirebaseAuth.instance.userChanges(),
                    initialData: FirebaseAuth.instance.currentUser,
                    builder: (context, snapshot) {
                      final firstName = _getFirstName(snapshot.data);
                      return Text(
                        '${_getGreetingPrefix()}, $firstName',
                        style: AppTypography.bodySm,
                      );
                    },
                  ),
                  Text('Find Your Pair', style: AppTypography.headlineSm),
                ],
              ),
            ],
          ),
          Row(
            children: [
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  final systemDark =
                      MediaQuery.platformBrightnessOf(context) ==
                      Brightness.dark;
                  final isDark = switch (themeMode) {
                    ThemeMode.dark => true,
                    ThemeMode.light => false,
                    ThemeMode.system => systemDark,
                  };
                  return GestureDetector(
                    onTap: () => context.read<ThemeCubit>().toggleLightDark(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: 20,
                        color: context.colors.onSurface,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: AppDimensions.gutterSm),
              BlocBuilder<CartCubit, CartState>(
                builder: (context, state) {
                  return GestureDetector(
                    onTap: () => context.push('/cart'),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainerLow,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            size: 20,
                            color: context.colors.onSurface,
                          ),
                        ),
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: context.colors.primary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${state.itemCount}',
                              style: AppTypography.labelSm.copyWith(
                                color: context.colors.onPrimary,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Search Bar
  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => context.push('/search'),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.gutterLg,
          vertical: AppDimensions.gutterSm,
        ),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          border: Border.all(color: context.colors.outlineVariant),
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: 20, color: context.colors.outline),
            const SizedBox(width: AppDimensions.gutterSm),
            Expanded(
              child: Text(
                'Search sneakers, brands...',
                style: AppTypography.bodyMd.copyWith(
                  color: context.colors.outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Promotional Sneaker Banner
  Widget _buildPromoBanner() {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.primary,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: AppDimensions.promoBannerShadow,
      ),
      padding: const EdgeInsets.all(AppDimensions.gutterLg),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.gutterSm,
                    vertical: AppDimensions.gutterXs,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                  ),
                  child: Text(
                    'New Season',
                    style: AppTypography.labelSm.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.gutterSm),
                Text(
                  '20% Off Aero Pulse',
                  style: AppTypography.headlineMd.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.gutterXs),
                Text(
                  'Lightweight carbon-plate runners.',
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.primaryContainer,
                  ),
                ),
                const SizedBox(height: AppDimensions.gutterSm),
                ElevatedButton(
                  onPressed: () {
                    // Navigate to categories / explore
                    context.go('/categories');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.surface,
                    foregroundColor: context.colors.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.gutterLg,
                      vertical: AppDimensions.gutterXs,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull,
                      ),
                    ),
                    minimumSize: const Size(0, 32),
                  ),
                  child: Text(
                    'Shop Now',
                    style: AppTypography.labelMd.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.gutterSm),
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              child: Container(
                height: 112,
                color: context.colors.electricBlue,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppDimensions.gutterMd),
                    decoration: BoxDecoration(
                      color: context.colors.surface.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.directions_run_rounded,
                      color: context.colors.surface,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4. Popular Brands
  Widget _buildPopularBrands() {
    final brands = [
      {'name': 'Nike', 'icon': Icons.bolt},
      {'name': 'Adidas', 'icon': Icons.directions_run},
      {'name': 'Jordan', 'icon': Icons.sports_basketball},
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Popular Brands', style: AppTypography.headlineSm),
            GestureDetector(
              onTap: () => context.go('/categories'),
              child: Text(
                'See all',
                style: AppTypography.labelMd.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        Row(
          children: brands.map((brand) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.gutterMd,
                  horizontal: AppDimensions.gutterSm,
                ),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  border: Border.all(color: context.colors.outlineVariant),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Column(
                  children: [
                    Icon(
                      brand['icon'] as IconData,
                      size: 22,
                      color: context.colors.primary,
                    ),
                    const SizedBox(height: AppDimensions.gutterXs),
                    Text(brand['name'] as String, style: AppTypography.labelSm),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // 5. Category Filter Chips
  Widget _buildCategoryChips() {
    final categories = ['All', 'Running', 'Basketball', 'Lifestyle'];

    return BlocBuilder<ProductCubit, ProductState>(
      builder: (context, state) {
        String selected = 'All';
        if (state is ProductLoaded) {
          selected = state.selectedCategory;
        }

        return SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppDimensions.gutterSm),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = cat == selected;

              return GestureDetector(
                onTap: () => context.read<ProductCubit>().selectCategory(cat),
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
                      cat,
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
        );
      },
    );
  }

  // 6. Featured Sneakers (Two-Column Grid)
  Widget _buildFeaturedSneakers() {
    return _buildProductSection(
      title: 'Featured Sneakers',
      actionLabel: 'View all',
      emptySubtitle: 'Check back soon for new drops.',
      emptyIcon: Icons.inventory_2_outlined,
      selector: (state) => state.featured,
    );
  }

  // 7. New Arrivals (Two-Column Grid)
  Widget _buildNewArrivals() {
    return _buildProductSection(
      title: 'New Arrivals',
      actionLabel: 'See all',
      emptySubtitle: 'New seasonal collection arriving shortly.',
      emptyIcon: Icons.new_releases_outlined,
      selector: (state) => state.newArrivals,
    );
  }

  Widget _buildProductSection({
    required String title,
    required String actionLabel,
    required String emptySubtitle,
    required IconData emptyIcon,
    required List<ProductModel> Function(ProductLoaded state) selector,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTypography.headlineSm),
            GestureDetector(
              onTap: () => context.push('/search'),
              child: Text(
                actionLabel,
                style: AppTypography.labelMd.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        BlocBuilder<ProductCubit, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading || state is ProductInitial) {
              return _buildSectionLoading();
            }
            if (state is ProductError) {
              return _buildSectionError(state.message);
            }
            if (state is ProductLoaded) {
              final products = selector(state);
              if (products.isEmpty) {
                return _buildSectionEmpty(emptyIcon, emptySubtitle);
              }
              return _buildProductGrid(products);
            }
            return _buildSectionLoading();
          },
        ),
      ],
    );
  }

  Widget _buildProductGrid(List<ProductModel> products) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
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

  Widget _buildSectionLoading() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.gutterXl),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.colors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionError(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.gutterLg),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, size: 36, color: context.colors.error),
          const SizedBox(height: AppDimensions.gutterSm),
          Text(
            'Unable to load sneakers',
            style: AppTypography.titleMd.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.gutterXs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: context.colors.outline),
          ),
          const SizedBox(height: AppDimensions.gutterMd),
          TextButton(
            onPressed: () =>
                context.read<ProductCubit>().loadProducts(forceRefresh: true),
            child: Text(
              'Try again',
              style: AppTypography.labelMd.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionEmpty(IconData icon, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.gutterXl,
        horizontal: AppDimensions.gutterLg,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: context.colors.outline),
          const SizedBox(height: AppDimensions.gutterSm),
          Text(
            'No products available',
            style: AppTypography.titleMd.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.gutterXs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: context.colors.outline),
          ),
        ],
      ),
    );
  }
}
