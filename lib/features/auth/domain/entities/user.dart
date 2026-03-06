/// User domain entity
/// Represents a family/customer using the app
/// TODO: Convert to Freezed when build_runner issue is resolved
class User {
  final String uid;
  final String phoneNumber;
  final String fullName;
  final String city;
  final String primaryAddress;
  final int? householdSize;
  final String preferredLanguage;
  final int pointsBalance;
  final bool? isAdmin;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const User({
    required this.uid,
    required this.phoneNumber,
    required this.fullName,
    required this.city,
    required this.primaryAddress,
    this.householdSize,
    this.preferredLanguage = 'ar',
    this.pointsBalance = 0,
    this.isAdmin,
    required this.createdAt,
    this.updatedAt,
  });

  /// Check if user profile is complete
  bool get isProfileComplete {
    return fullName.isNotEmpty &&
        city.isNotEmpty &&
        primaryAddress.isNotEmpty;
  }

  /// Format points balance with currency conversion
  /// 100 points = 1 currency unit
  double get pointsAsCurrency {
    return pointsBalance / 100.0;
  }

  /// Create a copy with modified fields
  User copyWith({
    String? uid,
    String? phoneNumber,
    String? fullName,
    String? city,
    String? primaryAddress,
    int? householdSize,
    String? preferredLanguage,
    int? pointsBalance,
    bool? isAdmin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fullName: fullName ?? this.fullName,
      city: city ?? this.city,
      primaryAddress: primaryAddress ?? this.primaryAddress,
      householdSize: householdSize ?? this.householdSize,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      pointsBalance: pointsBalance ?? this.pointsBalance,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
