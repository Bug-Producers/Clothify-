import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:flutter/material.dart';

/// Visual timeline for order progression: Pending -> Confirmed -> Shipped -> Delivered (F6).
class OrderStatusStepper extends StatelessWidget {
  const OrderStatusStepper({
    super.key,
    required this.status,
  });

  final OrderStatus status;

  static const List<OrderStatus> _steps = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.shipped,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_rounded, color: theme.colorScheme.error),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'This order has been cancelled.',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final activeIndex = _steps.indexOf(status);

    return Row(
      children: List.generate(_steps.length, (index) {
        final step = _steps[index];
        final completed = index <= activeIndex;
        final color = completed
            ? theme.colorScheme.tertiary
            : theme.colorScheme.outline;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index == 0
                          ? Colors.transparent
                          : (index <= activeIndex
                              ? theme.colorScheme.tertiary
                              : theme.colorScheme.outline),
                    ),
                  ),
                  Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 22,
                    color: color,
                  ),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index == _steps.length - 1
                          ? Colors.transparent
                          : (index < activeIndex
                              ? theme.colorScheme.tertiary
                              : theme.colorScheme.outline),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                step.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: completed
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: completed ? FontWeight.w600 : FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }),
    );
  }
}
