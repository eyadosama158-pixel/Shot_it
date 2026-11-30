class ProductModel {
  final String id;
  final String name;
  final String brand;
  final double price;
  final String image;
  final String? badge;
  final bool isFavorite;

  const ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.image,
    this.badge,
    this.isFavorite = false,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String,
      badge: json['badge'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'price': price,
      'image': image,
      'badge': badge,
      'isFavorite': isFavorite,
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? brand,
    double? price,
    String? image,
    String? badge,
    bool? isFavorite,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      image: image ?? this.image,
      badge: badge ?? this.badge,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class BrandModel {
  final String id;
  final String name;
  final String icon;

  const BrandModel({
    required this.id,
    required this.name,
    required this.icon,
  });
}
