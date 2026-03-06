// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Ration Points';

  @override
  String get welcome => 'Welcome';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get phone => 'Phone';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get enterPhone => 'Enter your phone number';

  @override
  String get sendCode => 'Send Code';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get enterCode => 'Enter verification code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get profile => 'Profile';

  @override
  String get fullName => 'Full Name';

  @override
  String get city => 'City';

  @override
  String get address => 'Address';

  @override
  String get householdSize => 'Household Size';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String get catalog => 'Store';

  @override
  String get products => 'Products';

  @override
  String get productDetails => 'Product Details';

  @override
  String get price => 'Price';

  @override
  String get points => 'Points';

  @override
  String get pointsPerUnit => 'Points per unit';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get cart => 'Cart';

  @override
  String get emptyCart => 'Cart is empty';

  @override
  String get quantity => 'Quantity';

  @override
  String get remove => 'Remove';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get total => 'Total';

  @override
  String get checkout => 'Checkout';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get orders => 'Orders';

  @override
  String get orderHistory => 'Order History';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get orderDate => 'Order Date';

  @override
  String get orderStatus => 'Order Status';

  @override
  String get pending => 'Pending';

  @override
  String get preparing => 'Preparing';

  @override
  String get outForDelivery => 'Out for Delivery';

  @override
  String get completed => 'Completed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get wallet => 'Wallet';

  @override
  String get pointsBalance => 'Points Balance';

  @override
  String get currentBalance => 'Current Balance';

  @override
  String get transactions => 'Transactions';

  @override
  String get transactionHistory => 'Transaction History';

  @override
  String get earned => 'Earned';

  @override
  String get redeemed => 'Redeemed';

  @override
  String get pointsEarned => 'Points Earned';

  @override
  String get pointsRedeemed => 'Points Redeemed';

  @override
  String get redemption => 'Redemption';

  @override
  String get redeemPoints => 'Redeem Points';

  @override
  String get minRedemption => 'Minimum Redemption';

  @override
  String get redeemAsDiscount => 'Redeem as Discount';

  @override
  String get requestCashout => 'Request Cashout';

  @override
  String get redemptionSuccess => 'Redemption Successful';

  @override
  String get redemptionSuccessMessage => 'Your redemption was successful!';

  @override
  String get redemptionConfirmation => 'Redemption Confirmation';

  @override
  String get redemptionInfo => 'Redemption Information';

  @override
  String get insufficientPoints => 'Insufficient Points';

  @override
  String get needMorePoints => 'You need more points';

  @override
  String get morePoints => 'more points';

  @override
  String get conversionRate => 'Conversion Rate';

  @override
  String get selectAmount => 'Select Amount';

  @override
  String get youWillReceive => 'You will receive';

  @override
  String get confirmRedemption => 'Confirm Redemption';

  @override
  String get currencyReceived => 'Currency Received';

  @override
  String get newBalance => 'New Balance';

  @override
  String get backToWallet => 'Back to Wallet';

  @override
  String get balance => 'Balance';

  @override
  String get viewAll => 'View All';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get tapToViewOrder => 'Tap to view order details';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'Arabic';

  @override
  String get french => 'French';

  @override
  String get english => 'English';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get confirm => 'Confirm';

  @override
  String get deliveryAddress => 'Delivery Address';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get orderConfirmation => 'Order Confirmation';

  @override
  String get orderPlacedSuccess => 'Order placed successfully';

  @override
  String pointsWillEarn(int points) {
    return 'You will earn $points points';
  }

  @override
  String currency(num amount) {
    return '$amount units';
  }

  @override
  String pointsValue(int points) {
    return '$points points';
  }

  @override
  String get searchProducts => 'Search products';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get viewDetails => 'View Details';

  @override
  String get unit => 'unit';

  @override
  String youWillEarn(int points) {
    return 'You will earn $points points';
  }

  @override
  String get cartSummary => 'Cart Summary';

  @override
  String itemsInCart(int count) {
    return '$count items in cart';
  }

  @override
  String get proceedToCheckout => 'Proceed to Checkout';

  @override
  String get continueShopping => 'Continue Shopping';

  @override
  String get removeFromCart => 'Remove from cart';

  @override
  String get updateQuantity => 'Update quantity';

  @override
  String minOrderValue(num amount, String currency) {
    return 'Minimum order $amount $currency';
  }

  @override
  String maxItemsExceeded(int max) {
    return 'Maximum $max items exceeded';
  }

  @override
  String totalItems(int count) {
    return 'Total items: $count';
  }

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get removedFromCart => 'Removed from cart';

  @override
  String get cartCleared => 'Cart cleared';

  @override
  String get clearCart => 'Clear cart';

  @override
  String get confirmClearCart => 'Do you want to clear the cart?';

  @override
  String get home => 'Home';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get orderSummary => 'Order Summary';

  @override
  String get editAddress => 'Edit Address';

  @override
  String get confirmOrder => 'Confirm Order';

  @override
  String get placingOrder => 'Placing order...';

  @override
  String get orderCreated => 'Order created successfully';

  @override
  String get orderCreationFailed => 'Order creation failed';

  @override
  String get addressRequired => 'Address is required';

  @override
  String get minOrderNotMet => 'Minimum order value not met';

  @override
  String get maxQuantityExceeded => 'Maximum quantity exceeded';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get orderConfirmed => 'Your order is confirmed';

  @override
  String get orderIdLabel => 'Order ID';

  @override
  String get pointsWillBeAdded => 'Points will be added shortly';

  @override
  String get goToOrders => 'Go to Orders';

  @override
  String get thankYouForOrder => 'Thank you for your order!';

  @override
  String get myOrders => 'My Orders';

  @override
  String get noOrders => 'No Orders';

  @override
  String get noOrdersDescription => 'You don\'t have any orders yet';

  @override
  String get startShopping => 'Start Shopping';

  @override
  String get orderCreatedAt => 'Created At';

  @override
  String get orderTotal => 'Order Total';

  @override
  String get orderPoints => 'Points Earned';

  @override
  String get itemsOrdered => 'Items Ordered';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get lineTotal => 'Total';

  @override
  String orderItemsCount(int count) {
    return '$count items';
  }

  @override
  String get pointsProcessing => 'Processing points...';

  @override
  String get orderTotalPrice => 'Total Price';

  @override
  String get orderTotalPoints => 'Total Points';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get adminDashboardSubtitle => 'Manage your ration points system';

  @override
  String get welcomeAdmin => 'Welcome, Admin';

  @override
  String get adminFeatures => 'Admin Features';

  @override
  String get admin => 'Admin';

  @override
  String get adminAccessRequired => 'Admin access required';

  @override
  String get accessDenied => 'Access Denied';

  @override
  String get productManagement => 'Product Management';

  @override
  String get manageProducts => 'Manage Products';

  @override
  String get addProduct => 'Add Product';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get productName => 'Product Name';

  @override
  String get productAdded => 'Product added successfully';

  @override
  String get productUpdated => 'Product updated successfully';

  @override
  String get productDeleted => 'Product deleted successfully';

  @override
  String get noProducts => 'No products available';

  @override
  String get addFirstProduct => 'Add your first product';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get deleteProductConfirm =>
      'Are you sure you want to delete this product?';

  @override
  String get fillRequiredFields => 'Please fill all required fields';

  @override
  String get showInactive => 'Show Inactive';

  @override
  String get hideInactive => 'Hide Inactive';

  @override
  String get stock => 'Stock';

  @override
  String get imageUrl => 'Image URL';

  @override
  String get description => 'Description';

  @override
  String get orderMonitoring => 'Order Monitoring';

  @override
  String get manageOrders => 'Manage Orders';

  @override
  String get allOrders => 'All Orders';

  @override
  String get totalOrders => 'Total Orders';

  @override
  String get revenue => 'Revenue';

  @override
  String get customer => 'Customer';

  @override
  String get startPreparing => 'Start Preparing';

  @override
  String get markCompleted => 'Mark Completed';

  @override
  String get confirmCancel => 'Confirm Cancel';

  @override
  String get cancelOrderConfirm =>
      'Are you sure you want to cancel this order?';

  @override
  String get statusUpdated => 'Status updated successfully';

  @override
  String get statusManagement => 'Status Management';

  @override
  String get orderNotFound => 'Order not found';

  @override
  String get orderInformation => 'Order Information';

  @override
  String get customerInformation => 'Customer Information';

  @override
  String get items => 'Items';

  @override
  String get totalEarned => 'Total Earned';

  @override
  String get userManagement => 'User Management';

  @override
  String get manageUsers => 'Manage Users';

  @override
  String get noUsers => 'No users found';

  @override
  String get members => 'Members';

  @override
  String get totalSpent => 'Total Spent';

  @override
  String get awardBonusPoints => 'Award Bonus Points';

  @override
  String get awardPoints => 'Award Points';

  @override
  String get pointsToAward => 'Points to Award';

  @override
  String get enterPositiveNumber => 'Please enter a positive number';

  @override
  String get invalidPoints => 'Invalid points value';

  @override
  String get reason => 'Reason';

  @override
  String get reasonRequired => 'Reason is required';

  @override
  String get award => 'Award';

  @override
  String get viewTransactions => 'View Transactions';

  @override
  String get userNotFound => 'User not found';

  @override
  String get user => 'User';

  @override
  String get manageConfig => 'Configuration';

  @override
  String get appConfiguration => 'App Configuration';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get delete => 'Delete';

  @override
  String get analytics => 'Analytics & Reports';

  @override
  String get viewAnalytics => 'View insights and reports';

  @override
  String get ordersOverTime => 'Orders Over Time';

  @override
  String get revenueByDay => 'Revenue by Day';

  @override
  String get pointsEarnedVsRedeemed => 'Points: Earned vs Redeemed';

  @override
  String get topProducts => 'Top Products';

  @override
  String get activeRecently => 'active recently';

  @override
  String get timeRange => 'Time Range';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get last30Days => 'Last 30 Days';

  @override
  String get thisYear => 'This Year';

  @override
  String get refresh => 'Refresh';

  @override
  String get totalUsers => 'Total Users';

  @override
  String get activeUsers => 'Active Users';

  @override
  String get completedOrdersPercent => 'Completed Orders %';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get totalPointsEarned => 'Total Points Earned';

  @override
  String get totalPointsRedeemed => 'Total Points Redeemed';

  @override
  String get bonusPointsAwarded => 'Bonus points awarded successfully';

  @override
  String get days => 'days';

  @override
  String get ordersCount => 'Orders';
}
