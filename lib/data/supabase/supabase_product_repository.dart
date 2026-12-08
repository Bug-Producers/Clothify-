import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/repositories/product_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Supabase PostgREST implementation of [ProductRepository] reading `products`
 * and `product_variants` tables (Use Cases F2 & F3).
 *
 * @see ProductRepository
 */
class SupabaseProductRepository implements ProductRepository {
  /**
   * Creates a [SupabaseProductRepository] backed by [_client].
   *
   * @param _client Initialized [SupabaseClient] instance.
   */
  SupabaseProductRepository(this._client);

  final SupabaseClient _client;

  static const String _productSelect =
      '*, categories(slug, label, sort_order), product_variants(*)';

  @override
  Future<List<Category>> getCategories() async {
    final rows = await _client
        .from('categories')
        .select('slug, label, sort_order')
        .order('sort_order', ascending: true)
        .order('label', ascending: true);
    return (rows as List<dynamic>)
        .map((row) => Category.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Product>> getProducts([
    ProductFilter filter = const ProductFilter(),
  ]) async {
    var query = _client.from('products').select(_productSelect);

    if (filter.category != null) {
      query = query.eq('category', filter.category!.dbValue);
    }
    if (filter.searchQuery.trim().isNotEmpty) {
      query = query.ilike('title', '%${filter.searchQuery.trim()}%');
    }
    if (filter.minPrice != null) {
      query = query.gte('price', filter.minPrice!);
    }
    if (filter.maxPrice != null) {
      query = query.lte('price', filter.maxPrice!);
    }

    final rows = await query.order('created_at', ascending: false);
    final products = (rows as List<dynamic>)
        .map((row) => Product.fromJson(row as Map<String, dynamic>))
        .toList();

    if (filter.size != null) {
      return products
          .where(
            (p) => p.variants.any(
              (v) => v.size == filter.size && v.stockQty > 0,
            ),
          )
          .toList();
    }
    return products;
  }

  @override
  Future<Product?> getProductById(String productId) async {
    final row = await _client
        .from('products')
        .select(_productSelect)
        .eq('product_id', productId)
        .maybeSingle();
    if (row == null) return null;
    return Product.fromJson(row);
  }

  @override
  Future<List<ProductVariant>> getVariantsForProduct(String productId) async {
    final rows = await _client
        .from('product_variants')
        .select()
        .eq('product_id', productId);
    return (rows as List<dynamic>)
        .map((row) => ProductVariant.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Map<String, ProductVariant>> getVariantsByIds(
    List<String> variantIds,
  ) async {
    if (variantIds.isEmpty) return const {};
    final rows = await _client
        .from('product_variants')
        .select()
        .inFilter('variant_id', variantIds);
    final result = <String, ProductVariant>{};
    for (final row in rows as List<dynamic>) {
      final variant = ProductVariant.fromJson(row as Map<String, dynamic>);
      result[variant.variantId] = variant;
    }
    return result;
  }
}
