import 'dart:convert';

import 'delivery_address_model.dart';

class OrderItemRecord {
  final String productId;
  final String productName;
  final String productImage;
  final String selectedSize;
  final double unitPrice;
  final int quantity;
  final double itemTotal;

  const OrderItemRecord({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.selectedSize,
    required this.unitPrice,
    required this.quantity,
    required this.itemTotal,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'productImage': productImage,
        'selectedSize': selectedSize,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'itemTotal': itemTotal,
      };

  factory OrderItemRecord.fromMap(Map<String, dynamic> map) {
    double d(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    int i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
    return OrderItemRecord(
      productId: (map['productId'] ?? '').toString(),
      productName: (map['productName'] ?? '').toString(),
      productImage: (map['productImage'] ?? '').toString(),
      selectedSize: (map['selectedSize'] ?? '').toString(),
      unitPrice: d(map['unitPrice']),
      quantity: i(map['quantity']),
      itemTotal: d(map['itemTotal']),
    );
  }
}

class OrderRecordModel {
  final String orderId;
  final String userId;
  final String status;
  final List<OrderItemRecord> items;
  final double subtotal;
  final double deliveryFee;
  final double totalAmount;
  final String phoneNumber;
  final DeliveryAddressModel? deliveryAddress;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus; // pending | synced | failed

  const OrderRecordModel({
    required this.orderId,
    required this.userId,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.totalAmount,
    required this.phoneNumber,
    required this.deliveryAddress,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });

  OrderRecordModel copyWith({String? syncStatus, DateTime? updatedAt}) {
    return OrderRecordModel(
      orderId: orderId,
      userId: userId,
      status: status,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      totalAmount: totalAmount,
      phoneNumber: phoneNumber,
      deliveryAddress: deliveryAddress,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toFirestoreMap() => {
        'orderId': orderId,
        'userId': userId,
        'status': status,
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'totalAmount': totalAmount,
        'phoneNumber': phoneNumber,
        'deliveryAddress': deliveryAddress?.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  Map<String, dynamic> toDisplayMap() => {
        ...toFirestoreMap(),
        'id': orderId,
        'syncStatus': syncStatus,
      };

  static DeliveryAddressModel? _addr(dynamic v) {
    if (v is Map) {
      return DeliveryAddressModel.fromJson(Map<String, dynamic>.from(v));
    }
    if (v is String && v.isNotEmpty) {
      try {
        final decoded = jsonDecode(v);
        if (decoded is Map) {
          return DeliveryAddressModel.fromJson(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }
    return null;
  }

  static DateTime _dt(dynamic v) {
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    try {
      final dynamic t = v;
      final d = t.toDate();
      if (d is DateTime) return d;
    } catch (_) {}
    return DateTime.now();
  }

  factory OrderRecordModel.fromMap(Map<String, dynamic> map, {String? fallbackId}) {
    final itemsRaw = map['items'];
    final items = itemsRaw is List
        ? itemsRaw.whereType<Map>().map((e) => OrderItemRecord.fromMap(Map<String, dynamic>.from(e))).toList()
        : <OrderItemRecord>[];
    double d(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    return OrderRecordModel(
      orderId: (map['orderId'] ?? map['id'] ?? fallbackId ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      status: (map['status'] ?? 'Placed').toString(),
      items: items,
      subtotal: d(map['subtotal']),
      deliveryFee: d(map['deliveryFee']),
      totalAmount: d(map['totalAmount'] ?? map['total']),
      phoneNumber: (map['phoneNumber'] ?? map['phone'] ?? '').toString(),
      deliveryAddress: _addr(map['deliveryAddress']),
      createdAt: _dt(map['createdAt']),
      updatedAt: _dt(map['updatedAt'] ?? map['createdAt']),
      syncStatus: (map['syncStatus'] ?? 'synced').toString(),
    );
  }
}
