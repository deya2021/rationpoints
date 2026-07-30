import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../models/user_model.dart';

/// Remote data source for authentication operations
/// Handles Firebase Auth and Firestore operations
class AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSource(this._auth, this._firestore);

  /// Get auth state changes stream
  Stream<firebase_auth.User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  /// Get current Firebase user
  firebase_auth.User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Send OTP to phone number
  Future<String> sendOTP({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(firebase_auth.FirebaseAuthException error) onError,
  }) async {
    final completer = Completer<String>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (firebase_auth.PhoneAuthCredential credential) async {
          // Auto-retrieval or instant verification
          // On some devices, SMS code is retrieved automatically
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (firebase_auth.FirebaseAuthException error) {
          onError(error);
          if (!completer.isCompleted) {
            completer.completeError(error);
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
          if (!completer.isCompleted) {
            completer.complete(verificationId);
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Timeout reached, code was not auto-retrieved
          if (!completer.isCompleted) {
            completer.complete(verificationId);
          }
        },
      );

      return await completer.future;
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }

  /// Verify OTP code
  Future<firebase_auth.User> verifyOTP({
    required String verificationId,
    required String otpCode,
  }) async {
    try {
      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user == null) {
        throw Exception('Authentication failed - no user returned');
      }

      return userCredential.user!;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception('Invalid OTP: ${e.message}');
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }

  /// Get user document from Firestore
  Future<UserModel?> getUserDocument(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        return null;
      }

      return UserModel.fromFirestore(doc.data()!, uid);
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  /// Create or update user document in Firestore
  /// This is idempotent - safe to call multiple times
  Future<UserModel> saveUserDocument({
    required String uid,
    required String phoneNumber,
    required String fullName,
    required String city,
    required String primaryAddress,
    int? householdSize,
    required String preferredLanguage,
  }) async {
    try {
      final userRef = _firestore.collection('users').doc(uid);
      final doc = await userRef.get();

      final now = DateTime.now();

      if (doc.exists) {
        // Update existing user
        final updates = {
          'fullName': fullName,
          'city': city,
          'primaryAddress': primaryAddress,
          'householdSize': householdSize,
          'preferredLanguage': preferredLanguage,
          'updatedAt': Timestamp.fromDate(now),
        };

        await userRef.update(updates);

        // Fetch updated document
        final updatedDoc = await userRef.get();
        return UserModel.fromFirestore(updatedDoc.data()!, uid);
      } else {
        // Create new user with initial points balance
        final userData = {
          'uid': uid,
          'phoneNumber': phoneNumber,
          'fullName': fullName,
          'city': city,
          'primaryAddress': primaryAddress,
          'householdSize': householdSize,
          'preferredLanguage': preferredLanguage,
          'pointsBalance': 0, // Initialize with 0 points
          'isAdmin': false,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        };

        await userRef.set(userData);

        return UserModel(
          uid: uid,
          phoneNumber: phoneNumber,
          fullName: fullName,
          city: city,
          primaryAddress: primaryAddress,
          householdSize: householdSize,
          preferredLanguage: preferredLanguage,
          pointsBalance: 0,
          createdAt: now,
          updatedAt: null,
        );
      }
    } catch (e) {
      throw Exception('Failed to save user profile: $e');
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }
}
