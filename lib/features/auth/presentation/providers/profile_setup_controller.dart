import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import 'auth_providers.dart';

/// State for profile setup screen
class ProfileSetupState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSaved;

  const ProfileSetupState({
    this.isLoading = false,
    this.errorMessage,
    this.isSaved = false,
  });

  ProfileSetupState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSaved,
  }) {
    return ProfileSetupState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

/// Controller for profile setup screen
class ProfileSetupController extends StateNotifier<ProfileSetupState> {
  final Ref _ref;

  ProfileSetupController(this._ref) : super(const ProfileSetupState());

  /// Save user profile to Firestore
  Future<void> saveProfile({
    required String uid,
    required String phoneNumber,
    required String fullName,
    required String city,
    required String primaryAddress,
    int? householdSize,
    required String preferredLanguage,
  }) async {
    // Validate inputs
    if (fullName.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter your full name',
      );
      return;
    }

    if (city.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter your city',
      );
      return;
    }

    if (primaryAddress.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter your address',
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final repository = _ref.read(authRepositoryProvider);

      await repository.saveUserProfile(
        uid: uid,
        phoneNumber: phoneNumber,
        fullName: fullName.trim(),
        city: city.trim(),
        primaryAddress: primaryAddress.trim(),
        householdSize: householdSize,
        preferredLanguage: preferredLanguage,
      );

      // Invalidate user profile provider to force refresh
      _ref.invalidate(currentUserProfileProvider);

      state = state.copyWith(
        isLoading: false,
        isSaved: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to save profile: ${e.toString()}',
      );
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider for ProfileSetupController
final profileSetupControllerProvider =
    StateNotifierProvider<ProfileSetupController, ProfileSetupState>((ref) {
  return ProfileSetupController(ref);
});
