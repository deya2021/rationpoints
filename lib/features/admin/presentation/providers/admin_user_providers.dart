import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/data/models/user_model.dart';

/// Provider for all users (admin view)
final adminAllUsersProvider = StreamProvider<List<UserModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return UserModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    }).toList();
  });
});

/// Provider for user statistics (orders, spending, points earned)
final adminUserStatsProvider = StreamProvider.family<Map<String, dynamic>, String>(
  (ref, userId) {
    return FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      int totalOrders = snapshot.docs.length;
      int totalSpent = 0;
      int totalPointsEarned = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        totalSpent += (data['total_price_cents'] as int?) ?? 0;
        totalPointsEarned += (data['total_points_earned'] as int?) ?? 0;
      }

      return {
        'totalOrders': totalOrders,
        'totalSpent': totalSpent,
        'totalPointsEarned': totalPointsEarned,
      };
    });
  },
);

/// Provider for user by ID
final adminUserByIdProvider = StreamProvider.family<UserModel?, String>(
  (ref, userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    });
  },
);
