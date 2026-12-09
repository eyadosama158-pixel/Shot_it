// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_order_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HiveOrderRecordAdapter extends TypeAdapter<HiveOrderRecord> {
  @override
  final int typeId = 5;

  @override
  HiveOrderRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveOrderRecord(
      orderId: fields[0] as String,
      userId: fields[1] as String,
      status: fields[2] as String,
      items: (fields[3] as List).cast<HiveOrderItem>(),
      subtotal: fields[4] as double,
      deliveryFee: fields[5] as double,
      totalAmount: fields[6] as double,
      phoneNumber: fields[7] as String,
      deliveryAddressJson: fields[8] as String,
      createdAt: fields[9] as DateTime,
      updatedAt: fields[10] as DateTime,
      syncStatus: fields[11] as String,
    );
  }

  @override
  void write(BinaryWriter writer, HiveOrderRecord obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.orderId)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.items)
      ..writeByte(4)
      ..write(obj.subtotal)
      ..writeByte(5)
      ..write(obj.deliveryFee)
      ..writeByte(6)
      ..write(obj.totalAmount)
      ..writeByte(7)
      ..write(obj.phoneNumber)
      ..writeByte(8)
      ..write(obj.deliveryAddressJson)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.updatedAt)
      ..writeByte(11)
      ..write(obj.syncStatus);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HiveOrderRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
