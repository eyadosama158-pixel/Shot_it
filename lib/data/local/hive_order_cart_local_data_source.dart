import 'package:hive/hive.dart';

import '../../logic/cubits/cart/cart_cubit.dart';
import '../models/product_model.dart';
import '../../core/database/hive_models/hive_cart_item.dart';
import '../../core/database/hive_models/hive_order_record.dart';

class CartLocalDataSource {
  static String _boxName(String uid) => 'cart_$uid';

  Future<Box<HiveCartItem>> _box(String uid) async {
    final name = _boxName(uid);
    if (Hive.isBoxOpen(name)) return Hive.box<HiveCartItem>(name);
    return Hive.openBox<HiveCartItem>(name);
  }

  Future<List<CartItem>> load(String uid) async {
    final box = await _box(uid);
    return box.values.map(_toCartItem).toList(growable: false);
  }

  Future<void> save(String uid, List<CartItem> items) async {
    final box = await _box(uid);
    await box.clear();
    if (items.isEmpty) return;
    await box.addAll(items.map(_toHive));
  }

  Future<void> clear(String uid) async {
    final box = await _box(uid);
    await box.clear();
  }

  CartItem _toCartItem(HiveCartItem h) {
    return CartItem(
      product: ProductModel(
        id: h.productId,
        name: h.name,
        brand: h.brand,
        price: h.price,
        image: h.image,
        images: h.image.isEmpty ? const [] : [h.image],
      ),
      size: h.size,
      quantity: h.quantity,
    );
  }

  HiveCartItem _toHive(CartItem item) {
    return HiveCartItem(
      productId: item.product.id,
      name: item.product.name,
      brand: item.product.brand,
      price: item.product.price,
      image: item.product.image,
      size: item.size,
      quantity: item.quantity,
    );
  }
}

class OrderLocalDataSource {
  static String _boxName(String uid) => 'orders_$uid';

  Future<Box<HiveOrderRecord>> _box(String uid) async {
    final name = _boxName(uid);
    if (Hive.isBoxOpen(name)) return Hive.box<HiveOrderRecord>(name);
    return Hive.openBox<HiveOrderRecord>(name);
  }

  Future<List<HiveOrderRecord>> getOrders(String uid) async {
    final box = await _box(uid);
    final list = box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<HiveOrderRecord?> getOrder(String uid, String orderId) async {
    final box = await _box(uid);
    for (final r in box.values) {
      if (r.orderId == orderId) return r;
    }
    return null;
  }

  Future<void> upsert(String uid, HiveOrderRecord record) async {
    final box = await _box(uid);
    HiveOrderRecord? existing;
    for (final r in box.values) {
      if (r.orderId == record.orderId) {
        existing = r;
        break;
      }
    }
    if (existing != null) {
      await existing.delete();
    }
    await box.add(record);
  }

  Future<void> updateSyncStatus(
    String uid,
    String orderId,
    String syncStatus,
  ) async {
    final box = await _box(uid);
    for (final r in box.values) {
      if (r.orderId == orderId) {
        final updated = HiveOrderRecord(
          orderId: r.orderId,
          userId: r.userId,
          status: r.status,
          items: r.items,
          subtotal: r.subtotal,
          deliveryFee: r.deliveryFee,
          totalAmount: r.totalAmount,
          phoneNumber: r.phoneNumber,
          deliveryAddressJson: r.deliveryAddressJson,
          createdAt: r.createdAt,
          updatedAt: DateTime.now(),
          syncStatus: syncStatus,
        );
        await r.delete();
        await box.add(updated);
        return;
      }
    }
  }
}
