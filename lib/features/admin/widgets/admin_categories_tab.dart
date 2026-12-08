import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/admin/widgets/category_editor_dialog.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Admin customizable category management tab View bound to [AdminViewModel]
 * and [categoriesProvider].
 */
class AdminCategoriesTab extends ConsumerWidget {
  /**
   * Creates an [AdminCategoriesTab].
   */
  const AdminCategoriesTab({super.key});

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final ok = await ref
        .read(adminViewModelProvider.notifier)
        .deleteCategory(category.dbValue);
    if (!context.mounted || ok) return;
    final err = ref.read(adminViewModelProvider).error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err?.toString() ?? 'Could not delete category.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final products =
        ref.watch(catalogProductsProvider).valueOrNull ?? const <Product>[];
    final theme = Theme.of(context);

    final productCounts = <String, int>{};
    for (final p in products) {
      productCounts.update(
        p.category.dbValue,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final horizontalPad = isWide ? AppSpacing.lg : AppSpacing.md;
        final categories =
            categoriesAsync.valueOrNull ?? const <Category>[];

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
                          'Product Categories',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${categories.length} category(s) • Synced with catalog & editor',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('admin-add-category'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => showDialog<bool>(
                      context: context,
                      builder: (_) => const CategoryEditorDialog(),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Category'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: categoriesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => AppErrorView(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(categoriesProvider),
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.category_outlined,
                        title: 'No categories defined',
                        subtitle: 'Create a category to organize products.',
                      );
                    }

                    if (!isWide) {
                      return ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final cat = list[index];
                          final count = productCounts[cat.dbValue] ?? 0;
                          return Card(
                            child: ListTile(
                              title: Text(
                                cat.label,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${cat.dbValue} • $count product(s) • Order ${cat.sortOrder}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    key: ValueKey(
                                      'admin-edit-category-${cat.dbValue}',
                                    ),
                                    onPressed: () => showDialog<bool>(
                                      context: context,
                                      builder: (_) => CategoryEditorDialog(
                                        existingCategory: cat,
                                      ),
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    key: ValueKey(
                                      'admin-delete-category-${cat.dbValue}',
                                    ),
                                    onPressed: () =>
                                        _deleteCategory(context, ref, cat),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
                                  child: _CategoryHeader('Label'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _CategoryHeader('Slug Key'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _CategoryHeader('Assigned Products'),
                                ),
                                SizedBox(
                                  width: 100,
                                  child: _CategoryHeader('Sort Order'),
                                ),
                                SizedBox(
                                  width: 96,
                                  child: _CategoryHeader('Actions'),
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
                              itemCount: list.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.25),
                              ),
                              itemBuilder: (context, index) {
                                final cat = list[index];
                                final count = productCounts[cat.dbValue] ?? 0;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          cat.label,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme
                                                  .surfaceContainerHighest,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              cat.dbValue,
                                              style:
                                                  theme.textTheme.labelSmall,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          '$count item(s)',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 100,
                                        child: Text(
                                          '${cat.sortOrder}',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 96,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              key: ValueKey(
                                                'admin-edit-category-${cat.dbValue}',
                                              ),
                                              tooltip: 'Edit category',
                                              onPressed: () =>
                                                  showDialog<bool>(
                                                context: context,
                                                builder: (_) =>
                                                    CategoryEditorDialog(
                                                  existingCategory: cat,
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                              ),
                                            ),
                                            IconButton(
                                              key: ValueKey(
                                                'admin-delete-category-${cat.dbValue}',
                                              ),
                                              tooltip: count > 0
                                                  ? 'Reassign products before deleting'
                                                  : 'Delete category',
                                              onPressed: () => _deleteCategory(
                                                context,
                                                ref,
                                                cat,
                                              ),
                                              icon: Icon(
                                                Icons.delete_outline_rounded,
                                                color: count > 0
                                                    ? theme.colorScheme
                                                        .onSurfaceVariant
                                                    : theme.colorScheme.error,
                                              ),
                                            ),
                                          ],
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader(this.text);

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
