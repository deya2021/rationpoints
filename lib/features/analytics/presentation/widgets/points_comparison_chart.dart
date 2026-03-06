import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/models/analytics_metrics.dart';

/// Points Earned vs Redeemed Dual Line Chart
/// Compares points earned and redeemed over time
class PointsComparisonChart extends StatelessWidget {
  final List<TimeSeriesData> earnedData;
  final List<TimeSeriesData> redeemedData;
  final String title;

  const PointsComparisonChart({
    super.key,
    required this.earnedData,
    required this.redeemedData,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (earnedData.isEmpty && redeemedData.isEmpty) {
      return _buildEmptyState(context, theme);
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildLegend(),
              ],
            ),
            const SizedBox(height: 24),
            
            // Chart
            SizedBox(
              height: 300,
              child: LineChart(
                _buildLineChartData(theme),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      children: [
        _buildLegendItem('Earned', Colors.green),
        const SizedBox(width: 16),
        _buildLegendItem('Redeemed', Colors.red),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  LineChartData _buildLineChartData(ThemeData theme) {
    // Combine both datasets to find common date range
    final allData = [...earnedData, ...redeemedData];
    if (allData.isEmpty) {
      return LineChartData();
    }

    // Find max value for Y-axis
    final maxY = allData.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    
    // Create spots for earned line
    final earnedSpots = earnedData.asMap().entries.map((entry) {
      final timeSeriesData = entry.value;
      return FlSpot(entry.key.toDouble(), timeSeriesData.value);
    }).toList();

    // Create spots for redeemed line
    final redeemedSpots = redeemedData.asMap().entries.map((entry) {
      final timeSeriesData = entry.value;
      return FlSpot(entry.key.toDouble(), timeSeriesData.value);
    }).toList();

    final maxDataLength = earnedData.length > redeemedData.length 
        ? earnedData.length 
        : redeemedData.length;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: maxY / 5,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey[300],
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: Colors.grey[300],
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              // Use earned data for labels (longer dataset)
              final labelData = earnedData.length >= redeemedData.length 
                  ? earnedData 
                  : redeemedData;
              
              if (index < 0 || index >= labelData.length) {
                return const Text('');
              }
              
              // Show every 5th label to avoid crowding
              if (index % 5 != 0) {
                return const Text('');
              }
              
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  labelData[index].label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: maxY / 5,
            reservedSize: 50,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.grey[300]!),
      ),
      minX: 0,
      maxX: (maxDataLength - 1).toDouble(),
      minY: 0,
      maxY: maxY + (maxY * 0.1), // Add 10% padding to top
      lineBarsData: [
        // Earned points line
        if (earnedSpots.isNotEmpty)
          LineChartBarData(
            spots: earnedSpots,
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.green,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withValues(alpha: 0.1),
            ),
          ),
        
        // Redeemed points line
        if (redeemedSpots.isNotEmpty)
          LineChartBarData(
            spots: redeemedSpots,
            isCurved: true,
            color: Colors.red,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: Colors.red,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.red.withValues(alpha: 0.1),
            ),
          ),
      ],
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final isEarned = barSpot.barIndex == 0;
              final dataList = isEarned ? earnedData : redeemedData;
              final index = barSpot.x.toInt();
              
              if (index < 0 || index >= dataList.length) {
                return null;
              }
              
              final dataPoint = dataList[index];
              final label = isEarned ? 'Earned' : 'Redeemed';
              
              return LineTooltipItem(
                '$label\n${dataPoint.label}\n${dataPoint.value.toInt()} pts',
                TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  backgroundColor: isEarned ? Colors.green : Colors.red,
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No points data available',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
