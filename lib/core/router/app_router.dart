import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import screens (will be created next)
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/profile_setup_screen.dart';
import '../../features/catalog/presentation/screens/product_list_screen.dart';
import '../../features/catalog/presentation/screens/product_detail_screen.dart';
import '../../features/cart_checkout/presentation/screens/cart_screen.dart';
import '../../features/cart_checkout/presentation/screens/checkout_screen.dart';
import '../../features/orders/presentation/screens/order_confirmation_screen.dart';
import '../../features/orders/presentation/screens/order_history_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/wallet/presentation/screens/wallet_screen.dart';
import '../../features/wallet/presentation/screens/transaction_history_screen.dart';
import '../../features/redemption/presentation/screens/redemption_screen.dart';
import '../../features/redemption/presentation/screens/redemption_confirmation_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/language_selection_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_products_screen.dart';
import '../../features/admin/presentation/screens/admin_orders_screen.dart';
import '../../features/admin/presentation/screens/admin_order_detail_screen.dart';
import '../../features/admin/presentation/screens/admin_users_screen.dart';
import '../../features/analytics/presentation/screens/admin_analytics_screen.dart';
import '../providers/firebase_providers.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';

/// Route names as constants
class AppRoutes {
  // Auth routes
  static const String login = '/login';
  static const String otpVerify = '/otp-verify';
  static const String profileSetup = '/profile-setup';

  // Main app routes
  static const String home = '/';
  static const String catalog = '/catalog';
  static const String productDetail = '/catalog/product/:id';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation/:orderId';
  static const String orders = '/orders';
  static const String orderDetail = '/order/:id';
  static const String wallet = '/wallet';
  static const String transactions = '/transactions';
  static const String redemption = '/redemption';
  static const String redemptionConfirmation = '/redemption-confirmation';
  static const String settings = '/settings';
  static const String language = '/language';
}

/// Provider for GoRouter instance with auth guard
final routerProvider = Provider<GoRouter>((ref) {
  // Import auth providers
  final authState = ref.watch(firebaseAuthStateProvider);
  final userProfile = ref.watch(currentUserProfileProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) async {
      // Get auth state
      final isAuthenticated = await authState.when(
        data: (user) => user != null,
        loading: () => null, // Still loading, don't redirect yet
        error: (_, __) => false,
      );

      // If still loading auth state, stay on current route
      if (isAuthenticated == null) {
        return null;
      }

      final isOnLoginPage = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.otpVerify;
      final isOnProfileSetup = state.matchedLocation == AppRoutes.profileSetup;

      // Not authenticated → redirect to login (unless already there)
      if (!isAuthenticated && !isOnLoginPage) {
        return AppRoutes.login;
      }

      // Authenticated → check profile completeness
      if (isAuthenticated) {
        // Authenticated and on login page → check profile
        if (isOnLoginPage) {
          final profile = await userProfile.when(
            data: (user) => user,
            loading: () => null,
            error: (_, __) => null,
          );

          // Profile complete → go to home
          if (profile != null && profile.isProfileComplete) {
            return AppRoutes.home;
          }
          // Profile incomplete → go to profile setup
          return AppRoutes.profileSetup;
        }

        // Authenticated but not on login → check if profile is complete
        if (!isOnProfileSetup) {
          final profile = await userProfile.when(
            data: (user) => user,
            loading: () => null,
            error: (_, __) => null,
          );

          // Profile incomplete → redirect to profile setup
          if (profile == null || !profile.isProfileComplete) {
            return AppRoutes.profileSetup;
          }
        }
      }

      return null; // No redirect needed
    },
    routes: [
      // Auth routes
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerify,
        builder: (context, state) {
          final phoneNumber = state.uri.queryParameters['phone'] ?? '';
          final verificationId = state.uri.queryParameters['verificationId'] ?? '';
          return OTPVerificationScreen(
            phoneNumber: phoneNumber,
            verificationId: verificationId,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),

      // Main app routes
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const ProductListScreen(),
      ),
      GoRoute(
        path: AppRoutes.catalog,
        builder: (context, state) => const ProductListScreen(),
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderConfirmation,
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return OrderConfirmationScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          return OrderDetailScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppRoutes.transactions,
        builder: (context, state) => const TransactionHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.redemption,
        builder: (context, state) => const RedemptionScreen(),
      ),
      GoRoute(
        path: AppRoutes.redemptionConfirmation,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return RedemptionConfirmationScreen(
            pointsRedeemed: extra?['pointsRedeemed'] as int? ?? 0,
            currencyReceived: extra?['currencyReceived'] as double? ?? 0.0,
            newBalance: extra?['newBalance'] as int? ?? 0,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      
      // Admin routes
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/products',
        builder: (context, state) => const AdminProductsScreen(),
      ),
      GoRoute(
        path: '/admin/orders',
        builder: (context, state) => const AdminOrdersScreen(),
      ),
      GoRoute(
        path: '/admin/orders/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return AdminOrderDetailScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: '/admin/analytics',
        builder: (context, state) => const AdminAnalyticsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});
