import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../entities/user.dart';

/// Abstract repository interface for authentication operations
/// This interface defines the contract for auth-related operations
abstract class AuthRepository {
  /// Stream of authentication state changes
  /// Returns null if user is not authenticated
  Stream<firebase_auth.User?> authStateChanges();

  /// Get current Firebase user (synchronous)
  firebase_auth.User? getCurrentFirebaseUser();

  /// Request OTP for phone number authentication
  /// Returns verification ID needed for OTP verification
  Future<String> sendOTP({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(firebase_auth.FirebaseAuthException error) onError,
  });

  /// Verify OTP code and complete phone authentication
  /// Returns User entity on success
  Future<User> verifyOTP({
    required String verificationId,
    required String otpCode,
  });

  /// Get user profile from Firestore
  /// Returns null if user document doesn't exist
  Future<User?> getUserProfile(String uid);

  /// Create or update user profile in Firestore
  /// This is idempotent - safe to call multiple times
  Future<User> saveUserProfile({
    required String uid,
    required String phoneNumber,
    required String fullName,
    required String city,
    required String primaryAddress,
    int? householdSize,
    required String preferredLanguage,
  });

  /// Sign out the current user
  Future<void> signOut();
}
