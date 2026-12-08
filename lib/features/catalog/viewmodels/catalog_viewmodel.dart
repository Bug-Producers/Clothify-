import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/repositories/product_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * MVVM ViewModel managing active catalog category, search query, price range,
 * and clothing size filter state (Use Case F2).
 *
 * @see ProductFilter
 */
class CatalogFilterViewModel extends Notifier<ProductFilter> {
  @override
  ProductFilter build() => const ProductFilter();

  /**
   * Filters the catalog by [category], or shows all categories when `null`.
   *
   * @param category Target [Category] filter or `null`.
   */
  void setCategory(Category? category) {
    state = state.copyWith(category: () => category);
  }

  /**
   * Updates the case-insensitive product search [query].
   *
   * @param query Free-text search string entered by the customer.
   */
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /**
   * Applies optional minimum price, maximum price, and in-stock [size] filters.
   *
   * @param minPrice Optional lower price bound.
   * @param maxPrice Optional upper price bound.
   * @param size Optional [ClothingSize] availability requirement.
   */
  void setPriceAndSize({
    double? minPrice,
    double? maxPrice,
    ClothingSize? size,
  }) {
    state = state.copyWith(
      minPrice: () => minPrice,
      maxPrice: () => maxPrice,
      size: () => size,
    );
  }

  /**
   * Resets all catalog filters back to their default unfiltered state.
   */
  void clearFilters() {
    state = const ProductFilter();
  }
}

/**
 * Provides the [CatalogFilterViewModel] managing catalog search and filtering.
 */
final catalogFilterViewModelProvider =
    NotifierProvider<CatalogFilterViewModel, ProductFilter>(
  CatalogFilterViewModel.new,
);

/**
 * Asynchronously fetches products matching the current [CatalogFilterViewModel].
 *
 * @see ProductRepository.getProducts
 */
final catalogProductsProvider = FutureProvider<List<Product>>((ref) async {
  final filter = ref.watch(catalogFilterViewModelProvider);
  final repo = ref.watch(productRepositoryProvider);
  return repo.getProducts(filter);
});

/**
 * Fetches customizable apparel categories for both catalog filtering and
 * admin product assignment.
 *
 * @see ProductRepository.getCategories
 */
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(productRepositoryProvider).getCategories();
});

/**
 * Fetches a single [Product] and its live variant stock by `productId` (Use Case F3).
 */
final productDetailProvider =
    FutureProvider.family<Product?, String>((ref, productId) async {
  return ref.watch(productRepositoryProvider).getProductById(productId);
});
