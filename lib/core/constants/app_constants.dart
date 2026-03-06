/// Application-wide business rules and constants
/// These values should match the Firebase configuration
class BusinessRules {
  /// Points to currency conversion rate (100 points = 1 currency unit)
  static const int pointsToCurrencyRate = 100;

  /// Minimum points required to redeem
  static const int minRedemptionThreshold = 1000;

  /// Maximum discount percentage per order (0.5 = 50%)
  static const double maxDiscountPercentage = 0.5;

  /// Minimum order value in currency units
  static const double minOrderValue = 500;

  /// Maximum items allowed per order
  static const int maxItemsPerOrder = 50;
}

/// Firebase collection and document names
class FirestoreConstants {
  // Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String pointsTransactionsCollection = 'pointsTransactions';
  static const String redemptionsCollection = 'redemptions';
  static const String configCollection = 'config';

  // Document IDs
  static const String appConfigDoc = 'app_config';

  // Field names - User
  static const String userFullName = 'fullName';
  static const String userPhoneNumber = 'phoneNumber';
  static const String userCity = 'city';
  static const String userPrimaryAddress = 'primaryAddress';
  static const String userHouseholdSize = 'householdSize';
  static const String userPreferredLanguage = 'preferredLanguage';
  static const String userPointsBalance = 'pointsBalance';
  static const String userCreatedAt = 'createdAt';
  static const String userUpdatedAt = 'updatedAt';

  // Field names - Product
  static const String productNameAr = 'name_ar';
  static const String productNameFr = 'name_fr';
  static const String productDescAr = 'description_ar';
  static const String productDescFr = 'description_fr';
  static const String productPriceCents = 'price_cents';
  static const String productUnitLabelAr = 'unitLabel_ar';
  static const String productUnitLabelFr = 'unitLabel_fr';
  static const String productPointsPerUnit = 'points_per_unit';
  static const String productImageUrl = 'imageUrl';
  static const String productIsActive = 'isActive';

  // Field names - Order
  static const String orderUserId = 'userId';
  static const String orderStatus = 'status';
  static const String orderPaymentMethod = 'payment_method';
  static const String orderPaymentStatus = 'payment_status';
  static const String orderTotalPriceCents = 'total_price_cents';
  static const String orderTotalPointsEarned = 'total_points_earned';
  static const String orderDeliveryAddress = 'deliveryAddress';
  static const String orderItems = 'items';

  // Field names - PointsTransaction
  static const String txUserId = 'userId';
  static const String txType = 'type';
  static const String txSource = 'source';
  static const String txOrderId = 'orderId';
  static const String txRedemptionId = 'redemptionId';
  static const String txPointsDelta = 'points_delta';
  static const String txBalanceAfter = 'balance_after';
}

/// App configuration keys
class AppConfigKeys {
  static const String languagePreference = 'language_preference';
  static const String lastUserId = 'last_user_id';
  static const String onboardingComplete = 'onboarding_complete';
}

/// Supported languages
enum AppLanguage {
  arabic('ar', 'العربية'),
  french('fr', 'Français'),
  english('en', 'English');

  const AppLanguage(this.code, this.displayName);

  final String code;
  final String displayName;
}

/// Order statuses
enum OrderStatus {
  pending,
  preparing,
  outForDelivery,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.preparing:
        return 'preparing';
      case OrderStatus.outForDelivery:
        return 'out_for_delivery';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }
}

/// Payment methods
enum PaymentMethod {
  cashOnDelivery;

  String get displayName => 'cash_on_delivery';
}

/// Payment statuses
enum PaymentStatus {
  unpaid,
  paid;

  String get displayName {
    switch (this) {
      case PaymentStatus.unpaid:
        return 'unpaid';
      case PaymentStatus.paid:
        return 'paid';
    }
  }
}

/// Transaction types
enum TransactionType {
  earn,
  redeem;

  String get displayName {
    switch (this) {
      case TransactionType.earn:
        return 'earn';
      case TransactionType.redeem:
        return 'redeem';
    }
  }
}

/// Transaction sources
enum TransactionSource {
  order,
  manual,
  adjustment;

  String get displayName {
    switch (this) {
      case TransactionSource.order:
        return 'order';
      case TransactionSource.manual:
        return 'manual';
      case TransactionSource.adjustment:
        return 'adjustment';
    }
  }
}

/// Redemption types
enum RedemptionType {
  discount,
  cashout;

  String get displayName {
    switch (this) {
      case RedemptionType.discount:
        return 'discount';
      case RedemptionType.cashout:
        return 'cashout';
    }
  }
}

/// Redemption statuses
enum RedemptionStatus {
  pending,
  approved,
  rejected;

  String get displayName {
    switch (this) {
      case RedemptionStatus.pending:
        return 'pending';
      case RedemptionStatus.approved:
        return 'approved';
      case RedemptionStatus.rejected:
        return 'rejected';
    }
  }
}
