import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/location/location_cubit.dart';
import 'address_details_form.dart';

/// Content of the draggable bottom sheet.
///
/// Collapsed, it surfaces the resolved address and the confirm action.
/// Expanded, it reveals the optional delivery detail form. The confirm button
/// is kept outside the scroll view so it is always reachable.
class SelectedAddressPanel extends StatelessWidget {
  final ScrollController scrollController;

  const SelectedAddressPanel({super.key, required this.scrollController});

  void _confirm(BuildContext context) {
    final cubit = context.read<LocationCubit>();
    context.pop(cubit.buildDeliveryAddress());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(6, 29, 99, 0.12),
            offset: Offset(0, -8),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildHandle(context),
          Expanded(
            child: BlocBuilder<LocationCubit, LocationState>(
              buildWhen: (previous, current) =>
                  previous.resolvedAddress != current.resolvedAddress ||
                  previous.city != current.city ||
                  previous.area != current.area ||
                  previous.isReverseGeocoding != current.isReverseGeocoding ||
                  previous.reverseGeocodeError != current.reverseGeocodeError ||
                  previous.selectedCoordinates != current.selectedCoordinates,
              builder: (context, state) => _buildBody(context, state),
            ),
          ),
          BlocBuilder<LocationCubit, LocationState>(
            buildWhen: (previous, current) =>
                previous.isReverseGeocoding != current.isReverseGeocoding ||
                previous.hasSelection != current.hasSelection,
            builder: (context, state) => _buildConfirm(context, state),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.gutterMd,
        bottom: AppDimensions.gutterSm,
      ),
      child: Container(
        width: 44,
        height: 5,
        decoration: BoxDecoration(
          color: context.colors.outlineVariant,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, LocationState state) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.pageMargin,
        AppDimensions.gutterXs,
        AppDimensions.pageMargin,
        AppDimensions.gutterLg,
      ),
      children: [
        _buildHeader(context),
        const SizedBox(height: AppDimensions.gutterMd),
        _buildAddressCard(context, state),
        if (state.city != null || state.area != null) ...[
          const SizedBox(height: AppDimensions.gutterMd),
          _buildAreaChips(context, state),
        ],
        const SizedBox(height: AppDimensions.gutterLg),
        Divider(color: context.colors.outlineVariant),
        const SizedBox(height: AppDimensions.gutterLg),
        Row(
          children: [
            Text('Delivery details', style: AppTypography.titleLg),
            const SizedBox(width: AppDimensions.gutterSm),
            Text(
              '(optional)',
              style: AppTypography.bodySm.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        const AddressDetailsForm(),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.location_on_rounded,
            size: 20,
            color: context.colors.primary,
          ),
        ),
        const SizedBox(width: AppDimensions.gutterMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selected Location', style: AppTypography.titleLg),
              Text(
                'Drag the map to fine-tune the pin',
                style: AppTypography.bodySm.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressCard(BuildContext context, LocationState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.gutterMd),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusDefault),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.place_outlined, size: 20, color: context.colors.primary),
          const SizedBox(width: AppDimensions.gutterSm),
          Expanded(child: _buildAddressContent(context, state)),
        ],
      ),
    );
  }

  Widget _buildAddressContent(BuildContext context, LocationState state) {
    if (state.isReverseGeocoding && !state.hasResolvedAddress) {
      return _statusRow(
        context,
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.colors.primary,
          ),
        ),
        'Finding the address for this location…',
      );
    }

    if (!state.hasResolvedAddress && state.reverseGeocodeError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Address unavailable for this pin',
            style: AppTypography.titleMd,
          ),
          const SizedBox(height: 2),
          Text(
            state.reverseGeocodeError!,
            style: AppTypography.bodySm.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.gutterXs),
          TextButton(
            onPressed: () =>
                context.read<LocationCubit>().retryReverseGeocode(),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Retry address lookup',
              style: AppTypography.labelMd.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(state.displayAddress, style: AppTypography.bodyLg),
        if (state.isReverseGeocoding) ...[
          const SizedBox(height: AppDimensions.gutterXs),
          _statusRow(
            context,
            SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.colors.primary,
              ),
            ),
            'Updating address…',
          ),
        ],
      ],
    );
  }

  Widget _statusRow(BuildContext context, Widget leading, String message) {
    return Row(
      children: [
        leading,
        const SizedBox(width: AppDimensions.gutterSm),
        Expanded(
          child: Text(
            message,
            style: AppTypography.bodySm.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAreaChips(BuildContext context, LocationState state) {
    final chips = <Widget>[];
    if (state.area != null && state.area!.trim().isNotEmpty) {
      chips.add(_chip(context, Icons.map_outlined, state.area!.trim()));
    }
    if (state.city != null && state.city!.trim().isNotEmpty) {
      chips.add(
        _chip(context, Icons.location_city_outlined, state.city!.trim()),
      );
    }

    return Wrap(
      spacing: AppDimensions.gutterSm,
      runSpacing: AppDimensions.gutterSm,
      children: chips,
    );
  }

  Widget _chip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.gutterMd,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.colors.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: context.colors.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirm(BuildContext context, LocationState state) {
    final enabled = state.canConfirm;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.pageMargin,
          AppDimensions.gutterSm,
          AppDimensions.pageMargin,
          AppDimensions.gutterMd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!enabled)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.gutterSm),
                child: Text(
                  'Move the map or search to pick a delivery location.',
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: enabled ? () => _confirm(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  disabledBackgroundColor: context.colors.outlineVariant,
                  disabledForegroundColor: context.colors.onSurfaceVariant,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.gutterMd,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 18),
                    const SizedBox(width: AppDimensions.gutterSm),
                    Text(
                      'Confirm Location',
                      style: AppTypography.labelLg.copyWith(
                        color: enabled
                            ? context.colors.onPrimary
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
