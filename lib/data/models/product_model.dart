class ProductModel {
  final String id;
  final String name;
  final String brand;
  final double price;
  final String image;
  final List<String> images;
  final String color;
  final List<String> sizes;
  final String silhouette;
  final String description;
  final List<String> gender;
  final String released;
  final String? badge;

  const ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.image = '',
    this.images = const [],
    this.color = '',
    this.sizes = const [],
    this.silhouette = '',
    this.description = '',
    this.gender = const [],
    this.released = '',
    this.badge,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final images = _toStringList(json['image'] ?? json['images']);
    final name = _toString(json['name']);

    return ProductModel(
      id: _normalizeId(json['id'], fallback: name),
      name: name.isEmpty ? 'Unnamed Sneaker' : name,
      brand: _toString(json['brand'], fallback: 'Unknown'),
      price: _toDouble(json['price']),
      image: images.isNotEmpty
          ? images.first
          : _toString(json['image'] is List ? null : json['image']),
      images: images,
      color: _toString(json['color']),
      sizes: _toStringList(json['sizes']),
      silhouette: _toString(json['silhouette']),
      description: _toString(json['description']),
      gender: _toStringList(json['gender']),
      released: _toString(json['released']),
      badge: _toStringOrNull(json['badge']),
    );
  }

  List<String> get galleryImages {
    if (images.isNotEmpty) return images;
    if (image.isNotEmpty) return [image];
    return const [];
  }

  DateTime? get releasedDate {
    final value = released.trim();
    if (value.isEmpty) return null;

    final isoDate = DateTime.tryParse(value);
    if (isoDate != null) return isoDate;

    // The sneaker API returns dates as MM-DD-YYYY.
    final parts = value.split(RegExp(r'[-/]'));
    if (parts.length == 3) {
      final month = int.tryParse(parts[0]);
      final day = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (month != null &&
          day != null &&
          year != null &&
          month >= 1 &&
          month <= 12 &&
          day >= 1 &&
          day <= 31 &&
          year > 0) {
        final date = DateTime(year, month, day);
        final isValid =
            date.year == year && date.month == month && date.day == day;
        if (isValid) return date;
      }
    }

    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'price': price,
      'image': image,
      'images': images,
      'color': color,
      'sizes': sizes,
      'silhouette': silhouette,
      'description': description,
      'gender': gender,
      'released': released,
      'badge': badge,
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? brand,
    double? price,
    String? image,
    List<String>? images,
    String? color,
    List<String>? sizes,
    String? silhouette,
    String? description,
    List<String>? gender,
    String? released,
    String? badge,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      image: image ?? this.image,
      images: images ?? this.images,
      color: color ?? this.color,
      sizes: sizes ?? this.sizes,
      silhouette: silhouette ?? this.silhouette,
      description: description ?? this.description,
      gender: gender ?? this.gender,
      released: released ?? this.released,
      badge: badge ?? this.badge,
    );
  }

  static String _normalizeId(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    if (value is num && value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final id = value.toString().trim();
    return id.isEmpty ? fallback : id;
  }

  static String _toString(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String? _toStringOrNull(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final normalized = value.replaceAll(RegExp(r'[^0-9.\-]'), '');
      return double.tryParse(normalized) ?? 0;
    }
    return 0;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value
          .map((item) => _toString(item))
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
    }
    if (value is String && value.trim().isNotEmpty) {
      return [value.trim()];
    }
    return const [];
  }
}

class BrandModel {
  final String id;
  final String name;
  final String icon;

  const BrandModel({required this.id, required this.name, required this.icon});
}
