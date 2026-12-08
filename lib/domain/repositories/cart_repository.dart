import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/product_variant.dart';

/**
 * Persistent shopping cart repository contract (Use Case F4).
 */
abstract interface class CartRepository {
  /** Streams persistent cart updates for [userId]. */
  Stream<Cart> watchCart(String userId);

  /** Fetches the current [Cart] owned by [userId]. */
  Future<Cart> getCart(String userId);

  /**
   * Adds [quantity] units of [variant] at [unitPrice] to [userId]'s cart.
   *
   * @param userId Owner user UUID.
   * @param variant Target size/colour SKU.
   * @param unitPrice Unit price at add time.
   * @param quantity Positive unit count to add.
   * @return Updated [Cart].
   */
  Future<Cart> addItem({
    required String userId,
    required ProductVariant variant,
    required double unitPrice,
    int quantity = 1,
  });

  /**
   * Updates the quantity of [cartItemId] (deletes when `quantity <= 0`).
   *
   * @param userId Owner user UUID.
   * @param cartItemId Target cart line UUID.
   * @param quantity Desired quantity.
   * @return Updated [Cart].
   */
  Future<Cart> updateQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  });

  /**
   * Removes [cartItemId] from [userId]'s cart.
   *
   * @param userId Owner user UUID.
   * @param cartItemId Target cart line UUID.
   * @return Updated [Cart].
   */
  Future<Cart> removeItem({
    required String userId,
    required String cartItemId,
  });

  /** Clears all items from [userId]'s cart. */
  Future<void> clearCart(String userId);
}
