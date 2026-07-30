import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_item_model.dart';

/// Order model - represents a user's order with items
class OrderModel {
  final String id;
  final String userId;
  final String status; // pending, preparing, out_for_delivery, completed, cancelled
  final String paymentMethod; // cash_on_delivery
  final String paymentStatus; // unpaid, paid
  final int totalPriceCents;
  final int totalPointsEarned; // Calculated by Cloud Function
  final String deliveryAddress;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.totalPriceCents,
    this.totalPointsEarned = 0, // Default 0, Cloud Function will update
    required this.deliveryAddress,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get total price in decimal format
  double get totalPriceDecimal => totalPriceCents / 100.0;

  /// Format total price with currency
  String formatTotalPrice({String currencySymbol = 'أ.م'}) {
    return '${totalPriceDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Alias for compatibility
  String formattedTotalPrice() {
    return formatTotalPrice();
  }

  /// Get total quantity of all items
  int get totalQuantity {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Check if order is pending
  bool get isPending => status == 'pending';

  /// Check if order is completed
  bool get isCompleted => status == 'completed';

  /// Check if order is cancelled
  bool get isCancelled => status == 'cancelled';

  /// Get localized status string
  String getLocalizedStatus(String languageCode) {
    // This will be replaced with proper localization in UI
    switch (status) {
      case 'pending':
        return languageCode == 'ar' ? 'قيد الانتظار' : 'Pending';
      case 'preparing':
        return languageCode == 'ar' ? 'قيد التحضير' : 'Preparing';
      case 'out_for_delivery':
        return languageCode == 'ar' ? 'في طريق التسليم' : 'Out for Delivery';
      case 'completed':
        return languageCode == 'ar' ? 'مكتمل' : 'Completed';
      case 'cancelled':
        return languageCode == 'ar' ? 'ملغي' : 'Cancelled';
      default:
        return status;
    }
  }

  /// Create from Firestore document
  factory OrderModel.fromFirestore(Map<String, dynamic> data, String id) {
    // Parse items array
    final List<OrderItemModel> items = [];
    if (data['items'] != null && data['items'] is List) {
      for (final itemData in data['items']) {
        if (itemData is Map<String, dynamic>) {
          items.add(OrderItemModel.fromFirestore(itemData));
        }
      }
    }

    return OrderModel(
      id: id,
      userId: data['userId'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      paymentMethod: data['payment_method'] as String? ?? 'cash_on_delivery',
      paymentStatus: data['payment_status'] as String? ?? 'unpaid',
      totalPriceCents: data['total_price_cents'] as int? ?? 0,
      totalPointsEarned: data['total_points_earned'] as int? ?? 0,
      deliveryAddress: data['deliveryAddress'] as String? ?? '',
      items: items,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'status': status,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'total_price_cents': totalPriceCents,
      'total_points_earned': totalPointsEarned,
      'deliveryAddress': deliveryAddress,
      'items': items.map((item) => item.toFirestore()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? status,
    String? paymentMethod,
    String? paymentStatus,
    int? totalPriceCents,
    int? totalPointsEarned,
    String? deliveryAddress,
    List<OrderItemModel>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      totalPriceCents: totalPriceCents ?? this.totalPriceCents,
      totalPointsEarned: totalPointsEarned ?? this.totalPointsEarned,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'OrderModel(id: $id, status: $status, totalPrice: $totalPriceCents, pointsEarned: $totalPointsEarned)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
