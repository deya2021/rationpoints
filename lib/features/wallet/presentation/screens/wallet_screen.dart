import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/providers/configuration_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/wallet_providers.dart';
import '../../data/models/points_transaction_model.dart';

/// Wallet Overview Screen showing points balance and recent transactions
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Get current user
    final userProfileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wallet),
        elevation: 0,
      ),
      body: userProfileAsync.when(
        data: (user) {
          if (user == null) {
            return Center(child: Text(l10n.error));
          }

          // Watch balance and config
          final balanceAsync = ref.watch(walletBalanceProvider);
          final balanceCurrencyAsync = ref.watch(walletBalanceCurrencyProvider);
          final configAsync = ref.watch(configurationProvider);
          final canRedeemAsync = ref.watch(canRedeemPointsProvider);

          // Fetch latest 3 transactions for preview
          final latestTransactionsAsync = ref.watch(
            latestTransactionsProvider((userId: user.uid, limit: 3)),
          );

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(walletBalanceProvider);
              ref.invalidate(latestTransactionsProvider);
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Points Balance Card
                  _buildBalanceCard(
                    context,
                    balanceAsync,
                    balanceCurrencyAsync,
                    configAsync,
                    theme,
                    l10n,
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(
                    context,
                    canRedeemAsync,
                    theme,
                    l10n,
                  ),
                  const SizedBox(height: 24),

                  // Recent Transactions Section
                  _buildRecentTransactionsSection(
                    context,
                    latestTransactionsAsync,
                    theme,
                    l10n,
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

  /// Build balance card
  Widget _buildBalanceCard(
    BuildContext context,
    AsyncValue<int> balanceAsync,
    AsyncValue<double> balanceCurrencyAsync,
    AsyncValue configAsync,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Card(
      elevation: 4,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Balance label
            Text(
              l10n.currentBalance,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 12),

            // Points value
            balanceAsync.when(
              data: (balance) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.stars,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    balance.toString(),
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.points,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => Text(l10n.error),
            ),
            const SizedBox(height: 12),

            // Currency equivalent
            balanceCurrencyAsync.when(
              data: (currencyValue) => configAsync.when(
                data: (config) => Text(
                  '≈ ${currencyValue.toStringAsFixed(2)} ${config.currencySymbol}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  /// Build action buttons
  Widget _buildActionButtons(
    BuildContext context,
    AsyncValue<bool> canRedeemAsync,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Row(
      children: [
        // View All Transactions Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              context.push(AppRoutes.transactions);
            },
            icon: const Icon(Icons.history),
            label: Text(l10n.transactionHistory),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Redeem Points Button
        Expanded(
          child: canRedeemAsync.when(
            data: (canRedeem) => ElevatedButton.icon(
              onPressed: canRedeem
                  ? () {
                      context.push(AppRoutes.redemption);
                    }
                  : null,
              icon: const Icon(Icons.redeem),
              label: Text(l10n.redeemPoints),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.colorScheme.secondary,
              ),
            ),
            loading: () => ElevatedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.redeem),
              label: Text(l10n.redeemPoints),
            ),
            error: (_, __) => ElevatedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.redeem),
              label: Text(l10n.redeemPoints),
            ),
          ),
        ),
      ],
    );
  }

  /// Build recent transactions section
  Widget _buildRecentTransactionsSection(
    BuildContext context,
    AsyncValue<List<PointsTransactionModel>> transactionsAsync,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.transactions,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                context.push(AppRoutes.transactions);
              },
              child: Text(l10n.viewAll ?? 'View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Transactions list
        transactionsAsync.when(
          data: (transactions) {
            if (transactions.isEmpty) {
              return _buildEmptyTransactions(context, theme, l10n);
            }

            return Column(
              children: transactions
                  .map((transaction) => _buildTransactionTile(
                        context,
                        transaction,
                        theme,
                        l10n,
                      ))
                  .toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text('${l10n.error}: $error'),
            ),
          ),
        ),
      ],
    );
  }

  /// Build empty transactions state
  Widget _buildEmptyTransactions(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noTransactions ?? 'No transactions yet',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build transaction tile
  Widget _buildTransactionTile(
    BuildContext context,
    PointsTransactionModel transaction,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final isPositive = transaction.pointsDelta > 0;
    final displayColor = isPositive ? Colors.green : Colors.red;
    final icon = isPositive ? Icons.add_circle : Icons.remove_circle;
    final formattedDate = DateFormat.yMd().add_Hm().format(transaction.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: displayColor.withValues(alpha: 0.1),
          child: Icon(icon, color: displayColor),
        ),
        title: Text(
          transaction.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(formattedDate),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isPositive ? '+' : ''}${transaction.pointsDelta}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: displayColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${l10n.balance ?? 'Balance'}: ${transaction.balanceAfter}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: transaction.orderId != null
            ? () {
                context.push('/order/${transaction.orderId}');
              }
            : null,
      ),
    );
  }
}
