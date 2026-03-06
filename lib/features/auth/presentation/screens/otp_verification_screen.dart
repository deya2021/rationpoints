import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../providers/otp_controller.dart';
import '../providers/auth_providers.dart';

/// OTP verification screen
class OTPVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String verificationId;

  const OTPVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
  });

  @override
  ConsumerState<OTPVerificationScreen> createState() =>
      _OTPVerificationScreenState();
}

class _OTPVerificationScreenState
    extends ConsumerState<OTPVerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  Timer? _timer;
  int _remainingSeconds = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  /// Start countdown timer for OTP resend
  void _startTimer() {
    _remainingSeconds = 60;
    _canResend = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  /// Validate OTP code
  String? _validateOTP(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter the verification code';
    }

    if (value.length < 6) {
      return 'Code must be 6 digits';
    }

    return null;
  }

  /// Handle verify button press
  void _onVerify() {
    if (_formKey.currentState!.validate()) {
      ref.read(otpControllerProvider.notifier).verifyOTP(
            verificationId: widget.verificationId,
            otpCode: _otpController.text.trim(),
          );
    }
  }

  /// Handle resend OTP
  void _onResend() {
    // TODO: Implement resend OTP logic
    // For now, just restart the timer
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resending verification code...'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final otpState = ref.watch(otpControllerProvider);

    // Listen for state changes
    ref.listen<OTPState>(otpControllerProvider, (previous, next) {
      // Show error message
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Theme.of(context).colorScheme.error,
            action: SnackBarAction(
              label: l10n.ok,
              textColor: Colors.white,
              onPressed: () {
                ref.read(otpControllerProvider.notifier).clearError();
              },
            ),
          ),
        );
      }

      // Navigate to profile setup or home on success
      if (next.isVerified && !next.isLoading) {
        // Check if profile is complete
        final userProfile = ref.read(currentUserProfileProvider).value;

        if (userProfile != null && userProfile.isProfileComplete) {
          // Profile complete, go to home
          context.go(AppRoutes.home);
        } else {
          // Profile incomplete, go to profile setup
          context.go(AppRoutes.profileSetup);
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.verifyCode),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),

                // Lock icon
                Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 24),

                // Title
                Text(
                  l10n.verifyCode,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Subtitle with phone number
                Text(
                  '${l10n.enterCode}\n${widget.phoneNumber}',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 48),

                // OTP input
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.enterCode,
                    hintText: '000000',
                    counterText: '',
                  ),
                  maxLength: 6,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: _validateOTP,
                  enabled: !otpState.isLoading,
                ),

                const SizedBox(height: 32),

                // Verify button
                ElevatedButton(
                  onPressed: otpState.isLoading ? null : _onVerify,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: otpState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          l10n.verify,
                          style: const TextStyle(fontSize: 16),
                        ),
                ),

                const SizedBox(height: 24),

                // Timer and resend
                if (_canResend)
                  TextButton(
                    onPressed: _onResend,
                    child: Text(l10n.resendCode),
                  )
                else
                  Text(
                    'Resend code in $_remainingSeconds seconds',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
