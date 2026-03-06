import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';

/// User data model for Firestore serialization
/// Maps between Firestore documents and User entity
class UserModel {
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

  UserModel({
    required this.uid,
    required this.phoneNumber,
    required this.fullName,
    required this.city,
    required this.primaryAddress,
    this.householdSize,
    required this.preferredLanguage,
    required this.pointsBalance,
    this.isAdmin,
    required this.createdAt,
    this.updatedAt,
  });

  /// Convert from Firestore document to UserModel
  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      phoneNumber: data['phoneNumber'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      city: data['city'] as String? ?? '',
      primaryAddress: data['primaryAddress'] as String? ?? '',
      householdSize: data['householdSize'] as int?,
      preferredLanguage: data['preferredLanguage'] as String? ?? 'ar',
      pointsBalance: data['pointsBalance'] as int? ?? 0,
      isAdmin: data['isAdmin'] as bool?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore document format
  Map<String, dynamic> toFirestore() {
    return {
      'phoneNumber': phoneNumber,
      'fullName': fullName,
      'city': city,
      'primaryAddress': primaryAddress,
      'householdSize': householdSize,
      'preferredLanguage': preferredLanguage,
      'pointsBalance': pointsBalance,
      'isAdmin': isAdmin,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Convert to User entity
  User toEntity() {
    return User(
      uid: uid,
      phoneNumber: phoneNumber,
      fullName: fullName,
      city: city,
      primaryAddress: primaryAddress,
      householdSize: householdSize,
      preferredLanguage: preferredLanguage,
      pointsBalance: pointsBalance,
      isAdmin: isAdmin ?? false,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Create from User entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      uid: user.uid,
      phoneNumber: user.phoneNumber,
      fullName: user.fullName,
      city: user.city,
      primaryAddress: user.primaryAddress,
      householdSize: user.householdSize,
      preferredLanguage: user.preferredLanguage,
      pointsBalance: user.pointsBalance,
      isAdmin: user.isAdmin ?? false,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }

  /// Check if profile is complete
  bool get isProfileComplete {
    return fullName.isNotEmpty &&
        city.isNotEmpty &&
        primaryAddress.isNotEmpty;
  }
}
