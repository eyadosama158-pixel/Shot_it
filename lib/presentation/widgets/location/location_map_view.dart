import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';

/// Interactive OpenStreetMap view with a fixed centre pin.
///
/// The user moves the map underneath the pin to choose a location. The widget
/// only reports the settled centre back to the caller after user gestures so
/// programmatic camera moves (search/GPS) do not trigger extra lookups.
class LocationMapView extends StatefulWidget {
  final MapController mapController;
  final LatLng initialCenter;
  final double initialZoom;
  final VoidCallback? onMapReady;
  final ValueChanged<LatLng>? onCenterSettled;
  final ValueChanged<bool>? onMovingChanged;
  final VoidCallback? onTileError;

  const LocationMapView({
    super.key,
    required this.mapController,
    required this.initialCenter,
    this.initialZoom = 15,
    this.onMapReady,
    this.onCenterSettled,
    this.onMovingChanged,
    this.onTileError,
  });

  @override
  State<LocationMapView> createState() => _LocationMapViewState();
}

class _LocationMapViewState extends State<LocationMapView> {
  Timer? _settleTimer;
  bool _isMoving = false;
  bool _tileErrorReported = false;

  @override
  void dispose() {
    _settleTimer?.cancel();
    super.dispose();
  }

  void _handlePositionChanged(MapCamera camera, bool hasGesture) {
    if (!hasGesture) return;

    if (!_isMoving) {
      _isMoving = true;
      widget.onMovingChanged?.call(true);
      if (mounted) setState(() {});
    }

    _settleTimer?.cancel();
    _settleTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _isMoving = false;
      setState(() {});
      widget.onMovingChanged?.call(false);
      widget.onCenterSettled?.call(camera.center);
    });
  }

  void _handleTileError() {
    if (_tileErrorReported) return;
    _tileErrorReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onTileError?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          mapController: widget.mapController,
          options: MapOptions(
            initialCenter: widget.initialCenter,
            initialZoom: widget.initialZoom,
            minZoom: 3,
            maxZoom: 19,
            backgroundColor: context.colors.surfaceContainerHigh,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onMapReady: widget.onMapReady,
            onPositionChanged: _handlePositionChanged,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.shotit.shot_it',
              maxZoom: 19,
              errorTileCallback: (tile, error, stackTrace) =>
                  _handleTileError(),
            ),
            RichAttributionWidget(
              alignment: AttributionAlignment.bottomLeft,
              attributions: const [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        // Fixed centre pin.
        IgnorePointer(
          child: Align(
            alignment: Alignment.center,
            child: AnimatedScale(
              scale: _isMoving ? 0.9 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: Transform.translate(
                offset: const Offset(0, -23),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colors.primary.withValues(alpha: 0.12),
                      ),
                    ),
                    Icon(
                      Icons.location_on_rounded,
                      size: 46,
                      color: context.colors.primary,
                      shadows: const [
                        Shadow(
                          color: Color.fromRGBO(6, 29, 99, 0.35),
                          offset: Offset(0, 4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Subtle "moving" indicator.
        IgnorePointer(
          child: Align(
            alignment: const Alignment(0, -0.22),
            child: AnimatedOpacity(
              opacity: _isMoving ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.gutterMd,
                  vertical: AppDimensions.gutterXs + 2,
                ),
                decoration: BoxDecoration(
                  color: context.colors.deepNavy.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colors.pureWhite,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.gutterSm),
                    Text(
                      'Selecting location',
                      style: AppTypography.labelSm.copyWith(
                        color: context.colors.pureWhite,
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
