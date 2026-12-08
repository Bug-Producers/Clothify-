import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/product_image.dart';
import 'package:clothify/core/widgets/rating_stars.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:clothify/features/catalog/widgets/variant_selector.dart';
import 'package:clothify/features/reviews/viewmodels/reviews_viewmodel.dart';
import 'package:clothify/features/reviews/widgets/review_dialog.dart';
import 'package:clothify/features/reviews/widgets/review_list.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/**
 * Product detail View supporting size/colour stock checks (Use Case F3),
 * adding items to cart (Use Case F4), and reading/writing reviews (Use Case F7).
 */
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  ClothingSize? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;

  void _ensureDefaultSelection(Product product) {
    if (product.variants.isEmpty) return;
    if (_selectedSize == null) {
      final firstAvailable =
          product.variants.firstWhereOrNull((v) => v.stockQty > 0) ??
              product.variants.first;
      _selectedSize = firstAvailable.size;
      _selectedColor = firstAvailable.color;
    } else {
      final matchingColor = product.variants.any(
        (v) => v.size == _selectedSize && v.color == _selectedColor,
      );
      if (!matchingColor) {
        final fallback = product.variants.firstWhereOrNull(
          (v) => v.size == _selectedSize,
        );
        _selectedColor = fallback?.color;
      }
    }
  }

  Future<void> _addToCart(Product product, ProductVariant variant) async {
    final ok = await ref.read(cartViewModelProvider.notifier).addItem(
          variant: variant,
          unitPrice: product.price,
          quantity: _quantity,
        );
    if (!mounted) return;

    if (ok) {
      final router = GoRouter.of(context);
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          content: Text(
            'Added ${product.title} (${variant.size.label} / ${variant.color}) to cart',
          ),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: () {
              messenger.hideCurrentSnackBar();
              router.go('/cart');
            },
          ),
        ),
      );
    } else {
      final error = ref.read(cartViewModelProvider).error;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(error?.toString() ?? 'Could not add to cart'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));
    final reviewsAsync = ref.watch(productReviewsProvider(widget.productId));
    final purchasedAsync =
        ref.watch(hasPurchasedProductProvider(widget.productId));
    final user = ref.watch(currentUserProvider);
    final cartActionState = ref.watch(cartViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(productDetailProvider(widget.productId)),
        ),
        data: (product) {
          if (product == null) {
            return const AppErrorView(
              title: 'Product not found',
              message: 'This item may no longer be available.',
            );
          }

          _ensureDefaultSelection(product);
          final selectedVariant = product.variants.firstWhereOrNull(
            (v) => v.size == _selectedSize && v.color == _selectedColor,
          );
          final canAdd = selectedVariant != null &&
              selectedVariant.checkStock(_quantity) &&
              !cartActionState.isLoading;

          final theme = Theme.of(context);
          final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
          final reviews = reviewsAsync.valueOrNull ?? const [];
          final userReview = user == null
              ? null
              : reviews.firstWhereOrNull((r) => r.userId == user.userId);
          final hasPurchased = purchasedAsync.valueOrNull ?? false;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SizedBox(
                height: 240,
                child: ProductImage(
                  imageUrl: product.imageUrl,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Chip(
                    label: Text(product.category.label),
                    visualDensity: VisualDensity.compact,
                  ),
                  const Spacer(),
                  if (product.averageRating > 0) ...[
                    RatingStars(rating: product.averageRating),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      product.averageRating.toStringAsFixed(1),
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                product.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                currency.format(product.price),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                product.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Divider(height: AppSpacing.xl),
              VariantSelector(
                variants: product.variants,
                selectedSize: _selectedSize,
                selectedColor: _selectedColor,
                onSizeSelected: (size) {
                  final firstColor = product.variants
                      .firstWhereOrNull((v) => v.size == size)
                      ?.color;
                  setState(() {
                    _selectedSize = size;
                    _selectedColor = firstColor;
                    _quantity = 1;
                  });
                },
                onColorSelected: (color) {
                  setState(() {
                    _selectedColor = color;
                    _quantity = 1;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Text(
                    'Quantity',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  IconButton.outlined(
                    key: const ValueKey('detail-qty-dec'),
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity -= 1)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text(
                      '$_quantity',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    key: const ValueKey('detail-qty-inc'),
                    onPressed: selectedVariant != null &&
                            selectedVariant.checkStock(_quantity + 1)
                        ? () => setState(() => _quantity += 1)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                key: const ValueKey('add-to-cart-button'),
                onPressed: canAdd
                    ? () => _addToCart(product, selectedVariant)
                    : null,
                icon: const Icon(Icons.shopping_bag_outlined),
                label: Text(
                  selectedVariant == null || !selectedVariant.isAvailable
                      ? 'Unavailable'
                      : 'Add to Cart',
                ),
              ),
              const Divider(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Customer Reviews (${reviews.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (hasPurchased || userReview != null)
                    TextButton.icon(
                      key: const ValueKey('write-review-button'),
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => ReviewDialog(
                          productId: product.productId,
                          productTitle: product.title,
                          existingReview: userReview,
                        ),
                      ),
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: Text(
                        userReview != null ? 'Edit Review' : 'Write Review',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ReviewList(reviews: reviews),
            ],
          );
        },
      ),
    );
  }
}
