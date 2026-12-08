import 'dart:async';

import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import 'geocoding_service.dart';

/// [GeocodingService] backed by the public OpenStreetMap Nominatim API.
///
/// The public Nominatim endpoint has a strict usage policy:
///  * No more than **one request per second** (enforced here with a queue).
///  * Requests must identify the application (User-Agent header).
///  * No autocomplete-style traffic. Search is intentionally debounced in the
///    state layer and results are cached in the repository.
///
/// If usage grows, point [NominatimService] at a self-hosted instance or swap
/// it for another [GeocodingService] implementation.
class NominatimService implements GeocodingService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';
  static const String _userAgent =
      'ShotItSneakerStore/1.0 (com.shotit.shot_it)';

  /// Public policy is max 1 request/second. Keep a small safety margin.
  static const Duration _minRequestInterval = Duration(milliseconds: 1100);

  final Dio _dio;

  DateTime? _lastRequestAt;
  Future<void> _requestQueue = Future<void>.value();
  bool _disposed = false;

  NominatimService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: _baseUrl,
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
              responseType: ResponseType.json,
              headers: {'User-Agent': _userAgent, 'Accept': 'application/json'},
            ),
          );

  @override
  Future<GeocodingResult?> reverseGeocode(LatLng coordinates) {
    if (!_isValid(coordinates)) {
      return Future<GeocodingResult?>.value(null);
    }

    return _enqueue(() async {
      try {
        final response = await _dio.get<dynamic>(
          '/reverse',
          queryParameters: {
            'format': 'jsonv2',
            'lat': coordinates.latitude,
            'lon': coordinates.longitude,
            'addressdetails': 1,
            'zoom': 18,
          },
        );

        final data = response.data;
        if (data is Map && data['address'] is Map) {
          return _resultFromJson(Map<String, dynamic>.from(data), coordinates);
        }
        return null;
      } on DioException catch (error) {
        throw GeocodingException(_messageFor(error));
      } catch (_) {
        throw const GeocodingException(
          'Address lookup failed. Please try again.',
        );
      }
    });
  }

  @override
  Future<List<GeocodingResult>> search(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return Future<List<GeocodingResult>>.value(const []);
    }

    return _enqueue(() async {
      try {
        final response = await _dio.get<dynamic>(
          '/search',
          queryParameters: {
            'format': 'jsonv2',
            'q': trimmed,
            'addressdetails': 1,
            'limit': 6,
          },
        );

        final data = response.data;
        if (data is! List) return const [];

        return data
            .whereType<Map>()
            .map((item) {
              final map = Map<String, dynamic>.from(item);
              final latitude = _toDouble(map['lat']);
              final longitude = _toDouble(map['lon']);
              if (latitude == null || longitude == null) return null;
              return _resultFromJson(map, LatLng(latitude, longitude));
            })
            .whereType<GeocodingResult>()
            .toList(growable: false);
      } on DioException catch (error) {
        throw GeocodingException(_messageFor(error));
      } catch (_) {
        throw const GeocodingException(
          'Search is unavailable right now. Please try again.',
        );
      }
    });
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _dio.close(force: true);
  }

  /// Serialises requests and keeps at least [_minRequestInterval] between them
  /// so the public rate limit is never exceeded.
  Future<T> _enqueue<T>(Future<T> Function() task) {
    final result = _requestQueue.then((_) async {
      await _respectRateLimit();
      return task();
    });

    // Keep the queue alive even when a request fails.
    _requestQueue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<void> _respectRateLimit() async {
    final last = _lastRequestAt;
    if (last != null) {
      final elapsed = DateTime.now().difference(last);
      if (elapsed < _minRequestInterval) {
        await Future<void>.delayed(_minRequestInterval - elapsed);
      }
    }
    _lastRequestAt = DateTime.now();
  }

  GeocodingResult _resultFromJson(
    Map<String, dynamic> json,
    LatLng coordinates,
  ) {
    final address = json['address'] is Map
        ? Map<String, dynamic>.from(json['address'] as Map)
        : const <String, dynamic>{};

    final displayName =
        _toString(json['display_name']) ?? _composeAddress(address);

    return GeocodingResult(
      coordinates: coordinates,
      displayName: displayName,
      city: _firstOf(address, const [
        'city',
        'town',
        'village',
        'municipality',
        'hamlet',
        'county',
        'state',
      ]),
      area: _firstOf(address, const [
        'suburb',
        'neighbourhood',
        'quarter',
        'city_district',
        'district',
        'residential',
      ]),
      road: _firstOf(address, const ['road', 'pedestrian', 'footway', 'path']),
    );
  }

  String _composeAddress(Map<String, dynamic> address) {
    final parts = <String>[];
    for (final key in const [
      'road',
      'suburb',
      'neighbourhood',
      'city',
      'town',
      'village',
      'state',
      'country',
    ]) {
      final value = _toString(address[key]);
      if (value != null && !parts.contains(value)) parts.add(value);
    }
    return parts.join(', ');
  }

  String? _firstOf(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = _toString(map[key]);
      if (value != null) return value;
    }
    return null;
  }

  String? _toString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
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

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'The request timed out. Check your internet and try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        if (status == 429) {
          return 'Too many location requests. Please wait a moment and try again.';
        }
        return 'Location service error${status == null ? '' : ' ($status)'}. Please try again.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'The secure connection to the location service failed.';
      case DioExceptionType.unknown:
        return 'Unable to reach the location service. Check your connection.';
    }
  }
}
