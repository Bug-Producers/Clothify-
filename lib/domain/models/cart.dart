import 'package:clothify/domain/models/cart_item.dart';
import 'package:flutter/foundation.dart' show listEquals;

/**
 * Shopping cart owned 1-to-1 by a customer (`Cart` in Clothify Fig. 2).
 */
class Cart {
  Cart({
    required this.cartId,
    required this.userId,
    required this.updatedAt,
    List<CartItem> items = const [],
  }) : items = List.unmodifiable(items);

  final String cartId;
  final String userId;
  final DateTime updatedAt;
  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /**
   * Computes the sum of every line total in the cart (PDF Fig. 2 `getSubtotal`).
   *
   * @return Cart subtotal before any external fees.
   */
  double getSubtotal() =>
      items.fold(0.0, (sum, item) => sum + item.getLineTotal());

  Cart copyWith({
    String? cartId,
    String? userId,
    DateTime? updatedAt,
    List<CartItem>? items,
  }) {
    return Cart(
      cartId: cartId ?? this.cartId,
      userId: userId ?? this.userId,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  factory Cart.fromJson(Map<String, dynamic> json) {
    final rawItems = json['cart_items'] as List<dynamic>? ??
        json['items'] as List<dynamic>? ??
        const [];
    return Cart(
      cartId: json['cart_id'] as String,
      userId: json['user_id'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String),
      items: rawItems
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'cart_id': cartId,
        'user_id': userId,
        'updated_at': updatedAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cart &&
          runtimeType == other.runtimeType &&
          cartId == other.cartId &&
          userId == other.userId &&
          updatedAt == other.updatedAt &&
          listEquals(items, other.items);

  @override
  int get hashCode =>
      Object.hash(cartId, userId, updatedAt, Object.hashAll(items));
}
