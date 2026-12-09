import 'package:hive/hive.dart';

import '../hive_type_ids.dart';
import 'hive_order_item.dart';

part 'hive_order_record.g.dart';

@HiveType(typeId: HiveTypeIds.orderRecord)
class HiveOrderRecord extends HiveObject {
  HiveOrderRecord({
    required this.orderId,
    required this.userId,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.totalAmount,
    required this.phoneNumber,
    required this.deliveryAddressJson,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });

  @HiveField(0)
  final String orderId;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String status;
  @HiveField(3)
  final List<HiveOrderItem> items;
  @HiveField(4)
  final double subtotal;
  @HiveField(5)
  final double deliveryFee;
  @HiveField(6)
  final double totalAmount;
  @HiveField(7)
  final String phoneNumber;
  @HiveField(8)
  final String deliveryAddressJson;
  @HiveField(9)
  final DateTime createdAt;
  @HiveField(10)
  final DateTime updatedAt;
  @HiveField(11)
  final String syncStatus; // pending | synced | failed
}
