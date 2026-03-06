import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../providers/login_controller.dart';

/// Login screen for phone number input
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isPhoneValid = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  /// Validate phone number format
  /// Accepts formats like: +213XXXXXXXXX or 0XXXXXXXXX
  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }

    // Remove spaces and special characters
    final cleaned = value.replaceAll(RegExp(r'[^\d+]'), '');

    // Check for Algerian format: +213 followed by 9 digits
    // or local format: 0 followed by 9 digits
    if (cleaned.startsWith('+213')) {
      if (cleaned.length != 13) {
        return 'Phone number must be in format +213XXXXXXXXX';
      }
    } else if (cleaned.startsWith('0')) {
      if (cleaned.length != 10) {
        return 'Phone number must be in format 0XXXXXXXXX';
      }
    } else {
      return 'Phone number must start with +213 or 0';
    }

    return null;
  }

  /// Format phone number to E.164 format (+213XXXXXXXXX)
  String _formatPhoneNumber(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^\d+]'), '');

    if (cleaned.startsWith('+213')) {
      return cleaned;
    } else if (cleaned.startsWith('0')) {
      // Convert 0XXXXXXXXX to +213XXXXXXXXX
      return '+213${cleaned.substring(1)}';
    }

    return cleaned;
  }

  /// Handle send OTP button press
  void _onSendOTP() {
    if (_formKey.currentState!.validate()) {
      final phoneNumber = _formatPhoneNumber(_phoneController.text);
      ref.read(loginControllerProvider.notifier).sendOTP(phoneNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loginState = ref.watch(loginControllerProvider);

    // Listen for state changes
    ref.listen<LoginState>(loginControllerProvider, (previous, next) {
      // Clear previous errors
      if (previous?.errorMessage != null && next.errorMessage == null) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }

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
                ref.read(loginControllerProvider.notifier).clearError();
              },
            ),
          ),
        );
      }

      // Navigate to OTP screen on success
      if (next.verificationId != null && !next.isLoading) {
        final phoneNumber = _formatPhoneNumber(_phoneController.text);
        context.push(
          '${AppRoutes.otpVerify}?phone=$phoneNumber&verificationId=${next.verificationId}',
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.login),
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

                // App icon/logo
                Icon(
                  Icons.phone_android,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 24),

                // Welcome text
                Text(
                  l10n.welcome,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  l10n.enterPhone,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 48),

                // Phone number input
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.phoneNumber,
                    hintText: '+213XXXXXXXXX',
                    prefixIcon: const Icon(Icons.phone),
                    suffixIcon: _isPhoneValid
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d+\s-]')),
                  ],
                  validator: _validatePhoneNumber,
                  onChanged: (value) {
                    setState(() {
                      _isPhoneValid = _validatePhoneNumber(value) == null;
                    });
                  },
                  enabled: !loginState.isLoading,
                ),

                const SizedBox(height: 32),

                // Send OTP button
                ElevatedButton(
                  onPressed: loginState.isLoading ? null : _onSendOTP,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: loginState.isLoading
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
                          l10n.sendCode,
                          style: const TextStyle(fontSize: 16),
                        ),
                ),

                const SizedBox(height: 24),

                // Info text
                Text(
                  'We will send you a verification code via SMS',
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
