import 'package:cloud_firestore/cloud_firestore.dart';

/// Application configuration model stored in Firestore
/// Contains business rules and settings
class AppConfiguration {
  final String id;
  final int pointsPerCurrency; // 100 points = 1 currency unit
  final int minRedemptionPoints; // Minimum 1000 points
  final int minOrderValueCents; // Minimum 500 units = 50000 cents
  final double maxDiscountRate; // Maximum 50% = 0.5
  final int maxItemsPerOrder; // Maximum 50 items
  final String currencySymbol; // "أ.م" for Mauritanian Ouguiya
  final String currencyCode; // "MRU"
  final DateTime createdAt;
  final DateTime updatedAt;

  AppConfiguration({
    required this.id,
    required this.pointsPerCurrency,
    required this.minRedemptionPoints,
    required this.minOrderValueCents,
    required this.maxDiscountRate,
    required this.maxItemsPerOrder,
    required this.currencySymbol,
    required this.currencyCode,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get minimum order value in decimal format
  double get minOrderValueDecimal => minOrderValueCents / 100.0;

  /// Convert points to currency value
  /// Example: 1000 points → 10.00 currency units
  double pointsToCurrency(int points) {
    return points / pointsPerCurrency;
  }

  /// Convert currency to points
  /// Example: 10.00 currency → 1000 points
  int currencyToPoints(double currency) {
    return (currency * pointsPerCurrency).round();
  }

  /// Calculate maximum discount allowed for an order total
  /// Example: Order total 10000 cents → max discount 5000 cents (50%)
  int calculateMaxDiscount(int orderTotalCents) {
    return (orderTotalCents * maxDiscountRate).round();
  }

  /// Check if points can be redeemed
  bool canRedeemPoints(int points) {
    return points >= minRedemptionPoints;
  }

  /// Check if order meets minimum value requirement
  bool meetsMinOrderValue(int orderTotalCents) {
    return orderTotalCents >= minOrderValueCents;
  }

  /// Check if item count is within limits
  bool isWithinItemLimit(int itemCount) {
    return itemCount <= maxItemsPerOrder;
  }

  /// Format currency with symbol
  String formatCurrency(double amount) {
    return '${amount.toStringAsFixed(2)} $currencySymbol';
  }

  /// Create AppConfiguration from Firestore document
  factory AppConfiguration.fromFirestore(Map<String, dynamic> data, String id) {
    return AppConfiguration(
      id: id,
      pointsPerCurrency: data['points_per_currency'] as int? ?? 100,
      minRedemptionPoints: data['min_redemption_points'] as int? ?? 1000,
      minOrderValueCents: data['min_order_value_cents'] as int? ?? 50000,
      maxDiscountRate: (data['max_discount_rate'] as num?)?.toDouble() ?? 0.5,
      maxItemsPerOrder: data['max_items_per_order'] as int? ?? 50,
      currencySymbol: data['currency_symbol'] as String? ?? 'أ.م',
      currencyCode: data['currency_code'] as String? ?? 'MRU',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'points_per_currency': pointsPerCurrency,
      'min_redemption_points': minRedemptionPoints,
      'min_order_value_cents': minOrderValueCents,
      'max_discount_rate': maxDiscountRate,
      'max_items_per_order': maxItemsPerOrder,
      'currency_symbol': currencySymbol,
      'currency_code': currencyCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Default configuration (fallback if Firestore fetch fails)
  factory AppConfiguration.defaultConfig() {
    return AppConfiguration(
      id: 'app_config',
      pointsPerCurrency: 100,
      minRedemptionPoints: 1000,
      minOrderValueCents: 50000,
      maxDiscountRate: 0.5,
      maxItemsPerOrder: 50,
      currencySymbol: 'أ.م',
      currencyCode: 'MRU',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  AppConfiguration copyWith({
    String? id,
    int? pointsPerCurrency,
    int? minRedemptionPoints,
    int? minOrderValueCents,
    double? maxDiscountRate,
    int? maxItemsPerOrder,
    String? currencySymbol,
    String? currencyCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppConfiguration(
      id: id ?? this.id,
      pointsPerCurrency: pointsPerCurrency ?? this.pointsPerCurrency,
      minRedemptionPoints: minRedemptionPoints ?? this.minRedemptionPoints,
      minOrderValueCents: minOrderValueCents ?? this.minOrderValueCents,
      maxDiscountRate: maxDiscountRate ?? this.maxDiscountRate,
      maxItemsPerOrder: maxItemsPerOrder ?? this.maxItemsPerOrder,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyCode: currencyCode ?? this.currencyCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'AppConfiguration(pointsPerCurrency: $pointsPerCurrency, minRedemptionPoints: $minRedemptionPoints, minOrderValueCents: $minOrderValueCents)';
  }
}
