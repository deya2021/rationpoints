/// Route names as constants for the RationPoints app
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
