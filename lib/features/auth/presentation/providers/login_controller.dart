import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_providers.dart';

/// State for login screen
class LoginState {
  final bool isLoading;
  final String? errorMessage;
  final String? verificationId;

  const LoginState({
    this.isLoading = false,
    this.errorMessage,
    this.verificationId,
  });

  LoginState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? verificationId,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      verificationId: verificationId ?? this.verificationId,
    );
  }
}

/// Controller for login screen
class LoginController extends StateNotifier<LoginState> {
  final Ref _ref;

  LoginController(this._ref) : super(const LoginState());

  /// Send OTP to phone number
  Future<void> sendOTP(String phoneNumber) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final repository = _ref.read(authRepositoryProvider);

      await repository.sendOTP(
        phoneNumber: phoneNumber,
        onCodeSent: (verificationId) {
          state = state.copyWith(
            isLoading: false,
            verificationId: verificationId,
          );
        },
        onError: (FirebaseAuthException error) {
          String errorMessage = 'Failed to send OTP';

          // Map Firebase error codes to user-friendly messages
          switch (error.code) {
            case 'invalid-phone-number':
              errorMessage = 'Invalid phone number format';
              break;
            case 'too-many-requests':
              errorMessage = 'Too many requests. Please try again later';
              break;
            case 'network-request-failed':
              errorMessage = 'Network error. Please check your connection';
              break;
            default:
              errorMessage = error.message ?? 'Failed to send OTP';
          }

          state = state.copyWith(
            isLoading: false,
            errorMessage: errorMessage,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider for LoginController
final loginControllerProvider =
    StateNotifierProvider<LoginController, LoginState>((ref) {
  return LoginController(ref);
});
