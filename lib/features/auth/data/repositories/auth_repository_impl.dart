import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementation of AuthRepository
/// Delegates to AuthRemoteDataSource for Firebase operations
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Stream<firebase_auth.User?> authStateChanges() {
    return _dataSource.authStateChanges();
  }

  @override
  firebase_auth.User? getCurrentFirebaseUser() {
    return _dataSource.getCurrentUser();
  }

  @override
  Future<String> sendOTP({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(firebase_auth.FirebaseAuthException error) onError,
  }) async {
    return await _dataSource.sendOTP(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
      onError: onError,
    );
  }

  @override
  Future<User> verifyOTP({
    required String verificationId,
    required String otpCode,
  }) async {
    final firebaseUser = await _dataSource.verifyOTP(
      verificationId: verificationId,
      otpCode: otpCode,
    );

    // After successful authentication, check if user profile exists
    final userModel = await _dataSource.getUserDocument(firebaseUser.uid);

    if (userModel != null) {
      return userModel.toEntity();
    }

    // Profile doesn't exist yet - return minimal user info
    // Profile will be completed in profile setup screen
    return User(
      uid: firebaseUser.uid,
      phoneNumber: firebaseUser.phoneNumber ?? '',
      fullName: '',
      city: '',
      primaryAddress: '',
      preferredLanguage: 'ar',
      pointsBalance: 0,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<User?> getUserProfile(String uid) async {
    final userModel = await _dataSource.getUserDocument(uid);
    return userModel?.toEntity();
  }

  @override
  Future<User> saveUserProfile({
    required String uid,
    required String phoneNumber,
    required String fullName,
    required String city,
    required String primaryAddress,
    int? householdSize,
    required String preferredLanguage,
  }) async {
    final userModel = await _dataSource.saveUserDocument(
      uid: uid,
      phoneNumber: phoneNumber,
      fullName: fullName,
      city: city,
      primaryAddress: primaryAddress,
      householdSize: householdSize,
      preferredLanguage: preferredLanguage,
    );

    return userModel.toEntity();
  }

  @override
  Future<void> signOut() async {
    await _dataSource.signOut();
  }
}
