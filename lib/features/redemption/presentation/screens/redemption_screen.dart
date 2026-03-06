import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/configuration_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../wallet/presentation/providers/wallet_providers.dart';

/// Redemption Screen for converting points to currency
class RedemptionScreen extends ConsumerStatefulWidget {
  const RedemptionScreen({super.key});

  @override
  ConsumerState<RedemptionScreen> createState() => _RedemptionScreenState();
}

class _RedemptionScreenState extends ConsumerState<RedemptionScreen> {
  int _selectedPoints = 0;
  bool _isLoading = false;

  /// Redeem points using Cloud Function
  Future<void> _redeemPoints() async {
    final l10n = AppLocalizations.of(context)!;
    final userProfileAsync = ref.read(currentUserProfileProvider);
    final user = userProfileAsync.value;

    if (user == null || _selectedPoints <= 0) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Call Cloud Function
      final functions = FirebaseFunctions.instance;
      final callable = functions.httpsCallable('redeemPoints');
      
      final result = await callable.call({
        'pointsToRedeem': _selectedPoints,
      });

      final data = result.data as Map<String, dynamic>;
      final newBalance = data['newBalance'] as int;
      final redeemedCurrency = data['redeemedAmountInCurrency'] as double;

      if (mounted) {
        // Navigate to confirmation screen
        context.push(
          '/redemption-confirmation',
          extra: {
            'pointsRedeemed': _selectedPoints,
            'currencyReceived': redeemedCurrency,
            'newBalance': newBalance,
          },
        );
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.error}: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Watch balance and config
    final balanceAsync = ref.watch(walletBalanceProvider);
    final configAsync = ref.watch(configurationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.redeemPoints),
        elevation: 0,
      ),
      body: balanceAsync.when(
        data: (balance) {
          return configAsync.when(
            data: (config) {
              final minRedemption = config.minRedemptionPoints;
              final canRedeem = balance >= minRedemption;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Current balance card
                    _buildBalanceCard(balance, config, theme, l10n),
                    const SizedBox(height: 24),

                    // Redemption info card
                    _buildRedemptionInfoCard(config, theme, l10n),
                    const SizedBox(height: 24),

                    // Points selection
                    if (canRedeem) ...[
                      _buildPointsSelection(balance, config, theme, l10n),
                      const SizedBox(height: 24),

                      // Conversion preview
                      if (_selectedPoints > 0)
                        _buildConversionPreview(config, theme, l10n),
                      
                      if (_selectedPoints > 0)
                        const SizedBox(height: 24),

                      // Redeem button
                      _buildRedeemButton(balance, config, theme, l10n),
                    ] else ...[
                      _buildInsufficientBalanceCard(
                        balance,
                        minRedemption,
                        theme,
                        l10n,
                      ),
                    ],
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text('${l10n.error}: $error'),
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
    int balance,
    dynamic config,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Card(
      elevation: 2,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              l10n.currentBalance,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.stars,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  balance.toString(),
                  style: theme.textTheme.displayMedium?.copyWith(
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
          ],
        ),
      ),
    );
  }

  /// Build redemption info card
  Widget _buildRedemptionInfoCard(
    dynamic config,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  l10n.redemptionInfo ?? 'Redemption Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(
              Icons.check_circle,
              l10n.minRedemption,
              '${config.minRedemptionPoints} ${l10n.points}',
              theme,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.calculate,
              l10n.conversionRate ?? 'Conversion Rate',
              '${config.pointsPerCurrency} ${l10n.points} = 1 ${config.currencySymbol}',
              theme,
            ),
          ],
        ),
      ),
    );
  }

  /// Build info row
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    ThemeData theme,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Build points selection
  Widget _buildPointsSelection(
    int balance,
    dynamic config,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final minRedemption = config.minRedemptionPoints;
    
    // Generate redemption options (multiples of 500)
    final options = <int>[];
    for (int i = minRedemption; i <= balance && i <= 10000; i += 500) {
      options.add(i);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.selectAmount ?? 'Select Amount',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((points) {
            final isSelected = _selectedPoints == points;
            return ChoiceChip(
              label: Text('$points'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedPoints = selected ? points : 0;
                });
              },
              selectedColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : null,
                fontWeight: FontWeight.bold,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Build conversion preview
  Widget _buildConversionPreview(
    dynamic config,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final currencyValue = config.pointsToCurrency(_selectedPoints);

    return Card(
      elevation: 2,
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.youWillReceive ?? 'You will receive',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${currencyValue.toStringAsFixed(2)} ${config.currencySymbol}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.arrow_forward,
              color: Colors.green.shade700,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }

  /// Build redeem button
  Widget _buildRedeemButton(
    int balance,
    dynamic config,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final isValid = _selectedPoints > 0 && 
                     _selectedPoints >= config.minRedemptionPoints &&
                     _selectedPoints <= balance;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isValid && !_isLoading ? _redeemPoints : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                l10n.confirmRedemption ?? 'Confirm Redemption',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  /// Build insufficient balance card
  Widget _buildInsufficientBalanceCard(
    int balance,
    int minRedemption,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final needed = minRedemption - balance;

    return Card(
      elevation: 2,
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              Icons.warning_amber,
              size: 64,
              color: Colors.orange.shade700,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.insufficientPoints,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.needMorePoints ?? 'You need'} $needed ${l10n.morePoints ?? 'more points'}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.orange.shade800,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.go('/');
              },
              child: Text(l10n.continueShopping),
            ),
          ],
        ),
      ),
    );
  }
}
