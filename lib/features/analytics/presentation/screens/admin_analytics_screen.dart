import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../generated/app_localizations.dart';
import '../../data/models/analytics_metrics.dart';
import '../providers/analytics_providers.dart';
import '../widgets/kpi_card.dart';
import '../widgets/orders_over_time_chart.dart';
import '../widgets/revenue_by_day_chart.dart';
import '../widgets/points_comparison_chart.dart';
import '../widgets/top_products_chart.dart';

/// Admin Analytics Screen
/// Displays KPIs, charts, and insights for administrators
class AdminAnalyticsScreen extends ConsumerStatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  ConsumerState<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends ConsumerState<AdminAnalyticsScreen> {
  AnalyticsDateRange _selectedDateRange = AnalyticsDateRange.last7Days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    // Watch analytics data
    final metricsAsync = ref.watch(analyticsMetricsProvider);
    final ordersOverTimeAsync = ref.watch(ordersOverTimeProvider(_selectedDateRange));
    final revenueByDayAsync = ref.watch(revenueByDayProvider);
    final pointsComparisonAsync = ref.watch(pointsComparisonProvider);
    final topProductsAsync = ref.watch(topProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analytics ?? 'Analytics'),
        elevation: 2,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(analyticsMetricsProvider);
              ref.invalidate(ordersOverTimeProvider);
              ref.invalidate(revenueByDayProvider);
              ref.invalidate(pointsComparisonProvider);
              ref.invalidate(topProductsProvider);
            },
            tooltip: l10n.refresh ?? 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(analyticsMetricsProvider);
          ref.invalidate(ordersOverTimeProvider);
          ref.invalidate(revenueByDayProvider);
          ref.invalidate(pointsComparisonProvider);
          ref.invalidate(topProductsProvider);
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // KPI Cards Section
              metricsAsync.when(
                data: (metrics) => _buildKPICards(context, theme, l10n, metrics),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => _buildErrorState(context, theme, l10n, error),
              ),
              
              const SizedBox(height: 32),
              
              // Date range filter for orders chart
              _buildDateRangeFilter(theme, l10n),
              
              const SizedBox(height: 16),
              
              // Orders Over Time Chart
              ordersOverTimeAsync.when(
                data: (data) => OrdersOverTimeChart(
                  data: data,
                  title: l10n.ordersOverTime ?? 'Orders Over Time',
                ),
                loading: () => _buildChartLoadingState(300),
                error: (error, stack) => _buildChartErrorState(300),
              ),
              
              const SizedBox(height: 24),
              
              // Revenue by Day Chart
              revenueByDayAsync.when(
                data: (data) => RevenueByDayChart(
                  data: data,
                  title: l10n.revenueByDay ?? 'Revenue by Day (Last 30 Days)',
                ),
                loading: () => _buildChartLoadingState(300),
                error: (error, stack) => _buildChartErrorState(300),
              ),
              
              const SizedBox(height: 24),
              
              // Points Comparison Chart
              pointsComparisonAsync.when(
                data: (data) => PointsComparisonChart(
                  earnedData: data['earned'] ?? [],
                  redeemedData: data['redeemed'] ?? [],
                  title: l10n.pointsEarnedVsRedeemed ?? 'Points: Earned vs Redeemed',
                ),
                loading: () => _buildChartLoadingState(300),
                error: (error, stack) => _buildChartErrorState(300),
              ),
              
              const SizedBox(height: 24),
              
              // Top Products Chart
              topProductsAsync.when(
                data: (products) => TopProductsChart(
                  products: products,
                  title: l10n.topProducts ?? 'Top Products',
                ),
                loading: () => _buildChartLoadingState(300),
                error: (error, stack) => _buildChartErrorState(300),
              ),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKPICards(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    AnalyticsMetrics metrics,
  ) {
    return KPICardsGrid(
      crossAxisCount: 4,
      cards: [
        KPICard(
          icon: Icons.people,
          label: l10n.totalUsers ?? 'Total Users',
          value: metrics.totalUsers.toString(),
          color: Colors.blue,
          subtitle: '${metrics.activeUsersLast7Days} ${l10n.activeRecently ?? 'active recently'}',
        ),
        KPICard(
          icon: Icons.shopping_bag,
          label: l10n.totalOrders ?? 'Total Orders',
          value: metrics.totalOrders.toString(),
          color: Colors.orange,
          subtitle: metrics.formatCompletedPercentage() + ' ${l10n.completed ?? 'completed'}',
        ),
        KPICard(
          icon: Icons.attach_money,
          label: l10n.totalRevenue ?? 'Total Revenue',
          value: metrics.totalRevenueDecimal.toStringAsFixed(2),
          color: Colors.green,
          subtitle: 'د.ج', // DZD currency symbol
        ),
        KPICard(
          icon: Icons.stars,
          label: l10n.pointsEarned ?? 'Points Earned',
          value: metrics.totalPointsEarned.toString(),
          color: Colors.purple,
          subtitle: '${metrics.totalPointsRedeemed} ${l10n.redeemed ?? 'redeemed'}',
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter(ThemeData theme, AppLocalizations l10n) {
    return Row(
      children: [
        Text(
          '${l10n.timeRange ?? 'Time Range'}:',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 16),
        ...AnalyticsDateRange.values.map((range) {
          final isSelected = _selectedDateRange == range;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(_getDateRangeLabel(l10n, range)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedDateRange = range;
                  });
                }
              },
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : null,
                fontWeight: isSelected ? FontWeight.bold : null,
              ),
            ),
          );
        }),
      ],
    );
  }

  String _getDateRangeLabel(AppLocalizations l10n, AnalyticsDateRange range) {
    switch (range) {
      case AnalyticsDateRange.last7Days:
        return l10n.last7Days ?? 'Last 7 Days';
      case AnalyticsDateRange.last30Days:
        return l10n.last30Days ?? 'Last 30 Days';
      case AnalyticsDateRange.thisYear:
        return l10n.thisYear ?? 'This Year';
    }
  }

  Widget _buildErrorState(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    Object error,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[300],
              ),
              const SizedBox(height: 16),
              Text(
                '${l10n.error}: $error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(analyticsMetricsProvider);
                },
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartLoadingState(double height) {
    return Card(
      elevation: 2,
      child: SizedBox(
        height: height,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildChartErrorState(double height) {
    return Card(
      elevation: 2,
      child: SizedBox(
        height: height,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red[300],
              ),
              const SizedBox(height: 16),
              const Text('Failed to load chart'),
            ],
          ),
        ),
      ),
    );
  }
}
