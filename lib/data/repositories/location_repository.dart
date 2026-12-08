import 'package:latlong2/latlong.dart';

import '../services/geocoding_service.dart';

class _TimedEntry<T> {
  final T value;
  final DateTime storedAt;

  _TimedEntry(this.value) : storedAt = DateTime.now();

  bool isFresh(Duration ttl) => DateTime.now().difference(storedAt) < ttl;
}

/// Coordinates geocoding + search with in-memory caching and request
/// de-duplication.
///
/// This sits between the UI/state layer and the raw [GeocodingService] so the
/// same coordinate is never reverse-geocoded twice in quick succession and the
/// same query is not re-sent while a previous one is still in flight.
class LocationRepository {
  static const Duration _reverseCacheTtl = Duration(minutes: 10);
  static const Duration _searchCacheTtl = Duration(minutes: 5);

  final GeocodingService _geocodingService;

  final Map<String, _TimedEntry<GeocodingResult?>> _reverseCache = {};
  final Map<String, _TimedEntry<List<GeocodingResult>>> _searchCache = {};
  final Map<String, Future<GeocodingResult?>> _reverseInFlight = {};
  final Map<String, Future<List<GeocodingResult>>> _searchInFlight = {};

  LocationRepository(this._geocodingService);

  Future<GeocodingResult?> reverseGeocode(LatLng coordinates) {
    final key = _coordinateKey(coordinates);

    final cached = _reverseCache[key];
    if (cached != null && cached.isFresh(_reverseCacheTtl)) {
      return Future<GeocodingResult?>.value(cached.value);
    }

    final existing = _reverseInFlight[key];
    if (existing != null) return existing;

    final request = _geocodingService
        .reverseGeocode(coordinates)
        .then((result) {
          if (result != null) {
            _reverseCache[key] = _TimedEntry(result);
          }
          return result;
        })
        .whenComplete(() => _reverseInFlight.remove(key));

    _reverseInFlight[key] = request;
    return request;
  }

  Future<List<GeocodingResult>> search(String query) {
    final key = query.trim().toLowerCase();
    if (key.isEmpty) {
      return Future<List<GeocodingResult>>.value(const []);
    }

    final cached = _searchCache[key];
    if (cached != null && cached.isFresh(_searchCacheTtl)) {
      return Future<List<GeocodingResult>>.value(cached.value);
    }

    final existing = _searchInFlight[key];
    if (existing != null) return existing;

    final request = _geocodingService
        .search(key)
        .then((results) {
          _searchCache[key] = _TimedEntry(results);
          return results;
        })
        .whenComplete(() => _searchInFlight.remove(key));

    _searchInFlight[key] = request;
    return request;
  }

  /// Rounds coordinates (~11 m) so tiny map jitters reuse the cached address.
  String _coordinateKey(LatLng coordinates) {
    return '${coordinates.latitude.toStringAsFixed(4)},'
        '${coordinates.longitude.toStringAsFixed(4)}';
  }

  void dispose() {
    _geocodingService.dispose();
    _reverseCache.clear();
    _searchCache.clear();
  }
}
