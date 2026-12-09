import 'package:hive/hive.dart';

import '../hive_type_ids.dart';

part 'hive_order_item.g.dart';

@HiveType(typeId: HiveTypeIds.orderItem)
class HiveOrderItem extends HiveObject {
  HiveOrderItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.selectedSize,
    required this.unitPrice,
    required this.quantity,
    required this.itemTotal,
  });

  @HiveField(0)
  final String productId;
  @HiveField(1)
  final String productName;
  @HiveField(2)
  final String productImage;
  @HiveField(3)
  final String selectedSize;
  @HiveField(4)
  final double unitPrice;
  @HiveField(5)
  final int quantity;
  @HiveField(6)
  final double itemTotal;
}
