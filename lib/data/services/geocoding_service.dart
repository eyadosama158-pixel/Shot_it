import 'package:latlong2/latlong.dart';

/// A single place returned by a geocoding provider.
class GeocodingResult {
  final LatLng coordinates;
  final String displayName;
  final String? city;
  final String? area;
  final String? road;

  const GeocodingResult({
    required this.coordinates,
    required this.displayName,
    this.city,
    this.area,
    this.road,
  });
}

/// Thrown when a geocoding provider request cannot be completed.
class GeocodingException implements Exception {
  final String message;

  const GeocodingException(this.message);

  @override
  String toString() => message;
}

/// Abstraction over a geocoding provider.
///
/// Keeping this as an interface lets the screen stay provider-agnostic so the
/// backing service (e.g. Nominatim) can be swapped without redesigning the UI
/// or the state layer.
abstract class GeocodingService {
  /// Resolves a coordinate into a readable address. Returns `null` when no
  /// address could be found for the coordinate.
  Future<GeocodingResult?> reverseGeocode(LatLng coordinates);

  /// Searches for places matching [query].
  Future<List<GeocodingResult>> search(String query);

  /// Releases any resources (HTTP clients, etc.).
  void dispose();
}
