import 'package:hive/hive.dart';

import '../hive_type_ids.dart';

part 'hive_cart_item.g.dart';

@HiveType(typeId: HiveTypeIds.cartItem)
class HiveCartItem extends HiveObject {
  HiveCartItem({
    required this.productId,
    required this.name,
    required this.brand,
    required this.price,
    required this.image,
    required this.size,
    required this.quantity,
  });

  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String brand;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final String image;

  @HiveField(5)
  final String size;

  @HiveField(6)
  final int quantity;
}
