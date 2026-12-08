import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/order_item.dart';
import 'package:clothify/domain/repositories/order_repository.dart';

class InMemoryOrderRepository implements OrderRepository {
  InMemoryOrderRepository(this._store);

  final InMemoryStore _store;

  @override
  Future<OrderPlacementResult> placeOrder({
    required String userId,
    required String shippingAddress,
  }) async {
    if (_store.failNextTransaction) {
      _store.failNextTransaction = false;
      throw const TransactionFailure('Order failed, please try again.');
    }

    final cart = _store.cartsByUserId[userId];
    if (cart == null || cart.isEmpty) {
      throw const ValidationFailure('Cart is empty.');
    }

    final unavailable = <UnavailableItem>[];
    for (final item in cart.items) {
      final variant = _store.variantsById[item.variantId];
      final product =
          variant == null ? null : _store.productsById[variant.productId];
      if (variant == null || !variant.checkStock(item.quantity)) {
        unavailable.add(
          UnavailableItem(
            variantId: item.variantId,
            productTitle: product?.title ?? item.productTitle,
            size: variant?.size.label ?? item.size?.label ?? '',
            color: variant?.color ?? item.color,
            requestedQty: item.quantity,
            availableQty: variant?.stockQty ?? 0,
          ),
        );
      }
    }

    if (unavailable.isNotEmpty) {
      throw OutOfStockFailure(unavailable);
    }

    final orderId = _store.nextId('ord');
    final now = DateTime.now();
    final dateTag =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final trackingId =
        'CLF-$dateTag-${orderId.replaceAll('-', '').toUpperCase()}';

    final orderItems = <OrderItem>[];
    double total = 0;

    for (final item in cart.items) {
      final variant = _store.variantsById[item.variantId]!;
      final product = _store.productsById[variant.productId]!;
      final updatedVariant =
          variant.copyWith(stockQty: variant.stockQty - item.quantity);
      _store.variantsById[variant.variantId] = updatedVariant;
      _store.syncProductVariants(variant.productId);

      total += product.price * item.quantity;
      orderItems.add(
        OrderItem(
          orderItemId: _store.nextId('oi'),
          variantId: variant.variantId,
          quantity: item.quantity,
          priceAtPurchase: product.price,
          productId: product.productId,
          productTitle: product.title,
          productImageUrl: product.imageUrl,
          size: variant.size,
          color: variant.color,
        ),
      );
    }

    final order = Order(
      orderId: orderId,
      userId: userId,
      orderDate: now,
      shippingAddress: shippingAddress.trim(),
      totalAmount: total,
      status: OrderStatus.pending,
      trackingId: trackingId,
      items: orderItems,
    );

    _store.ordersById[orderId] = order;
    _store.cartsByUserId[userId] = cart.copyWith(
      items: const [],
      updatedAt: now,
    );
    _store.emitCart(userId);

    return OrderPlacementResult(
      orderId: orderId,
      trackingId: trackingId,
      totalAmount: total,
    );
  }

  @override
  Future<List<Order>> getOrders(String userId) async {
    final list = _store.ordersById.values
        .where((o) => o.userId == userId)
        .toList()
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return list;
  }

  @override
  Future<Order?> getOrderById(String orderId) async =>
      _store.ordersById[orderId];

  @override
  Future<void> cancelOrder(String orderId) async {
    final order = _store.ordersById[orderId];
    if (order == null) {
      throw const NotFoundFailure('Order not found.');
    }
    if (!order.canCancel) {
      throw const ValidationFailure('Only PENDING orders can be cancelled.');
    }

    for (final item in order.items) {
      final variant = _store.variantsById[item.variantId];
      if (variant != null) {
        _store.variantsById[variant.variantId] = variant.copyWith(
          stockQty: variant.stockQty + item.quantity,
        );
        _store.syncProductVariants(variant.productId);
      }
    }

    _store.ordersById[orderId] = order.copyWith(status: OrderStatus.cancelled);
  }
}
