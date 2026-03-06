import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/repositories/points_transaction_repository.dart';
import '../../data/models/points_transaction_model.dart';
import '../../../../core/providers/configuration_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// ============================================================================
// REPOSITORY PROVIDER
// ============================================================================

/// Provider for PointsTransactionRepository
final pointsTransactionRepositoryProvider = Provider<PointsTransactionRepository>((ref) {
  return PointsTransactionRepository(
    firestore: FirebaseFirestore.instance,
  );
});

// ============================================================================
// WALLET BALANCE PROVIDER
// ============================================================================

/// Provider for current user's points balance
/// Watches the user profile for real-time balance updates
final walletBalanceProvider = Provider<AsyncValue<int>>((ref) {
  final userProfileAsync = ref.watch(currentUserProfileProvider);
  
  return userProfileAsync.when(
    data: (user) {
      if (user == null) return const AsyncValue.data(0);
      return AsyncValue.data(user.pointsBalance);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for wallet balance in currency units
/// 100 points = 1 currency unit
final walletBalanceCurrencyProvider = Provider<AsyncValue<double>>((ref) {
  final balanceAsync = ref.watch(walletBalanceProvider);
  final configAsync = ref.watch(configurationProvider);

  return balanceAsync.when(
    data: (balance) {
      return configAsync.when(
        data: (config) {
          final currencyValue = config.pointsToCurrency(balance);
          return AsyncValue.data(currencyValue);
        },
        loading: () => const AsyncValue.loading(),
        error: (error, stack) => AsyncValue.error(error, stack),
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ============================================================================
// TRANSACTIONS PROVIDERS
// ============================================================================

/// Stream provider for all user transactions
final userTransactionsStreamProvider = StreamProvider.family<List<PointsTransactionModel>, String>(
  (ref, userId) {
    final repository = ref.watch(pointsTransactionRepositoryProvider);
    return repository.streamUserTransactions(userId);
  },
);

/// Future provider for all user transactions (one-time fetch)
final userTransactionsProvider = FutureProvider.family<List<PointsTransactionModel>, String>(
  (ref, userId) async {
    final repository = ref.watch(pointsTransactionRepositoryProvider);
    return await repository.fetchUserTransactions(userId);
  },
);

/// Future provider for latest N transactions (for preview)
final latestTransactionsProvider = FutureProvider.family<List<PointsTransactionModel>, ({String userId, int limit})>(
  (ref, params) async {
    final repository = ref.watch(pointsTransactionRepositoryProvider);
    return await repository.fetchLatestTransactions(
      params.userId,
      limit: params.limit,
    );
  },
);

/// Future provider for transactions by type
final transactionsByTypeProvider = FutureProvider.family<List<PointsTransactionModel>, ({String userId, String type})>(
  (ref, params) async {
    final repository = ref.watch(pointsTransactionRepositoryProvider);
    return await repository.fetchTransactionsByType(
      params.userId,
      params.type,
    );
  },
);

// ============================================================================
// STATISTICS PROVIDERS
// ============================================================================

/// Provider for total points earned (lifetime)
final totalPointsEarnedProvider = FutureProvider.family<int, String>(
  (ref, userId) async {
    final repository = ref.watch(pointsTransactionRepositoryProvider);
    return await repository.calculateTotalPointsEarned(userId);
  },
);

/// Provider for total points redeemed (lifetime)
final totalPointsRedeemedProvider = FutureProvider.family<int, String>(
  (ref, userId) async {
    final repository = ref.watch(pointsTransactionRepositoryProvider);
    return await repository.calculateTotalPointsRedeemed(userId);
  },
);

// ============================================================================
// REDEMPTION ELIGIBILITY PROVIDER
// ============================================================================

/// Provider to check if user can redeem points
final canRedeemPointsProvider = Provider<AsyncValue<bool>>((ref) {
  final balanceAsync = ref.watch(walletBalanceProvider);
  final configAsync = ref.watch(configurationProvider);

  return balanceAsync.when(
    data: (balance) {
      return configAsync.when(
        data: (config) {
          final canRedeem = config.canRedeemPoints(balance);
          return AsyncValue.data(canRedeem);
        },
        loading: () => const AsyncValue.loading(),
        error: (error, stack) => AsyncValue.error(error, stack),
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for minimum redemption points from config
final minRedemptionPointsProvider = Provider<AsyncValue<int>>((ref) {
  final configAsync = ref.watch(configurationProvider);
  
  return configAsync.when(
    data: (config) => AsyncValue.data(config.minRedemptionPoints),
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

// ============================================================================
// ADMIN: ALL TRANSACTIONS PROVIDER
// ============================================================================

/// Admin: Stream provider for ALL transactions (across all users)
final allTransactionsProvider = StreamProvider<List<PointsTransactionModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('points_transactions')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return PointsTransactionModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    }).toList();
  });
});
