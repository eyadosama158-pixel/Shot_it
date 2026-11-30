import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shot_it/presentation/widgets/product_image_placeholder.dart';
import 'package:shot_it/core/constants/app_colors.dart';
import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/core/constants/app_typography.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/logic/cubits/cart/cart_cubit.dart';
import 'package:shot_it/logic/cubits/product/product_cubit.dart';
import 'package:shot_it/presentation/widgets/staggered_entrance_widget.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;
  final String heroTag;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  int _selectedSizeIndex = 2; // Default size 9 US
  int _quantity = 1;
  late bool _isFavorite;

  final List<String> _sizes = ['7', '8', '9', '10', '11'];

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.product.isFavorite;

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Coordinate entrance after hero transition commences
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _entranceController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.gutterSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroImagePresentation(),
                    const SizedBox(height: AppDimensions.gutterXl),
                    _buildBrandAndRating(),
                    const SizedBox(height: AppDimensions.gutterSm),
                    _buildTitleAndPrice(),
                    const SizedBox(height: AppDimensions.gutterSm),
                    _buildDescription(),
                    const SizedBox(height: AppDimensions.gutterXl),
                    _buildSizeSelector(),
                    const SizedBox(height: AppDimensions.gutterXl),
                    _buildQuantityAndAddToCart(context),
                    const SizedBox(height: AppDimensions.gutterXl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Sticky / Top Detail Header
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageMargin,
        vertical: AppDimensions.gutterMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.onSurface,
              ),
            ),
          ),
          Text(
            'Sneaker Details',
            style: AppTypography.headlineSm,
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _isFavorite = !_isFavorite;
              });
              context.read<ProductCubit>().toggleFavorite(widget.product.id);
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                size: 20,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 2. Large Sneaker Product Hero Presentation
  Widget _buildHeroImagePresentation() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft Radial backdrop spotlight matching Stitch aesthetic
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.75,
                    colors: [
                      AppColors.surface.withValues(alpha: 0.6),
                      AppColors.surfaceContainerLow,
                    ],
                  ),
                ),
              ),
            ),
            // Hero Sneaker Placeholder
            Hero(
              tag: widget.heroTag,
              child: ProductImagePlaceholder(
                borderRadius: AppDimensions.radiusXl,
                iconSize: 72,
                icon: Icons.directions_run_rounded,
              ),
            ),
            // Floating "In Stock" badge
            Positioned(
              bottom: 12,
              left: 12,
              child: StaggeredFadeSlide(
                controller: _entranceController,
                startInterval: 0.4,
                endInterval: 0.7,
                slideOffset: const Offset(0, 0.4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.gutterMd,
                    vertical: AppDimensions.gutterXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(6, 29, 99, 0.08),
                        offset: Offset(0, 4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Text(
                    'In Stock',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Product Brand & Rating
  Widget _buildBrandAndRating() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Brand: Fade + Slide Up
        StaggeredFadeSlide(
          controller: _entranceController,
          startInterval: 0.0,
          endInterval: 0.35,
          slideOffset: const Offset(0, 0.3),
          child: Text(
            '${widget.product.brand} · Running',
            style: AppTypography.labelLg.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
        // Rating: Fade In
        StaggeredFadeSlide(
          controller: _entranceController,
          startInterval: 0.1,
          endInterval: 0.45,
          slideOffset: Offset.zero, // Pure Fade In
          child: Row(
            children: [
              const Icon(
                Icons.star,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppDimensions.gutterXs),
              Text(
                '4.9',
                style: AppTypography.titleMd.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: AppDimensions.gutterXs),
              Text(
                '(128)',
                style: AppTypography.bodySm.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 4. Product Name & Price
  Widget _buildTitleAndPrice() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // Product Name: Fade + Slide Up
        Expanded(
          child: StaggeredFadeSlide(
            controller: _entranceController,
            startInterval: 0.15,
            endInterval: 0.5,
            slideOffset: const Offset(0, 0.3),
            child: Text(
              widget.product.name,
              style: AppTypography.headlineLg,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.gutterMd),
        // Price: Fade + Scale
        StaggeredFadeSlide(
          controller: _entranceController,
          startInterval: 0.2,
          endInterval: 0.55,
          slideOffset: Offset.zero,
          enableScale: true,
          startScale: 0.8,
          child: Text(
            '\$${widget.product.price.toStringAsFixed(2)}',
            style: AppTypography.headlineMd.copyWith(
              color: AppColors.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  // 5. Product Description: Fade + Slide Up
  Widget _buildDescription() {
    return StaggeredFadeSlide(
      controller: _entranceController,
      startInterval: 0.25,
      endInterval: 0.6,
      slideOffset: const Offset(0, 0.25),
      child: Text(
        'Engineered with breathable knit mesh and dual-density responsive foam for effortless daily miles and crisp street style.',
        style: AppTypography.bodyMd.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }

  // 6. Size Selector: Fade + Slide Up
  Widget _buildSizeSelector() {
    return StaggeredFadeSlide(
      controller: _entranceController,
      startInterval: 0.35,
      endInterval: 0.7,
      slideOffset: const Offset(0, 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Size (US)',
                style: AppTypography.titleMd,
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Size guide',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.gutterSm),
          Row(
            children: List.generate(_sizes.length, (index) {
              final isSelected = index == _selectedSizeIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedSizeIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOutCubic,
                    margin: EdgeInsets.only(
                      right: index == _sizes.length - 1 ? 0 : AppDimensions.gutterSm,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.gutterMd,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surfaceContainerLow,
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusDefault),
                      boxShadow: isSelected
                          ? const [
                              BoxShadow(
                                color: Color.fromRGBO(7, 85, 216, 0.35),
                                offset: Offset(0, 6),
                                blurRadius: 16,
                                spreadRadius: -4,
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _sizes[index],
                      style: AppTypography.labelMd.copyWith(
                        color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // 7. Quantity Selector & Add to Cart
  Widget _buildQuantityAndAddToCart(BuildContext context) {
    return Row(
      children: [
        // Quantity Selector: Scale + Fade
        StaggeredFadeSlide(
          controller: _entranceController,
          startInterval: 0.45,
          endInterval: 0.8,
          slideOffset: Offset.zero,
          enableScale: true,
          startScale: 0.85,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.gutterMd,
              vertical: AppDimensions.gutterSm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border.all(color: AppColors.outlineVariant),
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (_quantity > 1) {
                      setState(() {
                        _quantity--;
                      });
                    }
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.remove,
                      size: 16,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.gutterMd,
                  ),
                  child: Text(
                    '$_quantity',
                    style: AppTypography.titleMd.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _quantity++;
                    });
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 16,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.gutterMd),
        // Add to Cart Button: Fade + Scale
        Expanded(
          child: StaggeredFadeSlide(
            controller: _entranceController,
            startInterval: 0.55,
            endInterval: 0.9,
            slideOffset: const Offset(0, 0.2),
            enableScale: true,
            startScale: 0.9,
            child: GestureDetector(
              onTap: () {
                for (int i = 0; i < _quantity; i++) {
                  context.read<CartCubit>().addItem();
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Added $_quantity x ${widget.product.name} (US ${_sizes[_selectedSizeIndex]}) to cart',
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.gutterXl,
                  vertical: AppDimensions.gutterMd,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  boxShadow: AppDimensions.primaryButtonShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: AppColors.onPrimary,
                    ),
                    const SizedBox(width: AppDimensions.gutterSm),
                    Text(
                      'Add to Cart',
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
