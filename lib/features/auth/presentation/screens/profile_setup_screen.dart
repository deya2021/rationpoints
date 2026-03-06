import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../providers/profile_setup_controller.dart';
import '../providers/auth_providers.dart';

/// Profile setup screen for new users
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _householdSizeController = TextEditingController();

  String _selectedLanguage = 'ar'; // Default to Arabic

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _householdSizeController.dispose();
    super.dispose();
  }

  /// Validate required text fields
  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $fieldName';
    }
    return null;
  }

  /// Handle save profile button press
  void _onSaveProfile() async {
    if (_formKey.currentState!.validate()) {
      final firebaseUser = ref.read(authRepositoryProvider).getCurrentFirebaseUser();

      if (firebaseUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication error. Please login again.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Parse household size
      int? householdSize;
      if (_householdSizeController.text.trim().isNotEmpty) {
        householdSize = int.tryParse(_householdSizeController.text.trim());
      }

      await ref.read(profileSetupControllerProvider.notifier).saveProfile(
            uid: firebaseUser.uid,
            phoneNumber: firebaseUser.phoneNumber ?? '',
            fullName: _nameController.text.trim(),
            city: _cityController.text.trim(),
            primaryAddress: _addressController.text.trim(),
            householdSize: householdSize,
            preferredLanguage: _selectedLanguage,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profileState = ref.watch(profileSetupControllerProvider);

    // Listen for state changes
    ref.listen<ProfileSetupState>(profileSetupControllerProvider,
        (previous, next) {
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
                ref.read(profileSetupControllerProvider.notifier).clearError();
              },
            ),
          ),
        );
      }

      // Navigate to home on success
      if (next.isSaved && !next.isLoading) {
        context.go(AppRoutes.home);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        centerTitle: true,
        automaticallyImplyLeading: false, // Prevent back button
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                // Icon
                Icon(
                  Icons.person_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 16),

                // Title
                Text(
                  'Welcome to RationPoints!',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  'Please complete your profile to continue',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Full Name
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.fullName,
                    hintText: 'Enter your full name',
                    prefixIcon: const Icon(Icons.person),
                  ),
                  validator: (value) => _validateRequired(value, 'full name'),
                  enabled: !profileState.isLoading,
                  textCapitalization: TextCapitalization.words,
                ),

                const SizedBox(height: 16),

                // City
                TextFormField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    labelText: l10n.city,
                    hintText: 'Enter your city',
                    prefixIcon: const Icon(Icons.location_city),
                  ),
                  validator: (value) => _validateRequired(value, 'city'),
                  enabled: !profileState.isLoading,
                  textCapitalization: TextCapitalization.words,
                ),

                const SizedBox(height: 16),

                // Primary Address
                TextFormField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: l10n.address,
                    hintText: 'Enter your delivery address',
                    prefixIcon: const Icon(Icons.home),
                  ),
                  validator: (value) => _validateRequired(value, 'address'),
                  enabled: !profileState.isLoading,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                ),

                const SizedBox(height: 16),

                // Household Size (Optional)
                TextFormField(
                  controller: _householdSizeController,
                  decoration: InputDecoration(
                    labelText: '${l10n.householdSize} (Optional)',
                    hintText: 'Number of family members',
                    prefixIcon: const Icon(Icons.group),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  enabled: !profileState.isLoading,
                ),

                const SizedBox(height: 24),

                // Language Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.language,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        RadioListTile<String>(
                          title: Text(l10n.arabic),
                          value: 'ar',
                          groupValue: _selectedLanguage,
                          onChanged: profileState.isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    _selectedLanguage = value!;
                                  });
                                },
                        ),
                        RadioListTile<String>(
                          title: Text(l10n.french),
                          value: 'fr',
                          groupValue: _selectedLanguage,
                          onChanged: profileState.isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    _selectedLanguage = value!;
                                  });
                                },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Save button
                ElevatedButton(
                  onPressed: profileState.isLoading ? null : _onSaveProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: profileState.isLoading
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
                          l10n.save,
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
