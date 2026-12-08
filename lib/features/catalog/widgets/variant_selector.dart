import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

/// Interactive size (XS–XXL) and colour picker backed by live variant stock (F3).
class VariantSelector extends StatelessWidget {
  const VariantSelector({
    super.key,
    required this.variants,
    required this.selectedSize,
    required this.selectedColor,
    required this.onSizeSelected,
    required this.onColorSelected,
  });

  final List<ProductVariant> variants;
  final ClothingSize? selectedSize;
  final String? selectedColor;
  final ValueChanged<ClothingSize> onSizeSelected;
  final ValueChanged<String> onColorSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final availableSizes = ClothingSize.values
        .where((s) => variants.any((v) => v.size == s))
        .toList();

    final colorsForSize = variants
        .where((v) => selectedSize == null || v.size == selectedSize)
        .map((v) => v.color)
        .toSet()
        .toList();

    final selectedVariant = variants.firstWhereOrNull(
      (v) => v.size == selectedSize && v.color == selectedColor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Size',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: availableSizes.map((size) {
            final hasAnyStock =
                variants.any((v) => v.size == size && v.stockQty > 0);
            final isSelected = selectedSize == size;
            return ChoiceChip(
              key: ValueKey('size-${size.dbValue}'),
              label: Text(hasAnyStock ? size.label : '${size.label} (Out)'),
              selected: isSelected,
              onSelected: (_) => onSizeSelected(size),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Colour',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: colorsForSize.map((color) {
            final variant = variants.firstWhereOrNull(
              (v) => v.size == selectedSize && v.color == color,
            );
            final inStock = (variant?.stockQty ?? 0) > 0;
            return ChoiceChip(
              key: ValueKey('color-$color'),
              label: Text(inStock ? color : '$color (Out)'),
              selected: selectedColor == color,
              onSelected: (_) => onColorSelected(color),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (selectedVariant != null)
          _StockStatusBadge(stockQty: selectedVariant.stockQty),
      ],
    );
  }
}

class _StockStatusBadge extends StatelessWidget {
  const _StockStatusBadge({required this.stockQty});

  final int stockQty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inStock = stockQty > 0;
    final badgeColor =
        inStock ? theme.colorScheme.tertiary : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            inStock
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            size: 16,
            color: badgeColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            inStock ? '$stockQty in stock' : 'Out of stock',
            style: theme.textTheme.labelMedium?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
