import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/points_transaction_model.dart';

/// Repository for points transactions operations
class PointsTransactionRepository {
  final FirebaseFirestore _firestore;

  PointsTransactionRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  /// Get user's transactions stream (real-time)
  Stream<List<PointsTransactionModel>> streamUserTransactions(String userId) {
    return _firestore
        .collection('points_transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PointsTransactionModel.fromFirestore(
                doc.data(),
                doc.id,
              ))
          .toList();
    });
  }

  /// Get user's transactions (one-time fetch)
  Future<List<PointsTransactionModel>> fetchUserTransactions(String userId) async {
    final snapshot = await _firestore
        .collection('points_transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PointsTransactionModel.fromFirestore(
              doc.data(),
              doc.id,
            ))
        .toList();
  }

  /// Get latest N transactions for preview
  Future<List<PointsTransactionModel>> fetchLatestTransactions(
    String userId, {
    int limit = 3,
  }) async {
    final snapshot = await _firestore
        .collection('points_transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => PointsTransactionModel.fromFirestore(
              doc.data(),
              doc.id,
            ))
        .toList();
  }

  /// Get transactions by type
  Future<List<PointsTransactionModel>> fetchTransactionsByType(
    String userId,
    String type,
  ) async {
    final snapshot = await _firestore
        .collection('points_transactions')
        .where('userId', isEqualTo: userId)
        .where('type', isEqualTo: type)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PointsTransactionModel.fromFirestore(
              doc.data(),
              doc.id,
            ))
        .toList();
  }

  /// Get single transaction by ID
  Future<PointsTransactionModel?> fetchTransactionById(String transactionId) async {
    final doc = await _firestore
        .collection('points_transactions')
        .doc(transactionId)
        .get();

    if (!doc.exists) return null;

    return PointsTransactionModel.fromFirestore(
      doc.data()!,
      doc.id,
    );
  }

  /// Calculate total points earned (all earn transactions)
  Future<int> calculateTotalPointsEarned(String userId) async {
    final transactions = await fetchTransactionsByType(userId, 'earn');
    return transactions.fold<int>(
      0,
      (sum, transaction) => sum + transaction.pointsDelta,
    );
  }

  /// Calculate total points redeemed (all redeem transactions)
  Future<int> calculateTotalPointsRedeemed(String userId) async {
    final transactions = await fetchTransactionsByType(userId, 'redeem');
    return transactions.fold<int>(
      0,
      (sum, transaction) => sum + transaction.pointsDelta.abs(),
    );
  }
}
