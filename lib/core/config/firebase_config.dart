import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_functions/cloud_functions.dart';

/// Firebase configuration with emulator support
class FirebaseConfig {
  /// Toggle between emulator and real Firebase
  /// Set to false for production
  static const bool useEmulator = true; // TODO: Set to false for production

  /// Emulator host (use 10.0.2.2 for Android emulator, localhost for iOS simulator/web)
  static const String emulatorHost = 'localhost';

  /// Emulator ports
  static const int authEmulatorPort = 9099;
  static const int firestoreEmulatorPort = 8080;
  static const int functionsEmulatorPort = 5001;

  /// Configure Firebase emulators
  static Future<void> configureEmulators() async {
    if (!useEmulator) return;

    // Configure Firestore Emulator
    FirebaseFirestore.instance.useFirestoreEmulator(
      emulatorHost,
      firestoreEmulatorPort,
    );

    // Configure Auth Emulator
    await firebase_auth.FirebaseAuth.instance.useAuthEmulator(
      emulatorHost,
      authEmulatorPort,
    );

    // Configure Functions Emulator
    FirebaseFunctions.instance.useFunctionsEmulator(
      emulatorHost,
      functionsEmulatorPort,
    );

    if (kDebugMode) {
      debugPrint('🔧 Firebase Emulators configured:');
      debugPrint('   Auth: $emulatorHost:$authEmulatorPort');
      debugPrint('   Firestore: $emulatorHost:$firestoreEmulatorPort');
      debugPrint('   Functions: $emulatorHost:$functionsEmulatorPort');
    }
  }
}
