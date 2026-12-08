import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/core/widgets/empty_state_view.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/**
 * Admin order management tab View bound to [AdminOrderFilterViewModel] and [AdminViewModel].
 */
class AdminOrdersTab extends ConsumerWidget {
  const AdminOrdersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStatus = ref.watch(adminOrderStatusFilterProvider);
    final ordersAsync = ref.watch(adminOrdersProvider);
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 720;
        final horizontalPad = isDesktop ? AppSpacing.lg : AppSpacing.md;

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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: selectedStatus == null,
                          onSelected: (_) => ref
                              .read(adminOrderStatusFilterProvider.notifier)
                              .setStatus(null),
                        ),
                        ...OrderStatus.values.map(
                          (status) => ChoiceChip(
                            label: Text(status.label),
                            selected: selectedStatus == status,
                            onSelected: (_) => ref
                                .read(adminOrderStatusFilterProvider.notifier)
                                .setStatus(status),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (ordersAsync.valueOrNull != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${ordersAsync.valueOrNull!.length} order(s)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ordersAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => AppErrorView(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(adminOrdersProvider),
                  ),
                  data: (orders) {
                    if (orders.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'No matching orders',
                        subtitle:
                            'Orders for the selected status will appear here.',
                      );
                    }

                    if (!isDesktop) {
                      return ListView.separated(
                        itemCount: orders.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) =>
                            _AdminOrderCard(order: orders[index]),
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
                                  flex: 2,
                                  child: _HeaderLabel('Order ID'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _HeaderLabel('Date'),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: _HeaderLabel('Items'),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: _HeaderLabel('Shipping Address'),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: _HeaderLabel('Total'),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: _HeaderLabel('Status'),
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
                              itemCount: orders.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.25),
                              ),
                              itemBuilder: (context, index) =>
                                  _AdminOrderTableRow(order: orders[index]),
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

class _HeaderLabel extends StatelessWidget {
  const _HeaderLabel(this.text);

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

class _AdminOrderTableRow extends ConsumerWidget {
  const _AdminOrderTableRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final dateFmt = DateFormat.yMMMd().add_jm();
    final isLocked = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.delivered;
    final busy = ref.watch(adminViewModelProvider).isLoading;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              order.trackingId,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              dateFmt.format(order.orderDate),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${order.items.length} item(s)',
              style: theme.textTheme.bodySmall,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              order.shippingAddress,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              currency.format(order.getTotal()),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.55),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: _OrderStatusDropdown(
                      order: order,
                      isLocked: isLocked,
                      busy: busy,
                    ),
                  ),
                ),
                _QuickAdvanceButton(order: order, busy: busy),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminOrderCard extends ConsumerWidget {
  const _AdminOrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final dateFmt = DateFormat.yMMMd().add_jm();
    final isLocked = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.delivered;
    final busy = ref.watch(adminViewModelProvider).isLoading;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.trackingId,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  currency.format(order.getTotal()),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              '${dateFmt.format(order.orderDate)} • ${order.items.length} item(s)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              'Ship to: ${order.shippingAddress}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Status:', style: theme.textTheme.labelLarge),
                _OrderStatusDropdown(
                  order: order,
                  isLocked: isLocked,
                  busy: busy,
                ),
                _QuickAdvanceButton(order: order, busy: busy),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderStatusDropdown extends ConsumerWidget {
  const _OrderStatusDropdown({
    required this.order,
    required this.isLocked,
    required this.busy,
  });

  final Order order;
  final bool isLocked;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DropdownButton<OrderStatus>(
      key: ValueKey('admin-order-status-${order.orderId}'),
      value: order.status,
      isDense: true,
      onChanged: (isLocked || busy)
          ? null
          : (next) async {
              if (next == null || next == order.status) return;
              final ok = await ref
                  .read(adminViewModelProvider.notifier)
                  .updateOrderStatus(
                    orderId: order.orderId,
                    newStatus: next,
                  );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Order ${order.trackingId} -> ${next.label}'
                        : 'Failed to update order status',
                  ),
                ),
              );
            },
      items: OrderStatus.values
          .map(
            (s) => DropdownMenuItem<OrderStatus>(
              value: s,
              child: Text(s.label),
            ),
          )
          .toList(),
    );
  }
}

class _QuickAdvanceButton extends ConsumerWidget {
  const _QuickAdvanceButton({
    required this.order,
    required this.busy,
  });

  final Order order;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spec = switch (order.status) {
      OrderStatus.pending => (
          key: ValueKey('admin-accept-order-${order.orderId}'),
          label: 'Accept',
          next: OrderStatus.confirmed,
        ),
      OrderStatus.confirmed => (
          key: ValueKey('admin-ship-order-${order.orderId}'),
          label: 'Ship',
          next: OrderStatus.shipped,
        ),
      OrderStatus.shipped => (
          key: ValueKey('admin-deliver-order-${order.orderId}'),
          label: 'Deliver',
          next: OrderStatus.delivered,
        ),
      OrderStatus.delivered || OrderStatus.cancelled => null,
    };

    if (spec == null) return const SizedBox.shrink();

    return FilledButton(
      key: spec.key,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      onPressed: busy
          ? null
          : () async {
              final ok = await ref
                  .read(adminViewModelProvider.notifier)
                  .updateOrderStatus(
                    orderId: order.orderId,
                    newStatus: spec.next,
                  );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Order ${order.trackingId} -> ${spec.next.label}'
                        : 'Failed to update order status',
                  ),
                ),
              );
            },
      child: Text(spec.label),
    );
  }
}
