import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/product_model.dart';

abstract class ProductService {
  Future<List<ProductModel>> fetchProducts();
}

class JsonProductService implements ProductService {
  @override
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/products.json');
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Fallback default Stitch products if file loading fails
      return const [
        ProductModel(
          id: 'prod_1',
          name: 'Aero Pulse X1',
          brand: 'Nike',
          price: 165.00,
          image: 'assets/images/products/sneaker_aero_pulse.jpg',
          isFavorite: true,
        ),
        ProductModel(
          id: 'prod_2',
          name: 'Court Glide Pro',
          brand: 'Adidas',
          price: 148.00,
          image: 'assets/images/products/sneaker_court_glide.jpg',
          isFavorite: false,
        ),
        ProductModel(
          id: 'prod_3',
          name: 'Velocity Carbon',
          brand: 'Nike',
          price: 210.00,
          image: 'assets/images/products/sneaker_velocity_pro.jpg',
          badge: 'New',
          isFavorite: false,
        ),
        ProductModel(
          id: 'prod_4',
          name: 'Street Flux Low',
          brand: 'Puma',
          price: 132.00,
          image: 'assets/images/products/sneaker_street_flux.jpg',
          badge: 'New',
          isFavorite: false,
        ),
      ];
    }
  }
}
