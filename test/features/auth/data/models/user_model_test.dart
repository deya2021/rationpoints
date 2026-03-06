import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ration_points/features/auth/data/models/user_model.dart';
import 'package:ration_points/features/auth/domain/entities/user.dart';

void main() {
  group('UserModel Serialization Tests', () {
    final now = DateTime.now();
    final testUser = User(
      uid: 'test_uid_123',
      phoneNumber: '+1234567890',
      fullName: 'Ahmed Hassan',
      city: 'Cairo',
      primaryAddress: '123 Main St, District 5',
      householdSize: 5,
      preferredLanguage: 'ar',
      pointsBalance: 1500,
      isAdmin: true,
      createdAt: now,
      updatedAt: now,
    );

    final testUserModel = UserModel(
      uid: 'test_uid_123',
      phoneNumber: '+1234567890',
      fullName: 'Ahmed Hassan',
      city: 'Cairo',
      primaryAddress: '123 Main St, District 5',
      householdSize: 5,
      preferredLanguage: 'ar',
      pointsBalance: 1500,
      isAdmin: true,
      createdAt: now,
      updatedAt: now,
    );

    group('toEntity() Tests', () {
      test('should convert UserModel to User entity with all fields', () {
        final entity = testUserModel.toEntity();

        expect(entity.uid, testUserModel.uid);
        expect(entity.phoneNumber, testUserModel.phoneNumber);
        expect(entity.fullName, testUserModel.fullName);
        expect(entity.city, testUserModel.city);
        expect(entity.primaryAddress, testUserModel.primaryAddress);
        expect(entity.householdSize, testUserModel.householdSize);
        expect(entity.preferredLanguage, testUserModel.preferredLanguage);
        expect(entity.pointsBalance, testUserModel.pointsBalance);
        expect(entity.isAdmin, testUserModel.isAdmin);
        expect(entity.createdAt, testUserModel.createdAt);
        expect(entity.updatedAt, testUserModel.updatedAt);
      });

      test('should default isAdmin to false when null in UserModel', () {
        final modelWithoutAdmin = UserModel(
          uid: 'test_uid',
          phoneNumber: '+1234567890',
          fullName: 'Test User',
          city: 'Test City',
          primaryAddress: 'Test Address',
          preferredLanguage: 'ar',
          pointsBalance: 0,
          isAdmin: null,
          createdAt: now,
        );

        final entity = modelWithoutAdmin.toEntity();
        expect(entity.isAdmin, false);
      });
    });

    group('fromEntity() Tests', () {
      test('should convert User entity to UserModel with all fields', () {
        final model = UserModel.fromEntity(testUser);

        expect(model.uid, testUser.uid);
        expect(model.phoneNumber, testUser.phoneNumber);
        expect(model.fullName, testUser.fullName);
        expect(model.city, testUser.city);
        expect(model.primaryAddress, testUser.primaryAddress);
        expect(model.householdSize, testUser.householdSize);
        expect(model.preferredLanguage, testUser.preferredLanguage);
        expect(model.pointsBalance, testUser.pointsBalance);
        expect(model.isAdmin, testUser.isAdmin);
        expect(model.createdAt, testUser.createdAt);
        expect(model.updatedAt, testUser.updatedAt);
      });

      test('should handle null isAdmin in User entity', () {
        final userWithoutAdmin = User(
          uid: 'test_uid',
          phoneNumber: '+1234567890',
          fullName: 'Test User',
          city: 'Test City',
          primaryAddress: 'Test Address',
          preferredLanguage: 'ar',
          pointsBalance: 0,
          isAdmin: null,
          createdAt: now,
        );

        final model = UserModel.fromEntity(userWithoutAdmin);
        expect(model.isAdmin, false);
      });
    });

    group('Round-trip Conversion Tests', () {
      test('should maintain data integrity through entity->model->entity', () {
        final model = UserModel.fromEntity(testUser);
        final entityAgain = model.toEntity();

        expect(entityAgain.uid, testUser.uid);
        expect(entityAgain.phoneNumber, testUser.phoneNumber);
        expect(entityAgain.fullName, testUser.fullName);
        expect(entityAgain.city, testUser.city);
        expect(entityAgain.primaryAddress, testUser.primaryAddress);
        expect(entityAgain.householdSize, testUser.householdSize);
        expect(entityAgain.preferredLanguage, testUser.preferredLanguage);
        expect(entityAgain.pointsBalance, testUser.pointsBalance);
        expect(entityAgain.isAdmin, testUser.isAdmin);
        expect(entityAgain.createdAt, testUser.createdAt);
        expect(entityAgain.updatedAt, testUser.updatedAt);
      });

      test('should maintain data integrity through model->entity->model', () {
        final entity = testUserModel.toEntity();
        final modelAgain = UserModel.fromEntity(entity);

        expect(modelAgain.uid, testUserModel.uid);
        expect(modelAgain.phoneNumber, testUserModel.phoneNumber);
        expect(modelAgain.fullName, testUserModel.fullName);
        expect(modelAgain.city, testUserModel.city);
        expect(modelAgain.primaryAddress, testUserModel.primaryAddress);
        expect(modelAgain.householdSize, testUserModel.householdSize);
        expect(modelAgain.preferredLanguage, testUserModel.preferredLanguage);
        expect(modelAgain.pointsBalance, testUserModel.pointsBalance);
        expect(modelAgain.isAdmin, testUserModel.isAdmin);
        expect(modelAgain.createdAt, testUserModel.createdAt);
        expect(modelAgain.updatedAt, testUserModel.updatedAt);
      });
    });

    group('Firestore Serialization Tests', () {
      test('should serialize to Firestore format correctly', () {
        final firestoreData = testUserModel.toFirestore();

        expect(firestoreData['phoneNumber'], testUserModel.phoneNumber);
        expect(firestoreData['fullName'], testUserModel.fullName);
        expect(firestoreData['city'], testUserModel.city);
        expect(firestoreData['primaryAddress'], testUserModel.primaryAddress);
        expect(firestoreData['householdSize'], testUserModel.householdSize);
        expect(firestoreData['preferredLanguage'], testUserModel.preferredLanguage);
        expect(firestoreData['pointsBalance'], testUserModel.pointsBalance);
        expect(firestoreData['isAdmin'], testUserModel.isAdmin);
        expect(firestoreData['createdAt'], isA<Timestamp>());
        expect(firestoreData['updatedAt'], isA<Timestamp>());
      });

      test('should deserialize from Firestore format correctly', () {
        final firestoreData = {
          'phoneNumber': '+1234567890',
          'fullName': 'Ahmed Hassan',
          'city': 'Cairo',
          'primaryAddress': '123 Main St',
          'householdSize': 5,
          'preferredLanguage': 'ar',
          'pointsBalance': 1500,
          'isAdmin': true,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        };

        final model = UserModel.fromFirestore(firestoreData, 'test_uid');

        expect(model.uid, 'test_uid');
        expect(model.phoneNumber, '+1234567890');
        expect(model.fullName, 'Ahmed Hassan');
        expect(model.city, 'Cairo');
        expect(model.primaryAddress, '123 Main St');
        expect(model.householdSize, 5);
        expect(model.preferredLanguage, 'ar');
        expect(model.pointsBalance, 1500);
        expect(model.isAdmin, true);
        expect(model.createdAt.year, now.year);
        expect(model.updatedAt!.year, now.year);
      });
    });

    group('Backwards Compatibility Tests', () {
      test('should handle Firestore data without isAdmin field', () {
        final legacyFirestoreData = {
          'phoneNumber': '+1234567890',
          'fullName': 'Legacy User',
          'city': 'Cairo',
          'primaryAddress': '123 Main St',
          'householdSize': 5,
          'preferredLanguage': 'ar',
          'pointsBalance': 1000,
          // isAdmin field intentionally missing
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        };

        final model = UserModel.fromFirestore(legacyFirestoreData, 'legacy_uid');

        expect(model.isAdmin, isNull);
        expect(model.toEntity().isAdmin, false); // Should default to false in entity
      });

      test('should handle Firestore data with minimal fields', () {
        final minimalData = {
          'phoneNumber': '+1234567890',
          'createdAt': Timestamp.fromDate(now),
        };

        final model = UserModel.fromFirestore(minimalData, 'minimal_uid');

        expect(model.uid, 'minimal_uid');
        expect(model.phoneNumber, '+1234567890');
        expect(model.fullName, '');
        expect(model.city, '');
        expect(model.primaryAddress, '');
        expect(model.householdSize, isNull);
        expect(model.preferredLanguage, 'ar');
        expect(model.pointsBalance, 0);
        expect(model.isAdmin, isNull);
        expect(model.createdAt.year, now.year);
        expect(model.updatedAt, isNull);
      });

      test('should handle null values gracefully', () {
        final dataWithNulls = {
          'phoneNumber': '+1234567890',
          'fullName': null,
          'city': null,
          'primaryAddress': null,
          'householdSize': null,
          'preferredLanguage': null,
          'pointsBalance': null,
          'isAdmin': null,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': null,
        };

        final model = UserModel.fromFirestore(dataWithNulls, 'null_uid');

        expect(model.fullName, '');
        expect(model.city, '');
        expect(model.primaryAddress, '');
        expect(model.householdSize, isNull);
        expect(model.preferredLanguage, 'ar');
        expect(model.pointsBalance, 0);
        expect(model.isAdmin, isNull);
        expect(model.updatedAt, isNull);
      });
    });

    group('Profile Completeness Tests', () {
      test('should identify complete profile', () {
        expect(testUserModel.isProfileComplete, true);
      });

      test('should identify incomplete profile with missing fullName', () {
        final incompleteModel = UserModel(
          uid: 'test',
          phoneNumber: '+1234567890',
          fullName: '',
          city: 'Cairo',
          primaryAddress: '123 Main St',
          preferredLanguage: 'ar',
          pointsBalance: 0,
          createdAt: now,
        );

        expect(incompleteModel.isProfileComplete, false);
      });

      test('should identify incomplete profile with missing city', () {
        final incompleteModel = UserModel(
          uid: 'test',
          phoneNumber: '+1234567890',
          fullName: 'Ahmed Hassan',
          city: '',
          primaryAddress: '123 Main St',
          preferredLanguage: 'ar',
          pointsBalance: 0,
          createdAt: now,
        );

        expect(incompleteModel.isProfileComplete, false);
      });

      test('should identify incomplete profile with missing address', () {
        final incompleteModel = UserModel(
          uid: 'test',
          phoneNumber: '+1234567890',
          fullName: 'Ahmed Hassan',
          city: 'Cairo',
          primaryAddress: '',
          preferredLanguage: 'ar',
          pointsBalance: 0,
          createdAt: now,
        );

        expect(incompleteModel.isProfileComplete, false);
      });
    });
  });
}
