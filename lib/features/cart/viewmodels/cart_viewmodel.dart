import 'dart:async';

import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Streams the persistent [Cart] for the currently authenticated user (Use Case F4).
 *
 * Emits `null` when no user is signed in.
 */
final cartProvider = StreamProvider<Cart?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream<Cart?>.value(null);
  }
  return ref.watch(cartRepositoryProvider).watchCart(user.userId);
});

/**
 * Derived total item count displayed on the Cart navigation badge.
 */
final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).valueOrNull?.totalItemCount ?? 0;
});

/**
 * Derived cart subtotal computed from active [Cart] line totals.
 */
final cartSubtotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).valueOrNull?.getSubtotal() ?? 0.0;
});

/**
 * MVVM ViewModel handling shopping cart mutations: adding variants, adjusting
 * quantities, and removing line items (Use Case F4).
 *
 * @see CartRepository
 */
class CartViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /**
   * Adds [quantity] units of [variant] at [unitPrice] to the active user's cart.
   *
   * @param variant Selected size/colour SKU to add.
   * @param unitPrice Current product unit price.
   * @param quantity Number of units to add (defaults to `1`).
   * @return `true` when the item was added within available stock.
   */
  Future<bool> addItem({
    required ProductVariant variant,
    required double unitPrice,
    int quantity = 1,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(cartRepositoryProvider).addItem(
            userId: user.userId,
            variant: variant,
            unitPrice: unitPrice,
            quantity: quantity,
          );
    });
    return !state.hasError;
  }

  /**
   * Updates an existing cart line identified by [cartItemId] to [quantity].
   *
   * Quantities `<= 0` remove the line item automatically.
   *
   * @param cartItemId Identifier of the cart line item.
   * @param quantity Desired new quantity.
   * @return `true` if the update succeeded.
   */
  Future<bool> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(cartRepositoryProvider).updateQuantity(
            userId: user.userId,
            cartItemId: cartItemId,
            quantity: quantity,
          );
    });
    return !state.hasError;
  }

  /**
   * Removes the line item identified by [cartItemId] from the active cart.
   *
   * @param cartItemId Identifier of the cart item to remove.
   * @return `true` if removal succeeded.
   */
  Future<bool> removeItem(String cartItemId) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(cartRepositoryProvider).removeItem(
            userId: user.userId,
            cartItemId: cartItemId,
          );
    });
    return !state.hasError;
  }
}

/**
 * Provides the [CartViewModel] used by product detail and shopping cart Views.
 */
final cartViewModelProvider =
    AutoDisposeAsyncNotifierProvider<CartViewModel, void>(CartViewModel.new);
