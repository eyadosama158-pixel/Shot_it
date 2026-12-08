import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../data/models/delivery_address_model.dart';
import '../../../data/repositories/location_repository.dart';
import '../../../data/services/geocoding_service.dart';
import '../../../data/services/location_service.dart';
import 'location_state.dart';

export 'location_state.dart';

/// Owns all delivery-location logic: map selection, reverse geocoding, search,
/// GPS and the optional address form. The screen only renders state and
/// forwards user intent here.
class LocationCubit extends Cubit<LocationState> {
  /// Neutral starting camera used before the user interacts. This is not
  /// treated as the user's location; no address is resolved until the user
  /// moves the map, searches, or taps "my location".
  static const LatLng defaultCenter = LatLng(40.7128, -74.0060);
  static const double defaultZoom = 15;

  static const Duration _searchDebounceDuration = Duration(milliseconds: 650);

  final LocationRepository _repository;
  final LocationService _locationService;

  Timer? _searchDebounce;
  int _searchRequestId = 0;
  int _reverseRequestId = 0;
  String? _lastGeocodedKey;

  LocationCubit(
    this._repository,
    this._locationService, {
    DeliveryAddressModel? initialAddress,
  }) : super(
         LocationState(
           selectedCoordinates: initialAddress != null
               ? LatLng(initialAddress.latitude, initialAddress.longitude)
               : defaultCenter,
           resolvedAddress: initialAddress?.fullAddress,
           city: initialAddress?.city,
           area: initialAddress?.area,
           hasSelection: initialAddress != null,
           building: initialAddress?.building ?? '',
           apartment: initialAddress?.apartment ?? '',
           floor: initialAddress?.floor ?? '',
           landmark: initialAddress?.landmark ?? '',
           deliveryInstructions: initialAddress?.deliveryInstructions ?? '',
         ),
       );

  /// Centres the map on the last known device fix when permission has already
  /// been granted, without prompting. Falls back to the neutral default when
  /// no previous fix is available. When editing an existing address the known
  /// location is kept.
  Future<void> initialize() async {
    if (isClosed || state.hasResolvedAddress) return;

    final known = await _locationService.getLastKnownIfPermitted();
    if (isClosed || known == null) return;

    final target = LatLng(known.latitude, known.longitude);
    _lastGeocodedKey = null;
    emit(
      state.copyWith(
        selectedCoordinates: target,
        hasSelection: true,
        cameraTarget: target,
        cameraMoveId: state.cameraMoveId + 1,
      ),
    );
    _reverseGeocode(target);
  }

  // ---------------------------------------------------------------------------
  // Map interaction
  // ---------------------------------------------------------------------------

  void setMapMoving(bool moving) {
    if (isClosed || state.isMapMoving == moving) return;
    emit(state.copyWith(isMapMoving: moving));
  }

  /// Called when the map settles after a user gesture.
  void onCenterChanged(LatLng center) {
    if (isClosed || !_isValid(center)) return;
    emit(state.copyWith(selectedCoordinates: center, hasSelection: true));
    _reverseGeocode(center);
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  void searchChanged(String rawQuery) {
    if (isClosed) return;

    _searchDebounce?.cancel();
    final query = rawQuery.trim();

    if (query.isEmpty) {
      _searchRequestId++;
      emit(
        state.copyWith(
          searchQuery: '',
          searchResults: const [],
          isSearching: false,
          isSearchVisible: false,
          clearSearchError: true,
        ),
      );
      return;
    }

    _searchRequestId++;

    final shouldSearch = query.length >= 2;
    emit(
      state.copyWith(
        searchQuery: rawQuery,
        isSearchVisible: shouldSearch,
        isSearching: shouldSearch,
        searchResults: const [],
        clearSearchError: true,
      ),
    );

    if (!shouldSearch) return;

    _searchDebounce = Timer(_searchDebounceDuration, () => _runSearch(query));
  }

  void retrySearch() {
    final query = state.searchQuery.trim();
    if (query.length < 2) return;
    _searchDebounce?.cancel();
    _runSearch(query);
  }

  Future<void> _runSearch(String query) async {
    if (isClosed) return;
    final requestId = ++_searchRequestId;
    emit(
      state.copyWith(
        isSearching: true,
        isSearchVisible: true,
        searchResults: const [],
        clearSearchError: true,
      ),
    );

    try {
      final results = await _repository.search(query);
      if (isClosed || requestId != _searchRequestId) return;
      emit(
        state.copyWith(
          isSearching: false,
          searchResults: results,
          clearSearchError: true,
        ),
      );
    } on GeocodingException catch (error) {
      if (isClosed || requestId != _searchRequestId) return;
      emit(
        state.copyWith(
          isSearching: false,
          searchResults: const [],
          searchError: error.message,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _searchRequestId) return;
      emit(
        state.copyWith(
          isSearching: false,
          searchResults: const [],
          searchError: 'Search is unavailable right now. Please try again.',
        ),
      );
    }
  }

  void selectSearchResult(GeocodingResult result) {
    if (isClosed || !_isValid(result.coordinates)) return;

    _searchDebounce?.cancel();
    _searchRequestId++;
    _lastGeocodedKey = _coordinateKey(result.coordinates);

    emit(
      state.copyWith(
        selectedCoordinates: result.coordinates,
        hasSelection: true,
        resolvedAddress: result.displayName,
        city: result.city,
        area: result.area,
        isReverseGeocoding: false,
        clearReverseGeocodeError: true,
        searchQuery: '',
        searchResults: const [],
        isSearching: false,
        isSearchVisible: false,
        clearSearchError: true,
        cameraTarget: result.coordinates,
        cameraMoveId: state.cameraMoveId + 1,
      ),
    );
  }

  void clearSearch() {
    if (isClosed) return;
    _searchDebounce?.cancel();
    _searchRequestId++;
    emit(
      state.copyWith(
        searchQuery: '',
        searchResults: const [],
        isSearching: false,
        isSearchVisible: false,
        clearSearchError: true,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Current location
  // ---------------------------------------------------------------------------

  /// Requests the device location. Returns an error message for a one-off
  /// snackbar when it fails, or `null` on success.
  Future<String?> goToCurrentLocation() async {
    if (isClosed || state.isLocating) return null;

    emit(state.copyWith(isLocating: true, clearLocationFailure: true));

    try {
      final location = await _locationService.getCurrentLocation();
      if (isClosed) return null;

      final target = LatLng(location.latitude, location.longitude);
      _lastGeocodedKey = null;

      emit(
        state.copyWith(
          isLocating: false,
          clearLocationFailure: true,
          selectedCoordinates: target,
          hasSelection: true,
          clearResolvedAddress: true,
          clearCity: true,
          clearArea: true,
          clearReverseGeocodeError: true,
          cameraTarget: target,
          cameraMoveId: state.cameraMoveId + 1,
        ),
      );
      _reverseGeocode(target);
      return null;
    } on LocationServiceException catch (error) {
      if (isClosed) return null;
      emit(state.copyWith(isLocating: false, locationFailure: error.failure));
      return error.message;
    } catch (_) {
      if (isClosed) return null;
      emit(
        state.copyWith(
          isLocating: false,
          locationFailure: LocationFailure.unavailable,
        ),
      );
      return 'Your location is unavailable right now. You can pick the location on the map.';
    }
  }

  // ---------------------------------------------------------------------------
  // Reverse geocoding
  // ---------------------------------------------------------------------------

  void retryReverseGeocode() {
    if (isClosed) return;
    _lastGeocodedKey = null;
    _reverseGeocode(state.selectedCoordinates);
  }

  Future<void> _reverseGeocode(LatLng center) async {
    if (isClosed || !_isValid(center)) return;

    final key = _coordinateKey(center);
    if (_lastGeocodedKey == key && state.hasResolvedAddress) return;
    _lastGeocodedKey = key;

    final requestId = ++_reverseRequestId;
    emit(
      state.copyWith(isReverseGeocoding: true, clearReverseGeocodeError: true),
    );

    try {
      final result = await _repository.reverseGeocode(center);
      if (isClosed || requestId != _reverseRequestId) return;

      if (result == null) {
        emit(
          state.copyWith(
            isReverseGeocoding: false,
            reverseGeocodeError: 'Could not find an address for this spot. You can still confirm the pinned location.',
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          isReverseGeocoding: false,
          resolvedAddress: result.displayName,
          city: result.city,
          area: result.area,
          clearReverseGeocodeError: true,
        ),
      );
    } on GeocodingException catch (error) {
      if (isClosed || requestId != _reverseRequestId) return;
      emit(
        state.copyWith(
          isReverseGeocoding: false,
          reverseGeocodeError: error.message,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _reverseRequestId) return;
      emit(
        state.copyWith(
          isReverseGeocoding: false,
          reverseGeocodeError: 'Address lookup failed. Check your connection or confirm the pinned location.',
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Address form
  // ---------------------------------------------------------------------------

  void updateBuilding(String value) => _updateForm(building: value);

  void updateApartment(String value) => _updateForm(apartment: value);

  void updateFloor(String value) => _updateForm(floor: value);

  void updateLandmark(String value) => _updateForm(landmark: value);

  void updateDeliveryInstructions(String value) =>
      _updateForm(deliveryInstructions: value);

  void _updateForm({
    String? building,
    String? apartment,
    String? floor,
    String? landmark,
    String? deliveryInstructions,
  }) {
    if (isClosed) return;
    emit(
      state.copyWith(
        building: building,
        apartment: apartment,
        floor: floor,
        landmark: landmark,
        deliveryInstructions: deliveryInstructions,
      ),
    );
  }

  /// Builds the structured address returned to Checkout when the user confirms.
  DeliveryAddressModel buildDeliveryAddress() {
    final coordinates = state.selectedCoordinates;
    final address = state.hasResolvedAddress
        ? state.resolvedAddress!.trim()
        : _coordinateFallback(coordinates);

    return DeliveryAddressModel(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
      fullAddress: address,
      city: _nullable(state.city),
      area: _nullable(state.area),
      building: _nullable(state.building),
      apartment: _nullable(state.apartment),
      floor: _nullable(state.floor),
      landmark: _nullable(state.landmark),
      deliveryInstructions: _nullable(state.deliveryInstructions),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String _coordinateFallback(LatLng coordinates) {
    return 'Pinned location '
        '(${coordinates.latitude.toStringAsFixed(5)}, '
        '${coordinates.longitude.toStringAsFixed(5)})';
  }

  String _coordinateKey(LatLng coordinates) {
    return '${coordinates.latitude.toStringAsFixed(4)},'
        '${coordinates.longitude.toStringAsFixed(4)}';
  }

  String? _nullable(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _isValid(LatLng coordinates) {
    final lat = coordinates.latitude;
    final lng = coordinates.longitude;
    return lat.isFinite &&
        lng.isFinite &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    _repository.dispose();
    return super.close();
  }
}
