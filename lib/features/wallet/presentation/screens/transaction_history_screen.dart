import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/wallet_providers.dart';
import '../../data/models/points_transaction_model.dart';

/// Full Points Transaction History Screen
class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Get current user
    final userProfileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionHistory),
        elevation: 0,
      ),
      body: userProfileAsync.when(
        data: (user) {
          if (user == null) {
            return Center(child: Text(l10n.error));
          }

          // Watch user transactions stream
          final transactionsAsync = ref.watch(userTransactionsStreamProvider(user.uid));

          return transactionsAsync.when(
            data: (transactions) {
              if (transactions.isEmpty) {
                return _buildEmptyState(context, theme, l10n);
              }

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(userTransactionsStreamProvider(user.uid));
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return _buildTransactionCard(
                      context,
                      transaction,
                      theme,
                      l10n,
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
                  Text(
                    '${l10n.error}: $error',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('${l10n.error}: $error'),
        ),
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
              Icons.receipt_long_outlined,
              size: 96,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.noTransactions ?? 'No transactions yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.startShopping ?? 'Start shopping to earn points!',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.go('/');
              },
              icon: const Icon(Icons.shopping_cart),
              label: Text(l10n.continueShopping),
            ),
          ],
        ),
      ),
    );
  }

  /// Build transaction card
  Widget _buildTransactionCard(
    BuildContext context,
    PointsTransactionModel transaction,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    // Determine transaction type and styling
    final TransactionStyle style = _getTransactionStyle(transaction, theme);
    final formattedDate = DateFormat.yMMMd().add_Hm().format(transaction.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: transaction.orderId != null
            ? () {
                context.push('/order/${transaction.orderId}');
              }
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Type indicator + Points delta
              Row(
                children: [
                  // Type indicator badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: style.backgroundColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          style.icon,
                          size: 16,
                          color: style.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          style.label,
                          style: TextStyle(
                            color: style.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  
                  // Points delta
                  Text(
                    '${transaction.pointsDelta > 0 ? '+' : ''}${transaction.pointsDelta}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: style.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                transaction.description,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              // Additional details
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    formattedDate,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Balance after + Order ID (if applicable)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.account_balance_wallet,
                          size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '${l10n.balance ?? 'Balance'}: ${transaction.balanceAfter}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  
                  // Order ID chip (if exists)
                  if (transaction.orderId != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.blue.shade200,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt,
                            size: 12,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            transaction.orderId!.substring(0, 8),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              // Tap hint for order navigation
              if (transaction.orderId != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.touch_app,
                        size: 12,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.tapToViewOrder ?? 'Tap to view order details',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[400],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Get transaction styling based on type
  TransactionStyle _getTransactionStyle(
    PointsTransactionModel transaction,
    ThemeData theme,
  ) {
    if (transaction.pointsDelta > 0) {
      // Earned points
      return TransactionStyle(
        color: Colors.green.shade700,
        backgroundColor: Colors.green.shade50,
        icon: Icons.add_circle,
        label: 'Earned',
      );
    } else if (transaction.type == 'redemption') {
      // Redeemed points
      return TransactionStyle(
        color: Colors.red.shade700,
        backgroundColor: Colors.red.shade50,
        icon: Icons.redeem,
        label: 'Redeemed',
      );
    } else if (transaction.type == 'admin_adjustment') {
      // Admin adjustment
      return TransactionStyle(
        color: Colors.blue.shade700,
        backgroundColor: Colors.blue.shade50,
        icon: Icons.admin_panel_settings,
        label: 'Adjustment',
      );
    } else {
      // Default (deduction)
      return TransactionStyle(
        color: Colors.orange.shade700,
        backgroundColor: Colors.orange.shade50,
        icon: Icons.remove_circle,
        label: 'Deducted',
      );
    }
  }
}

/// Transaction styling helper class
class TransactionStyle {
  final Color color;
  final Color backgroundColor;
  final IconData icon;
  final String label;

  TransactionStyle({
    required this.color,
    required this.backgroundColor,
    required this.icon,
    required this.label,
  });
}
