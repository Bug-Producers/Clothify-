import 'dart:async';

import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Fetches the signed-in customer's order history sorted newest first (Use Case F6).
 */
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(orderRepositoryProvider).getOrders(user.userId);
});

/**
 * Fetches a single [Order] with its line items by `orderId` (Use Case F6).
 */
final orderDetailProvider =
    FutureProvider.family<Order?, String>((ref, orderId) async {
  return ref.watch(orderRepositoryProvider).getOrderById(orderId);
});

/**
 * MVVM ViewModel handling customer order actions such as cancelling a pending
 * order and refreshing order/catalog projections (Use Case F6).
 *
 * @see OrderRepository
 */
class OrdersViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /**
   * Cancels a `PENDING` order identified by [orderId] and restores stock.
   *
   * @param orderId Identifier of the pending order to cancel.
   * @return `true` if cancellation succeeded.
   */
  Future<bool> cancelOrder(String orderId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(orderRepositoryProvider).cancelOrder(orderId);
      ref.invalidate(ordersProvider);
      ref.invalidate(orderDetailProvider(orderId));
      ref.invalidate(catalogProductsProvider);
    });
    return !state.hasError;
  }
}

/**
 * Provides the [OrdersViewModel] bound to order detail Views.
 */
final ordersViewModelProvider =
    AutoDisposeAsyncNotifierProvider<OrdersViewModel, void>(
  OrdersViewModel.new,
);
