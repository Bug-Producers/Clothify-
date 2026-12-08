import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Modal editor dialog View bound to [AdminViewModel] for creating or updating products.
 */
class ProductEditorDialog extends ConsumerStatefulWidget {
  const ProductEditorDialog({
    super.key,
    this.existingProduct,
  });

  final Product? existingProduct;

  @override
  ConsumerState<ProductEditorDialog> createState() =>
      _ProductEditorDialogState();
}

class _ProductEditorDialogState extends ConsumerState<ProductEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;
  late Category _category;

  @override
  void initState() {
    super.initState();
    final product = widget.existingProduct;
    _titleController = TextEditingController(text: product?.title ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toStringAsFixed(2) : '',
    );
    _imageUrlController = TextEditingController(text: product?.imageUrl ?? '');
    _category = product?.category ?? Category.men;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final ok = await ref.read(adminViewModelProvider.notifier).upsertProduct(
          productId: widget.existingProduct?.productId,
          title: _titleController.text,
          description: _descriptionController.text,
          price: price,
          category: _category,
          imageUrl: _imageUrlController.text,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(adminViewModelProvider).isLoading;
    final availableCategories =
        ref.watch(categoriesProvider).valueOrNull ?? Category.defaults;
    final dropdownCategories = <Category>[
      ...availableCategories,
      if (!availableCategories.contains(_category)) _category,
    ];

    return AlertDialog(
      title: Text(
        widget.existingProduct == null ? 'Add Product' : 'Edit Product',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('admin-product-title'),
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => (v?.trim().length ?? 0) < 2
                    ? 'At least 2 characters'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<Category>(
                key: const ValueKey('admin-product-category'),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: dropdownCategories
                    .map(
                      (c) => DropdownMenuItem<Category>(
                        value: c,
                        child: Text(c.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('admin-product-price'),
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: r'Price ($)'),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid non-negative price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('admin-product-description'),
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('admin-product-image'),
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Image URL (optional)',
                ),
              ),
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
          key: const ValueKey('admin-product-save'),
          onPressed: busy ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
