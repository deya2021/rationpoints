import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_repository.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import '../../../cart_checkout/data/models/cart_item_model.dart';

/// Implementation of OrderRepository using Firestore
class OrderRepositoryImpl implements OrderRepository {
  final FirebaseFirestore _firestore;

  OrderRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<String> createOrder({
    required String userId,
    required List<CartItemModel> cartItems,
    required String deliveryAddress,
  }) async {
    try {
      // Convert cart items to order items
      final orderItems = cartItems.map((cartItem) {
        return OrderItemModel(
          productId: cartItem.productId,
          productNameSnapshot: cartItem.productNameSnapshot,
          unitPriceCents: cartItem.unitPriceCents,
          quantity: cartItem.quantity,
          pointsPerUnit: cartItem.pointsPerUnit,
          pointsEarned: 0, // Cloud Function will calculate this
        );
      }).toList();

      // Calculate total price
      final totalPriceCents = cartItems.fold<int>(
        0,
        (sum, item) => sum + item.totalPriceCents,
      );

      // Create order document
      final now = DateTime.now();
      final orderData = {
        'userId': userId,
        'status': 'pending',
        'payment_method': 'cash_on_delivery',
        'payment_status': 'unpaid',
        'total_price_cents': totalPriceCents,
        'total_points_earned': 0, // Cloud Function will calculate this
        'deliveryAddress': deliveryAddress,
        'items': orderItems.map((item) => item.toFirestore()).toList(),
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      };

      // Add to Firestore
      final docRef = await _firestore.collection('orders').add(orderData);

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  @override
  Future<List<OrderModel>> fetchUserOrders(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch user orders: $e');
    }
  }

  @override
  Future<OrderModel?> fetchOrderById(String orderId) async {
    try {
      final docSnapshot = await _firestore.collection('orders').doc(orderId).get();

      if (!docSnapshot.exists) {
        return null;
      }

      return OrderModel.fromFirestore(
        docSnapshot.data() as Map<String, dynamic>,
        docSnapshot.id,
      );
    } catch (e) {
      throw Exception('Failed to fetch order: $e');
    }
  }

  @override
  Stream<List<OrderModel>> streamUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Stream<OrderModel?> streamOrderById(String orderId) {
    return _firestore.collection('orders').doc(orderId).snapshots().map((docSnapshot) {
      if (!docSnapshot.exists) return null;
      return OrderModel.fromFirestore(
        docSnapshot.data() as Map<String, dynamic>,
        docSnapshot.id,
      );
    });
  }
}
