import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:clothify/features/checkout/viewmodels/checkout_viewmodel.dart';
import 'package:clothify/features/checkout/services/checkout_workflow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/**
 * Checkout View bound to [CheckoutViewModel] implementing the Checkout & Place
 * Order workflow across CFG paths P1–P6 (Use Case F5).
 */
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressController = TextEditingController();
  String? _addressError;
  bool _seededAddress = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    setState(() => _addressError = null);

    final result = await ref
        .read(checkoutViewModelProvider.notifier)
        .confirmOrder(_addressController.text);

    if (!mounted) return;

    switch (result) {
      case CheckoutSuccess(:final result):
        context.go('/order-confirmation', extra: result);
      case CheckoutInvalidAddress(:final message):
        setState(() => _addressError = message);
      case CheckoutCartEmpty(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      case CheckoutSessionExpired(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        await ref.read(authViewModelProvider.notifier).logout();
      case CheckoutOutOfStock(:final items):
        await _showOutOfStockDialog(items);
      case CheckoutTransactionFailed(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
    }
  }

  Future<void> _showOutOfStockDialog(List<UnavailableItem> items) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Items Unavailable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stock changed for the following items. Update your cart to continue:',
            ),
            const SizedBox(height: AppSpacing.sm),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  '• ${item.displayLabel}: requested ${item.requestedQty}, available ${item.availableQty}',
                ),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/cart');
            },
            child: const Text('Update Cart'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final cart = ref.watch(cartProvider).valueOrNull;
    final checkoutState = ref.watch(checkoutViewModelProvider);
    final isSubmitting = checkoutState.isLoading;

    if (!_seededAddress && user != null && user.defaultAddress.isNotEmpty) {
      _seededAddress = true;
      _addressController.text = user.defaultAddress;
    }

    if (cart == null || cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: EmptyStateView(
          icon: Icons.shopping_cart_outlined,
          title: 'Cart is empty',
          subtitle: 'Add apparel items before placing an order.',
          actionLabel: 'Back to Shop',
          onAction: () => context.go('/'),
        ),
      );
    }

    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Shipping Address',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            key: const ValueKey('checkout-address-input'),
            controller: _addressController,
            maxLines: 3,
            onChanged: (_) {
              if (_addressError != null) {
                setState(() => _addressError = null);
              }
            },
            decoration: InputDecoration(
              hintText: 'Street, building, city, postal code',
              errorText: _addressError,
              prefixIcon: const Icon(Icons.local_shipping_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Order Summary (${cart.totalItemCount} items)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  ...cart.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}x ${item.productTitle} (${item.size?.label ?? '-'} / ${item.color})',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            currency.format(item.getLineTotal()),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        currency.format(cart.getSubtotal()),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            key: const ValueKey('confirm-order-button'),
            onPressed: isSubmitting ? null : _confirmOrder,
            child: isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Confirm & Place Order'),
          ),
        ],
      ),
    );
  }
}
