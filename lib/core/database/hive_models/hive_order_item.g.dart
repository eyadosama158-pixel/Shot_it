// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_order_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HiveOrderItemAdapter extends TypeAdapter<HiveOrderItem> {
  @override
  final int typeId = 4;

  @override
  HiveOrderItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveOrderItem(
      productId: fields[0] as String,
      productName: fields[1] as String,
      productImage: fields[2] as String,
      selectedSize: fields[3] as String,
      unitPrice: fields[4] as double,
      quantity: fields[5] as int,
      itemTotal: fields[6] as double,
    );
  }

  @override
  void write(BinaryWriter writer, HiveOrderItem obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.productImage)
      ..writeByte(3)
      ..write(obj.selectedSize)
      ..writeByte(4)
      ..write(obj.unitPrice)
      ..writeByte(5)
      ..write(obj.quantity)
      ..writeByte(6)
      ..write(obj.itemTotal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HiveOrderItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
