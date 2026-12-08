import 'package:clothify/domain/enums/clothing_size.dart';

/**
 * Line item inside a customer's shopping cart (`CartItem` in Clothify Fig. 2).
 */
class CartItem {
  const CartItem({
    required this.cartItemId,
    required this.variantId,
    required this.quantity,
    required this.unitPrice,
    this.productId = '',
    this.productTitle = '',
    this.productImageUrl = '',
    this.size,
    this.color = '',
    this.availableStock = 0,
  });

  final String cartItemId;
  final String variantId;
  final int quantity;
  final double unitPrice;

  // Hydrated display metadata from Product + ProductVariant
  final String productId;
  final String productTitle;
  final String productImageUrl;
  final ClothingSize? size;
  final String color;
  final int availableStock;

  /**
   * Computes the line total as `unitPrice * quantity` (PDF Fig. 2 `getLineTotal`).
   *
   * @return Extended price for this cart line.
   */
  double getLineTotal() => unitPrice * quantity;

  CartItem copyWith({
    String? cartItemId,
    String? variantId,
    int? quantity,
    double? unitPrice,
    String? productId,
    String? productTitle,
    String? productImageUrl,
    ClothingSize? size,
    String? color,
    int? availableStock,
  }) {
    return CartItem(
      cartItemId: cartItemId ?? this.cartItemId,
      variantId: variantId ?? this.variantId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      size: size ?? this.size,
      color: color ?? this.color,
      availableStock: availableStock ?? this.availableStock,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final variant = json['product_variants'] as Map<String, dynamic>?;
    final product = variant?['products'] as Map<String, dynamic>?;
    final sizeRaw = (variant?['size'] ?? json['size']) as String?;

    return CartItem(
      cartItemId: json['cart_item_id'] as String,
      variantId: json['variant_id'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unit_price'] as num).toDouble(),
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
      availableStock: ((variant?['stock_qty'] ?? json['available_stock'] ?? 0)
              as num)
          .toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'cart_item_id': cartItemId,
        'variant_id': variantId,
        'quantity': quantity,
        'unit_price': unitPrice,
        'product_id': productId,
        'product_title': productTitle,
        'product_image_url': productImageUrl,
        'size': size?.dbValue,
        'color': color,
        'available_stock': availableStock,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          cartItemId == other.cartItemId &&
          variantId == other.variantId &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice &&
          productId == other.productId &&
          productTitle == other.productTitle &&
          productImageUrl == other.productImageUrl &&
          size == other.size &&
          color == other.color &&
          availableStock == other.availableStock;

  @override
  int get hashCode => Object.hash(
        cartItemId,
        variantId,
        quantity,
        unitPrice,
        productId,
        productTitle,
        productImageUrl,
        size,
        color,
        availableStock,
      );
}
