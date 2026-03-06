/// Analytics Metrics Model
/// Represents computed KPI metrics for the admin dashboard
class AnalyticsMetrics {
  // User Metrics
  final int totalUsers;
  final int activeUsersLast7Days;
  
  // Order Metrics
  final int totalOrders;
  final int completedOrders;
  final double completedOrdersPercentage;
  
  // Revenue Metrics
  final int totalRevenueCents;
  final double totalRevenueDecimal;
  
  // Points Metrics
  final int totalPointsEarned;
  final int totalPointsRedeemed;
  final int totalPointsBalance;

  const AnalyticsMetrics({
    required this.totalUsers,
    required this.activeUsersLast7Days,
    required this.totalOrders,
    required this.completedOrders,
    required this.completedOrdersPercentage,
    required this.totalRevenueCents,
    required this.totalRevenueDecimal,
    required this.totalPointsEarned,
    required this.totalPointsRedeemed,
    required this.totalPointsBalance,
  });

  /// Empty state for initialization
  factory AnalyticsMetrics.empty() {
    return const AnalyticsMetrics(
      totalUsers: 0,
      activeUsersLast7Days: 0,
      totalOrders: 0,
      completedOrders: 0,
      completedOrdersPercentage: 0.0,
      totalRevenueCents: 0,
      totalRevenueDecimal: 0.0,
      totalPointsEarned: 0,
      totalPointsRedeemed: 0,
      totalPointsBalance: 0,
    );
  }

  /// Format revenue with currency symbol
  String formatRevenue({String currencySymbol = 'د.ج'}) {
    return '${totalRevenueDecimal.toStringAsFixed(2)} $currencySymbol';
  }

  /// Format percentage
  String formatCompletedPercentage() {
    return '${completedOrdersPercentage.toStringAsFixed(1)}%';
  }

  AnalyticsMetrics copyWith({
    int? totalUsers,
    int? activeUsersLast7Days,
    int? totalOrders,
    int? completedOrders,
    double? completedOrdersPercentage,
    int? totalRevenueCents,
    double? totalRevenueDecimal,
    int? totalPointsEarned,
    int? totalPointsRedeemed,
    int? totalPointsBalance,
  }) {
    return AnalyticsMetrics(
      totalUsers: totalUsers ?? this.totalUsers,
      activeUsersLast7Days: activeUsersLast7Days ?? this.activeUsersLast7Days,
      totalOrders: totalOrders ?? this.totalOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      completedOrdersPercentage: completedOrdersPercentage ?? this.completedOrdersPercentage,
      totalRevenueCents: totalRevenueCents ?? this.totalRevenueCents,
      totalRevenueDecimal: totalRevenueDecimal ?? this.totalRevenueDecimal,
      totalPointsEarned: totalPointsEarned ?? this.totalPointsEarned,
      totalPointsRedeemed: totalPointsRedeemed ?? this.totalPointsRedeemed,
      totalPointsBalance: totalPointsBalance ?? this.totalPointsBalance,
    );
  }
}

/// Time series data point for charts
class TimeSeriesData {
  final DateTime date;
  final double value;
  final String label;

  const TimeSeriesData({
    required this.date,
    required this.value,
    required this.label,
  });
}

/// Product performance data for pie chart
class ProductPerformance {
  final String productId;
  final String productName;
  final int totalQuantity;
  final int totalRevenueCents;
  final double percentage;

  const ProductPerformance({
    required this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalRevenueCents,
    required this.percentage,
  });
}

/// Analytics date range filter
enum AnalyticsDateRange {
  last7Days,
  last30Days,
  thisYear,
}

extension AnalyticsDateRangeExtension on AnalyticsDateRange {
  /// Get start date for the range
  DateTime get startDate {
    final now = DateTime.now();
    switch (this) {
      case AnalyticsDateRange.last7Days:
        return now.subtract(const Duration(days: 7));
      case AnalyticsDateRange.last30Days:
        return now.subtract(const Duration(days: 30));
      case AnalyticsDateRange.thisYear:
        return DateTime(now.year, 1, 1);
    }
  }

  /// Get end date for the range (always now)
  DateTime get endDate => DateTime.now();

  /// Get label for UI
  String get label {
    switch (this) {
      case AnalyticsDateRange.last7Days:
        return 'Last 7 Days';
      case AnalyticsDateRange.last30Days:
        return 'Last 30 Days';
      case AnalyticsDateRange.thisYear:
        return 'This Year';
    }
  }
}
