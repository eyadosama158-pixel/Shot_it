import 'package:latlong2/latlong.dart';

import '../../../data/services/geocoding_service.dart';
import '../../../data/services/location_service.dart';

/// Immutable state for the delivery location picker.
///
/// A single state class is used because the screen combines several
/// independent concerns (map camera, reverse geocoding, search, GPS, and the
/// address form) that are easier to model together than as exclusive
/// sub-states.
class LocationState {
  /// The coordinate currently under the centre pin.
  final LatLng selectedCoordinates;

  /// The resolved street address for [selectedCoordinates], if available.
  final String? resolvedAddress;
  final String? city;
  final String? area;

  final bool isReverseGeocoding;
  final String? reverseGeocodeError;

  /// Whether the user has actively chosen a location (moved the map, picked a
  /// search result, or used the device location). Guards against confirming
  /// the neutral starting camera by accident.
  final bool hasSelection;

  final bool isMapMoving;

  final String searchQuery;
  final List<GeocodingResult> searchResults;
  final bool isSearching;
  final String? searchError;
  final bool isSearchVisible;

  final bool isLocating;
  final LocationFailure? locationFailure;

  /// Programmatic camera target requested by search / GPS. The map listens to
  /// [cameraMoveId] to animate towards [cameraTarget].
  final LatLng? cameraTarget;
  final int cameraMoveId;

  // Optional delivery details entered by the user.
  final String building;
  final String apartment;
  final String floor;
  final String landmark;
  final String deliveryInstructions;

  const LocationState({
    required this.selectedCoordinates,
    this.resolvedAddress,
    this.city,
    this.area,
    this.isReverseGeocoding = false,
    this.reverseGeocodeError,
    this.hasSelection = false,
    this.isMapMoving = false,
    this.searchQuery = '',
    this.searchResults = const [],
    this.isSearching = false,
    this.searchError,
    this.isSearchVisible = false,
    this.isLocating = false,
    this.locationFailure,
    this.cameraTarget,
    this.cameraMoveId = 0,
    this.building = '',
    this.apartment = '',
    this.floor = '',
    this.landmark = '',
    this.deliveryInstructions = '',
  });

  bool get hasResolvedAddress =>
      resolvedAddress != null && resolvedAddress!.trim().isNotEmpty;

  bool get canConfirm => hasSelection;

  bool get hasUnitDetails =>
      building.trim().isNotEmpty ||
      apartment.trim().isNotEmpty ||
      floor.trim().isNotEmpty ||
      landmark.trim().isNotEmpty ||
      deliveryInstructions.trim().isNotEmpty;

  /// Address text shown to the user, with an honest fallback while the pin has
  /// no resolved address yet.
  String get displayAddress {
    if (hasResolvedAddress) return resolvedAddress!.trim();
    return 'Move the map or search to select a delivery location';
  }

  LocationState copyWith({
    LatLng? selectedCoordinates,
    String? resolvedAddress,
    bool clearResolvedAddress = false,
    String? city,
    bool clearCity = false,
    String? area,
    bool clearArea = false,
    bool? isReverseGeocoding,
    String? reverseGeocodeError,
    bool clearReverseGeocodeError = false,
    bool? hasSelection,
    bool? isMapMoving,
    String? searchQuery,
    List<GeocodingResult>? searchResults,
    bool? isSearching,
    String? searchError,
    bool clearSearchError = false,
    bool? isSearchVisible,
    bool? isLocating,
    LocationFailure? locationFailure,
    bool clearLocationFailure = false,
    LatLng? cameraTarget,
    int? cameraMoveId,
    String? building,
    String? apartment,
    String? floor,
    String? landmark,
    String? deliveryInstructions,
  }) {
    return LocationState(
      selectedCoordinates: selectedCoordinates ?? this.selectedCoordinates,
      resolvedAddress: clearResolvedAddress
          ? null
          : (resolvedAddress ?? this.resolvedAddress),
      city: clearCity ? null : (city ?? this.city),
      area: clearArea ? null : (area ?? this.area),
      isReverseGeocoding: isReverseGeocoding ?? this.isReverseGeocoding,
      reverseGeocodeError: clearReverseGeocodeError
          ? null
          : (reverseGeocodeError ?? this.reverseGeocodeError),
      hasSelection: hasSelection ?? this.hasSelection,
      isMapMoving: isMapMoving ?? this.isMapMoving,
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
      searchError: clearSearchError ? null : (searchError ?? this.searchError),
      isSearchVisible: isSearchVisible ?? this.isSearchVisible,
      isLocating: isLocating ?? this.isLocating,
      locationFailure: clearLocationFailure
          ? null
          : (locationFailure ?? this.locationFailure),
      cameraTarget: cameraTarget ?? this.cameraTarget,
      cameraMoveId: cameraMoveId ?? this.cameraMoveId,
      building: building ?? this.building,
      apartment: apartment ?? this.apartment,
      floor: floor ?? this.floor,
      landmark: landmark ?? this.landmark,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
    );
  }
}
