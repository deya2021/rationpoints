import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_providers.dart';

/// State for OTP verification screen
class OTPState {
  final bool isLoading;
  final String? errorMessage;
  final bool isVerified;

  const OTPState({
    this.isLoading = false,
    this.errorMessage,
    this.isVerified = false,
  });

  OTPState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isVerified,
  }) {
    return OTPState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

/// Controller for OTP verification screen
class OTPController extends StateNotifier<OTPState> {
  final Ref _ref;

  OTPController(this._ref) : super(const OTPState());

  /// Verify OTP code
  Future<void> verifyOTP({
    required String verificationId,
    required String otpCode,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final repository = _ref.read(authRepositoryProvider);

      await repository.verifyOTP(
        verificationId: verificationId,
        otpCode: otpCode,
      );

      state = state.copyWith(
        isLoading: false,
        isVerified: true,
      );
    } catch (e) {
      String errorMessage = 'Failed to verify OTP';

      if (e.toString().contains('Invalid OTP')) {
        errorMessage = 'Invalid verification code. Please try again';
      } else if (e.toString().contains('expired')) {
        errorMessage = 'Verification code has expired. Please request a new one';
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage,
      );
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Reset state (for resend OTP)
  void reset() {
    state = const OTPState();
  }
}

/// Provider for OTPController
final otpControllerProvider =
    StateNotifierProvider<OTPController, OTPState>((ref) {
  return OTPController(ref);
});
