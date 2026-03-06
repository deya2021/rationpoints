import 'package:hive_flutter/hive_flutter.dart';

/// Cart item model for local persistence
/// Represents a product added to the shopping cart
@HiveType(typeId: 0)
class CartItemModel {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String productNameSnapshot; // Localized product name at time of adding

  @HiveField(2)
  final int unitPriceCents;

  @HiveField(3)
  final int pointsPerUnit;

  @HiveField(4)
  final int quantity;

  @HiveField(5)
  final String? imageUrl;

  @HiveField(6)
  final String? unitLabel; // Localized unit label (e.g., "كيس 10 كغ")

  CartItemModel({
    required this.productId,
    required this.productNameSnapshot,
    required this.unitPriceCents,
    required this.pointsPerUnit,
    required this.quantity,
    this.imageUrl,
    this.unitLabel,
  });

  /// Calculate total price for this cart item
  int get totalPriceCents => unitPriceCents * quantity;

  /// Calculate total points for this cart item
  int get totalPoints => pointsPerUnit * quantity;

  /// Get price in decimal format
  double get unitPriceDecimal => unitPriceCents / 100.0;

  /// Get total price in decimal format
  double get totalPriceDecimal => totalPriceCents / 100.0;

  /// Format unit price with currency
  String formatUnitPrice({String currencySymbol = 'د.ج'}) {
    return '${unitPriceDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Format total price with currency
  String formatTotalPrice({String currencySymbol = 'د.ج'}) {
    return '${totalPriceDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Create a copy with updated fields
  CartItemModel copyWith({
    String? productId,
    String? productNameSnapshot,
    int? unitPriceCents,
    int? pointsPerUnit,
    int? quantity,
    String? imageUrl,
    String? unitLabel,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      pointsPerUnit: pointsPerUnit ?? this.pointsPerUnit,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      unitLabel: unitLabel ?? this.unitLabel,
    );
  }

  /// Convert to JSON for Hive storage
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productNameSnapshot': productNameSnapshot,
      'unitPriceCents': unitPriceCents,
      'pointsPerUnit': pointsPerUnit,
      'quantity': quantity,
      'imageUrl': imageUrl,
      'unitLabel': unitLabel,
    };
  }

  /// Create from JSON
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'] as String,
      productNameSnapshot: json['productNameSnapshot'] as String,
      unitPriceCents: json['unitPriceCents'] as int,
      pointsPerUnit: json['pointsPerUnit'] as int,
      quantity: json['quantity'] as int,
      imageUrl: json['imageUrl'] as String?,
      unitLabel: json['unitLabel'] as String?,
    );
  }

  @override
  String toString() {
    return 'CartItemModel(productId: $productId, name: $productNameSnapshot, quantity: $quantity, totalPrice: $totalPriceCents)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CartItemModel && other.productId == productId;
  }

  @override
  int get hashCode => productId.hashCode;
}
