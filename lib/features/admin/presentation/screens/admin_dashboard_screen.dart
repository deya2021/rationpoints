import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Admin Dashboard Main Screen
/// Central hub for admin operations with navigation to all admin features
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final userProfileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard ?? 'Admin Dashboard'),
        elevation: 2,
        actions: [
          // User info
          userProfileAsync.when(
            data: (user) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  user?.fullName ?? '',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
          ),
        ],
      ),
      body: userProfileAsync.when(
        data: (user) {
          // Verify user is admin
          if (user == null || !(user.isAdmin ?? false)) {
            return _buildUnauthorizedView(context, theme, l10n);
          }

          return _buildAdminDashboard(context, theme, l10n);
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

  /// Build unauthorized view for non-admin users
  Widget _buildUnauthorizedView(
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
              Icons.admin_panel_settings_outlined,
              size: 96,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.accessDenied ?? 'Access Denied',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.adminAccessRequired ?? 'Admin access required',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                context.go('/');
              },
              child: Text(l10n.home),
            ),
          ],
        ),
      ),
    );
  }

  /// Build main admin dashboard with feature cards
  Widget _buildAdminDashboard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome header
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.welcomeAdmin ?? 'Welcome, Administrator',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.adminDashboardSubtitle ??
                              'Manage products, orders, and users',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Admin features grid
          Text(
            l10n.adminFeatures ?? 'Admin Features',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Feature cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              _buildFeatureCard(
                context,
                theme,
                l10n,
                icon: Icons.inventory_2,
                title: l10n.productManagement ?? 'Product Management',
                subtitle: l10n.manageProducts ?? 'Manage products',
                color: Colors.blue,
                onTap: () {
                  context.push('/admin/products');
                },
              ),
              _buildFeatureCard(
                context,
                theme,
                l10n,
                icon: Icons.shopping_bag,
                title: l10n.orderMonitoring ?? 'Order Monitoring',
                subtitle: l10n.manageOrders ?? 'Manage orders',
                color: Colors.orange,
                onTap: () {
                  context.push('/admin/orders');
                },
              ),
              _buildFeatureCard(
                context,
                theme,
                l10n,
                icon: Icons.people,
                title: l10n.userManagement ?? 'User Management',
                subtitle: l10n.manageUsers ?? 'Manage users',
                color: Colors.green,
                onTap: () {
                  context.push('/admin/users');
                },
              ),
              _buildFeatureCard(
                context,
                theme,
                l10n,
                icon: Icons.analytics,
                title: l10n.analytics ?? 'Analytics & Reports',
                subtitle: l10n.viewAnalytics ?? 'View insights',
                color: Colors.teal,
                onTap: () {
                  context.push('/admin/analytics');
                },
              ),
              _buildFeatureCard(
                context,
                theme,
                l10n,
                icon: Icons.settings,
                title: l10n.appConfiguration ?? 'App Configuration',
                subtitle: l10n.manageConfig ?? 'Manage configuration',
                color: Colors.purple,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.comingSoon ?? 'Coming soon',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build feature card widget
  Widget _buildFeatureCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
