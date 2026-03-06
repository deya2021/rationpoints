import '../models/order_model.dart';
import '../../../cart_checkout/data/models/cart_item_model.dart';

/// Order repository interface (clean architecture)
abstract class OrderRepository {
  /// Create a new order from cart items
  Future<String> createOrder({
    required String userId,
    required List<CartItemModel> cartItems,
    required String deliveryAddress,
  });

  /// Fetch all orders for a user
  Future<List<OrderModel>> fetchUserOrders(String userId);

  /// Fetch single order by ID
  Future<OrderModel?> fetchOrderById(String orderId);

  /// Stream of user orders (real-time updates)
  Stream<List<OrderModel>> streamUserOrders(String userId);

  /// Stream single order (real-time updates)
  Stream<OrderModel?> streamOrderById(String orderId);
}
