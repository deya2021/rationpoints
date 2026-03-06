import 'package:cloud_firestore/cloud_firestore.dart';

/// Order item model - represents a product in an order
/// Snapshot of product data at time of order
class OrderItemModel {
  final String productId;
  final String productNameSnapshot; // Product name when ordered
  final int unitPriceCents;
  final int quantity;
  final int pointsPerUnit;
  final int pointsEarned; // Calculated by Cloud Function

  OrderItemModel({
    required this.productId,
    required this.productNameSnapshot,
    required this.unitPriceCents,
    required this.quantity,
    required this.pointsPerUnit,
    this.pointsEarned = 0, // Default 0, Cloud Function will update
  });

  /// Calculate total price for this item
  int get totalPriceCents => unitPriceCents * quantity;

  /// Get total price in decimal format
  double get totalPriceDecimal => totalPriceCents / 100.0;

  /// Format total price with currency
  String formatTotalPrice({String currencySymbol = 'د.ج'}) {
    return '${totalPriceDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Alias getter for compatibility (returns productNameSnapshot)
  String get productName => productNameSnapshot;

  /// Alias getter for compatibility (returns unitPriceCents)
  int get priceCents => unitPriceCents;

  /// Create from Firestore map
  factory OrderItemModel.fromFirestore(Map<String, dynamic> data) {
    return OrderItemModel(
      productId: data['productId'] as String? ?? '',
      productNameSnapshot: data['productName_snapshot'] as String? ?? '',
      unitPriceCents: data['unitPrice_cents'] as int? ?? 0,
      quantity: data['quantity'] as int? ?? 0,
      pointsPerUnit: data['points_per_unit'] as int? ?? 0,
      pointsEarned: data['points_earned'] as int? ?? 0,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName_snapshot': productNameSnapshot,
      'unitPrice_cents': unitPriceCents,
      'quantity': quantity,
      'points_per_unit': pointsPerUnit,
      'points_earned': pointsEarned,
    };
  }

  OrderItemModel copyWith({
    String? productId,
    String? productNameSnapshot,
    int? unitPriceCents,
    int? quantity,
    int? pointsPerUnit,
    int? pointsEarned,
  }) {
    return OrderItemModel(
      productId: productId ?? this.productId,
      productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      quantity: quantity ?? this.quantity,
      pointsPerUnit: pointsPerUnit ?? this.pointsPerUnit,
      pointsEarned: pointsEarned ?? this.pointsEarned,
    );
  }

  @override
  String toString() {
    return 'OrderItemModel(productId: $productId, quantity: $quantity, pointsEarned: $pointsEarned)';
  }
}
