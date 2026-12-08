import 'dart:async';

import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:clothify/domain/models/admin_metrics.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:clothify/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Fetches aggregate KPI metrics for the Admin Overview dashboard tab.
 */
final adminMetricsProvider = FutureProvider<AdminMetrics>((ref) async {
  return ref.watch(adminRepositoryProvider).getDashboardMetrics();
});

/**
 * MVVM ViewModel managing the active [OrderStatus] filter on the Admin Orders tab.
 */
class AdminOrderFilterViewModel extends Notifier<OrderStatus?> {
  @override
  OrderStatus? build() => null;

  /**
   * Filters admin orders by [status], or displays all orders when `null`.
   *
   * @param status Target [OrderStatus] filter or `null`.
   */
  void setStatus(OrderStatus? status) => state = status;
}

/**
 * Provides the [AdminOrderFilterViewModel] controlling order status filtering.
 */
final adminOrderStatusFilterProvider =
    NotifierProvider<AdminOrderFilterViewModel, OrderStatus?>(
  AdminOrderFilterViewModel.new,
);

/**
 * Fetches all store orders matching the current [AdminOrderFilterViewModel].
 */
final adminOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final status = ref.watch(adminOrderStatusFilterProvider);
  return ref.watch(adminRepositoryProvider).getAllOrders(status: status);
});

/**
 * Stock level filter modes for the Admin Stock Management console.
 */
enum AdminStockFilter {
  all('All SKUs'),
  lowStock('Low Stock'),
  outOfStock('Out of Stock'),
  inStock('In Stock');

  const AdminStockFilter(this.label);

  final String label;
}

/**
 * MVVM ViewModel managing the active [AdminStockFilter] on the Admin Stock tab.
 */
class AdminStockFilterViewModel extends Notifier<AdminStockFilter> {
  @override
  AdminStockFilter build() => AdminStockFilter.all;

  /**
   * Switches the active SKU inventory filter to [filter].
   *
   * @param filter Destination [AdminStockFilter].
   */
  void setFilter(AdminStockFilter filter) => state = filter;
}

/**
 * Provides the [AdminStockFilterViewModel] controlling inventory table filtering.
 */
final adminStockFilterProvider =
    NotifierProvider<AdminStockFilterViewModel, AdminStockFilter>(
  AdminStockFilterViewModel.new,
);

/**
 * Fetches all registered customer and administrator profiles for RBAC management.
 */
final adminUsersProvider = FutureProvider<List<UserProfile>>((ref) async {
  return ref.watch(adminRepositoryProvider).getAllUsers();
});

/**
 * Subscribes to Supabase Realtime changes on `public.orders` so new mobile
 * orders and cancellations appear immediately on the Admin Dashboard.
 */
final adminOrdersRealtimeProvider = Provider.autoDispose<void>((ref) {
  final isSupabase = ref.watch(isSupabaseModeProvider);
  if (!isSupabase) return;

  final client = Supabase.instance.client;
  final channel = client
      .channel('admin-orders-feed')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'orders',
        callback: (_) {
          ref.invalidate(adminOrdersProvider);
          ref.invalidate(adminMetricsProvider);
          ref.invalidate(catalogProductsProvider);
        },
      )
      .subscribe();

  ref.onDispose(() => client.removeChannel(channel));
});

/**
 * MVVM ViewModel coordinating Admin Dashboard mutations across orders, catalog
 * products/variants, and user roles.
 *
 * @see AdminRepository
 */
class AdminViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /**
   * Invalidates all dashboard, catalog, and order projections to pull fresh data.
   */
  void refreshAll() {
    ref.invalidate(adminMetricsProvider);
    ref.invalidate(adminOrdersProvider);
    ref.invalidate(adminUsersProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(catalogProductsProvider);
    ref.invalidate(ordersProvider);
  }

  /**
   * Transitions [orderId] to [newStatus] and refreshes store KPIs.
   *
   * @param orderId Target order identifier.
   * @param newStatus Target [OrderStatus].
   * @return `true` when the transition succeeded.
   */
  Future<bool> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).updateOrderStatus(
            orderId: orderId,
            newStatus: newStatus,
          );
      refreshAll();
      ref.invalidate(orderDetailProvider(orderId));
    });
    return !state.hasError;
  }

  /**
   * Promotes or demotes [userId] to [role].
   *
   * @param userId Target account identifier.
   * @param role Target [UserRole].
   * @return `true` when the role update succeeded.
   */
  Future<bool> setUserRole({
    required String userId,
    required UserRole role,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).setUserRole(
            userId: userId,
            role: role,
          );
      ref.invalidate(adminUsersProvider);
      ref.invalidate(adminMetricsProvider);
    });
    return !state.hasError;
  }

  /**
   * Creates or updates a catalog product and refreshes dashboard and shop lists.
   *
   * @param productId Existing product ID to update, or `null` to create.
   * @param title Product display title.
   * @param description Product description text.
   * @param price Unit price in USD.
   * @param category Apparel [Category].
   * @param imageUrl Optional preview image URL.
   * @return `true` if the product was saved.
   */
  Future<bool> upsertProduct({
    String? productId,
    required String title,
    required String description,
    required double price,
    required Category category,
    required String imageUrl,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).upsertProduct(
            productId: productId,
            title: title,
            description: description,
            price: price,
            category: category,
            imageUrl: imageUrl,
          );
      refreshAll();
    });
    return !state.hasError;
  }

  /**
   * Deletes the product identified by [productId] and its child variants.
   *
   * @param productId Target product identifier.
   * @return `true` when deletion succeeded.
   */
  Future<bool> deleteProduct(String productId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).deleteProduct(productId);
      refreshAll();
    });
    return !state.hasError;
  }

  /**
   * Creates or restocks a size/colour variant for [productId].
   *
   * @param variantId Existing variant ID to update, or `null` to insert/upsert.
   * @param productId Parent product identifier.
   * @param size Variant [ClothingSize].
   * @param color Variant colour label.
   * @param stockQty Available stock quantity (`>= 0`).
   * @return `true` when the variant was saved.
   */
  Future<bool> upsertVariant({
    String? variantId,
    required String productId,
    required ClothingSize size,
    required String color,
    required int stockQty,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).upsertVariant(
            variantId: variantId,
            productId: productId,
            size: size,
            color: color,
            stockQty: stockQty,
          );
      refreshAll();
    });
    return !state.hasError;
  }

  /**
   * Deletes the variant SKU identified by [variantId].
   *
   * @param variantId Target variant identifier.
   * @return `true` when deletion succeeded.
   */
  Future<bool> deleteVariant(String variantId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).deleteVariant(variantId);
      refreshAll();
    });
    return !state.hasError;
  }

  /**
   * Adjusts available stock for [variantId] by [delta] or an exact [newStockQty].
   *
   * @param variantId Target variant SKU UUID.
   * @param delta Positive or negative relative adjustment.
   * @param newStockQty Absolute stock quantity override (`>= 0`).
   * @return `true` when stock was updated.
   */
  Future<bool> adjustVariantStock({
    required String variantId,
    int? delta,
    int? newStockQty,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).adjustVariantStock(
            variantId: variantId,
            delta: delta,
            newStockQty: newStockQty,
          );
      refreshAll();
    });
    return !state.hasError;
  }

  /**
   * Creates or updates a customizable product [Category].
   *
   * @param slug Existing category slug when editing, or `null` to derive from [label].
   * @param label Category display label (`2`–`50` characters).
   * @param sortOrder Ascending display order.
   * @return `true` when the category was saved.
   */
  Future<bool> upsertCategory({
    String? slug,
    required String label,
    int sortOrder = 100,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).upsertCategory(
            slug: slug,
            label: label,
            sortOrder: sortOrder,
          );
      refreshAll();
    });
    return !state.hasError;
  }

  /**
   * Deletes the customizable category identified by [slug].
   *
   * @param slug Target category slug.
   * @return `true` when deletion succeeded.
   */
  Future<bool> deleteCategory(String slug) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(adminRepositoryProvider).deleteCategory(slug);
      refreshAll();
    });
    return !state.hasError;
  }
}

/**
 * Provides the [AdminViewModel] bound to [AdminDashboardScreen] and its tabs.
 */
final adminViewModelProvider =
    AutoDisposeAsyncNotifierProvider<AdminViewModel, void>(
  AdminViewModel.new,
);
