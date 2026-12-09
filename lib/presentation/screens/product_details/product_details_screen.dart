import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shot_it/presentation/widgets/product_image_placeholder.dart';
import 'package:shot_it/core/theme/app_palette.dart';
import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/core/constants/app_typography.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/logic/cubits/cart/cart_cubit.dart';
import 'package:shot_it/logic/cubits/product/product_cubit.dart';
import 'package:shot_it/presentation/widgets/staggered_entrance_widget.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  final ProductModel? initialProduct;
  final String heroTag;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.initialProduct,
    required this.heroTag,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  int _selectedSizeIndex = 2;
  int _quantity = 1;
  bool _isLoading = false;
  String? _error;
  ProductModel? _product;
  List<String> _sizes = const ['7', '8', '9', '10', '11'];

  ProductModel get _currentProduct => _product!;

  double get _unitPrice => _currentProduct.price;

  double get _totalPrice => _unitPrice * _quantity;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _product = widget.initialProduct;
    if (_product == null) {
      _loadProduct();
    } else {
      _applyProduct(_product!);
    }
  }

  void _applyProduct(ProductModel product) {
    _sizes = product.sizes.isNotEmpty
        ? product.sizes
        : const ['7', '8', '9', '10', '11'];
    _selectedSizeIndex = _sizes.length > 2 ? 2 : 0;
    _scheduleEntrance();
  }

  void _scheduleEntrance() {
    _entranceController.reset();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _entranceController.forward();
      }
    });
  }

  Future<void> _loadProduct() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final product = await context.read<ProductCubit>().getProductById(
        widget.productId,
      );
      if (!mounted) return;

      if (product == null) {
        setState(() {
          _isLoading = false;
          _error = 'Sneaker not found.';
        });
        return;
      }

      setState(() {
        _product = product;
        _isLoading = false;
        _error = null;
        _applyProduct(product);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Unable to load sneaker details. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_product == null) {
      return _buildLoadingState(context);
    }

    return Scaffold(
      backgroundColor: context.colors.surface,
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
                    const SizedBox(height: AppDimensions.gutterLg),
                    _buildTotalPrice(),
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

  Widget _buildLoadingState(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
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
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        size: 20,
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                  Text('Sneaker Details', style: AppTypography.headlineSm),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: _isLoading
                    ? CircularProgressIndicator(color: context.colors.primary)
                    : Padding(
                        padding: const EdgeInsets.all(AppDimensions.pageMargin),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_off_outlined,
                              size: 48,
                              color: context.colors.error,
                            ),
                            const SizedBox(height: AppDimensions.gutterMd),
                            Text(
                              'Unable to load sneaker',
                              style: AppTypography.titleLg,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppDimensions.gutterXs),
                            Text(
                              _error ??
                                  'Please check your connection and try again.',
                              style: AppTypography.bodySm.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppDimensions.gutterLg),
                            ElevatedButton(
                              onPressed: _loadProduct,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.colors.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.gutterXl,
                                  vertical: AppDimensions.gutterMd,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusFull,
                                  ),
                                ),
                              ),
                              child: Text(
                                'Try again',
                                style: AppTypography.labelLg.copyWith(
                                  color: context.colors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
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
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                size: 20,
                color: context.colors.onSurface,
              ),
            ),
          ),
          Text('Sneaker Details', style: AppTypography.headlineSm),
          const SizedBox(width: 40),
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
          color: context.colors.surfaceContainerLow,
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
                      context.colors.surface.withValues(alpha: 0.6),
                      context.colors.surfaceContainerLow,
                    ],
                  ),
                ),
              ),
            ),
            Hero(
              tag: widget.heroTag,
              child: ProductImagePlaceholder(
                width: double.infinity,
                height: double.infinity,
                borderRadius: AppDimensions.radiusXl,
                iconSize: 72,
                icon: Icons.directions_run_rounded,
                imageUrl: _currentProduct.image,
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
                    color: context.colors.surface.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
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
                      color: context.colors.primary,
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
        Expanded(
          child: StaggeredFadeSlide(
            controller: _entranceController,
            startInterval: 0.0,
            endInterval: 0.35,
            slideOffset: const Offset(0, 0.3),
            child: Text(
              '${_currentProduct.brand}${_currentProduct.silhouette.isEmpty ? '' : ' · ${_currentProduct.silhouette}'}',
              style: AppTypography.labelLg.copyWith(
                color: context.colors.primary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.gutterSm),
        StaggeredFadeSlide(
          controller: _entranceController,
          startInterval: 0.1,
          endInterval: 0.45,
          slideOffset: Offset.zero,
          child: Row(
            children: [
              Icon(Icons.star, size: 18, color: context.colors.primary),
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
              _currentProduct.name,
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
            '\$${_currentProduct.price.toStringAsFixed(2)}',
            style: AppTypography.headlineMd.copyWith(
              color: context.colors.primary,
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
        _currentProduct.description.isNotEmpty ? _currentProduct.description : 'Engineered with breathable knit mesh and dual-density responsive foam for effortless daily miles and crisp street style.',
        style: AppTypography.bodyMd.copyWith(
          color: context.colors.onSurfaceVariant,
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
              Text('Select Size (US)', style: AppTypography.titleMd),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Size guide',
                  style: AppTypography.labelMd.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.gutterSm),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: _sizes.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppDimensions.gutterSm),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedSizeIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedSizeIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOutCubic,
                    constraints: const BoxConstraints(minWidth: 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.gutterMd,
                      vertical: AppDimensions.gutterMd,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.colors.primary
                          : context.colors.surfaceContainerLow,
                      border: Border.all(
                        color: isSelected
                            ? context.colors.primary
                            : context.colors.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusDefault,
                      ),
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
                        color: isSelected
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 7. Live order total (unit price stays fixed, total scales with quantity)
  Widget _buildTotalPrice() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Total', style: AppTypography.titleMd),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: _totalPrice),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Text(
              '\$${value.toStringAsFixed(2)}',
              style: AppTypography.headlineMd.copyWith(
                color: context.colors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            );
          },
        ),
      ],
    );
  }

  // 8. Quantity Selector & Add to Cart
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
              color: context.colors.surfaceContainerLow,
              border: Border.all(color: context.colors.outlineVariant),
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
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.remove,
                      size: 16,
                      color: context.colors.onSurface,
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
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      size: 16,
                      color: context.colors.onPrimary,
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
                context.read<CartCubit>().addItem(
                  product: _currentProduct,
                  size: _sizes[_selectedSizeIndex],
                  quantity: _quantity,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Added $_quantity x ${_currentProduct.name} (US ${_sizes[_selectedSizeIndex]}) to cart',
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: context.colors.primary,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.gutterXl,
                  vertical: AppDimensions.gutterMd,
                ),
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  boxShadow: AppDimensions.primaryButtonShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: context.colors.onPrimary,
                    ),
                    const SizedBox(width: AppDimensions.gutterSm),
                    Text(
                      'Add to Cart',
                      style: AppTypography.labelLg.copyWith(
                        color: context.colors.onPrimary,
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
