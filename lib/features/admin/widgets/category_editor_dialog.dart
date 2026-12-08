import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Modal dialog View bound to [AdminViewModel] for creating, renaming,
 * or reordering customizable product categories.
 */
class CategoryEditorDialog extends ConsumerStatefulWidget {
  /**
   * Creates a [CategoryEditorDialog]. Pass [existingCategory] when editing.
   */
  const CategoryEditorDialog({
    super.key,
    this.existingCategory,
  });

  final Category? existingCategory;

  @override
  ConsumerState<CategoryEditorDialog> createState() =>
      _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends ConsumerState<CategoryEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _sortOrderController;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    final cat = widget.existingCategory;
    _labelController = TextEditingController(text: cat?.label ?? '');
    _sortOrderController = TextEditingController(
      text: (cat?.sortOrder ?? 10).toString(),
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final sortOrder = int.tryParse(_sortOrderController.text.trim()) ?? 100;
    final ok = await ref.read(adminViewModelProvider.notifier).upsertCategory(
          slug: widget.existingCategory?.dbValue,
          label: _labelController.text,
          sortOrder: sortOrder,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final err = ref.read(adminViewModelProvider).error;
      setState(() => _serverError = err?.toString() ?? 'Could not save.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = ref.watch(adminViewModelProvider).isLoading;
    final existing = widget.existingCategory;

    return AlertDialog(
      title: Text(existing == null ? 'Add Category' : 'Edit Category'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (existing != null) ...[
                  Text(
                    'Slug: ${existing.dbValue}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                TextFormField(
                  key: const ValueKey('admin-category-label'),
                  controller: _labelController,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    hintText: 'e.g. Outerwear, Streetwear, Accessories',
                  ),
                  validator: (v) {
                    final trimmed = v?.trim() ?? '';
                    if (trimmed.length < 2 || trimmed.length > 50) {
                      return 'Enter 2 to 50 characters';
                    }
                    if (existing == null &&
                        Category.normalizeSlug(trimmed).length < 2) {
                      return 'Include at least 2 letters or numbers';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  key: const ValueKey('admin-category-sort'),
                  controller: _sortOrderController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Display Sort Order',
                    helperText: 'Lower numbers appear first in the catalog',
                  ),
                  validator: (v) {
                    if (int.tryParse(v?.trim() ?? '') == null) {
                      return 'Enter a valid integer';
                    }
                    return null;
                  },
                ),
                if (_serverError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _serverError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('admin-category-save'),
          onPressed: busy ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
