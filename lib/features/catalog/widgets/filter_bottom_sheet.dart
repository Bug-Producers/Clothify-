import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/repositories/product_repository.dart';
import 'package:flutter/material.dart';

/// Price range and size refinement sheet (`Filter by Price and Size` use case).
class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  final ProductFilter initialFilter;
  final void Function({
    double? minPrice,
    double? maxPrice,
    ClothingSize? size,
  }) onApply;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  static const double _maxCatalogPrice = 200;

  late RangeValues _priceRange;
  ClothingSize? _selectedSize;

  @override
  void initState() {
    super.initState();
    _priceRange = RangeValues(
      widget.initialFilter.minPrice ?? 0,
      widget.initialFilter.maxPrice ?? _maxCatalogPrice,
    );
    _selectedSize = widget.initialFilter.size;
  }

  void _reset() {
    setState(() {
      _priceRange = const RangeValues(0, _maxCatalogPrice);
      _selectedSize = null;
    });
  }

  void _apply() {
    widget.onApply(
      minPrice: _priceRange.start > 0 ? _priceRange.start : null,
      maxPrice: _priceRange.end < _maxCatalogPrice ? _priceRange.end : null,
      size: _selectedSize,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Apparel',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: _reset,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Price Range: \$${_priceRange.start.round()} – \$${_priceRange.end.round()}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: _maxCatalogPrice,
              divisions: 20,
              labels: RangeLabels(
                '\$${_priceRange.start.round()}',
                '\$${_priceRange.end.round()}',
              ),
              onChanged: (values) => setState(() => _priceRange = values),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Available Size',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: ClothingSize.values.map((size) {
                final selected = _selectedSize == size;
                return ChoiceChip(
                  label: Text(size.label),
                  selected: selected,
                  onSelected: (isSelected) => setState(
                    () => _selectedSize = isSelected ? size : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('apply-filters-button'),
              onPressed: _apply,
              child: const Text('Apply Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
