import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:clothify/features/cart/widgets/cart_item_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/**
 * Persistent shopping cart View bound to [CartViewModel] displaying line totals,
 * subtotal, and order total (Use Case F4).
 */
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Cart')),
      body: cartAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(cartProvider),
        ),
        data: (cart) {
          if (cart == null || cart.isEmpty) {
            return EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              subtitle: 'Explore Men, Women, and Kids collections to add items.',
              actionLabel: 'Browse Catalog',
              onAction: () => context.go('/'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    final canIncrement = item.availableStock <= 0
                        ? false
                        : item.quantity < item.availableStock;
                    return CartItemTile(
                      key: ValueKey('cart-tile-${item.cartItemId}'),
                      item: item,
                      onIncrement: canIncrement
                          ? () => ref
                              .read(cartViewModelProvider.notifier)
                              .updateQuantity(
                                cartItemId: item.cartItemId,
                                quantity: item.quantity + 1,
                              )
                          : null,
                      onDecrement: () => ref
                          .read(cartViewModelProvider.notifier)
                          .updateQuantity(
                            cartItemId: item.cartItemId,
                            quantity: item.quantity - 1,
                          ),
                      onRemove: () => ref
                          .read(cartViewModelProvider.notifier)
                          .removeItem(item.cartItemId),
                    );
                  },
                ),
              ),
              _CartSummaryFooter(
                subtotal: cart.getSubtotal(),
                itemCount: cart.totalItemCount,
                onCheckout: () => context.push('/checkout'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartSummaryFooter extends StatelessWidget {
  const _CartSummaryFooter({
    required this.subtotal,
    required this.itemCount,
    required this.onCheckout,
  });

  final double subtotal;
  final int itemCount;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal ($itemCount item${itemCount == 1 ? '' : 's'})',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  currency.format(subtotal),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  currency.format(subtotal),
                  key: const ValueKey('cart-order-total'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const ValueKey('proceed-to-checkout'),
              onPressed: onCheckout,
              child: const Text('Proceed to Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}
