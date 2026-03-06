import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../core/providers/firebase_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart';

/// Provider for AuthRemoteDataSource
final authDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  final firestore = ref.watch(firestoreProvider);
  return AuthRemoteDataSource(auth, firestore);
});

/// Provider for AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authDataSourceProvider);
  return AuthRepositoryImpl(dataSource);
});

/// Provider that streams Firebase auth state changes
/// Returns null when user is not authenticated
final firebaseAuthStateProvider = StreamProvider<firebase_auth.User?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});

/// Provider that fetches current user profile from Firestore
/// Returns null if user is not authenticated or profile doesn't exist
final currentUserProfileProvider = StreamProvider<User?>((ref) async* {
  // Watch Firebase auth state
  final authState = await ref.watch(firebaseAuthStateProvider.future);

  if (authState == null) {
    yield null;
    return;
  }

  // Fetch user profile from Firestore
  final repository = ref.watch(authRepositoryProvider);
  final profile = await repository.getUserProfile(authState.uid);

  yield profile;

  // Continue watching for changes
  // Note: This is a simple implementation
  // For real-time updates, use Firestore snapshots
});

/// Provider that checks if user profile is complete
final isProfileCompleteProvider = Provider<bool>((ref) {
  final userProfile = ref.watch(currentUserProfileProvider);

  return userProfile.when(
    data: (user) => user?.isProfileComplete ?? false,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// Provider that checks if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(firebaseAuthStateProvider);

  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});
