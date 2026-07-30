import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/configuration_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../providers/cart_provider.dart';

/// Checkout screen with address editing, order summary, and validation
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  bool _isLoading = false;
  bool _isEditingAddress = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  /// Validate order before confirming
  String? _validateOrder(int totalPriceCents, int totalQuantity, int minOrderValueCents, int maxItemsPerOrder) {
    if (_addressController.text.trim().isEmpty) {
      return AppLocalizations.of(context)!.addressRequired;
    }

    if (totalPriceCents < minOrderValueCents) {
      final minValue = minOrderValueCents / 100.0;
      return '${AppLocalizations.of(context)!.minOrderNotMet} (${minValue.toStringAsFixed(2)} ${AppLocalizations.of(context)!.currency})';
    }

    if (totalQuantity > maxItemsPerOrder) {
      return AppLocalizations.of(context)!.maxItemsExceeded(maxItemsPerOrder);
    }

    return null;
  }

  /// Confirm order and navigate to confirmation screen
  Future<void> _confirmOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final userProfileAsync = ref.read(currentUserProfileProvider);
    final user = userProfileAsync.value;

    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.error)),
        );
      }
      return;
    }

    final cartItems = ref.read(cartProvider);
    final deliveryAddress = _addressController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      // Create order using repository
      final createOrderFn = ref.read(createOrderProvider);
      final orderId = await createOrderFn(
        userId: user.uid,
        cartItems: cartItems,
        deliveryAddress: deliveryAddress,
      );

      // Clear cart after successful order creation
      await ref.read(cartProvider.notifier).clearCart();

      // Navigate to order confirmation screen
      if (mounted) {
        context.go('/order-confirmation/$orderId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.orderCreationFailed),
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

    // Watch providers
    final userProfileAsync = ref.watch(currentUserProfileProvider);
    final cartItems = ref.watch(cartProvider);
    final totalPriceCents = ref.watch(cartTotalPriceProvider);
    final totalPoints = ref.watch(cartTotalPointsProvider);
    final totalQuantity = ref.watch(cartItemCountProvider);
    final configAsync = ref.watch(configurationProvider);

    // Pre-fill address when user profile loads
    userProfileAsync.whenData((user) {
      if (user != null && _addressController.text.isEmpty) {
        _addressController.text = user.primaryAddress;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.checkoutTitle),
        elevation: 0,
      ),
      body: userProfileAsync.when(
        data: (user) {
          if (user == null) {
            return Center(child: Text(l10n.error));
          }

          return configAsync.when(
            data: (config) {
              // Validate order
              final validationError = _validateOrder(
                totalPriceCents,
                totalQuantity,
                config.minOrderValueCents,
                config.maxItemsPerOrder,
              );
              final isOrderValid = validationError == null;

              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // ===== ADDRESS SECTION =====
                    _buildSectionHeader(l10n.deliveryAddress, theme),
                    const SizedBox(height: 12),
                    _buildAddressCard(user.primaryAddress, theme, l10n),
                    const SizedBox(height: 24),

                    // ===== ORDER SUMMARY SECTION =====
                    _buildSectionHeader(l10n.orderSummary, theme),
                    const SizedBox(height: 12),
                    _buildOrderSummaryCard(cartItems, totalPriceCents, totalPoints, totalQuantity, config, theme, l10n),
                    const SizedBox(height: 24),

                    // ===== VALIDATION WARNING =====
                    if (!isOrderValid)
                      _buildValidationWarning(validationError!, theme),
                    
                    if (!isOrderValid)
                      const SizedBox(height: 24),

                    // ===== CONFIRM ORDER BUTTON =====
                    _buildConfirmButton(isOrderValid, l10n),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.error),
                  const SizedBox(height: 8),
                  Text(error.toString(), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('${l10n.error}: $error')),
      ),
    );
  }

  /// Build section header
  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  /// Build address card with edit functionality
  Widget _buildAddressCard(String originalAddress, ThemeData theme, AppLocalizations l10n) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.location_on, color: theme.colorScheme.primary),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _isEditingAddress = !_isEditingAddress;
                      if (!_isEditingAddress) {
                        // Reset address when canceling edit
                        if (_addressController.text.trim().isEmpty) {
                          _addressController.text = originalAddress;
                        }
                      }
                    });
                  },
                  icon: Icon(_isEditingAddress ? Icons.close : Icons.edit),
                  label: Text(_isEditingAddress ? l10n.cancel : l10n.editAddress),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isEditingAddress)
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: l10n.address,
                  hintText: l10n.address,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_city),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.addressRequired;
                  }
                  return null;
                },
              )
            else
              Text(
                _addressController.text.isNotEmpty
                    ? _addressController.text
                    : originalAddress,
                style: theme.textTheme.bodyLarge,
              ),
          ],
        ),
      ),
    );
  }

  /// Build order summary card
  Widget _buildOrderSummaryCard(
    List cartItems,
    int totalPriceCents,
    int totalPoints,
    int totalQuantity,
    dynamic config,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final totalPrice = totalPriceCents / 100.0;
    final currencySymbol = config.currencySymbol ?? 'أ.م';

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Items list
            ...cartItems.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  // Product image
                  if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.imageUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 50,
                          height: 50,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.shopping_bag),
                    ),
                  const SizedBox(width: 12),
                  // Product details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productNameSnapshot,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.quantity}: ${item.quantity} × ${(item.unitPriceCents / 100.0).toStringAsFixed(2)} $currencySymbol',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Item total
                  Text(
                    '${(item.totalPriceCents / 100.0).toStringAsFixed(2)} $currencySymbol',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )),
            
            const Divider(height: 24, thickness: 1),

            // Total items
            _buildSummaryRow(
              l10n.totalItems(totalQuantity),
              '',
              theme,
              isBold: false,
            ),
            const SizedBox(height: 8),

            // Total price
            _buildSummaryRow(
              l10n.total,
              '${totalPrice.toStringAsFixed(2)} $currencySymbol',
              theme,
              isBold: true,
              isTotal: true,
            ),
            const SizedBox(height: 8),

            // Points to earn
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.stars,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.pointsWillEarn(totalPoints),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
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

  /// Build summary row
  Widget _buildSummaryRow(String label, String value, ThemeData theme, {bool isBold = false, bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 18 : null,
          ),
        ),
        if (value.isNotEmpty)
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : null,
              color: isTotal ? theme.colorScheme.primary : null,
            ),
          ),
      ],
    );
  }

  /// Build validation warning
  Widget _buildValidationWarning(String message, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.orange.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.orange.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build confirm order button
  Widget _buildConfirmButton(bool isEnabled, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isEnabled && !_isLoading ? _confirmOrder : null,
        style: ElevatedButton.styleFrom(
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
                l10n.confirmOrder,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
