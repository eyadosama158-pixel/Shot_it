import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../logic/cubits/location/location_cubit.dart';
import '../../widgets/location/current_location_button.dart';
import '../../widgets/location/location_map_view.dart';
import '../../widgets/location/location_search_bar.dart';
import '../../widgets/location/selected_address_panel.dart';

/// Full-screen delivery location picker.
///
/// The screen is intentionally "dumb": it renders cubit state, forwards map
/// gestures and button taps back to the cubit, and returns the confirmed
/// [DeliveryAddressModel] to Checkout via `context.pop`.
class LocationPickerScreen extends StatefulWidget {
  static const double _sheetInitialSize = 0.36;

  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  late final AnimationController _cameraAnimation;

  LatLng? _fromCenter;
  LatLng? _toCenter;
  LatLng? _pendingCameraTarget;
  double _fromZoom = LocationCubit.defaultZoom;
  double _toZoom = LocationCubit.defaultZoom;

  bool _mapReady = false;
  bool _tileErrorShown = false;

  @override
  void initState() {
    super.initState();
    _cameraAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..addListener(_handleCameraTick);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LocationCubit>().initialize();
    });
  }

  @override
  void dispose() {
    _cameraAnimation
      ..removeListener(_handleCameraTick)
      ..dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _handleCameraTick() {
    final from = _fromCenter;
    final to = _toCenter;
    if (!_mapReady || from == null || to == null) return;

    final t = Curves.easeInOutCubic.transform(_cameraAnimation.value);
    final center = LatLng(
      from.latitude + (to.latitude - from.latitude) * t,
      from.longitude + (to.longitude - from.longitude) * t,
    );
    final zoom = _fromZoom + (_toZoom - _fromZoom) * t;

    try {
      _mapController.move(center, zoom);
    } catch (_) {
      // The map may not be attached yet; the animation will settle on its own.
    }
  }

  void _animateCameraTo(LatLng target) {
    if (!_mapReady) {
      _pendingCameraTarget = target;
      return;
    }

    try {
      final camera = _mapController.camera;
      _fromCenter = camera.center;
      _fromZoom = camera.zoom;
      _toCenter = target;
      _toZoom = camera.zoom.clamp(15.0, 17.0);
      _cameraAnimation.forward(from: 0);
    } catch (_) {}
  }

  void _handleMapReady() {
    _mapReady = true;
    final pending = _pendingCameraTarget;
    if (pending != null) {
      _pendingCameraTarget = null;
      _animateCameraTo(pending);
    }
  }

  void _handleTileError() {
    if (_tileErrorShown || !mounted) return;
    _tileErrorShown = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Some map tiles could not load. Check your internet connection.',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.colors.deepNavy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LocationCubit>();
    final initialCenter = cubit.state.selectedCoordinates;

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: BlocListener<LocationCubit, LocationState>(
                listenWhen: (previous, current) =>
                    current.cameraMoveId != previous.cameraMoveId,
                listener: (context, state) {
                  final target = state.cameraTarget;
                  if (target != null) _animateCameraTo(target);
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final sheetHeight =
                        constraints.maxHeight *
                        LocationPickerScreen._sheetInitialSize;

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: LocationMapView(
                            mapController: _mapController,
                            initialCenter: initialCenter,
                            initialZoom: LocationCubit.defaultZoom,
                            onMapReady: _handleMapReady,
                            onMovingChanged: cubit.setMapMoving,
                            onCenterSettled: cubit.onCenterChanged,
                            onTileError: _handleTileError,
                          ),
                        ),
                        Positioned(
                          top: AppDimensions.gutterMd,
                          left: AppDimensions.pageMargin,
                          right: AppDimensions.pageMargin,
                          child: const LocationSearchBar(),
                        ),
                        Positioned(
                          right: AppDimensions.pageMargin,
                          bottom: sheetHeight + AppDimensions.gutterMd,
                          child: const CurrentLocationButton(),
                        ),
                        _buildSheet(),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: context.colors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.gutterSm,
        AppDimensions.gutterSm,
        AppDimensions.pageMargin,
        AppDimensions.gutterMd,
      ),
      child: Row(
        children: [
          _CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => context.pop(),
          ),
          const SizedBox(width: AppDimensions.gutterSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Delivery Location',
                  style: AppTypography.headlineMd,
                ),
                const SizedBox(height: 2),
                Text(
                  'Choose where you want your order delivered',
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheet() {
    return DraggableScrollableSheet(
      initialChildSize: LocationPickerScreen._sheetInitialSize,
      minChildSize: 0.24,
      maxChildSize: 0.92,
      snap: true,
      snapSizes: const [LocationPickerScreen._sheetInitialSize, 0.92],
      builder: (context, scrollController) {
        return SelectedAddressPanel(scrollController: scrollController);
      },
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Icon(icon, size: 20, color: context.colors.onSurface),
        ),
      ),
    );
  }
}
