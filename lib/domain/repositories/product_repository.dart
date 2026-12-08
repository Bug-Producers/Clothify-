import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';

/**
 * Filter criteria applied to catalog queries (Use Case F2).
 */
class ProductFilter {
  const ProductFilter({
    this.category,
    this.searchQuery = '',
    this.minPrice,
    this.maxPrice,
    this.size,
  });

  final Category? category;
  final String searchQuery;
  final double? minPrice;
  final double? maxPrice;
  final ClothingSize? size;

  /** Returns `true` when at least one search or filter criterion is active. */
  bool get hasActiveFilters =>
      category != null ||
      searchQuery.trim().isNotEmpty ||
      minPrice != null ||
      maxPrice != null ||
      size != null;

  ProductFilter copyWith({
    Category? Function()? category,
    String? searchQuery,
    double? Function()? minPrice,
    double? Function()? maxPrice,
    ClothingSize? Function()? size,
  }) {
    return ProductFilter(
      category: category != null ? category() : this.category,
      searchQuery: searchQuery ?? this.searchQuery,
      minPrice: minPrice != null ? minPrice() : this.minPrice,
      maxPrice: maxPrice != null ? maxPrice() : this.maxPrice,
      size: size != null ? size() : this.size,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductFilter &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          searchQuery == other.searchQuery &&
          minPrice == other.minPrice &&
          maxPrice == other.maxPrice &&
          size == other.size;

  @override
  int get hashCode =>
      Object.hash(category, searchQuery, minPrice, maxPrice, size);
}

/**
 * Catalog and live variant stock repository contract (Use Cases F2 & F3).
 */
abstract interface class ProductRepository {
  /**
   * Lists customizable apparel categories ordered for display.
   *
   * @return Ordered list of active [Category] entries.
   */
  Future<List<Category>> getCategories();

  /**
   * Lists products matching [filter].
   *
   * @param filter Optional category, search, price, and size criteria.
   * @return Matching [Product] list with hydrated variants.
   */
  Future<List<Product>> getProducts([
    ProductFilter filter = const ProductFilter(),
  ]);

  /**
   * Fetches a single product by [productId], or `null` if not found.
   *
   * @param productId Target product UUID.
   * @return Hydrated [Product] or `null`.
   */
  Future<Product?> getProductById(String productId);

  /**
   * Lists all size/colour variants belonging to [productId].
   *
   * @param productId Parent product UUID.
   * @return List of [ProductVariant] SKUs.
   */
  Future<List<ProductVariant>> getVariantsForProduct(String productId);

  /**
   * Reads current live stock levels for [variantIds] during checkout (`n11`).
   *
   * @param variantIds Variant UUIDs currently present in the customer's cart.
   * @return Map keyed by `variantId` to its current [ProductVariant] row.
   */
  Future<Map<String, ProductVariant>> getVariantsByIds(List<String> variantIds);
}
