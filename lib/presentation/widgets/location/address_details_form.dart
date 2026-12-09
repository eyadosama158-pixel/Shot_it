import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/location/location_cubit.dart';

/// Optional unit-level delivery details. Values are pushed into the cubit so
/// the confirmed [DeliveryAddressModel] carries them, while the text
/// controllers keep the field state local to avoid rebuilding the sheet on
/// every keystroke.
class AddressDetailsForm extends StatefulWidget {
  const AddressDetailsForm({super.key});

  @override
  State<AddressDetailsForm> createState() => _AddressDetailsFormState();
}

class _AddressDetailsFormState extends State<AddressDetailsForm> {
  late final TextEditingController _building;
  late final TextEditingController _apartment;
  late final TextEditingController _floor;
  late final TextEditingController _landmark;
  late final TextEditingController _instructions;

  @override
  void initState() {
    super.initState();
    final state = context.read<LocationCubit>().state;
    _building = TextEditingController(text: state.building);
    _apartment = TextEditingController(text: state.apartment);
    _floor = TextEditingController(text: state.floor);
    _landmark = TextEditingController(text: state.landmark);
    _instructions = TextEditingController(text: state.deliveryInstructions);
  }

  @override
  void dispose() {
    _building.dispose();
    _apartment.dispose();
    _floor.dispose();
    _landmark.dispose();
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LocationCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          label: 'Building / House Number',
          hint: 'e.g. 12B',
          icon: Icons.home_outlined,
          controller: _building,
          onChanged: cubit.updateBuilding,
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field(
                label: 'Apartment Number',
                hint: 'e.g. 4A',
                icon: Icons.meeting_room_outlined,
                controller: _apartment,
                onChanged: cubit.updateApartment,
              ),
            ),
            const SizedBox(width: AppDimensions.gutterMd),
            Expanded(
              child: _field(
                label: 'Floor',
                hint: 'e.g. 3rd',
                icon: Icons.stairs_rounded,
                controller: _floor,
                onChanged: cubit.updateFloor,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        _field(
          label: 'Landmark',
          hint: 'e.g. Opposite the blue mosque',
          icon: Icons.signpost_outlined,
          controller: _landmark,
          onChanged: cubit.updateLandmark,
        ),
        const SizedBox(height: AppDimensions.gutterMd),
        _field(
          label: 'Additional Delivery Instructions',
          hint: 'Gate code, call on arrival, etc.',
          icon: Icons.notes_rounded,
          controller: _instructions,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          onChanged: cubit.updateDeliveryInstructions,
        ),
      ],
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.words,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.gutterXs),
        Container(
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppDimensions.radiusDefault),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            textCapitalization: textCapitalization,
            textInputAction: maxLines > 1
                ? TextInputAction.newline
                : TextInputAction.next,
            onChanged: onChanged,
            style: AppTypography.bodyMd,
            inputFormatters: [
              LengthLimitingTextInputFormatter(maxLines > 1 ? 200 : 48),
            ],
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTypography.bodySm.copyWith(
                color: context.colors.outline,
              ),
              prefixIcon: Icon(icon, size: 18, color: context.colors.outline),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.gutterMd,
                vertical: AppDimensions.gutterMd,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
