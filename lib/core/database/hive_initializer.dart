import 'package:hive_flutter/hive_flutter.dart';

import 'hive_models/hive_cart_item.dart';
import 'hive_models/hive_order_item.dart';
import 'hive_models/hive_order_record.dart';
import 'hive_models/hive_sample_item.dart';
import 'hive_type_ids.dart';

class HiveInitializer {
  HiveInitializer._();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) {
      return;
    }

    await Hive.initFlutter();
    _registerAdapters();
    _initialized = true;
  }

  static void _registerAdapters() {
    _registerAdapter<HiveSampleItem>(
      HiveSampleItemAdapter(),
      HiveTypeIds.sampleItem,
    );
    _registerAdapter<HiveCartItem>(
      HiveCartItemAdapter(),
      HiveTypeIds.cartItem,
    );
    _registerAdapter<HiveOrderItem>(
      HiveOrderItemAdapter(),
      HiveTypeIds.orderItem,
    );
    _registerAdapter<HiveOrderRecord>(
      HiveOrderRecordAdapter(),
      HiveTypeIds.orderRecord,
    );
  }

  static void _registerAdapter<T>(
    TypeAdapter<T> adapter,
    int typeId,
  ) {
    if (!Hive.isAdapterRegistered(typeId)) {
      Hive.registerAdapter<T>(adapter);
    }
  }
}
