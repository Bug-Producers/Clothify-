import 'package:clothify/domain/enums/clothing_size.dart';

/**
 * Individual line item recorded inside an order (`OrderItem` in Clothify Fig. 2).
 */
class OrderItem {
  const OrderItem({
    required this.orderItemId,
    required this.variantId,
    required this.quantity,
    required this.priceAtPurchase,
    this.productId = '',
    this.productTitle = '',
    this.productImageUrl = '',
    this.size,
    this.color = '',
  });

  final String orderItemId;
  final String variantId;
  final int quantity;
  final double priceAtPurchase;

  // Hydrated metadata from Product + ProductVariant
  final String productId;
  final String productTitle;
  final String productImageUrl;
  final ClothingSize? size;
  final String color;

  /**
   * Computes the line total as `priceAtPurchase * quantity` (PDF Fig. 2 `getLineTotal`).
   *
   * @return Extended purchase price for this order line.
   */
  double getLineTotal() => priceAtPurchase * quantity;

  OrderItem copyWith({
    String? orderItemId,
    String? variantId,
    int? quantity,
    double? priceAtPurchase,
    String? productId,
    String? productTitle,
    String? productImageUrl,
    ClothingSize? size,
    String? color,
  }) {
    return OrderItem(
      orderItemId: orderItemId ?? this.orderItemId,
      variantId: variantId ?? this.variantId,
      quantity: quantity ?? this.quantity,
      priceAtPurchase: priceAtPurchase ?? this.priceAtPurchase,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      size: size ?? this.size,
      color: color ?? this.color,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final variant = json['product_variants'] as Map<String, dynamic>?;
    final product = variant?['products'] as Map<String, dynamic>?;
    final sizeRaw = (variant?['size'] ?? json['size']) as String?;

    return OrderItem(
      orderItemId: json['order_item_id'] as String,
      variantId: json['variant_id'] as String,
      quantity: (json['quantity'] as num).toInt(),
      priceAtPurchase: (json['price_at_purchase'] as num).toDouble(),
      productId: (product?['product_id'] ??
              variant?['product_id'] ??
              json['product_id'] ??
              '')
          as String,
      productTitle:
          (product?['title'] ?? json['product_title'] ?? '') as String,
      productImageUrl:
          (product?['image_url'] ?? json['product_image_url'] ?? '') as String,
      size: sizeRaw != null ? ClothingSize.fromDbValue(sizeRaw) : null,
      color: (variant?['color'] ?? json['color'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'order_item_id': orderItemId,
        'variant_id': variantId,
        'quantity': quantity,
        'price_at_purchase': priceAtPurchase,
        'product_id': productId,
        'product_title': productTitle,
        'product_image_url': productImageUrl,
        'size': size?.dbValue,
        'color': color,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderItem &&
          runtimeType == other.runtimeType &&
          orderItemId == other.orderItemId &&
          variantId == other.variantId &&
          quantity == other.quantity &&
          priceAtPurchase == other.priceAtPurchase &&
          productId == other.productId &&
          productTitle == other.productTitle &&
          productImageUrl == other.productImageUrl &&
          size == other.size &&
          color == other.color;

  @override
  int get hashCode => Object.hash(
        orderItemId,
        variantId,
        quantity,
        priceAtPurchase,
        productId,
        productTitle,
        productImageUrl,
        size,
        color,
      );
}
