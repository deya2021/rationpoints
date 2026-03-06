import 'package:cloud_firestore/cloud_firestore.dart';

/// Points Transaction Model - represents a points earn/redeem transaction
class PointsTransactionModel {
  final String id;
  final String userId;
  final String type; // earn, redeem, adjustment
  final int pointsDelta; // Positive for earn, negative for redeem
  final int balanceBefore;
  final int balanceAfter;
  final String? orderId; // Optional - only for earn transactions from orders
  final String? source; // order, bonus, manual_adjustment, redemption
  final String description;
  final DateTime createdAt;

  PointsTransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.pointsDelta,
    required this.balanceBefore,
    required this.balanceAfter,
    this.orderId,
    this.source,
    required this.description,
    required this.createdAt,
  });

  /// Get absolute value of points delta (for display)
  int get absolutePointsDelta => pointsDelta.abs();

  /// Check if transaction is an earn
  bool get isEarn => type == 'earn' && pointsDelta > 0;

  /// Check if transaction is a redeem
  bool get isRedeem => type == 'redeem' && pointsDelta < 0;

  /// Check if transaction is an adjustment
  bool get isAdjustment => type == 'adjustment';

  /// Get display color based on transaction type
  String get displayColor {
    if (isEarn) return 'green';
    if (isRedeem) return 'red';
    return 'blue';
  }

  /// Get localized type label
  String getTypeLabel(String languageCode) {
    switch (type) {
      case 'earn':
        return languageCode == 'ar' ? 'مكتسب' : (languageCode == 'fr' ? 'Gagné' : 'Earned');
      case 'redeem':
        return languageCode == 'ar' ? 'مستبدل' : (languageCode == 'fr' ? 'Échangé' : 'Redeemed');
      case 'adjustment':
        return languageCode == 'ar' ? 'تعديل' : (languageCode == 'fr' ? 'Ajustement' : 'Adjustment');
      default:
        return type;
    }
  }

  /// Get localized source label
  String getSourceLabel(String languageCode) {
    switch (source) {
      case 'order':
        return languageCode == 'ar' ? 'طلب' : (languageCode == 'fr' ? 'Commande' : 'Order');
      case 'bonus':
        return languageCode == 'ar' ? 'مكافأة' : (languageCode == 'fr' ? 'Bonus' : 'Bonus');
      case 'manual_adjustment':
        return languageCode == 'ar' ? 'تعديل يدوي' : (languageCode == 'fr' ? 'Ajustement manuel' : 'Manual Adjustment');
      case 'redemption':
        return languageCode == 'ar' ? 'استبدال' : (languageCode == 'fr' ? 'Échange' : 'Redemption');
      default:
        return source ?? type;
    }
  }

  /// Create from Firestore document
  factory PointsTransactionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PointsTransactionModel(
      id: id,
      userId: data['userId'] as String? ?? '',
      type: data['type'] as String? ?? 'earn',
      pointsDelta: data['points_delta'] as int? ?? 0,
      balanceBefore: data['balance_before'] as int? ?? 0,
      balanceAfter: data['balance_after'] as int? ?? 0,
      orderId: data['orderId'] as String?,
      source: data['source'] as String?,
      description: data['description'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'type': type,
      'points_delta': pointsDelta,
      'balance_before': balanceBefore,
      'balance_after': balanceAfter,
      if (orderId != null) 'orderId': orderId,
      if (source != null) 'source': source,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  String toString() {
    return 'PointsTransactionModel(id: $id, type: $type, points: $pointsDelta, balance: $balanceAfter)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PointsTransactionModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
