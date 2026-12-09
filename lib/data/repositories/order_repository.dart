import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../local/hive_order_cart_local_data_source.dart';
import '../models/delivery_address_model.dart';
import '../models/order_record_model.dart';
import '../../logic/cubits/cart/cart_cubit.dart';
import '../../core/database/hive_models/hive_order_item.dart';
import '../../core/database/hive_models/hive_order_record.dart';

class OrderRepository {
  final OrderLocalDataSource _local;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  OrderRepository(
    this._local, {
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) throw StateError('No authenticated user.');
    return uid;
  }

  Future<OrderRecordModel> placeOrder({
    required List<CartItem> cartItems,
    required String phoneNumber,
    required DeliveryAddressModel address,
    required double subtotal,
    required double deliveryFee,
    required double totalAmount,
  }) async {
    final uid = _uid;
    final now = DateTime.now();
    final raw = 'ORD-${now.millisecondsSinceEpoch}-$uid'.replaceAll(
      RegExp(r'[^A-Za-z0-9-]'),
      '',
    );
    final orderId = raw.length > 40 ? raw.substring(0, 40) : raw;

    final items = cartItems
        .map(
          (c) => OrderItemRecord(
            productId: c.product.id,
            productName: c.product.name,
            productImage: c.product.image,
            selectedSize: c.size,
            unitPrice: c.unitPrice,
            quantity: c.quantity,
            itemTotal: c.subtotal,
          ),
        )
        .toList();

    final record = OrderRecordModel(
      orderId: orderId,
      userId: uid,
      status: 'Placed',
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      totalAmount: totalAmount,
      phoneNumber: phoneNumber,
      deliveryAddress: address,
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
    );

    // 1) Save locally first (source of truth for this flow)
    await _local.upsert(uid, _toHive(record));

    // 2) Try cloud sync (best-effort; local order remains if this fails)
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('orders')
          .doc(orderId)
          .set({
            ...record.toFirestoreMap(),
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
      await _local.updateSyncStatus(uid, orderId, 'synced');
      return record.copyWith(syncStatus: 'synced');
    } catch (_) {
      // Keep local order; mark pending sync so UI can explain clearly.
      await _local.updateSyncStatus(uid, orderId, 'pending');
      return record.copyWith(syncStatus: 'pending');
    }
  }

  Future<List<OrderRecordModel>> getLocalOrders() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return const <OrderRecordModel>[];
    final list = await _local.getOrders(uid);
    return list.map<OrderRecordModel>(_fromHive).toList();
  }

  Future<List<OrderRecordModel>> fetchCloudOrders() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return const <OrderRecordModel>[];
    final snap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('orders')
        .get();
    return snap.docs
        .map<OrderRecordModel>(
          (d) => OrderRecordModel.fromMap({
            'id': d.id,
            ...d.data(),
          }, fallbackId: d.id),
        )
        .toList();
  }

  Future<List<OrderRecordModel>> getMergedOrders() async {
    final local = await getLocalOrders();
    List<OrderRecordModel> cloud = const <OrderRecordModel>[];
    try {
      cloud = await fetchCloudOrders();
    } catch (_) {}
    final byId = <String, OrderRecordModel>{};
    for (final o in cloud) {
      byId[o.orderId] = o;
    }
    for (final o in local) {
      final existing = byId[o.orderId];
      if (existing == null || o.syncStatus != 'synced') {
        byId[o.orderId] = o;
      }
    }
    final merged = byId.values.toList();
    merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }

  Future<OrderRecordModel?> getOrderById(String orderId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    final local = await _local.getOrder(uid, orderId);
    if (local != null) return _fromHive(local);
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('orders')
          .doc(orderId)
          .get();
      final data = doc.data();
      if (doc.exists && data != null)
        return OrderRecordModel.fromMap({
          'id': doc.id,
          ...data,
        }, fallbackId: doc.id);
    } catch (_) {}
    return null;
  }

  HiveOrderRecord _toHive(OrderRecordModel o) {
    return HiveOrderRecord(
      orderId: o.orderId,
      userId: o.userId,
      status: o.status,
      items: o.items
          .map(
            (i) => HiveOrderItem(
              productId: i.productId,
              productName: i.productName,
              productImage: i.productImage,
              selectedSize: i.selectedSize,
              unitPrice: i.unitPrice,
              quantity: i.quantity,
              itemTotal: i.itemTotal,
            ),
          )
          .toList(),
      subtotal: o.subtotal,
      deliveryFee: o.deliveryFee,
      totalAmount: o.totalAmount,
      phoneNumber: o.phoneNumber,
      deliveryAddressJson: o.deliveryAddress == null
          ? ''
          : jsonEncode(o.deliveryAddress!.toJson()),
      createdAt: o.createdAt,
      updatedAt: o.updatedAt,
      syncStatus: o.syncStatus,
    );
  }

  OrderRecordModel _fromHive(HiveOrderRecord r) {
    DeliveryAddressModel? addr;
    if (r.deliveryAddressJson.isNotEmpty) {
      try {
        addr = DeliveryAddressModel.fromJson(
          Map<String, dynamic>.from(jsonDecode(r.deliveryAddressJson) as Map),
        );
      } catch (_) {}
    }
    return OrderRecordModel(
      orderId: r.orderId,
      userId: r.userId,
      status: r.status,
      items: r.items
          .map(
            (i) => OrderItemRecord(
              productId: i.productId,
              productName: i.productName,
              productImage: i.productImage,
              selectedSize: i.selectedSize,
              unitPrice: i.unitPrice,
              quantity: i.quantity,
              itemTotal: i.itemTotal,
            ),
          )
          .toList(),
      subtotal: r.subtotal,
      deliveryFee: r.deliveryFee,
      totalAmount: r.totalAmount,
      phoneNumber: r.phoneNumber,
      deliveryAddress: addr,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      syncStatus: r.syncStatus,
    );
  }
}
