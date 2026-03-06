import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../data/models/order_model.dart';
import '../../../cart_checkout/data/models/cart_item_model.dart';

// ============================================================================
// REPOSITORY PROVIDERS
// ============================================================================

/// Provider for OrderRepository
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(firestore: FirebaseFirestore.instance);
});

// ============================================================================
// ORDER PROVIDERS
// ============================================================================

/// Stream provider for user's orders (real-time updates)
final userOrdersStreamProvider = StreamProvider.family<List<OrderModel>, String>((ref, userId) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.streamUserOrders(userId);
});

/// Future provider for user's orders (one-time fetch)
final userOrdersProvider = FutureProvider.family<List<OrderModel>, String>((ref, userId) async {
  final repository = ref.watch(orderRepositoryProvider);
  return await repository.fetchUserOrders(userId);
});

/// Stream provider for single order (real-time updates)
final orderByIdStreamProvider = StreamProvider.family<OrderModel?, String>((ref, orderId) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.streamOrderById(orderId);
});

/// Future provider for single order (one-time fetch)
final orderByIdProvider = FutureProvider.family<OrderModel?, String>((ref, orderId) async {
  final repository = ref.watch(orderRepositoryProvider);
  return await repository.fetchOrderById(orderId);
});

// ============================================================================
// ORDER CREATION PROVIDER
// ============================================================================

/// Provider for creating orders
/// Returns the order ID on success
final createOrderProvider = Provider<Future<String> Function({
  required String userId,
  required List<CartItemModel> cartItems,
  required String deliveryAddress,
})>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  
  return ({
    required String userId,
    required List<CartItemModel> cartItems,
    required String deliveryAddress,
  }) async {
    return await repository.createOrder(
      userId: userId,
      cartItems: cartItems,
      deliveryAddress: deliveryAddress,
    );
  };
});

// ============================================================================
// ORDER STATS PROVIDERS
// ============================================================================

/// Provider for counting pending orders
final pendingOrdersCountProvider = Provider.family<AsyncValue<int>, String>((ref, userId) {
  final ordersAsync = ref.watch(userOrdersStreamProvider(userId));
  
  return ordersAsync.when(
    data: (orders) {
      final pendingCount = orders.where((order) => order.isPending).length;
      return AsyncValue.data(pendingCount);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for total points earned from all completed orders
final totalPointsFromOrdersProvider = Provider.family<AsyncValue<int>, String>((ref, userId) {
  final ordersAsync = ref.watch(userOrdersStreamProvider(userId));
  
  return ordersAsync.when(
    data: (orders) {
      final totalPoints = orders
          .where((order) => order.isCompleted)
          .fold<int>(0, (sum, order) => sum + order.totalPointsEarned);
      return AsyncValue.data(totalPoints);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});
