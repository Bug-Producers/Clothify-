import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Modal editor dialog View bound to [AdminViewModel] for adding or restocking SKUs.
 */
class VariantEditorDialog extends ConsumerStatefulWidget {
  const VariantEditorDialog({
    super.key,
    required this.productId,
    required this.productTitle,
    this.existingVariant,
  });

  final String productId;
  final String productTitle;
  final ProductVariant? existingVariant;

  @override
  ConsumerState<VariantEditorDialog> createState() =>
      _VariantEditorDialogState();
}

class _VariantEditorDialogState extends ConsumerState<VariantEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late ClothingSize _size;
  late final TextEditingController _colorController;
  late final TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    final variant = widget.existingVariant;
    _size = variant?.size ?? ClothingSize.m;
    _colorController = TextEditingController(text: variant?.color ?? '');
    _stockController = TextEditingController(
      text: variant != null ? '${variant.stockQty}' : '10',
    );
  }

  @override
  void dispose() {
    _colorController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;
    final ok = await ref.read(adminViewModelProvider.notifier).upsertVariant(
          variantId: widget.existingVariant?.variantId,
          productId: widget.productId,
          size: _size,
          color: _colorController.text,
          stockQty: stock,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(adminViewModelProvider).isLoading;

    return AlertDialog(
      title: Text(
        widget.existingVariant == null
            ? 'Add Variant'
            : 'Update Variant Stock',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.productTitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<ClothingSize>(
                key: const ValueKey('admin-variant-size'),
                initialValue: _size,
                decoration: const InputDecoration(labelText: 'Size'),
                items: ClothingSize.values
                    .map(
                      (s) => DropdownMenuItem<ClothingSize>(
                        value: s,
                        child: Text(s.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _size = value);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('admin-variant-color'),
                controller: _colorController,
                decoration: const InputDecoration(labelText: 'Colour'),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Colour is required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('admin-variant-stock'),
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock Quantity'),
                validator: (v) {
                  final parsed = int.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter an integer >= 0';
                  }
                  return null;
                },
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
          key: const ValueKey('admin-variant-save'),
          onPressed: busy ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
