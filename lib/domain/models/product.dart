import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:flutter/foundation.dart' show listEquals;

/**
 * Apparel catalog item matching the `Product` class in Clothify Fig. 2.
 */
class Product {
  /**
   * Creates an immutable [Product] with an unmodifiable list of [variants].
   *
   * @param productId Unique product UUID.
   * @param title Apparel item display name.
   * @param description Detailed product copy.
   * @param price Unit retail price.
   * @param category Apparel [Category] (`MEN`, `WOMEN`, `KIDS`).
   * @param imageUrl Preview image URL.
   * @param averageRating Computed mean star rating (`0.0`–`5.0`).
   * @param variants Available size and colour SKUs.
   */
  Product({
    required this.productId,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    this.averageRating = 0.0,
    List<ProductVariant> variants = const [],
  }) : variants = List.unmodifiable(variants);

  final String productId;
  final String title;
  final String description;
  final double price;
  final Category category;
  final String imageUrl;
  final double averageRating;
  final List<ProductVariant> variants;

  /**
   * Returns `true` if at least one variant has positive stock (PDF Fig. 2 `isInStock`).
   *
   * @return Whether any SKU of this product is currently in stock.
   */
  bool isInStock() => variants.any((v) => v.stockQty > 0);

  Product copyWith({
    String? productId,
    String? title,
    String? description,
    double? price,
    Category? category,
    String? imageUrl,
    double? averageRating,
    List<ProductVariant>? variants,
  }) {
    return Product(
      productId: productId ?? this.productId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      averageRating: averageRating ?? this.averageRating,
      variants: variants ?? this.variants,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['product_variants'] as List<dynamic>? ??
        json['variants'] as List<dynamic>? ??
        const [];
    final joinedCategory = json['categories'] as Map<String, dynamic>?;
    final category = joinedCategory != null
        ? Category.fromJson(joinedCategory)
        : Category.fromDbValue(json['category'] as String);
    return Product(
      productId: json['product_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      category: category,
      imageUrl: json['image_url'] as String? ?? '',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      variants: rawVariants
          .map((v) => ProductVariant.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'title': title,
        'description': description,
        'price': price,
        'category': category.dbValue,
        'image_url': imageUrl,
        'average_rating': averageRating,
        'variants': variants.map((v) => v.toJson()).toList(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          productId == other.productId &&
          title == other.title &&
          description == other.description &&
          price == other.price &&
          category == other.category &&
          imageUrl == other.imageUrl &&
          averageRating == other.averageRating &&
          listEquals(variants, other.variants);

  @override
  int get hashCode => Object.hash(
        productId,
        title,
        description,
        price,
        category,
        imageUrl,
        averageRating,
        Object.hashAll(variants),
      );
}
