import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../orders/data/models/order_model.dart';
import '../providers/admin_order_providers.dart';

/// Admin Order Monitoring Screen
/// View all orders across users with filtering and status updates
class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  String _selectedStatus = 'all';
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    // Watch orders and stats
    final ordersAsync = ref.watch(adminAllOrdersProvider(_selectedStatus));
    final statsAsync = ref.watch(adminOrderStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderMonitoring ?? 'Order Monitoring'),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Statistics cards
          statsAsync.when(
            data: (stats) => _buildStatisticsBar(context, theme, l10n, stats),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          
          // Status filter tabs
          _buildStatusFilterTabs(theme, l10n),
          
          // Orders list
          Expanded(
            child: ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return _buildEmptyState(context, theme, l10n);
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminAllOrdersProvider);
                    ref.invalidate(adminOrderStatsProvider);
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(
                        context,
                        theme,
                        l10n,
                        orders[index],
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text('${l10n.error}: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(adminAllOrdersProvider);
                      },
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build statistics bar
  Widget _buildStatisticsBar(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    Map<String, dynamic> stats,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              l10n.totalOrders ?? 'Total',
              stats['total']?.toString() ?? '0',
              Icons.shopping_bag,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              l10n.pending ?? 'Pending',
              stats['pending']?.toString() ?? '0',
              Icons.hourglass_empty,
              Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              l10n.completed ?? 'Completed',
              stats['completed']?.toString() ?? '0',
              Icons.check_circle,
              Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              l10n.revenue ?? 'Revenue',
              '${(stats['revenue'] ?? 0) / 100}',
              Icons.attach_money,
              Colors.purple,
            ),
          ),
        ],
      ),
    );
  }

  /// Build stat card
  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Build status filter tabs
  Widget _buildStatusFilterTabs(ThemeData theme, AppLocalizations l10n) {
    final statuses = [
      {'value': 'all', 'label': l10n.allOrders ?? 'All'},
      {'value': 'pending', 'label': l10n.pending},
      {'value': 'preparing', 'label': l10n.preparing},
      {'value': 'out_for_delivery', 'label': l10n.outForDelivery},
      {'value': 'completed', 'label': l10n.completed},
      {'value': 'cancelled', 'label': l10n.cancelled},
    ];

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = _selectedStatus == status['value'];
          
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(status['label'] ?? ''),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedStatus = status['value']!;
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
        },
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 96,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.noOrders ?? 'No orders found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build order card
  Widget _buildOrderCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    OrderModel order,
  ) {
    final statusColor = _getStatusColor(order.status);
    final formattedDate = DateFormat.yMd().add_Hm().format(order.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          context.push('/admin/orders/${order.id}');
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order header
              Row(
                children: [
                  // Order ID
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.orderNumber ?? 'Order'}: ${order.id.substring(0, 8)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formattedDate,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      _getStatusLabel(l10n, order.status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 16),
              
              // Order details
              Row(
                children: [
                  Expanded(
                    child: _buildDetailRow(
                      Icons.person,
                      l10n.customer ?? 'Customer',
                      'User ${order.userId.substring(0, 8)}',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailRow(
                      Icons.shopping_cart,
                      l10n.items ?? 'Items',
                      '${order.items.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailRow(
                      Icons.attach_money,
                      l10n.total,
                      order.formattedTotalPrice(),
                    ),
                  ),
                  Expanded(
                    child: _buildDetailRow(
                      Icons.stars,
                      l10n.points,
                      '${order.totalPointsEarned}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Status update actions
              if (order.status != 'completed' && order.status != 'cancelled')
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (order.status == 'pending')
                      ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(order, 'preparing'),
                        icon: const Icon(Icons.restaurant, size: 18),
                        label: Text(l10n.startPreparing ?? 'Start Preparing'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                      ),
                    if (order.status == 'preparing')
                      ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(order, 'out_for_delivery'),
                        icon: const Icon(Icons.local_shipping, size: 18),
                        label: Text(l10n.outForDelivery ?? 'Out for Delivery'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    if (order.status == 'out_for_delivery')
                      ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(order, 'completed'),
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: Text(l10n.markCompleted ?? 'Mark Completed'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => _confirmCancelOrder(context, theme, l10n, order),
                      icon: const Icon(Icons.cancel, size: 18),
                      label: Text(l10n.cancel),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build detail row
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Get status color
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'out_for_delivery':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get status label
  String _getStatusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'pending':
        return l10n.pending;
      case 'preparing':
        return l10n.preparing;
      case 'out_for_delivery':
        return l10n.outForDelivery;
      case 'completed':
        return l10n.completed;
      case 'cancelled':
        return l10n.cancelled;
      default:
        return status;
    }
  }

  /// Update order status
  Future<void> _updateOrderStatus(OrderModel order, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id)
          .update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to $newStatus'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Confirm cancel order
  void _confirmCancelOrder(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    OrderModel order,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmCancel ?? 'Confirm Cancel'),
        content: Text(
          '${l10n.cancelOrderConfirm ?? 'Cancel order'}: ${order.id.substring(0, 8)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.no),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _updateOrderStatus(order, 'cancelled');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(l10n.yes),
          ),
        ],
      ),
    );
  }
}
