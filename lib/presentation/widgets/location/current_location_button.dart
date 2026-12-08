import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../logic/cubits/location/location_cubit.dart';

/// Floating circular button that centres the map on the device location.
///
/// Location permission is requested only when this button is tapped.
class CurrentLocationButton extends StatelessWidget {
  const CurrentLocationButton({super.key});

  Future<void> _handleTap(BuildContext context) async {
    final cubit = context.read<LocationCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final message = await cubit.goToCurrentLocation();
    if (message != null && context.mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.deepNavy,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationCubit, LocationState>(
      buildWhen: (previous, current) =>
          previous.isLocating != current.isLocating,
      builder: (context, state) {
        final isLocating = state.isLocating;

        return Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: AppColors.pureWhite,
            shape: BoxShape.circle,
            boxShadow: AppDimensions.elevatedCardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isLocating ? null : () => _handleTap(context),
              child: Center(
                child: isLocating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
