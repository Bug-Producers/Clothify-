import 'dart:async';

import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
 * Subscribes to Supabase Realtime changes on `public.orders` for the current
 * customer so admin approvals, shipments, and deliveries reflect immediately.
 */
final ordersRealtimeProvider = Provider.autoDispose<void>((ref) {
  final isSupabase = ref.watch(isSupabaseModeProvider);
  final user = ref.watch(currentUserProvider);
  if (!isSupabase || user == null) return;

  final client = Supabase.instance.client;
  final channel = client
      .channel('customer-orders-${user.userId}')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'orders',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: user.userId,
        ),
        callback: (payload) {
          ref.invalidate(ordersProvider);
          final orderId = (payload.newRecord['order_id'] ??
              payload.oldRecord['order_id']) as String?;
          if (orderId != null) {
            ref.invalidate(orderDetailProvider(orderId));
          } else {
            ref.invalidate(orderDetailProvider);
          }
          ref.invalidate(catalogProductsProvider);
        },
      )
      .subscribe();

  ref.onDispose(() => client.removeChannel(channel));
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
