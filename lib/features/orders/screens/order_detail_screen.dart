import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:clothify/features/orders/widgets/order_status_stepper.dart';
import 'package:clothify/features/reviews/widgets/review_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/**
 * Order tracking detail View bound to [OrdersViewModel] showing status stepper,
 * ordered items, cancellation, and per-item review actions (Use Cases F6 & F7).
 */
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text(
          'This will cancel your pending order and restore item stock.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Order'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final ok = await ref
        .read(ordersViewModelProvider.notifier)
        .cancelOrder(orderId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Order cancelled' : 'Unable to cancel order'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(ordersRealtimeProvider);
    final orderAsync = ref.watch(orderDetailProvider(orderId));
    final actionsState = ref.watch(ordersViewModelProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            key: const ValueKey('order-detail-back-button'),
            onPressed: () => _handleBack(context),
          ),
          title: const Text('Order Details'),
        ),
        body: orderAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => AppErrorView(
            message: error.toString(),
            onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
          ),
          data: (order) {
            if (order == null) {
              return const AppErrorView(
                title: 'Order not found',
                message: 'Could not locate this order.',
              );
            }
            return RefreshIndicator(
              onRefresh: () async =>
                  ref.refresh(orderDetailProvider(orderId).future),
              child: _OrderDetailContent(
                order: order,
                isCancelling: actionsState.isLoading,
                onCancel: () => _confirmCancel(context, ref),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OrderDetailContent extends StatelessWidget {
  const _OrderDetailContent({
    required this.order,
    required this.isCancelling,
    required this.onCancel,
  });

  final Order order;
  final bool isCancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final dateFmt = DateFormat.yMMMd().add_jm();

    final isPending = order.status == OrderStatus.pending;
    final hasTracking = order.status == OrderStatus.confirmed ||
        order.status == OrderStatus.shipped ||
        order.status == OrderStatus.delivered;
    final statusHeadline = switch (order.status) {
      OrderStatus.pending => 'Pending Store Approval',
      OrderStatus.confirmed => 'Accepted — Tracking Ready',
      OrderStatus.shipped => 'In Transit — Out for Delivery',
      OrderStatus.delivered => 'Delivered',
      OrderStatus.cancelled => 'Order Cancelled',
    };
    final statusDetail = switch (order.status) {
      OrderStatus.pending =>
        'Your order is awaiting store confirmation. Tracking will appear once an administrator accepts it.',
      OrderStatus.confirmed =>
        'Your order has been accepted and is being prepared for shipment.',
      OrderStatus.shipped => 'Your package is on the way to your address.',
      OrderStatus.delivered =>
        'Your order has been delivered! Thank you for shopping with Clothify.',
      OrderStatus.cancelled => 'This order was cancelled and item stock restored.',
    };
    final bannerColor = switch (order.status) {
      OrderStatus.delivered => theme.colorScheme.tertiary,
      OrderStatus.cancelled => theme.colorScheme.error,
      OrderStatus.shipped || OrderStatus.confirmed => theme.colorScheme.secondary,
      OrderStatus.pending => theme.colorScheme.primary,
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasTracking
                            ? 'Tracking ID: ${order.trackingId}'
                            : statusHeadline,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: bannerColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        order.status.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: bannerColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isPending || hasTracking) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    statusDetail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: hasTracking
                          ? bannerColor
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight:
                          hasTracking ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Placed ${dateFmt.format(order.orderDate)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OrderStatusStepper(status: order.status),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: ListTile(
            leading: const Icon(Icons.local_shipping_outlined),
            title: const Text('Shipping Address'),
            subtitle: Text(order.shippingAddress),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Items',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ...order.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${item.quantity}x • Size ${item.size?.label ?? '-'} • ${item.color}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          currency.format(item.getLineTotal()),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (item.productId.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          key: ValueKey('rate-item-${item.orderItemId}'),
                          onPressed: () => showDialog<bool>(
                            context: context,
                            builder: (_) => ReviewDialog(
                              productId: item.productId,
                              productTitle: item.productTitle,
                            ),
                          ),
                          icon: const Icon(Icons.star_outline_rounded, size: 18),
                          label: const Text('Rate & Review'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  currency.format(order.getTotal()),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (order.canCancel) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const ValueKey('cancel-order-button'),
            onPressed: isCancelling ? null : onCancel,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Cancel Pending Order'),
          ),
        ],
      ],
    );
  }
}
