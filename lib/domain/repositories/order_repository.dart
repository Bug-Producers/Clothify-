import 'package:clothify/domain/models/order.dart';

/**
 * Result returned when `place_order` commits atomically (Sequence Diagram Fig. 3).
 */
class OrderPlacementResult {
  const OrderPlacementResult({
    required this.orderId,
    required this.trackingId,
    required this.totalAmount,
  });

  final String orderId;
  final String trackingId;
  final double totalAmount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderPlacementResult &&
          runtimeType == other.runtimeType &&
          orderId == other.orderId &&
          trackingId == other.trackingId &&
          totalAmount == other.totalAmount;

  @override
  int get hashCode => Object.hash(orderId, trackingId, totalAmount);
}

/**
 * Order placement, cancellation, and status tracking repository contract
 * (Use Cases F5 & F6).
 */
abstract interface class OrderRepository {
  /**
   * Executes the atomic `place_order` transaction for [userId].
   *
   * @param userId Authenticated customer UUID.
   * @param shippingAddress Validated destination address.
   * @return [OrderPlacementResult] containing generated `orderId` and `trackingId`.
   */
  Future<OrderPlacementResult> placeOrder({
    required String userId,
    required String shippingAddress,
  });

  /** Lists all orders placed by [userId], newest first. */
  Future<List<Order>> getOrders(String userId);

  /** Fetches a single [Order] by [orderId], or `null` if not found. */
  Future<Order?> getOrderById(String orderId);

  /** Cancels a `PENDING` order and restores variant stock atomically. */
  Future<void> cancelOrder(String orderId);
}
