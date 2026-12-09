import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/services/geocoding_service.dart';
import '../../../logic/cubits/location/location_cubit.dart';

/// Floating search field with a results dropdown backed by the location cubit.
///
/// Requests are debounced in the cubit; this widget only renders state and
/// forwards user intent.
class LocationSearchBar extends StatefulWidget {
  const LocationSearchBar({super.key});

  @override
  State<LocationSearchBar> createState() => _LocationSearchBarState();
}

class _LocationSearchBarState extends State<LocationSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    context.read<LocationCubit>().searchChanged(value);
    setState(() {});
  }

  void _handleClear() {
    _controller.clear();
    context.read<LocationCubit>().clearSearch();
    setState(() {});
    _focusNode.unfocus();
  }

  void _handleSelect(GeocodingResult result) {
    _controller.clear();
    _focusNode.unfocus();
    context.read<LocationCubit>().selectSearchResult(result);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationCubit, LocationState>(
      buildWhen: (previous, current) =>
          previous.searchQuery != current.searchQuery ||
          previous.isSearching != current.isSearching ||
          previous.searchError != current.searchError ||
          previous.isSearchVisible != current.isSearchVisible ||
          previous.searchResults != current.searchResults,
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildField(state),
            if (state.isSearchVisible) ...[
              const SizedBox(height: AppDimensions.gutterSm),
              _buildResults(context, state),
            ],
          ],
        );
      },
    );
  }

  Widget _buildField(LocationState state) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.pureWhite,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: context.colors.outlineVariant),
        boxShadow: AppDimensions.elevatedCardShadow,
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        textInputAction: TextInputAction.search,
        style: AppTypography.bodyMd,
        onChanged: _handleChanged,
        decoration: InputDecoration(
          hintText: 'Search street, area or location...',
          hintStyle: AppTypography.bodyMd.copyWith(
            color: context.colors.outline,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.gutterLg,
            vertical: AppDimensions.gutterMd,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: context.colors.outline,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
          suffixIcon: _buildSuffix(state),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffix(LocationState state) {
    if (state.isSearching) {
      return Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.colors.primary,
          ),
        ),
      );
    }

    if (_controller.text.isNotEmpty) {
      return IconButton(
        icon: Icon(
          Icons.close_rounded,
          size: 18,
          color: context.colors.outline,
        ),
        onPressed: _handleClear,
        splashRadius: 20,
      );
    }

    return null;
  }

  Widget _buildResults(BuildContext context, LocationState state) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 340),
      decoration: BoxDecoration(
        color: context.colors.pureWhite,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: context.colors.outlineVariant),
        boxShadow: AppDimensions.elevatedCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: _buildResultsContent(context, state),
    );
  }

  Widget _buildResultsContent(BuildContext context, LocationState state) {
    if (state.isSearching && state.searchResults.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(AppDimensions.gutterLg),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.colors.primary,
              ),
            ),
            SizedBox(width: AppDimensions.gutterMd),
            Text('Searching…'),
          ],
        ),
      );
    }

    if (state.searchError != null && state.searchResults.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.gutterLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 20,
                  color: context.colors.error,
                ),
                const SizedBox(width: AppDimensions.gutterSm),
                Expanded(
                  child: Text(
                    state.searchError!,
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.gutterSm),
            TextButton(
              onPressed: () => context.read<LocationCubit>().retrySearch(),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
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

    if (state.searchResults.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.gutterLg),
        child: Row(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 20,
              color: context.colors.outline,
            ),
            const SizedBox(width: AppDimensions.gutterSm),
            Expanded(
              child: Text(
                'No places found. Try a different street, area or city.',
                style: AppTypography.bodySm.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.gutterXs),
      shrinkWrap: true,
      itemCount: state.searchResults.length,
      separatorBuilder: (_, _) =>
          Divider(height: 1, color: context.colors.outlineVariant),
      itemBuilder: (context, index) {
        final result = state.searchResults[index];
        return _SearchResultTile(
          result: result,
          onTap: () => _handleSelect(result),
        );
      },
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final GeocodingResult result;
  final VoidCallback onTap;

  const _SearchResultTile({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final segments = result.displayName.split(',');
    final title = segments.first.trim();
    final subtitle = result.displayName.trim();

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.gutterLg,
          vertical: AppDimensions.gutterMd,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: BorderRadius.circular(
                  AppDimensions.radiusDefault,
                ),
              ),
              child: Icon(
                Icons.place_rounded,
                size: 18,
                color: context.colors.primary,
              ),
            ),
            const SizedBox(width: AppDimensions.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMd,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.gutterSm),
            Icon(
              Icons.north_west_rounded,
              size: 16,
              color: context.colors.outline,
            ),
          ],
        ),
      ),
    );
  }
}
