import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/core/widgets/product_image.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/admin/widgets/variant_editor_dialog.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Row model pairing a parent [Product] with one of its [ProductVariant] SKUs.
 */
class _SkuInventoryRow {
  const _SkuInventoryRow({
    required this.product,
    required this.variant,
  });

  final Product product;
  final ProductVariant variant;
}

/**
 * Admin Stock Management console View bound to [AdminViewModel] and
 * [adminStockFilterProvider] for SKU-level inventory monitoring and restocking.
 */
class AdminStockTab extends ConsumerStatefulWidget {
  /**
   * Creates an [AdminStockTab].
   */
  const AdminStockTab({super.key});

  @override
  ConsumerState<AdminStockTab> createState() => _AdminStockTabState();
}

class _AdminStockTabState extends ConsumerState<AdminStockTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _adjustStock(
    BuildContext context,
    String variantId,
    int delta,
  ) async {
    final ok = await ref
        .read(adminViewModelProvider.notifier)
        .adjustVariantStock(variantId: variantId, delta: delta);
    if (!context.mounted || ok) return;
    final err = ref.read(adminViewModelProvider).error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err?.toString() ?? 'Could not adjust stock.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(catalogProductsProvider);
    final activeFilter = ref.watch(adminStockFilterProvider);
    final busy = ref.watch(adminViewModelProvider).isLoading;
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final horizontalPad = isWide ? AppSpacing.lg : AppSpacing.md;
        final products = productsAsync.valueOrNull ?? const <Product>[];

        final allRows = <_SkuInventoryRow>[
          for (final product in products)
            for (final variant in product.variants)
              _SkuInventoryRow(product: product, variant: variant),
        ]..sort((a, b) {
            final stockCmp = a.variant.stockQty.compareTo(b.variant.stockQty);
            if (stockCmp != 0) return stockCmp;
            final titleCmp = a.product.title.compareTo(b.product.title);
            if (titleCmp != 0) return titleCmp;
            return a.variant.size.index.compareTo(b.variant.size.index);
          });

        final totalUnits = allRows.fold<int>(
          0,
          (sum, row) => sum + row.variant.stockQty,
        );
        final lowStockCount = allRows
            .where((r) => r.variant.stockQty > 0 && r.variant.stockQty <= 5)
            .length;
        final outOfStockCount =
            allRows.where((r) => r.variant.stockQty == 0).length;

        final needle = _query.trim().toLowerCase();
        final filtered = allRows.where((row) {
          final qty = row.variant.stockQty;
          final matchesStatus = switch (activeFilter) {
            AdminStockFilter.all => true,
            AdminStockFilter.lowStock => qty > 0 && qty <= 5,
            AdminStockFilter.outOfStock => qty == 0,
            AdminStockFilter.inStock => qty > 5,
          };
          if (!matchesStatus) return false;
          if (needle.isEmpty) return true;
          return row.product.title.toLowerCase().contains(needle) ||
              row.product.category.label.toLowerCase().contains(needle) ||
              row.variant.color.toLowerCase().contains(needle) ||
              row.variant.size.label.toLowerCase().contains(needle);
        }).toList();

        return Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPad,
            AppSpacing.md,
            horizontalPad,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StockSummaryStrip(
                totalSkus: allRows.length,
                totalUnits: totalUnits,
                lowStockCount: lowStockCount,
                outOfStockCount: outOfStockCount,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final filter in AdminStockFilter.values)
                          FilterChip(
                            key: ValueKey('admin-stock-filter-${filter.name}'),
                            label: Text(filter.label),
                            selected: activeFilter == filter,
                            onSelected: (_) => ref
                                .read(adminStockFilterProvider.notifier)
                                .setFilter(filter),
                          ),
                      ],
                    ),
                  ),
                  if (isWide) ...[
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(
                      width: 240,
                      child: TextField(
                        key: const ValueKey('admin-stock-search'),
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Search SKU, color, product...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close_rounded, size: 16),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: productsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => AppErrorView(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(catalogProductsProvider),
                  ),
                  data: (_) {
                    if (filtered.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.warehouse_outlined,
                        title: 'No matching inventory SKUs',
                        subtitle: 'Try another stock status filter or search.',
                      );
                    }

                    if (!isWide) {
                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) => _StockMobileCard(
                          row: filtered[index],
                          busy: busy,
                          onAdjust: (delta) => _adjustStock(
                            context,
                            filtered[index].variant.variantId,
                            delta,
                          ),
                        ),
                      );
                    }

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Container(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 12,
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: _StockTableHeader('Product'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _StockTableHeader('SKU Variant'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _StockTableHeader('Health'),
                                ),
                                SizedBox(
                                  width: 88,
                                  child: _StockTableHeader('Available'),
                                ),
                                SizedBox(
                                  width: 248,
                                  child: _StockTableHeader('Quick Restock'),
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: theme.colorScheme.outline
                                .withValues(alpha: 0.35),
                          ),
                          Expanded(
                            child: ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.25),
                              ),
                              itemBuilder: (context, index) => _StockTableRow(
                                row: filtered[index],
                                busy: busy,
                                onAdjust: (delta) => _adjustStock(
                                  context,
                                  filtered[index].variant.variantId,
                                  delta,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StockSummaryStrip extends StatelessWidget {
  const _StockSummaryStrip({
    required this.totalSkus,
    required this.totalUnits,
    required this.lowStockCount,
    required this.outOfStockCount,
  });

  final int totalSkus;
  final int totalUnits;
  final int lowStockCount;
  final int outOfStockCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 780 ? 4 : 2;
        final tiles = [
          (
            label: 'Total SKUs',
            value: '$totalSkus',
            color: theme.colorScheme.primary,
          ),
          (
            label: 'Units in Inventory',
            value: '$totalUnits',
            color: theme.colorScheme.secondary,
          ),
          (
            label: 'Low Stock SKUs',
            value: '$lowStockCount',
            color: theme.colorScheme.secondary,
          ),
          (
            label: 'Depleted SKUs',
            value: '$outOfStockCount',
            color: outOfStockCount > 0
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
        ];

        const spacing = AppSpacing.sm;
        final itemWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: tiles
              .map(
                (t) => SizedBox(
                  width: itemWidth,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.value,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: t.color,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _StockTableHeader extends StatelessWidget {
  const _StockTableHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _StockTableRow extends StatelessWidget {
  const _StockTableRow({
    required this.row,
    required this.busy,
    required this.onAdjust,
  });

  final _SkuInventoryRow row;
  final bool busy;
  final ValueChanged<int> onAdjust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variant = row.variant;
    final product = row.product;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                SizedBox(
                  width: 42,
                  height: 42,
                  child: ProductImage(
                    imageUrl: product.imageUrl,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        product.category.label,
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
          Expanded(
            flex: 2,
            child: Text(
              '${variant.size.label} • ${variant.color}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _StockStatusBadge(stockQty: variant.stockQty),
            ),
          ),
          SizedBox(
            width: 88,
            child: Text(
              '${variant.stockQty}',
              key: ValueKey('admin-stock-qty-${variant.variantId}'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          SizedBox(
            width: 248,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton.outlined(
                  key: ValueKey('admin-stock-dec-${variant.variantId}'),
                  tooltip: 'Decrease by 1',
                  visualDensity: VisualDensity.compact,
                  onPressed: busy || variant.stockQty == 0
                      ? null
                      : () => onAdjust(-1),
                  icon: const Icon(Icons.remove_rounded, size: 16),
                ),
                const SizedBox(width: 4),
                IconButton.outlined(
                  key: ValueKey('admin-stock-inc-${variant.variantId}'),
                  tooltip: 'Increase by 1',
                  visualDensity: VisualDensity.compact,
                  onPressed: busy ? null : () => onAdjust(1),
                  icon: const Icon(Icons.add_rounded, size: 16),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  key: ValueKey('admin-stock-restock-${variant.variantId}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: busy ? null : () => onAdjust(10),
                  child: const Text('+10'),
                ),
                const SizedBox(width: 4),
                IconButton(
                  key: ValueKey('admin-stock-edit-${variant.variantId}'),
                  tooltip: 'Edit exact stock',
                  onPressed: () => showDialog<bool>(
                    context: context,
                    builder: (_) => VariantEditorDialog(
                      productId: product.productId,
                      productTitle: product.title,
                      existingVariant: variant,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StockMobileCard extends StatelessWidget {
  const _StockMobileCard({
    required this.row,
    required this.busy,
    required this.onAdjust,
  });

  final _SkuInventoryRow row;
  final bool busy;
  final ValueChanged<int> onAdjust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = row.product;
    final variant = row.variant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${product.category.label} • ${variant.size.label} ${variant.color}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StockStatusBadge(stockQty: variant.stockQty),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  'Qty: ${variant.stockQty}',
                  key: ValueKey('admin-stock-qty-${variant.variantId}'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton.outlined(
                  key: ValueKey('admin-stock-dec-${variant.variantId}'),
                  visualDensity: VisualDensity.compact,
                  onPressed: busy || variant.stockQty == 0
                      ? null
                      : () => onAdjust(-1),
                  icon: const Icon(Icons.remove_rounded, size: 16),
                ),
                const SizedBox(width: 4),
                IconButton.outlined(
                  key: ValueKey('admin-stock-inc-${variant.variantId}'),
                  visualDensity: VisualDensity.compact,
                  onPressed: busy ? null : () => onAdjust(1),
                  icon: const Icon(Icons.add_rounded, size: 16),
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  key: ValueKey('admin-stock-restock-${variant.variantId}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: busy ? null : () => onAdjust(10),
                  child: const Text('+10'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StockStatusBadge extends StatelessWidget {
  const _StockStatusBadge({required this.stockQty});

  final int stockQty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color) = stockQty == 0
        ? ('Out of Stock', theme.colorScheme.error)
        : stockQty <= 5
            ? ('Low Stock', theme.colorScheme.secondary)
            : ('Healthy', Colors.teal);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
