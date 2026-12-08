import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:clothify/domain/models/admin_metrics.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/domain/repositories/admin_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Supabase implementation of [AdminRepository] backed by `SECURITY DEFINER`
 * admin RPCs and RBAC RLS policies (`003_admin_rbac_and_rpcs.sql`).
 *
 * @see AdminRepository
 */
class SupabaseAdminRepository implements AdminRepository {
  /**
   * Creates a [SupabaseAdminRepository] backed by [_client].
   *
   * @param _client Initialized [SupabaseClient] instance.
   */
  SupabaseAdminRepository(this._client);

  final SupabaseClient _client;

  static const String _orderSelect =
      '*, order_items(*, product_variants(*, products(product_id, title, image_url)))';

  @override
  Future<AdminMetrics> getDashboardMetrics() async {
    try {
      final data = await _client.rpc<Map<String, dynamic>>(
        'admin_get_dashboard_metrics',
      );
      return AdminMetrics.fromJson(data);
    } on PostgrestException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<List<Order>> getAllOrders({OrderStatus? status}) async {
    var query = _client.from('orders').select(_orderSelect);
    if (status != null) {
      query = query.eq('status', status.dbValue);
    }
    final rows = await query.order('order_date', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Order.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
  }) async {
    try {
      await _client.rpc<bool>(
        'admin_update_order_status',
        params: {
          'p_order_id': orderId,
          'p_new_status': newStatus.dbValue,
        },
      );
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<List<UserProfile>> getAllUsers() async {
    final rows =
        await _client.from('users').select().order('email', ascending: true);
    return (rows as List<dynamic>)
        .map((row) => UserProfile.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> setUserRole({
    required String userId,
    required UserRole role,
  }) async {
    try {
      await _client.rpc<bool>(
        'admin_set_user_role',
        params: {
          'p_target_user_id': userId,
          'p_role': role.dbValue,
        },
      );
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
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
    try {
      final id = await _client.rpc<String>(
        'admin_upsert_product',
        params: {
          'p_product_id': productId,
          'p_title': title.trim(),
          'p_description': description.trim(),
          'p_price': price,
          'p_category': category.dbValue,
          'p_image_url': imageUrl.trim(),
        },
      );
      return id;
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      await _client.from('products').delete().eq('product_id', productId);
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<String> upsertVariant({
    String? variantId,
    required String productId,
    required ClothingSize size,
    required String color,
    required int stockQty,
  }) async {
    try {
      final id = await _client.rpc<String>(
        'admin_upsert_variant',
        params: {
          'p_variant_id': variantId,
          'p_product_id': productId,
          'p_size': size.dbValue,
          'p_color': color.trim(),
          'p_stock_qty': stockQty,
        },
      );
      return id;
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<void> deleteVariant(String variantId) async {
    try {
      await _client
          .from('product_variants')
          .delete()
          .eq('variant_id', variantId);
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<int> adjustVariantStock({
    required String variantId,
    int? delta,
    int? newStockQty,
  }) async {
    try {
      final updated = await _client.rpc<int>(
        'admin_adjust_variant_stock',
        params: {
          'p_variant_id': variantId,
          'p_delta': delta,
          'p_new_stock_qty': newStockQty,
        },
      );
      return updated;
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<String> upsertCategory({
    String? slug,
    required String label,
    int sortOrder = 100,
  }) async {
    try {
      final savedSlug = await _client.rpc<String>(
        'admin_upsert_category',
        params: {
          'p_slug': slug,
          'p_label': label.trim(),
          'p_sort_order': sortOrder,
        },
      );
      return savedSlug;
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }

  @override
  Future<void> deleteCategory(String slug) async {
    try {
      await _client.rpc<bool>(
        'admin_delete_category',
        params: {'p_slug': slug},
      );
    } on PostgrestException catch (e) {
      throw ValidationFailure(e.message);
    }
  }
}
