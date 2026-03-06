import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../../generated/app_localizations.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../auth/data/models/user_model.dart';
import '../providers/admin_order_providers.dart';

/// Admin Order Detail Screen
/// Full order information with user details and status management
class AdminOrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const AdminOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final orderAsync = ref.watch(adminOrderByIdProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.orderDetails} - ${orderId.substring(0, 8)}'),
        elevation: 2,
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return Center(
              child: Text(l10n.orderNotFound ?? 'Order not found'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order info card
                _buildOrderInfoCard(context, theme, l10n, order),
                const SizedBox(height: 16),

                // User info card
                _buildUserInfoCard(context, theme, l10n, order.userId),
                const SizedBox(height: 16),

                // Items list
                _buildItemsSection(context, theme, l10n, order),
                const SizedBox(height: 16),

                // Price summary
                _buildPriceSummaryCard(context, theme, l10n, order),
                const SizedBox(height: 16),

                // Status management
                if (order.status != 'completed' && order.status != 'cancelled')
                  _buildStatusManagement(context, theme, l10n, order),
              ],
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
            ],
          ),
        ),
      ),
    );
  }

  /// Build order info card
  Widget _buildOrderInfoCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    OrderModel order,
  ) {
    final formattedDate = DateFormat.yMd().add_Hm().format(order.createdAt);
    final statusColor = _getStatusColor(order.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.orderInformation ?? 'Order Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
            const Divider(height: 24),
            _buildInfoRow(l10n.orderNumber ?? 'Order ID', orderId.substring(0, 12)),
            const SizedBox(height: 8),
            _buildInfoRow(l10n.orderDate, formattedDate),
            const SizedBox(height: 8),
            _buildInfoRow(l10n.paymentMethod, order.paymentMethod),
            const SizedBox(height: 8),
            _buildInfoRow(
              l10n.deliveryAddress,
              order.deliveryAddress,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  /// Build user info card
  Widget _buildUserInfoCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    String userId,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.customerInformation ?? 'Customer Information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return Text(l10n.userNotFound ?? 'User not found');
                }

                final userData = snapshot.data!.data() as Map<String, dynamic>;
                final user = UserModel.fromFirestore(userData, userId);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(l10n.fullName, user.fullName),
                    const SizedBox(height: 8),
                    _buildInfoRow(l10n.phone, user.phoneNumber),
                    const SizedBox(height: 8),
                    _buildInfoRow(l10n.city, user.city),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      l10n.pointsBalance,
                      '${user.pointsBalance} ${l10n.points}',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Build items section
  Widget _buildItemsSection(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    OrderModel order,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.itemsOrdered,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ...order.items.map((item) {
              final subtotal = item.totalPriceCents;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${item.quantity} × ${(item.priceCents / 100).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${(subtotal / 100).toStringAsFixed(2)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.stars,
                            size: 14,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.pointsEarned}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// Build price summary card
  Widget _buildPriceSummaryCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    OrderModel order,
  ) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSummaryRow(
              l10n.subtotal,
              order.formattedTotalPrice(),
              bold: false,
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              l10n.total,
              order.formattedTotalPrice(),
              bold: true,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.stars, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Text(
                    '${order.totalPointsEarned} ${l10n.pointsEarned}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build status management
  Widget _buildStatusManagement(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    OrderModel order,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.statusManagement ?? 'Status Management',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: order.status,
              decoration: InputDecoration(
                labelText: l10n.orderStatus,
                border: const OutlineInputBorder(),
              ),
              items: _getAvailableStatuses(order.status).map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_getStatusLabel(l10n, status)),
                );
              }).toList(),
              onChanged: (newStatus) {
                if (newStatus != null && newStatus != order.status) {
                  _updateOrderStatus(context, l10n, order.id, newStatus);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Get available statuses based on current status
  List<String> _getAvailableStatuses(String currentStatus) {
    switch (currentStatus) {
      case 'pending':
        return ['pending', 'preparing', 'cancelled'];
      case 'preparing':
        return ['preparing', 'out_for_delivery', 'cancelled'];
      case 'out_for_delivery':
        return ['out_for_delivery', 'completed', 'cancelled'];
      default:
        return [currentStatus];
    }
  }

  /// Build info row
  Widget _buildInfoRow(String label, String value, {int maxLines = 1}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label:',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Build summary row
  Widget _buildSummaryRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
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
  Future<void> _updateOrderStatus(
    BuildContext context,
    AppLocalizations l10n,
    String orderId,
    String newStatus,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.statusUpdated ?? 'Status updated'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
