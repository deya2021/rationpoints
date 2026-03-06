import 'package:hive_flutter/hive_flutter.dart';
import 'cart_item_model.dart';

/// Manual Hive TypeAdapter for CartItemModel
/// Since build_runner is not working, we create this manually
class CartItemAdapter extends TypeAdapter<CartItemModel> {
  @override
  final int typeId = 0;

  @override
  CartItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CartItemModel(
      productId: fields[0] as String,
      productNameSnapshot: fields[1] as String,
      unitPriceCents: fields[2] as int,
      pointsPerUnit: fields[3] as int,
      quantity: fields[4] as int,
      imageUrl: fields[5] as String?,
      unitLabel: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CartItemModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productNameSnapshot)
      ..writeByte(2)
      ..write(obj.unitPriceCents)
      ..writeByte(3)
      ..write(obj.pointsPerUnit)
      ..writeByte(4)
      ..write(obj.quantity)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.unitLabel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
