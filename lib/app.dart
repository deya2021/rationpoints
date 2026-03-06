import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/app_localizations.dart';

import 'core/config/theme/app_theme.dart';
import 'core/router/app_router.dart';

/// Root widget of the RationPoints application
class RationPointsApp extends ConsumerWidget {
  const RationPointsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the router provider (includes auth guard logic)
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      // App title
      title: 'RationPoints',

      // Remove debug banner
      debugShowCheckedModeBanner: false,

      // Theme configuration (Material Design 3)
      theme: AppTheme.lightTheme,
      // darkTheme: AppTheme.darkTheme, // TODO: Implement in future

      // Localization delegates
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Supported locales (Arabic RTL, French LTR, English LTR)
      supportedLocales: const [
        Locale('ar'), // Arabic
        Locale('fr'), // French
        Locale('en'), // English
      ],

      // Default locale (Arabic)
      locale: const Locale('ar'),

      // Locale resolution callback
      localeResolutionCallback: (locale, supportedLocales) {
        // Check if the device locale is supported
        if (locale != null) {
          for (var supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale.languageCode) {
              return supportedLocale;
            }
          }
        }
        // Default to Arabic if device locale is not supported
        return const Locale('ar');
      },

      // GoRouter configuration
      routerConfig: router,
    );
  }
}
