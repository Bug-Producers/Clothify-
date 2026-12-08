import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:clothify/domain/models/admin_metrics.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/domain/repositories/admin_repository.dart';

class InMemoryAdminRepository implements AdminRepository {
  InMemoryAdminRepository(this._store);

  final InMemoryStore _store;

  UserProfile _requireAdmin() {
    final user = _store.currentUser;
    if (user == null) {
      throw const SessionExpiredFailure();
    }
    if (!user.isAdmin) {
      throw const AuthFailure('Admin access required.');
    }
    return user;
  }

  @override
  Future<AdminMetrics> getDashboardMetrics() async {
    _requireAdmin();
    final orders = _store.ordersById.values;
    final revenue = orders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold<double>(0.0, (sum, o) => sum + o.getTotal());
    final pendingCount =
        orders.where((o) => o.status == OrderStatus.pending).length;

    final variants = _store.variantsById.values;
    final lowStock =
        variants.where((v) => v.stockQty > 0 && v.stockQty <= 5).length;
    final outOfStock = variants.where((v) => v.stockQty == 0).length;

    return AdminMetrics(
      totalRevenue: revenue,
      totalOrders: orders.length,
      pendingOrders: pendingCount,
      totalCustomers: _store.usersById.length,
      totalProducts: _store.productsById.length,
      lowStockVariants: lowStock,
      outOfStockVariants: outOfStock,
    );
  }

  @override
  Future<List<Order>> getAllOrders({OrderStatus? status}) async {
    _requireAdmin();
    final list = _store.ordersById.values
        .where((o) => status == null || o.status == status)
        .toList()
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return list;
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
  }) async {
    _requireAdmin();
    final order = _store.ordersById[orderId];
    if (order == null) {
      throw const NotFoundFailure('Order not found.');
    }
    if (order.status == newStatus) return;
    if (order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.delivered) {
      throw ValidationFailure(
        'Cannot change status of a ${order.status.label} order.',
      );
    }

    if (newStatus == OrderStatus.cancelled) {
      for (final item in order.items) {
        final variant = _store.variantsById[item.variantId];
        if (variant != null) {
          _store.variantsById[variant.variantId] = variant.copyWith(
            stockQty: variant.stockQty + item.quantity,
          );
          _store.syncProductVariants(variant.productId);
        }
      }
    }

    _store.ordersById[orderId] = order.copyWith(status: newStatus);
  }

  @override
  Future<List<UserProfile>> getAllUsers() async {
    _requireAdmin();
    final list = _store.usersById.values.toList()
      ..sort((a, b) => a.email.compareTo(b.email));
    return list;
  }

  @override
  Future<void> setUserRole({
    required String userId,
    required UserRole role,
  }) async {
    final actor = _requireAdmin();
    if (userId == actor.userId && role != UserRole.admin) {
      throw const ValidationFailure('Cannot remove your own admin role.');
    }
    final target = _store.usersById[userId];
    if (target == null) {
      throw const NotFoundFailure('User not found.');
    }
    _store.usersById[userId] = target.copyWith(role: role);
  }

  @override
  Future<String> upsertProduct({
    String? productId,
    required String title,
    required String description,
    required double price,
    required Category category,
    required String imageUrl,
  }) async {
    _requireAdmin();
    if (title.trim().length < 2) {
      throw const ValidationFailure(
        'Product title must be at least 2 characters.',
      );
    }
    if (price < 0) {
      throw const ValidationFailure('Product price must be >= 0.');
    }
    final persistedCategory = _store.categoriesBySlug[category.dbValue];
    if (persistedCategory == null) {
      throw const ValidationFailure('Category does not exist.');
    }

    if (productId == null) {
      final newId = _store.nextId('prod');
      _store.productsById[newId] = Product(
        productId: newId,
        title: title.trim(),
        description: description.trim(),
        price: price,
        category: persistedCategory,
        imageUrl: imageUrl.trim(),
      );
      return newId;
    }

    final existing = _store.productsById[productId];
    if (existing == null) {
      throw const NotFoundFailure('Product not found.');
    }
    _store.productsById[productId] = existing.copyWith(
      title: title.trim(),
      description: description.trim(),
      price: price,
      category: persistedCategory,
      imageUrl: imageUrl.trim(),
    );
    return productId;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _requireAdmin();
    if (!_store.productsById.containsKey(productId)) {
      throw const NotFoundFailure('Product not found.');
    }
    _store.productsById.remove(productId);
    _store.variantsById.removeWhere((_, v) => v.productId == productId);
  }

  @override
  Future<String> upsertVariant({
    String? variantId,
    required String productId,
    required ClothingSize size,
    required String color,
    required int stockQty,
  }) async {
    _requireAdmin();
    if (color.trim().isEmpty) {
      throw const ValidationFailure('Variant colour is required.');
    }
    if (stockQty < 0) {
      throw const ValidationFailure('Stock quantity must be >= 0.');
    }

    if (variantId == null) {
      final duplicate = _store.variantsById.values.where(
        (v) =>
            v.productId == productId &&
            v.size == size &&
            v.color.toLowerCase() == color.trim().toLowerCase(),
      );
      if (duplicate.isNotEmpty) {
        final existing = duplicate.first;
        _store.variantsById[existing.variantId] =
            existing.copyWith(stockQty: stockQty);
        _store.syncProductVariants(productId);
        return existing.variantId;
      }

      final newId = _store.nextId('var');
      _store.variantsById[newId] = ProductVariant(
        variantId: newId,
        productId: productId,
        size: size,
        color: color.trim(),
        stockQty: stockQty,
      );
      _store.syncProductVariants(productId);
      return newId;
    }

    final existing = _store.variantsById[variantId];
    if (existing == null) {
      throw const NotFoundFailure('Variant not found.');
    }
    _store.variantsById[variantId] = existing.copyWith(
      size: size,
      color: color.trim(),
      stockQty: stockQty,
    );
    _store.syncProductVariants(existing.productId);
    return variantId;
  }

  @override
  Future<void> deleteVariant(String variantId) async {
    _requireAdmin();
    final existing = _store.variantsById.remove(variantId);
    if (existing == null) {
      throw const NotFoundFailure('Variant not found.');
    }
    _store.syncProductVariants(existing.productId);
  }

  @override
  Future<int> adjustVariantStock({
    required String variantId,
    int? delta,
    int? newStockQty,
  }) async {
    _requireAdmin();
    final existing = _store.variantsById[variantId];
    if (existing == null) {
      throw const NotFoundFailure('Variant not found.');
    }
    if (newStockQty == null && delta == null) {
      throw const ValidationFailure(
        'Provide either a stock delta or new quantity.',
      );
    }
    final nextQty = newStockQty ?? (existing.stockQty + delta!);
    if (nextQty < 0) {
      throw const ValidationFailure('Stock quantity cannot be negative.');
    }
    _store.variantsById[variantId] = existing.copyWith(stockQty: nextQty);
    _store.syncProductVariants(existing.productId);
    return nextQty;
  }

  @override
  Future<String> upsertCategory({
    String? slug,
    required String label,
    int sortOrder = 100,
  }) async {
    _requireAdmin();
    final trimmedLabel = label.trim();
    if (trimmedLabel.length < 2 || trimmedLabel.length > 50) {
      throw const ValidationFailure(
        'Category label must be between 2 and 50 characters.',
      );
    }
    final resolvedSlug = Category.normalizeSlug(
      (slug == null || slug.trim().isEmpty) ? trimmedLabel : slug,
    );
    if (resolvedSlug.length < 2 || resolvedSlug.length > 40) {
      throw const ValidationFailure(
        'Category slug must be 2–40 alphanumeric/underscore characters.',
      );
    }

    final duplicateLabel = _store.categoriesBySlug.values.any(
      (c) =>
          c.dbValue != resolvedSlug &&
          c.label.trim().toLowerCase() == trimmedLabel.toLowerCase(),
    );
    if (duplicateLabel) {
      throw const ValidationFailure(
        'Another category already uses that label.',
      );
    }

    final updated = Category(
      dbValue: resolvedSlug,
      label: trimmedLabel,
      sortOrder: sortOrder,
    );
    _store.categoriesBySlug[resolvedSlug] = updated;

    // Keep embedded Category metadata on existing products synchronized.
    for (final entry in _store.productsById.entries.toList()) {
      if (entry.value.category.dbValue == resolvedSlug) {
        _store.productsById[entry.key] =
            entry.value.copyWith(category: updated);
      }
    }

    return resolvedSlug;
  }

  @override
  Future<void> deleteCategory(String slug) async {
    _requireAdmin();
    final normalizedSlug = Category.normalizeSlug(slug);
    final inUse = _store.productsById.values.any(
      (p) => p.category.dbValue == normalizedSlug,
    );
    if (inUse) {
      throw const ValidationFailure(
        'Cannot delete a category that still has products assigned.',
      );
    }
    final removed = _store.categoriesBySlug.remove(normalizedSlug);
    if (removed == null) {
      throw const NotFoundFailure('Category not found.');
    }
  }
}
