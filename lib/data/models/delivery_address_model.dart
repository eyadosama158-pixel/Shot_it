import 'package:latlong2/latlong.dart';

/// Structured delivery address chosen by the user on the location picker.
///
/// The [fullAddress] is always the resolved (or pinned) location text, while
/// the remaining fields are the optional unit-level details entered by the
/// user. Coordinates are always required so an order can be dispatched to a
/// real map location.
class DeliveryAddressModel {
  final double latitude;
  final double longitude;
  final String fullAddress;
  final String? city;
  final String? area;
  final String? building;
  final String? apartment;
  final String? floor;
  final String? landmark;
  final String? deliveryInstructions;

  const DeliveryAddressModel({
    required this.latitude,
    required this.longitude,
    required this.fullAddress,
    this.city,
    this.area,
    this.building,
    this.apartment,
    this.floor,
    this.landmark,
    this.deliveryInstructions,
  });

  LatLng get coordinates => LatLng(latitude, longitude);

  bool get hasCoordinates =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  /// Whether the user supplied any optional unit-level detail.
  bool get hasUnitDetails =>
      _filled(building) ||
      _filled(apartment) ||
      _filled(floor) ||
      _filled(landmark) ||
      _filled(deliveryInstructions);

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'fullAddress': fullAddress,
      'city': city,
      'area': area,
      'building': building,
      'apartment': apartment,
      'floor': floor,
      'landmark': landmark,
      'deliveryInstructions': deliveryInstructions,
    };
  }

  factory DeliveryAddressModel.fromJson(Map<String, dynamic> json) {
    return DeliveryAddressModel(
      latitude: _toDouble(json['latitude']) ?? 0,
      longitude: _toDouble(json['longitude']) ?? 0,
      fullAddress: _toString(json['fullAddress']) ?? '',
      city: _toString(json['city']),
      area: _toString(json['area']),
      building: _toString(json['building']),
      apartment: _toString(json['apartment']),
      floor: _toString(json['floor']),
      landmark: _toString(json['landmark']),
      deliveryInstructions: _toString(json['deliveryInstructions']),
    );
  }

  DeliveryAddressModel copyWith({
    double? latitude,
    double? longitude,
    String? fullAddress,
    String? city,
    String? area,
    String? building,
    String? apartment,
    String? floor,
    String? landmark,
    String? deliveryInstructions,
  }) {
    return DeliveryAddressModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      fullAddress: fullAddress ?? this.fullAddress,
      city: city ?? this.city,
      area: area ?? this.area,
      building: building ?? this.building,
      apartment: apartment ?? this.apartment,
      floor: floor ?? this.floor,
      landmark: landmark ?? this.landmark,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
    );
  }

  /// Human readable one-line summary of the unit-level details.
  String get unitDetailsLine {
    final parts = <String>[];
    if (_filled(building)) parts.add('Bldg $building');
    if (_filled(apartment)) parts.add('Apt $apartment');
    if (_filled(floor)) parts.add('Floor $floor');
    if (_filled(landmark)) parts.add('Near $landmark');
    return parts.join(' · ');
  }

  static bool _filled(String? value) =>
      value != null && value.trim().isNotEmpty;

  static String? _toString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }
}
