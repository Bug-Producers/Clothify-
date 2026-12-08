import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/order_item.dart';
import 'package:flutter/foundation.dart' show listEquals;

/**
 * Customer order matching the `Order` class in Clothify Fig. 2.
 */
class Order {
  Order({
    required this.orderId,
    required this.userId,
    required this.orderDate,
    required this.shippingAddress,
    required this.totalAmount,
    required this.status,
    required this.trackingId,
    List<OrderItem> items = const [],
  }) : items = List.unmodifiable(items);

  final String orderId;
  final String userId;
  final DateTime orderDate;
  final String shippingAddress;
  final double totalAmount;
  final OrderStatus status;
  final String trackingId;
  final List<OrderItem> items;

  bool get canCancel => status == OrderStatus.pending;

  /**
   * Computes total from [items] when loaded, otherwise returns [totalAmount] (PDF Fig. 2 `getTotal`).
   *
   * @return Total monetary amount of the order.
   */
  double getTotal() {
    if (items.isEmpty) return totalAmount;
    return items.fold(0.0, (sum, item) => sum + item.getLineTotal());
  }

  Order copyWith({
    String? orderId,
    String? userId,
    DateTime? orderDate,
    String? shippingAddress,
    double? totalAmount,
    OrderStatus? status,
    String? trackingId,
    List<OrderItem>? items,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      orderDate: orderDate ?? this.orderDate,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      trackingId: trackingId ?? this.trackingId,
      items: items ?? this.items,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['order_items'] as List<dynamic>? ??
        json['items'] as List<dynamic>? ??
        const [];
    return Order(
      orderId: json['order_id'] as String,
      userId: json['user_id'] as String,
      orderDate: DateTime.parse(json['order_date'] as String),
      shippingAddress: json['shipping_address'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      status: OrderStatus.fromDbValue(json['status'] as String),
      trackingId: json['tracking_id'] as String,
      items: rawItems
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'order_id': orderId,
        'user_id': userId,
        'order_date': orderDate.toIso8601String(),
        'shipping_address': shippingAddress,
        'total_amount': totalAmount,
        'status': status.dbValue,
        'tracking_id': trackingId,
        'items': items.map((e) => e.toJson()).toList(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Order &&
          runtimeType == other.runtimeType &&
          orderId == other.orderId &&
          userId == other.userId &&
          orderDate == other.orderDate &&
          shippingAddress == other.shippingAddress &&
          totalAmount == other.totalAmount &&
          status == other.status &&
          trackingId == other.trackingId &&
          listEquals(items, other.items);

  @override
  int get hashCode => Object.hash(
        orderId,
        userId,
        orderDate,
        shippingAddress,
        totalAmount,
        status,
        trackingId,
        Object.hashAll(items),
      );
}
