import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Global Error Handler
/// Provides centralized error handling for the entire application
class GlobalErrorHandler {
  static final GlobalErrorHandler _instance = GlobalErrorHandler._internal();
  factory GlobalErrorHandler() => _instance;
  GlobalErrorHandler._internal();

  /// Initialize global error handlers
  static void initialize() {
    // Handle Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _instance._handleFlutterError(details);
    };

    // Handle platform errors (async errors outside Flutter)
    PlatformDispatcher.instance.onError = (error, stack) {
      _instance._handlePlatformError(error, stack);
      return true; // Handled
    };

    if (kDebugMode) {
      debugPrint('✅ Global Error Handler initialized');
    }
  }

  /// Handle Flutter framework errors
  void _handleFlutterError(FlutterErrorDetails details) {
    // Log to console in debug mode
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }

    // Log to Firestore in production
    if (kReleaseMode) {
      _logErrorToFirestore(
        errorType: 'FlutterError',
        error: details.exception.toString(),
        stackTrace: details.stack?.toString(),
        context: details.context?.toString(),
      );
    }
  }

  /// Handle platform/async errors
  void _handlePlatformError(Object error, StackTrace stack) {
    // Log to console in debug mode
    if (kDebugMode) {
      debugPrint('❌ Platform Error: $error');
      debugPrint('Stack trace: $stack');
    }

    // Log to Firestore in production
    if (kReleaseMode) {
      _logErrorToFirestore(
        errorType: 'PlatformError',
        error: error.toString(),
        stackTrace: stack.toString(),
      );
    }
  }

  /// Log error to Firestore for admin monitoring
  Future<void> _logErrorToFirestore({
    required String errorType,
    required String error,
    String? stackTrace,
    String? context,
    String? userId,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      
      await FirebaseFirestore.instance.collection('error_logs').add({
        'error_type': errorType,
        'error_message': error,
        'stack_trace': stackTrace,
        'context_info': context,
        'user_id': userId ?? user?.uid,
        'timestamp': FieldValue.serverTimestamp(),
        'platform': kIsWeb ? 'web' : 'mobile',
        'app_version': '1.0.0', // TODO: Get from package info
      });
    } catch (e) {
      // Silently fail - don't create infinite error loop
      if (kDebugMode) {
        debugPrint('Failed to log error to Firestore: $e');
      }
    }
  }

  /// Wrap async operations with error handling
  static Future<T?> guardAsync<T>(
    Future<T> Function() operation, {
    String? errorContext,
    T? fallbackValue,
    bool showUserError = true,
  }) async {
    try {
      return await operation();
    } catch (e, stack) {
      _instance._handleAsyncError(e, stack, errorContext, showUserError);
      return fallbackValue;
    }
  }

  /// Handle async operation errors
  void _handleAsyncError(
    Object error,
    StackTrace stack,
    String? context,
    bool showUserError,
  ) {
    if (kDebugMode) {
      debugPrint('❌ Async Error${context != null ? " in $context" : ""}: $error');
      debugPrint('Stack trace: $stack');
    }

    if (kReleaseMode) {
      _logErrorToFirestore(
        errorType: 'AsyncError',
        error: error.toString(),
        stackTrace: stack.toString(),
        context: context,
      );
    }
  }

  /// Log business logic errors (failed orders, transactions, etc.)
  static Future<void> logBusinessError({
    required String errorType,
    required String errorMessage,
    Map<String, dynamic>? metadata,
    String? userId,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      
      await FirebaseFirestore.instance.collection('business_error_logs').add({
        'error_type': errorType,
        'error_message': errorMessage,
        'metadata': metadata ?? {},
        'user_id': userId ?? user?.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });
      
      if (kDebugMode) {
        debugPrint('📊 Business Error Logged: $errorType - $errorMessage');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to log business error: $e');
      }
    }
  }

  /// Show user-friendly error message
  static void showUserError(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Show success message
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }

  /// Convert Firebase exceptions to user-friendly messages
  static String getUserFriendlyMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No user found with this phone number';
        case 'invalid-verification-code':
          return 'Invalid verification code';
        case 'code-expired':
          return 'Verification code has expired';
        case 'too-many-requests':
          return 'Too many requests. Please try again later';
        case 'network-request-failed':
          return 'Network error. Please check your connection';
        default:
          return 'Authentication error: ${error.message ?? error.code}';
      }
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to perform this action';
        case 'not-found':
          return 'Requested data not found';
        case 'already-exists':
          return 'This item already exists';
        case 'resource-exhausted':
          return 'Service temporarily unavailable';
        case 'unavailable':
          return 'Service temporarily unavailable. Please try again';
        case 'unauthenticated':
          return 'Please sign in to continue';
        default:
          return 'An error occurred: ${error.message ?? error.code}';
      }
    }

    return 'An unexpected error occurred. Please try again';
  }
}

/// Extension for easier error handling in widgets
extension ErrorHandlingExtension on BuildContext {
  void showError(String message) {
    GlobalErrorHandler.showUserError(this, message);
  }

  void showSuccess(String message) {
    GlobalErrorHandler.showSuccess(this, message);
  }
}
