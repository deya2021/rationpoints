import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/analytics_metrics.dart';

/// Analytics Metrics Provider
/// Computes real-time KPI metrics from Firestore
final analyticsMetricsProvider = FutureProvider.autoDispose<AnalyticsMetrics>((ref) async {
  final firestore = FirebaseFirestore.instance;
  
  // Get current timestamp for active users calculation
  final now = DateTime.now();
  final sevenDaysAgo = now.subtract(const Duration(days: 7));
  
  try {
    // Fetch all necessary data in parallel
    final results = await Future.wait([
      // Total users
      firestore.collection('users').get(),
      
      // Active users (last 7 days) - users with updatedAt in last 7 days
      firestore
          .collection('users')
          .where('updatedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(sevenDaysAgo))
          .get(),
      
      // All orders
      firestore.collection('orders').get(),
      
      // All points transactions
      firestore.collection('points_transactions').get(),
    ]);

    final usersSnapshot = results[0] as QuerySnapshot;
    final activeUsersSnapshot = results[1] as QuerySnapshot;
    final ordersSnapshot = results[2] as QuerySnapshot;
    final transactionsSnapshot = results[3] as QuerySnapshot;

    // Calculate user metrics
    final totalUsers = usersSnapshot.docs.length;
    final activeUsers = activeUsersSnapshot.docs.length;

    // Calculate order metrics
    final totalOrders = ordersSnapshot.docs.length;
    int completedOrders = 0;
    int totalRevenueCents = 0;
    int totalPointsEarned = 0;

    for (final doc in ordersSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] as String?;
      
      if (status == 'completed') {
        completedOrders++;
        totalRevenueCents += (data['total_price_cents'] as int?) ?? 0;
      }
      
      totalPointsEarned += (data['total_points_earned'] as int?) ?? 0;
    }

    final completedPercentage = totalOrders > 0
        ? (completedOrders / totalOrders) * 100
        : 0.0;

    // Calculate points metrics
    int totalPointsRedeemed = 0;
    
    for (final doc in transactionsSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final type = data['type'] as String?;
      
      if (type == 'redemption') {
        totalPointsRedeemed += (data['amount'] as int?) ?? 0;
      }
    }

    // Calculate total points balance (earned - redeemed)
    final totalPointsBalance = totalPointsEarned - totalPointsRedeemed;

    return AnalyticsMetrics(
      totalUsers: totalUsers,
      activeUsersLast7Days: activeUsers,
      totalOrders: totalOrders,
      completedOrders: completedOrders,
      completedOrdersPercentage: completedPercentage,
      totalRevenueCents: totalRevenueCents,
      totalRevenueDecimal: totalRevenueCents / 100.0,
      totalPointsEarned: totalPointsEarned,
      totalPointsRedeemed: totalPointsRedeemed,
      totalPointsBalance: totalPointsBalance,
    );
  } catch (e) {
    print('Error fetching analytics metrics: $e');
    return AnalyticsMetrics.empty();
  }
});

/// Orders Over Time Provider
/// Fetches orders grouped by date for line chart
final ordersOverTimeProvider = FutureProvider.autoDispose.family<List<TimeSeriesData>, AnalyticsDateRange>(
  (ref, dateRange) async {
    final firestore = FirebaseFirestore.instance;
    
    try {
      final startDate = dateRange.startDate;
      final ordersSnapshot = await firestore
          .collection('orders')
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .get();

      // Group orders by date
      final Map<String, int> ordersByDate = {};
      
      for (final doc in ordersSnapshot.docs) {
        final data = doc.data();
        final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
        
        if (createdAt != null) {
          final dateKey = '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
          ordersByDate[dateKey] = (ordersByDate[dateKey] ?? 0) + 1;
        }
      }

      // Convert to time series data
      final timeSeriesData = ordersByDate.entries.map((entry) {
        final parts = entry.key.split('-');
        final date = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        
        return TimeSeriesData(
          date: date,
          value: entry.value.toDouble(),
          label: '${parts[2]}/${parts[1]}',
        );
      }).toList();

      // Sort by date
      timeSeriesData.sort((a, b) => a.date.compareTo(b.date));

      return timeSeriesData;
    } catch (e) {
      print('Error fetching orders over time: $e');
      return [];
    }
  },
);

/// Revenue by Day Provider
/// Fetches revenue grouped by day for bar chart
final revenueByDayProvider = FutureProvider.autoDispose<List<TimeSeriesData>>((ref) async {
  final firestore = FirebaseFirestore.instance;
  
  try {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final ordersSnapshot = await firestore
        .collection('orders')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
        .where('status', isEqualTo: 'completed')
        .get();

    // Group revenue by date
    final Map<String, double> revenueByDate = {};
    
    for (final doc in ordersSnapshot.docs) {
      final data = doc.data();
      final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
      final totalPrice = (data['total_price_cents'] as int?) ?? 0;
      
      if (createdAt != null) {
        final dateKey = '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
        revenueByDate[dateKey] = (revenueByDate[dateKey] ?? 0) + (totalPrice / 100.0);
      }
    }

    // Convert to time series data
    final timeSeriesData = revenueByDate.entries.map((entry) {
      final parts = entry.key.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      
      return TimeSeriesData(
        date: date,
        value: entry.value,
        label: '${parts[2]}/${parts[1]}',
      );
    }).toList();

    // Sort by date
    timeSeriesData.sort((a, b) => a.date.compareTo(b.date));

    return timeSeriesData;
  } catch (e) {
    print('Error fetching revenue by day: $e');
    return [];
  }
});

/// Points Comparison Provider
/// Fetches earned vs redeemed points for dual line chart
final pointsComparisonProvider = FutureProvider.autoDispose<Map<String, List<TimeSeriesData>>>((ref) async {
  final firestore = FirebaseFirestore.instance;
  
  try {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    
    // Fetch orders for earned points
    final ordersSnapshot = await firestore
        .collection('orders')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
        .get();

    // Fetch transactions for redeemed points
    final transactionsSnapshot = await firestore
        .collection('points_transactions')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
        .where('type', isEqualTo: 'redemption')
        .get();

    // Group earned points by date
    final Map<String, double> earnedByDate = {};
    
    for (final doc in ordersSnapshot.docs) {
      final data = doc.data();
      final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
      final pointsEarned = (data['total_points_earned'] as int?) ?? 0;
      
      if (createdAt != null) {
        final dateKey = '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
        earnedByDate[dateKey] = (earnedByDate[dateKey] ?? 0) + pointsEarned.toDouble();
      }
    }

    // Group redeemed points by date
    final Map<String, double> redeemedByDate = {};
    
    for (final doc in transactionsSnapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
      final amount = (data['amount'] as int?) ?? 0;
      
      if (createdAt != null) {
        final dateKey = '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
        redeemedByDate[dateKey] = (redeemedByDate[dateKey] ?? 0) + amount.toDouble();
      }
    }

    // Convert to time series data
    final earnedData = earnedByDate.entries.map((entry) {
      final parts = entry.key.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      
      return TimeSeriesData(
        date: date,
        value: entry.value,
        label: '${parts[2]}/${parts[1]}',
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));

    final redeemedData = redeemedByDate.entries.map((entry) {
      final parts = entry.key.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      
      return TimeSeriesData(
        date: date,
        value: entry.value,
        label: '${parts[2]}/${parts[1]}',
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));

    return {
      'earned': earnedData,
      'redeemed': redeemedData,
    };
  } catch (e) {
    print('Error fetching points comparison: $e');
    return {'earned': [], 'redeemed': []};
  }
});

/// Top Products Provider
/// Fetches top-selling products for pie chart
final topProductsProvider = FutureProvider.autoDispose<List<ProductPerformance>>((ref) async {
  final firestore = FirebaseFirestore.instance;
  
  try {
    final ordersSnapshot = await firestore.collection('orders').get();
    
    // Aggregate product quantities
    final Map<String, Map<String, dynamic>> productStats = {};
    
    for (final doc in ordersSnapshot.docs) {
      final data = doc.data();
      final items = data['items'] as List<dynamic>? ?? [];
      
      for (final item in items) {
        final itemData = item as Map<String, dynamic>;
        final productId = itemData['productId'] as String? ?? '';
        final productName = itemData['productName_snapshot'] as String? ?? 'Unknown';
        final quantity = itemData['quantity'] as int? ?? 0;
        final unitPrice = itemData['unitPrice_cents'] as int? ?? 0;
        
        if (productId.isNotEmpty) {
          if (!productStats.containsKey(productId)) {
            productStats[productId] = {
              'name': productName,
              'totalQuantity': 0,
              'totalRevenue': 0,
            };
          }
          
          productStats[productId]!['totalQuantity'] = 
              (productStats[productId]!['totalQuantity'] as int) + quantity;
          productStats[productId]!['totalRevenue'] = 
              (productStats[productId]!['totalRevenue'] as int) + (quantity * unitPrice);
        }
      }
    }

    // Calculate total quantity for percentage
    final totalQuantity = productStats.values
        .fold<int>(0, (sum, stats) => sum + (stats['totalQuantity'] as int));

    // Convert to ProductPerformance list
    final products = productStats.entries.map((entry) {
      final quantity = entry.value['totalQuantity'] as int;
      final percentage = totalQuantity > 0 ? (quantity / totalQuantity) * 100 : 0.0;
      
      return ProductPerformance(
        productId: entry.key,
        productName: entry.value['name'] as String,
        totalQuantity: quantity,
        totalRevenueCents: entry.value['totalRevenue'] as int,
        percentage: percentage,
      );
    }).toList();

    // Sort by quantity descending and take top 10
    products.sort((a, b) => b.totalQuantity.compareTo(a.totalQuantity));
    
    return products.take(10).toList();
  } catch (e) {
    print('Error fetching top products: $e');
    return [];
  }
});
