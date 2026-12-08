import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/core/widgets/product_image.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/admin/widgets/product_editor_dialog.dart';
import 'package:clothify/features/admin/widgets/variant_editor_dialog.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/**
 * Admin product and variant inventory management tab View bound to [AdminViewModel].
 */
class AdminCatalogTab extends ConsumerStatefulWidget {
  /**
   * Creates an [AdminCatalogTab].
   */
  const AdminCatalogTab({super.key});

  @override
  ConsumerState<AdminCatalogTab> createState() => _AdminCatalogTabState();
}

class _AdminCatalogTabState extends ConsumerState<AdminCatalogTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(catalogProductsProvider);
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final horizontalPad = isWide ? AppSpacing.lg : AppSpacing.md;
        final allProducts = productsAsync.valueOrNull ?? const <Product>[];
        final needle = _query.trim().toLowerCase();
        final filtered = needle.isEmpty
            ? allProducts
            : allProducts
                .where(
                  (p) =>
                      p.title.toLowerCase().contains(needle) ||
                      p.category.label.toLowerCase().contains(needle),
                )
                .toList();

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
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Products & Inventory',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${filtered.length} product(s)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isWide) ...[
                    SizedBox(
                      width: 240,
                      child: TextField(
                        key: const ValueKey('admin-catalog-search'),
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Search products...',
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
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  FilledButton.icon(
                    key: const ValueKey('admin-add-product'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => showDialog<bool>(
                      context: context,
                      builder: (_) => const ProductEditorDialog(),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Product'),
                  ),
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
                        icon: Icons.inventory_2_outlined,
                        title: 'No matching products',
                        subtitle: 'Adjust your search or add a new product.',
                      );
                    }

                    if (!isWide) {
                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) =>
                            _AdminProductCard(product: filtered[index]),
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
                                  flex: 3,
                                  child: _CatalogHeader('Product'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _CatalogHeader('Category & Price'),
                                ),
                                Expanded(
                                  flex: 5,
                                  child: _CatalogHeader('Variants & Stock'),
                                ),
                                SizedBox(
                                  width: 96,
                                  child: _CatalogHeader('Actions'),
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
                              itemBuilder: (context, index) =>
                                  _AdminProductTableRow(
                                product: filtered[index],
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

class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader(this.text);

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

class _AdminProductTableRow extends ConsumerWidget {
  const _AdminProductTableRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ProductImage(
                    imageUrl: product.imageUrl,
                    borderRadius: BorderRadius.circular(10),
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
                      if (product.description.isNotEmpty)
                        Text(
                          product.description,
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
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currency.format(product.price),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product.category.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 5,
            child: _VariantWrap(product: product),
          ),
          SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  key: ValueKey('admin-edit-product-${product.productId}'),
                  tooltip: 'Edit product',
                  onPressed: () => showDialog<bool>(
                    context: context,
                    builder: (_) =>
                        ProductEditorDialog(existingProduct: product),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: ValueKey('admin-delete-product-${product.productId}'),
                  tooltip: 'Delete product',
                  onPressed: () => ref
                      .read(adminViewModelProvider.notifier)
                      .deleteProduct(product.productId),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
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

class _AdminProductCard extends ConsumerWidget {
  const _AdminProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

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
                        '${product.category.label} • ${currency.format(product.price)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey('admin-edit-product-${product.productId}'),
                  tooltip: 'Edit product',
                  onPressed: () => showDialog<bool>(
                    context: context,
                    builder: (_) =>
                        ProductEditorDialog(existingProduct: product),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: ValueKey('admin-delete-product-${product.productId}'),
                  tooltip: 'Delete product',
                  onPressed: () => ref
                      .read(adminViewModelProvider.notifier)
                      .deleteProduct(product.productId),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            _VariantWrap(product: product),
          ],
        ),
      ),
    );
  }
}

class _VariantWrap extends StatelessWidget {
  const _VariantWrap({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        ...product.variants.map((variant) {
          final isOut = variant.stockQty == 0;
          final isLow = !isOut && variant.stockQty <= 5;
          final tint = isOut
              ? theme.colorScheme.error.withValues(alpha: 0.1)
              : isLow
                  ? theme.colorScheme.secondary.withValues(alpha: 0.12)
                  : null;
          return ActionChip(
            key: ValueKey('admin-variant-${variant.variantId}'),
            backgroundColor: tint,
            label: Text(
              '${variant.size.label} ${variant.color}: ${variant.stockQty}',
            ),
            onPressed: () => showDialog<bool>(
              context: context,
              builder: (_) => VariantEditorDialog(
                productId: product.productId,
                productTitle: product.title,
                existingVariant: variant,
              ),
            ),
          );
        }),
        ActionChip(
          key: ValueKey('admin-add-variant-${product.productId}'),
          avatar: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Add Variant'),
          onPressed: () => showDialog<bool>(
            context: context,
            builder: (_) => VariantEditorDialog(
              productId: product.productId,
              productTitle: product.title,
            ),
          ),
        ),
      ],
    );
  }
}
