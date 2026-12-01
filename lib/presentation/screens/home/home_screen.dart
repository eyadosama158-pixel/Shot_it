import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shot_it/core/constants/app_colors.dart';
import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/core/constants/app_typography.dart';
import 'package:shot_it/logic/cubits/cart/cart_cubit.dart';
import 'package:shot_it/logic/cubits/product/product_cubit.dart';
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
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await context.read<ProductCubit>().loadProducts();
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
      color: AppColors.surface,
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
                  color: AppColors.surfaceContainerLow,
                  border: Border.all(color: AppColors.outlineVariant),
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
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 20,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${state.itemCount}',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onPrimary,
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
          color: AppColors.surfaceContainerLow,
          border: Border.all(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: AppColors.outline),
            const SizedBox(width: AppDimensions.gutterSm),
            Expanded(
              child: Text(
                'Search sneakers, brands...',
                style: AppTypography.bodyMd.copyWith(color: AppColors.outline),
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.tune,
                size: 18,
                color: AppColors.onPrimary,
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
        color: AppColors.primary,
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
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                  ),
                  child: Text(
                    'New Season',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.gutterSm),
                Text(
                  '20% Off Aero Pulse',
                  style: AppTypography.headlineMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.gutterXs),
                Text(
                  'Lightweight carbon-plate runners.',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.primaryContainer,
                  ),
                ),
                const SizedBox(height: AppDimensions.gutterSm),
                ElevatedButton(
                  onPressed: () {
                    // Navigate to categories / explore
                    context.go('/categories');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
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
                      color: AppColors.primary,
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
                color: AppColors.electricBlue,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppDimensions.gutterMd),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.directions_run_rounded,
                      color: AppColors.surface,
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
      {'name': 'Puma', 'icon': Icons.directions_run_outlined},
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
                style: AppTypography.labelMd.copyWith(color: AppColors.primary),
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
                  color: AppColors.surfaceContainerLow,
                  border: Border.all(color: AppColors.outlineVariant),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Column(
                  children: [
                    Icon(
                      brand['icon'] as IconData,
                      size: 22,
                      color: AppColors.primary,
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
                        ? AppColors.primary
                        : AppColors.surfaceContainerLow,
                    border: isSelected
                        ? null
                        : Border.all(color: AppColors.outlineVariant),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      cat,
                      style: AppTypography.labelMd.copyWith(
                        color: isSelected
                            ? AppColors.onPrimary
                            : AppColors.onSurface,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Featured Sneakers', style: AppTypography.headlineSm),
            GestureDetector(
              onTap: () => context.push('/search'),
              child: Text(
                'View all',
                style: AppTypography.labelMd.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.gutterXl,
            horizontal: AppDimensions.gutterLg,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 36,
                color: AppColors.outline,
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              Text(
                'No products available',
                style: AppTypography.titleMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXs),
              Text(
                'Check back soon for new drops.',
                style: AppTypography.bodySm.copyWith(color: AppColors.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 7. New Arrivals (Two-Column Grid)
  Widget _buildNewArrivals() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('New Arrivals', style: AppTypography.headlineSm),
            GestureDetector(
              onTap: () => context.push('/search'),
              child: Text(
                'See all',
                style: AppTypography.labelMd.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.gutterXl,
            horizontal: AppDimensions.gutterLg,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.new_releases_outlined,
                size: 36,
                color: AppColors.outline,
              ),
              const SizedBox(height: AppDimensions.gutterSm),
              Text(
                'No products available',
                style: AppTypography.titleMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.gutterXs),
              Text(
                'New seasonal collection arriving shortly.',
                style: AppTypography.bodySm.copyWith(color: AppColors.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
