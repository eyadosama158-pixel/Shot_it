import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/product/product_cubit.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedBrand = 'All';

  final List<String> _brands = ['All', 'Nike', 'Adidas', 'Puma', 'Jordan'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Header
            Padding(
              padding: const EdgeInsets.only(
                left: AppDimensions.pageMargin,
                right: AppDimensions.pageMargin,
                top: AppDimensions.gutterLg,
                bottom: AppDimensions.gutterMd,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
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
                        color: AppColors.surfaceContainerLow,
                        border: Border.all(color: AppColors.outlineVariant),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, size: 20, color: AppColors.outline),
                          const SizedBox(width: AppDimensions.gutterSm),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: AppTypography.bodyMd,
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val.trim().toLowerCase();
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Search sneakers, brands...',
                                hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.outline),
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
                              },
                              child: const Icon(Icons.close_rounded, size: 18, color: AppColors.outline),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Brand Filter Chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.pageMargin),
                itemCount: _brands.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppDimensions.gutterSm),
                itemBuilder: (context, index) {
                  final brand = _brands[index];
                  final isSelected = brand == _selectedBrand;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedBrand = brand;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.gutterLg,
                        vertical: AppDimensions.gutterSm,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.surfaceContainerLow,
                        border: isSelected ? null : Border.all(color: AppColors.outlineVariant),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Text(
                        brand,
                        style: AppTypography.labelMd.copyWith(
                          color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppDimensions.gutterLg),

            // Results Grid
            Expanded(
              child: BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: AppColors.outline,
                        ),
                        const SizedBox(height: AppDimensions.gutterMd),
                        Text(
                          'No products available',
                          style: AppTypography.titleLg,
                        ),
                        const SizedBox(height: AppDimensions.gutterXs),
                        Text(
                          'No sneakers match your selection at this time.',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
