import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// The reason a device location could not be determined.
enum LocationFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unavailable,
}

/// Error raised when the device location cannot be obtained, carrying both a
/// machine readable [failure] and a user friendly [message].
class LocationServiceException implements Exception {
  final LocationFailure failure;
  final String message;

  const LocationServiceException(this.failure, this.message);

  @override
  String toString() => message;
}

/// A pair of device coordinates.
class DeviceLocation {
  final double latitude;
  final double longitude;

  const DeviceLocation({required this.latitude, required this.longitude});
}

/// Thin wrapper around `geolocator` that centralises permission handling.
///
/// Permission is only ever requested when [getCurrentLocation] is called,
/// which the UI triggers from the "My Location" button. Nothing here runs on
/// application startup.
class LocationService {
  /// Returns the current device location, requesting permission if needed.
  ///
  /// Throws a [LocationServiceException] describing the failure otherwise.
  Future<DeviceLocation> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        LocationFailure.serviceDisabled,
        'Location services are turned off. Enable GPS to use your current location, or pick the location on the map.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        LocationFailure.permissionDeniedForever,
        'Location permission is permanently denied. Enable it in your device settings, or pick the location on the map.',
      );
    }

    if (permission == LocationPermission.denied) {
      throw const LocationServiceException(
        LocationFailure.permissionDenied,
        'Location permission was denied. You can still select your delivery location on the map.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on TimeoutException {
      final fallback = await _lastKnownOrNull();
      if (fallback != null) return fallback;
      throw const LocationServiceException(
        LocationFailure.timeout,
        'We could not get a GPS fix in time. Move to an open area or pick the location on the map.',
      );
    } catch (_) {
      final fallback = await _lastKnownOrNull();
      if (fallback != null) return fallback;
      throw const LocationServiceException(
        LocationFailure.unavailable,
        'Your location is unavailable right now. You can select the location manually on the map.',
      );
    }
  }

  /// Returns the last known device location when permission has **already**
  /// been granted, without ever prompting the user. Used to centre the map on
  /// first open when possible; never triggers a permission dialog.
  Future<DeviceLocation?> getLastKnownIfPermitted() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      return await _lastKnownOrNull();
    } catch (_) {
      return null;
    }
  }

  Future<DeviceLocation?> _lastKnownOrNull() async {
    try {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown == null) return null;
      return DeviceLocation(
        latitude: lastKnown.latitude,
        longitude: lastKnown.longitude,
      );
    } catch (_) {
      return null;
    }
  }
}
