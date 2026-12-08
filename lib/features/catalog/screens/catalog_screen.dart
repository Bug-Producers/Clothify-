import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:clothify/features/catalog/widgets/filter_bottom_sheet.dart';
import 'package:clothify/features/catalog/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/**
 * Apparel catalog browsing, search, and category/price/size filtering View
 * bound to [CatalogFilterViewModel] (Use Case F2).
 */
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    final currentFilter = ref.read(catalogFilterViewModelProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterBottomSheet(
        initialFilter: currentFilter,
        onApply: ({minPrice, maxPrice, size}) {
          ref.read(catalogFilterViewModelProvider.notifier).setPriceAndSize(
                minPrice: minPrice,
                maxPrice: maxPrice,
                size: size,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(catalogFilterViewModelProvider);
    final productsAsync = ref.watch(catalogProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clothify'),
        actions: [
          IconButton(
            key: const ValueKey('open-filter-sheet'),
            onPressed: _openFilterSheet,
            tooltip: 'Filter by price & size',
            icon: Badge(
              isLabelVisible:
                  filter.minPrice != null ||
                  filter.maxPrice != null ||
                  filter.size != null,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: TextField(
              key: const ValueKey('catalog-search'),
              controller: _searchController,
              onChanged: (value) => ref
                  .read(catalogFilterViewModelProvider.notifier)
                  .setSearchQuery(value),
              decoration: InputDecoration(
                hintText: 'Search shirts, dresses, jackets...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: filter.searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(catalogFilterViewModelProvider.notifier)
                              .setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          _CategoryBar(
            selectedCategory: filter.category,
            onSelect: (c) =>
                ref.read(catalogFilterViewModelProvider.notifier).setCategory(c),
          ),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => AppErrorView(
                message: error.toString(),
                onRetry: () => ref.invalidate(catalogProductsProvider),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No matching apparel',
                    subtitle: 'Try adjusting your category, search, or filters.',
                    actionLabel: filter.hasActiveFilters ? 'Clear Filters' : null,
                    onAction: filter.hasActiveFilters
                        ? () {
                            _searchController.clear();
                            ref
                                .read(catalogFilterViewModelProvider.notifier)
                                .clearFilters();
                          }
                        : null,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.refresh(catalogProductsProvider.future),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 900
                          ? 4
                          : constraints.maxWidth >= 600
                              ? 3
                              : 2;
                      return GridView.builder(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            key: ValueKey('product-${product.productId}'),
                            product: product,
                            onTap: () =>
                                context.push('/products/${product.productId}'),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends ConsumerWidget {
  const _CategoryBar({
    required this.selectedCategory,
    required this.onSelect,
  });

  final Category? selectedCategory;
  final ValueChanged<Category?> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? Category.defaults;

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ChoiceChip(
              key: const ValueKey('category-ALL'),
              label: const Text('All'),
              selected: selectedCategory == null,
              onSelected: (_) => onSelect(null),
            ),
          ),
          ...categories.map(
            (cat) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                key: ValueKey('category-${cat.dbValue}'),
                label: Text(cat.label),
                selected: selectedCategory == cat,
                onSelected: (_) => onSelect(cat),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
