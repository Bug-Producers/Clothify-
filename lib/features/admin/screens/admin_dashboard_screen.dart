import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/models/admin_metrics.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/admin/widgets/admin_catalog_tab.dart';
import 'package:clothify/features/admin/widgets/admin_categories_tab.dart';
import 'package:clothify/features/admin/widgets/admin_orders_tab.dart';
import 'package:clothify/features/admin/widgets/admin_overview_tab.dart';
import 'package:clothify/features/admin/widgets/admin_stock_tab.dart';
import 'package:clothify/features/admin/widgets/admin_users_tab.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Role-protected Admin Dashboard View bound to [AdminViewModel] with a
 * desktop-first sidebar console and compact narrow fallback for store KPIs,
 * order fulfillment, catalog SKUs, and user role management.
 */
class AdminDashboardScreen extends ConsumerStatefulWidget {
  /**
   * Creates an [AdminDashboardScreen].
   */
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedIndex = 0;

  static const _sectionTitles = <String>[
    'Store Overview',
    'Order Management',
    'Catalog & Inventory',
    'Stock Management',
    'Category Management',
    'User Directory',
  ];

  Widget _buildActiveSection() {
    return switch (_selectedIndex) {
      0 => const AdminOverviewTab(),
      1 => const AdminOrdersTab(),
      2 => const AdminCatalogTab(),
      3 => const AdminStockTab(),
      4 => const AdminCategoriesTab(),
      5 => const AdminUsersTab(),
      _ => const AdminOverviewTab(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ref.watch(adminOrdersRealtimeProvider);
    final metrics = ref.watch(adminMetricsProvider).valueOrNull;
    final usersCount = ref.watch(adminUsersProvider).valueOrNull?.length;
    final categoriesCount = ref.watch(categoriesProvider).valueOrNull?.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          final sidebarWidth = constraints.maxWidth >= 1100 ? 248.0 : 216.0;
          return Scaffold(
            body: Row(
              children: [
                _DesktopSidebar(
                  width: sidebarWidth,
                  selectedIndex: _selectedIndex,
                  onSelect: (index) => setState(() => _selectedIndex = index),
                  metrics: metrics,
                  usersCount: usersCount,
                  categoriesCount: categoriesCount,
                ),
                Expanded(
                  child: Column(
                    children: [
                      _DesktopTopBar(
                        title: _sectionTitles[_selectedIndex],
                        onRefresh: () => ref
                            .read(adminViewModelProvider.notifier)
                            .refreshAll(),
                        onLogout: () =>
                            ref.read(authViewModelProvider.notifier).logout(),
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1360),
                            child: _buildActiveSection(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Dashboard'),
            actions: [
              IconButton(
                key: const ValueKey('admin-refresh-all'),
                tooltip: 'Refresh data',
                onPressed: () =>
                    ref.read(adminViewModelProvider.notifier).refreshAll(),
                icon: const Icon(Icons.refresh_rounded),
              ),
              IconButton(
                key: const ValueKey('admin-logout'),
                tooltip: 'Sign out',
                onPressed: () =>
                    ref.read(authViewModelProvider.notifier).logout(),
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
          ),
          body: _buildActiveSection(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            indicatorColor: theme.colorScheme.secondaryContainer,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics_rounded),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: 'Catalog',
              ),
              NavigationDestination(
                icon: Icon(Icons.warehouse_outlined),
                selectedIcon: Icon(Icons.warehouse_rounded),
                label: 'Stock',
              ),
              NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category_rounded),
                label: 'Categories',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline_rounded),
                selectedIcon: Icon(Icons.people_rounded),
                label: 'Users',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopSidebar extends ConsumerWidget {
  const _DesktopSidebar({
    required this.width,
    required this.selectedIndex,
    required this.onSelect,
    required this.metrics,
    required this.usersCount,
    required this.categoriesCount,
  });

  final double width;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final AdminMetrics? metrics;
  final int? usersCount;
  final int? categoriesCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentUser = ref.watch(currentUserProvider);
    final alertSkus =
        (metrics?.lowStockVariants ?? 0) + (metrics?.outOfStockVariants ?? 0);
    final navItems = [
      (
        key: const ValueKey('admin-nav-overview'),
        label: 'Overview',
        icon: Icons.analytics_outlined,
        activeIcon: Icons.analytics_rounded,
        badge: null as int?,
      ),
      (
        key: const ValueKey('admin-nav-orders'),
        label: 'Orders',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        badge: (metrics?.pendingOrders ?? 0) > 0 ? metrics!.pendingOrders : null,
      ),
      (
        key: const ValueKey('admin-nav-catalog'),
        label: 'Catalog',
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
        badge: metrics?.totalProducts,
      ),
      (
        key: const ValueKey('admin-nav-stock'),
        label: 'Stock',
        icon: Icons.warehouse_outlined,
        activeIcon: Icons.warehouse_rounded,
        badge: alertSkus > 0 ? alertSkus : null,
      ),
      (
        key: const ValueKey('admin-nav-categories'),
        label: 'Categories',
        icon: Icons.category_outlined,
        activeIcon: Icons.category_rounded,
        badge: categoriesCount,
      ),
      (
        key: const ValueKey('admin-nav-users'),
        label: 'Users',
        icon: Icons.people_outline_rounded,
        activeIcon: Icons.people_rounded,
        badge: usersCount,
      ),
    ];

    final displayName = (currentUser?.fullName.isNotEmpty ?? false)
        ? currentUser!.fullName
        : 'Store Admin';
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'A';

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.checkroom_rounded,
                    size: 22,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CLOTHIFY',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.5,
                        ),
                      ),
                      Text(
                        'Admin Dashboard',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Column(
              children: [
                for (var i = 0; i < navItems.length; i++) ...[
                  _SidebarNavButton(
                    itemKey: navItems[i].key,
                    label: navItems[i].label,
                    icon: selectedIndex == i
                        ? navItems[i].activeIcon
                        : navItems[i].icon,
                    selected: selectedIndex == i,
                    badgeCount: navItems[i].badge,
                    onTap: () => onSelect(i),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                ],
              ],
            ),
          ),
          const Spacer(),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  child: Text(
                    initial,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        currentUser?.email ?? 'Administrator',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavButton extends StatelessWidget {
  const _SidebarNavButton({
    required this.itemKey,
    required this.label,
    required this.icon,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final Key itemKey;
  final String label;
  final IconData icon;
  final bool selected;
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = selected
        ? theme.colorScheme.onSecondaryContainer
        : theme.colorScheme.onSurfaceVariant;

    return Material(
      color: selected
          ? theme.colorScheme.secondaryContainer
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: itemKey,
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (badgeCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.surface.withValues(alpha: 0.75)
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({
    required this.title,
    required this.onRefresh,
    required this.onLogout,
  });

  final String title;
  final VoidCallback onRefresh;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          OutlinedButton.icon(
            key: const ValueKey('admin-refresh-all'),
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Refresh'),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            key: const ValueKey('admin-logout'),
            tooltip: 'Sign out',
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
