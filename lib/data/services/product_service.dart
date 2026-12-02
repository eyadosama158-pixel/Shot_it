import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../models/product_model.dart';

abstract class ProductService {
  Future<List<ProductModel>> fetchProducts();

  Future<ProductModel?> fetchProductById(String id);
}

class ApiProductService implements ProductService {
  static const String baseUrl = 'https://sneakers-api-cmkf.onrender.com';

  final Dio _dio;

  ApiProductService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 20),
              responseType: ResponseType.json,
            ),
          );

  @override
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final response = await _dio.get<dynamic>('/');
      return _parseProductList(response.data);
    } on DioException catch (error) {
      throw ProductServiceException(_messageFor(error));
    } catch (_) {
      throw const ProductServiceException(
        'Unable to read the sneaker data. Please try again.',
      );
    }
  }

  @override
  Future<ProductModel?> fetchProductById(String id) async {
    if (id.trim().isEmpty) return null;

    try {
      final response = await _dio.get<dynamic>(
        '/get-sneaker/${Uri.encodeComponent(id)}',
      );
      final data = response.data;

      if (data == null) return null;
      if (data is Map) {
        return ProductModel.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } on DioException catch (error) {
      throw ProductServiceException(_messageFor(error));
    } catch (_) {
      throw const ProductServiceException(
        'Unable to load sneaker details. Please try again.',
      );
    }
  }

  List<ProductModel> _parseProductList(dynamic data) {
    dynamic collection = data;

    if (data is Map) {
      for (final key in const ['data', 'products', 'sneakers']) {
        if (data[key] is List) {
          collection = data[key];
          break;
        }
      }
    }

    if (collection is! List) return const [];

    return collection
        .whereType<Map>()
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'The connection timed out. Please check your internet and try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network and try again.';
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        if (status == 503) {
          return 'The sneaker service is starting up. Please try again in a moment.';
        }
        return 'Unable to load sneakers${status == null ? '' : ' (status $status)'}. Please try again.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'The secure connection to the sneaker service failed.';
      case DioExceptionType.unknown:
        return 'Unable to reach the sneaker service. Please check your connection and try again.';
    }
  }
}

class ProductServiceException implements Exception {
  final String message;

  const ProductServiceException(this.message);

  @override
  String toString() => message;
}

class JsonProductService implements ProductService {
  @override
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/products.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .whereType<Map>()
          .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } catch (_) {
      // Keep the bundled catalog available as an offline fallback.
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

  @override
  Future<ProductModel?> fetchProductById(String id) async {
    final products = await fetchProducts();
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
