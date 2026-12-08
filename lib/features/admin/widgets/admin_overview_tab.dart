import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/admin_metrics.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/**
 * Admin KPI overview, recent orders summary, and low/out-of-stock alert View.
 */
class AdminOverviewTab extends ConsumerWidget {
  const AdminOverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(adminMetricsProvider);
    final productsAsync = ref.watch(catalogProductsProvider);
    final ordersAsync = ref.watch(adminOrdersProvider);

    return metricsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AppErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(adminMetricsProvider),
      ),
      data: (metrics) {
        final products = productsAsync.valueOrNull ?? const <Product>[];
        final orders = ordersAsync.valueOrNull ?? const <Order>[];

        return RefreshIndicator(
          onRefresh: () async =>
              ref.read(adminViewModelProvider.notifier).refreshAll(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 920;
              final pagePadding =
                  isDesktop ? AppSpacing.lg : AppSpacing.md;

              return ListView(
                padding: EdgeInsets.all(pagePadding),
                children: [
                  _MetricsGrid(metrics: metrics),
                  const SizedBox(height: AppSpacing.lg),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _RecentOrdersPanel(orders: orders),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 2,
                          child: _LowStockPanel(products: products),
                        ),
                      ],
                    )
                  else ...[
                    _RecentOrdersPanel(orders: orders),
                    const SizedBox(height: AppSpacing.md),
                    _LowStockPanel(products: products),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.metrics});

  final AdminMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final cards = [
      (
        label: 'Revenue',
        value: currency.format(metrics.totalRevenue),
        caption: 'Delivered & active',
        icon: Icons.payments_outlined,
        isAlert: false,
      ),
      (
        label: 'Total Orders',
        value: '${metrics.totalOrders}',
        caption: '${metrics.pendingOrders} pending',
        icon: Icons.receipt_long_outlined,
        isAlert: false,
      ),
      (
        label: 'Customers',
        value: '${metrics.totalCustomers}',
        caption: 'Registered accounts',
        icon: Icons.people_outline_rounded,
        isAlert: false,
      ),
      (
        label: 'Products',
        value: '${metrics.totalProducts}',
        caption: 'Active catalog items',
        icon: Icons.checkroom_rounded,
        isAlert: false,
      ),
      (
        label: 'Low Stock',
        value: '${metrics.lowStockVariants}',
        caption: '5 or fewer left',
        icon: Icons.inventory_2_outlined,
        isAlert: metrics.lowStockVariants > 0,
      ),
      (
        label: 'Out of Stock',
        value: '${metrics.outOfStockVariants}',
        caption: 'Needs restock',
        icon: Icons.warning_amber_rounded,
        isAlert: metrics.outOfStockVariants > 0,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1080
            ? 6
            : constraints.maxWidth >= 680
                ? 3
                : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            mainAxisExtent: 108,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final item = cards[index];
            return _KpiCard(
              label: item.label,
              value: item.value,
              caption: item.caption,
              icon: item.icon,
              isAlert: item.isAlert,
            );
          },
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.isAlert,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent =
        isAlert ? theme.colorScheme.error : theme.colorScheme.secondary;
    final tint = isAlert
        ? theme.colorScheme.error.withValues(alpha: 0.12)
        : theme.colorScheme.secondaryContainer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: accent),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentOrdersPanel extends StatelessWidget {
  const _RecentOrdersPanel({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final dateFmt = DateFormat.MMMd().add_jm();
    final recent = orders.take(6).toList();

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Text(
                  'Recent Orders',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${orders.length} total',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.35),
          ),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'No orders have been placed yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < recent.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recent[i].trackingId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            '${dateFmt.format(recent[i].orderDate)} • '
                            '${recent[i].items.length} item(s)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      currency.format(recent[i].getTotal()),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _StatusBadge(status: recent[i].status),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      OrderStatus.delivered => theme.colorScheme.tertiary,
      OrderStatus.cancelled => theme.colorScheme.error,
      OrderStatus.shipped || OrderStatus.confirmed => theme.colorScheme.secondary,
      OrderStatus.pending => theme.colorScheme.onSurfaceVariant,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LowStockPanel extends StatelessWidget {
  const _LowStockPanel({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alerts = <({String title, String sku, int stock})>[];
    for (final product in products) {
      for (final variant in product.variants) {
        if (variant.stockQty <= 5) {
          alerts.add((
            title: product.title,
            sku: '${variant.size.label} • ${variant.color}',
            stock: variant.stockQty,
          ));
        }
      }
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Low & Out of Stock Items',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: alerts.isEmpty
                        ? theme.colorScheme.surfaceContainerHighest
                        : theme.colorScheme.secondary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${alerts.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: alerts.isEmpty
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.35),
          ),
          if (alerts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'All variants are well stocked.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < alerts.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                ),
              _StockAlertRow(alert: alerts[i]),
            ],
        ],
      ),
    );
  }
}

class _StockAlertRow extends StatelessWidget {
  const _StockAlertRow({required this.alert});

  final ({String title, String sku, int stock}) alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOut = alert.stock == 0;
    final badgeColor =
        isOut ? theme.colorScheme.error : theme.colorScheme.secondary;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  alert.sku,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isOut ? 'Out of stock' : '${alert.stock} left',
              style: theme.textTheme.labelSmall?.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
