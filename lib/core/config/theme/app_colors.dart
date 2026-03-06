import 'package:flutter/material.dart';

/// App color constants using Material Design 3 color scheme
class AppColors {
  // Primary brand color - Green for food/grocery theme
  static const Color primary = Color(0xFF2E7D32); // Green 700
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFC8E6C9); // Light Green 100
  static const Color onPrimaryContainer = Color(0xFF1B5E20);

  // Secondary color - Orange for points/rewards
  static const Color secondary = Color(0xFFFF6F00); // Orange 900
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFE0B2); // Orange 100
  static const Color onSecondaryContainer = Color(0xFFE65100);

  // Tertiary color - Blue for trust/reliability
  static const Color tertiary = Color(0xFF0277BD); // Light Blue 800
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFB3E5FC); // Light Blue 100
  static const Color onTertiaryContainer = Color(0xFF01579B);

  // Error colors
  static const Color error = Color(0xFFD32F2F); // Red 700
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFCDD2); // Red 100
  static const Color onErrorContainer = Color(0xFFC62828);

  // Background colors
  static const Color background = Color(0xFFFAFAFA); // Grey 50
  static const Color onBackground = Color(0xFF212121);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF212121);

  // Surface variants
  static const Color surfaceVariant = Color(0xFFE0E0E0);
  static const Color onSurfaceVariant = Color(0xFF616161);
  static const Color outline = Color(0xFF9E9E9E);

  // Semantic colors for app-specific use
  static const Color success = Color(0xFF388E3C); // Green 600
  static const Color warning = Color(0xFFFFA000); // Amber 700
  static const Color info = Color(0xFF0288D1); // Light Blue 700

  // Points indicator color (gold/amber for premium feel)
  static const Color pointsGold = Color(0xFFFFB300); // Amber 600
  static const Color pointsBackground = Color(0xFFFFF8E1); // Amber 50
}
