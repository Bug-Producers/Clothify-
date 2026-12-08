import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:clothify/domain/models/admin_metrics.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/user_profile.dart';

/**
 * Administrative operations repository contract protected by RBAC (`ADMIN` role).
 */
abstract interface class AdminRepository {
  /** Fetches store-wide revenue, order, customer, and inventory KPIs. */
  Future<AdminMetrics> getDashboardMetrics();

  /** Lists all customer orders, optionally filtered by [status]. */
  Future<List<Order>> getAllOrders({OrderStatus? status});

  /**
   * Updates [orderId] to [newStatus], restoring stock if transitioning to `CANCELLED`.
   *
   * @param orderId Target order UUID.
   * @param newStatus Destination [OrderStatus].
   */
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
  });

  /** Lists all registered customer and administrator profiles. */
  Future<List<UserProfile>> getAllUsers();

  /**
   * Assigns [role] to the account identified by [userId].
   *
   * @param userId Target account UUID.
   * @param role Target [UserRole].
   */
  Future<void> setUserRole({
    required String userId,
    required UserRole role,
  });

  /**
   * Inserts or updates a catalog product and returns its UUID.
   *
   * @param productId Existing product UUID to update, or `null` to create.
   * @param title Product title.
   * @param description Product description.
   * @param price Retail unit price (`>= 0`).
   * @param category Apparel [Category].
   * @param imageUrl Optional preview image URL.
   * @return Persisted product UUID.
   */
  Future<String> upsertProduct({
    String? productId,
    required String title,
    required String description,
    required double price,
    required Category category,
    required String imageUrl,
  });

  /** Deletes the catalog product identified by [productId]. */
  Future<void> deleteProduct(String productId);

  /**
   * Inserts, upserts, or updates a product variant SKU and returns its UUID.
   *
   * @param variantId Existing variant UUID to update, or `null` to insert/upsert.
   * @param productId Parent product UUID.
   * @param size Variant [ClothingSize].
   * @param color Variant colour label.
   * @param stockQty Available stock quantity (`>= 0`).
   * @return Persisted variant UUID.
   */
  Future<String> upsertVariant({
    String? variantId,
    required String productId,
    required ClothingSize size,
    required String color,
    required int stockQty,
  });

  /** Deletes the variant SKU identified by [variantId]. */
  Future<void> deleteVariant(String variantId);

  /**
   * Adjusts available stock for [variantId] by [delta] or sets an exact [newStockQty].
   *
   * @param variantId Target variant SKU UUID.
   * @param delta Relative positive or negative stock adjustment.
   * @param newStockQty Absolute stock quantity override (`>= 0`).
   * @return Resulting non-negative stock quantity.
   */
  Future<int> adjustVariantStock({
    required String variantId,
    int? delta,
    int? newStockQty,
  });

  /**
   * Creates or updates a customizable product [Category] and returns its slug.
   *
   * @param slug Existing category slug to rename/reorder, or `null` to generate from [label].
   * @param label Display label (`2`–`50` characters).
   * @param sortOrder Ascending display sort order.
   * @return Persisted uppercase category slug.
   */
  Future<String> upsertCategory({
    String? slug,
    required String label,
    int sortOrder = 100,
  });

  /**
   * Deletes the customizable category identified by [slug] when unused.
   *
   * @param slug Target category slug.
   */
  Future<void> deleteCategory(String slug);
}
