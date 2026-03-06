import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_routes.dart';

/// Redemption Confirmation Screen shown after successful redemption
class RedemptionConfirmationScreen extends StatelessWidget {
  final int pointsRedeemed;
  final double currencyReceived;
  final int newBalance;

  const RedemptionConfirmationScreen({
    super.key,
    required this.pointsRedeemed,
    required this.currencyReceived,
    required this.newBalance,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.redemptionConfirmation ?? 'Redemption Confirmation'),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Success icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.green.shade600,
              ),
            ),
            const SizedBox(height: 24),

            // Success message
            Text(
              l10n.redemptionSuccess,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.redemptionSuccessMessage ?? 'Your points have been redeemed successfully',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Redemption details card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Points redeemed
                    _buildDetailRow(
                      Icons.remove_circle,
                      l10n.pointsRedeemed,
                      '-$pointsRedeemed',
                      Colors.red,
                      theme,
                    ),
                    const Divider(height: 24),

                    // Currency received
                    _buildDetailRow(
                      Icons.attach_money,
                      l10n.currencyReceived ?? 'Currency Received',
                      '${currencyReceived.toStringAsFixed(2)} د.ج',
                      Colors.green,
                      theme,
                    ),
                    const Divider(height: 24),

                    // New balance
                    _buildDetailRow(
                      Icons.account_balance_wallet,
                      l10n.newBalance ?? 'New Balance',
                      '$newBalance ${l10n.points}',
                      theme.colorScheme.primary,
                      theme,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Action buttons
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.go(AppRoutes.wallet);
                },
                icon: const Icon(Icons.account_balance_wallet),
                label: Text(
                  l10n.backToWallet ?? 'Back to Wallet',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.go(AppRoutes.home);
                },
                icon: const Icon(Icons.shopping_bag),
                label: Text(
                  l10n.continueShopping,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build detail row
  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value,
    Color color,
    ThemeData theme,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
