import 'package:clothify/domain/enums/clothing_size.dart';

/**
 * Specific size + colour SKU for a product (`ProductVariant` in Clothify Fig. 2).
 */
class ProductVariant {
  const ProductVariant({
    required this.variantId,
    required this.productId,
    required this.size,
    required this.color,
    required this.stockQty,
  });

  final String variantId;
  final String productId;
  final ClothingSize size;
  final String color;
  final int stockQty;

  /**
   * Checks whether at least [qty] units are currently in stock (PDF Fig. 2 `checkStock`).
   *
   * @param qty Desired quantity (`> 0`).
   * @return `true` when `qty > 0` and `stockQty >= qty`.
   */
  bool checkStock(int qty) => qty > 0 && stockQty >= qty;

  bool get isAvailable => stockQty > 0;

  ProductVariant copyWith({
    String? variantId,
    String? productId,
    ClothingSize? size,
    String? color,
    int? stockQty,
  }) {
    return ProductVariant(
      variantId: variantId ?? this.variantId,
      productId: productId ?? this.productId,
      size: size ?? this.size,
      color: color ?? this.color,
      stockQty: stockQty ?? this.stockQty,
    );
  }

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      variantId: json['variant_id'] as String,
      productId: json['product_id'] as String,
      size: ClothingSize.fromDbValue(json['size'] as String),
      color: json['color'] as String,
      stockQty: (json['stock_qty'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'variant_id': variantId,
        'product_id': productId,
        'size': size.dbValue,
        'color': color,
        'stock_qty': stockQty,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductVariant &&
          runtimeType == other.runtimeType &&
          variantId == other.variantId &&
          productId == other.productId &&
          size == other.size &&
          color == other.color &&
          stockQty == other.stockQty;

  @override
  int get hashCode =>
      Object.hash(variantId, productId, size, color, stockQty);
}
