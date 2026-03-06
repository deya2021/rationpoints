import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../orders/data/models/order_model.dart';

/// Provider for all orders (admin view) with optional status filter
final adminAllOrdersProvider = StreamProvider.family<List<OrderModel>, String>(
  (ref, statusFilter) {
    final ordersRef = FirebaseFirestore.instance.collection('orders');
    
    Query query = ordersRef.orderBy('createdAt', descending: true);
    
    // Apply status filter if not 'all'
    if (statusFilter != 'all') {
      query = query.where('status', isEqualTo: statusFilter);
    }
    
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  },
);

/// Provider for order statistics (today's stats)
final adminOrderStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final ordersRef = FirebaseFirestore.instance.collection('orders');
  
  // Get today's start timestamp
  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);
  
  return ordersRef
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
      .snapshots()
      .map((snapshot) {
    int total = snapshot.docs.length;
    int pending = 0;
    int completed = 0;
    int revenue = 0;
    
    for (final doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] as String?;
      
      if (status == 'pending') pending++;
      if (status == 'completed') {
        completed++;
        revenue += (data['total_price_cents'] as int?) ?? 0;
      }
    }
    
    return {
      'total': total,
      'pending': pending,
      'completed': completed,
      'revenue': revenue,
    };
  });
});

/// Provider for single order by ID (admin view)
final adminOrderByIdProvider = StreamProvider.family<OrderModel?, String>(
  (ref, orderId) {
    return FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return OrderModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    });
  },
);
