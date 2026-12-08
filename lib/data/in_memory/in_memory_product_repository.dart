import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/repositories/product_repository.dart';

class InMemoryProductRepository implements ProductRepository {
  InMemoryProductRepository(this._store);

  final InMemoryStore _store;

  @override
  Future<List<Category>> getCategories() async {
    final list = _store.categoriesBySlug.values.toList()
      ..sort((a, b) {
        final orderCmp = a.sortOrder.compareTo(b.sortOrder);
        return orderCmp != 0 ? orderCmp : a.label.compareTo(b.label);
      });
    return list;
  }

  @override
  Future<List<Product>> getProducts([
    ProductFilter filter = const ProductFilter(),
  ]) async {
    final query = filter.searchQuery.trim().toLowerCase();
    return _store.productsById.values.where((product) {
      if (filter.category != null && product.category != filter.category) {
        return false;
      }
      if (query.isNotEmpty &&
          !product.title.toLowerCase().contains(query) &&
          !product.description.toLowerCase().contains(query)) {
        return false;
      }
      if (filter.minPrice != null && product.price < filter.minPrice!) {
        return false;
      }
      if (filter.maxPrice != null && product.price > filter.maxPrice!) {
        return false;
      }
      if (filter.size != null) {
        final hasAvailableSize = product.variants.any(
          (v) => v.size == filter.size && v.stockQty > 0,
        );
        if (!hasAvailableSize) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<Product?> getProductById(String productId) async =>
      _store.productsById[productId];

  @override
  Future<List<ProductVariant>> getVariantsForProduct(String productId) async =>
      _store.variantsById.values
          .where((v) => v.productId == productId)
          .toList();

  @override
  Future<Map<String, ProductVariant>> getVariantsByIds(
    List<String> variantIds,
  ) async {
    final result = <String, ProductVariant>{};
    for (final id in variantIds) {
      final variant = _store.variantsById[id];
      if (variant != null) {
        result[id] = variant;
      }
    }
    return result;
  }
}
