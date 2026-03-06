import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_configuration.dart';

/// Provider for app configuration from Firestore
/// Fetches configuration document with business rules
final configurationProvider = FutureProvider<AppConfiguration>((ref) async {
  try {
    final firestore = FirebaseFirestore.instance;
    final docSnapshot =
        await firestore.collection('configuration').doc('app_config').get();

    if (!docSnapshot.exists) {
      // Return default configuration if not found in Firestore
      return AppConfiguration.defaultConfig();
    }

    return AppConfiguration.fromFirestore(
      docSnapshot.data() as Map<String, dynamic>,
      docSnapshot.id,
    );
  } catch (e) {
    // On error, return default configuration
    return AppConfiguration.defaultConfig();
  }
});

/// Stream provider for real-time configuration updates
final configurationStreamProvider = StreamProvider<AppConfiguration>((ref) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('configuration')
      .doc('app_config')
      .snapshots()
      .map((docSnapshot) {
    if (!docSnapshot.exists) {
      return AppConfiguration.defaultConfig();
    }

    return AppConfiguration.fromFirestore(
      docSnapshot.data() as Map<String, dynamic>,
      docSnapshot.id,
    );
  }).handleError((error) {
    // On error, return default configuration
    return AppConfiguration.defaultConfig();
  });
});
