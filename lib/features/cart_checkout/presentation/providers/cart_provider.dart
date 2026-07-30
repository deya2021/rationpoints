import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/cart_item_adapter.dart';
import '../../../catalog/data/models/product_model.dart';

// ============================================================================
// CART STATE NOTIFIER
// ============================================================================

/// Cart state notifier with Hive persistence
class CartNotifier extends StateNotifier<List<CartItemModel>> {
  static const String _cartBoxName = 'cart_box';
  Box<dynamic>? _cartBox;

  CartNotifier() : super([]) {
    _initializeCart();
  }

  /// Initialize Hive and load cart items
  Future<void> _initializeCart() async {
    try {
      // Register adapter if not already registered
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(CartItemAdapter());
      }

      // Open cart box
      _cartBox = await Hive.openBox(_cartBoxName);

      // Load cart items from Hive
      final savedCart = _cartBox?.get('cart_items');
      if (savedCart != null && savedCart is List) {
        state = savedCart.cast<Map<String, dynamic>>()
            .map((json) => CartItemModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
    } catch (e) {
      // If loading fails, start with empty cart
      state = [];
    }
  }

  /// Save cart to Hive
  Future<void> _saveCart() async {
    try {
      final cartJson = state.map((item) => item.toJson()).toList();
      await _cartBox?.put('cart_items', cartJson);
    } catch (e) {
      // Silently fail - cart will be in memory
    }
  }

  /// Add item to cart or update quantity if it exists
  Future<void> addItem(ProductModel product, int quantity,
      {required String languageCode}) async {
    // Check if item already exists in cart
    final existingIndex =
        state.indexWhere((item) => item.productId == product.id);

    if (existingIndex >= 0) {
      // Update quantity
      final existingItem = state[existingIndex];
      final updatedItem =
          existingItem.copyWith(quantity: existingItem.quantity + quantity);

      state = [
        ...state.sublist(0, existingIndex),
        updatedItem,
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      // Add new item
      final newItem = CartItemModel(
        productId: product.id,
        productNameSnapshot: product.getLocalizedName(languageCode),
        unitPriceCents: product.priceCents,
        pointsPerUnit: product.pointsPerUnit,
        quantity: quantity,
        imageUrl: product.imageUrl,
        unitLabel: product.getLocalizedUnitLabel(languageCode),
      );

      state = [...state, newItem];
    }

    await _saveCart();
  }

  /// Remove item from cart
  Future<void> removeItem(String productId) async {
    state = state.where((item) => item.productId != productId).toList();
    await _saveCart();
  }

  /// Update item quantity
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }

    final itemIndex =
        state.indexWhere((item) => item.productId == productId);

    if (itemIndex >= 0) {
      final updatedItem = state[itemIndex].copyWith(quantity: quantity);
      state = [
        ...state.sublist(0, itemIndex),
        updatedItem,
        ...state.sublist(itemIndex + 1),
      ];
      await _saveCart();
    }
  }

  /// Clear entire cart
  Future<void> clearCart() async {
    state = [];
    await _saveCart();
  }

  /// Get total number of items in cart (sum of quantities)
  int get totalItemCount {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Get total price in cents
  int get totalPriceCents {
    return state.fold(0, (sum, item) => sum + item.totalPriceCents);
  }

  /// Get total price in decimal format
  double get totalPriceDecimal {
    return totalPriceCents / 100.0;
  }

  /// Get total points that will be earned
  int get totalPoints {
    return state.fold(0, (sum, item) => sum + item.totalPoints);
  }

  /// Format total price with currency
  String formatTotalPrice({String currencySymbol = 'أ.م'}) {
    return '${totalPriceDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Check if cart is empty
  bool get isEmpty => state.isEmpty;

  /// Check if cart is not empty
  bool get isNotEmpty => state.isNotEmpty;

  /// Get number of unique products in cart
  int get uniqueProductCount => state.length;
}

// ============================================================================
// PROVIDERS
// ============================================================================

/// Provider for cart state
final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  return CartNotifier();
});

/// Provider for cart item count (for badge)
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

/// Provider for cart total price in cents
final cartTotalPriceProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.totalPriceCents);
});

/// Provider for cart total points
final cartTotalPointsProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.totalPoints);
});

/// Provider for checking if cart is empty
final cartIsEmptyProvider = Provider<bool>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.isEmpty;
});

/// Provider for cart total in decimal format
final cartTotalDecimalProvider = Provider<double>((ref) {
  final totalCents = ref.watch(cartTotalPriceProvider);
  return totalCents / 100.0;
});
