import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/repositories/order_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Supabase implementation of [OrderRepository] invoking atomic PostgreSQL
 * `place_order` and `cancel_order` RPC functions (Use Cases F5 & F6).
 *
 * @see OrderRepository
 */
class SupabaseOrderRepository implements OrderRepository {
  /**
   * Creates a [SupabaseOrderRepository] backed by [_client].
   *
   * @param _client Initialized [SupabaseClient] instance.
   */
  SupabaseOrderRepository(this._client);

  final SupabaseClient _client;

  static const String _orderSelect =
      '*, order_items(*, product_variants(*, products(product_id, title, image_url)))';

  @override
  Future<OrderPlacementResult> placeOrder({
    required String userId,
    required String shippingAddress,
  }) async {
    try {
      final result = await _client.rpc<Map<String, dynamic>>(
        'place_order',
        params: {'p_shipping_address': shippingAddress.trim()},
      );

      return OrderPlacementResult(
        orderId: result['order_id'] as String,
        trackingId: result['tracking_id'] as String,
        totalAmount: (result['total_amount'] as num).toDouble(),
      );
    } on PostgrestException catch (e) {
      if (e.message.contains('SESSION_EXPIRED')) {
        throw const SessionExpiredFailure();
      }
      if (e.message.contains('OUT_OF_STOCK:')) {
        throw OutOfStockFailure(const [], e.message);
      }
      if (e.message.contains('VALIDATION_ERROR:') ||
          e.message.contains('CART_EMPTY:')) {
        throw ValidationFailure(e.message);
      }
      throw const TransactionFailure();
    }
  }

  @override
  Future<List<Order>> getOrders(String userId) async {
    final rows = await _client
        .from('orders')
        .select(_orderSelect)
        .eq('user_id', userId)
        .order('order_date', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Order.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Order?> getOrderById(String orderId) async {
    final row = await _client
        .from('orders')
        .select(_orderSelect)
        .eq('order_id', orderId)
        .maybeSingle();
    if (row == null) return null;
    return Order.fromJson(row);
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    try {
      await _client.rpc<bool>(
        'cancel_order',
        params: {'p_order_id': orderId},
      );
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }
}
