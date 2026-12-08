import 'dart:async';

import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/repositories/cart_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Supabase PostgREST implementation of [CartRepository] managing `carts` and
 * `cart_items` protected by customer RLS policies (Use Case F4).
 *
 * @see CartRepository
 */
class SupabaseCartRepository implements CartRepository {
  /**
   * Creates a [SupabaseCartRepository] backed by [_client].
   *
   * @param _client Initialized [SupabaseClient] instance.
   */
  SupabaseCartRepository(this._client);

  final SupabaseClient _client;
  final StreamController<String> _changeController =
      StreamController<String>.broadcast();

  static const String _cartSelect =
      '*, cart_items(*, product_variants(*, products(product_id, title, image_url)))';

  Future<Map<String, dynamic>> _ensureCartRow(String userId) async {
    final existing = await _client
        .from('carts')
        .select(_cartSelect)
        .eq('user_id', userId)
        .maybeSingle();
    if (existing != null) return existing;

    return _client
        .from('carts')
        .insert({'user_id': userId})
        .select(_cartSelect)
        .single();
  }

  @override
  Stream<Cart> watchCart(String userId) async* {
    yield await getCart(userId);
    await for (final changedUserId in _changeController.stream) {
      if (changedUserId == userId) {
        yield await getCart(userId);
      }
    }
  }

  @override
  Future<Cart> getCart(String userId) async {
    final row = await _ensureCartRow(userId);
    return Cart.fromJson(row);
  }

  @override
  Future<Cart> addItem({
    required String userId,
    required ProductVariant variant,
    required double unitPrice,
    int quantity = 1,
  }) async {
    if (quantity <= 0) {
      throw const ValidationFailure('Quantity must be at least 1.');
    }

    final current = await getCart(userId);
    final existingItem = current.items
        .where((i) => i.variantId == variant.variantId)
        .firstOrNull;
    final targetQty = (existingItem?.quantity ?? 0) + quantity;

    final liveVariantRow = await _client
        .from('product_variants')
        .select()
        .eq('variant_id', variant.variantId)
        .single();
    final liveVariant = ProductVariant.fromJson(liveVariantRow);
    if (!liveVariant.checkStock(targetQty)) {
      throw ValidationFailure(
        'Only ${liveVariant.stockQty} available in stock for ${liveVariant.size.label} / ${liveVariant.color}.',
      );
    }

    if (existingItem != null) {
      await _client
          .from('cart_items')
          .update({'quantity': targetQty, 'unit_price': unitPrice})
          .eq('cart_item_id', existingItem.cartItemId);
    } else {
      await _client.from('cart_items').insert({
        'cart_id': current.cartId,
        'variant_id': variant.variantId,
        'quantity': quantity,
        'unit_price': unitPrice,
      });
    }

    await _client
        .from('carts')
        .update({'updated_at': DateTime.now().toIso8601String()})
        .eq('cart_id', current.cartId);

    _changeController.add(userId);
    return getCart(userId);
  }

  @override
  Future<Cart> updateQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      return removeItem(userId: userId, cartItemId: cartItemId);
    }

    final itemRow = await _client
        .from('cart_items')
        .select('cart_id, variant_id, product_variants(*)')
        .eq('cart_item_id', cartItemId)
        .single();
    final variant = ProductVariant.fromJson(
      itemRow['product_variants'] as Map<String, dynamic>,
    );
    if (!variant.checkStock(quantity)) {
      throw ValidationFailure(
        'Only ${variant.stockQty} available in stock.',
      );
    }

    await _client
        .from('cart_items')
        .update({'quantity': quantity})
        .eq('cart_item_id', cartItemId);
    await _client
        .from('carts')
        .update({'updated_at': DateTime.now().toIso8601String()})
        .eq('cart_id', itemRow['cart_id'] as String);

    _changeController.add(userId);
    return getCart(userId);
  }

  @override
  Future<Cart> removeItem({
    required String userId,
    required String cartItemId,
  }) async {
    await _client
        .from('cart_items')
        .delete()
        .eq('cart_item_id', cartItemId);
    _changeController.add(userId);
    return getCart(userId);
  }

  @override
  Future<void> clearCart(String userId) async {
    final cart = await getCart(userId);
    await _client.from('cart_items').delete().eq('cart_id', cart.cartId);
    _changeController.add(userId);
  }
}
