import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/cart_item.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/repositories/cart_repository.dart';
import 'package:collection/collection.dart';

class InMemoryCartRepository implements CartRepository {
  InMemoryCartRepository(this._store);

  final InMemoryStore _store;

  Cart _ensureCart(String userId) {
    final existing = _store.cartsByUserId[userId];
    if (existing != null) return _hydrateCart(existing);
    final created = Cart(
      cartId: _store.nextId('cart'),
      userId: userId,
      updatedAt: DateTime.now(),
    );
    _store.cartsByUserId[userId] = created;
    return created;
  }

  Cart _hydrateCart(Cart cart) {
    final hydratedItems = cart.items.map((item) {
      final variant = _store.variantsById[item.variantId];
      final product =
          variant == null ? null : _store.productsById[variant.productId];
      return item.copyWith(
        productId: product?.productId ?? item.productId,
        productTitle: product?.title ?? item.productTitle,
        productImageUrl: product?.imageUrl ?? item.productImageUrl,
        size: variant?.size ?? item.size,
        color: variant?.color ?? item.color,
        availableStock: variant?.stockQty ?? item.availableStock,
      );
    }).toList();
    return cart.copyWith(items: hydratedItems);
  }

  @override
  Stream<Cart> watchCart(String userId) async* {
    yield _ensureCart(userId);
    await for (final changedUserId in _store.cartUserChangedController.stream) {
      if (changedUserId == userId) {
        yield _ensureCart(userId);
      }
    }
  }

  @override
  Future<Cart> getCart(String userId) async => _ensureCart(userId);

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

    final liveVariant = _store.variantsById[variant.variantId] ?? variant;
    final cart = _ensureCart(userId);
    final existing =
        cart.items.firstWhereOrNull((i) => i.variantId == liveVariant.variantId);
    final targetQty = (existing?.quantity ?? 0) + quantity;

    if (!liveVariant.checkStock(targetQty)) {
      throw ValidationFailure(
        'Only ${liveVariant.stockQty} available in stock for ${liveVariant.size.label} / ${liveVariant.color}.',
      );
    }

    final product = _store.productsById[liveVariant.productId];
    final updatedItems = existing != null
        ? [
            for (final item in cart.items)
              if (item.cartItemId == existing.cartItemId)
                item.copyWith(
                  quantity: targetQty,
                  unitPrice: unitPrice,
                  availableStock: liveVariant.stockQty,
                )
              else
                item,
          ]
        : [
            ...cart.items,
            CartItem(
              cartItemId: _store.nextId('ci'),
              variantId: liveVariant.variantId,
              quantity: quantity,
              unitPrice: unitPrice,
              productId: liveVariant.productId,
              productTitle: product?.title ?? '',
              productImageUrl: product?.imageUrl ?? '',
              size: liveVariant.size,
              color: liveVariant.color,
              availableStock: liveVariant.stockQty,
            ),
          ];

    final updatedCart = cart.copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
    _store.cartsByUserId[userId] = updatedCart;
    _store.emitCart(userId);
    return _hydrateCart(updatedCart);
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
    final cart = _ensureCart(userId);
    final target =
        cart.items.firstWhereOrNull((i) => i.cartItemId == cartItemId);
    if (target == null) {
      throw const NotFoundFailure('Cart item not found.');
    }

    final liveVariant = _store.variantsById[target.variantId];
    if (liveVariant != null && !liveVariant.checkStock(quantity)) {
      throw ValidationFailure(
        'Only ${liveVariant.stockQty} available in stock.',
      );
    }

    final updatedCart = cart.copyWith(
      items: [
        for (final item in cart.items)
          if (item.cartItemId == cartItemId)
            item.copyWith(
              quantity: quantity,
              availableStock: liveVariant?.stockQty ?? item.availableStock,
            )
          else
            item,
      ],
      updatedAt: DateTime.now(),
    );
    _store.cartsByUserId[userId] = updatedCart;
    _store.emitCart(userId);
    return _hydrateCart(updatedCart);
  }

  @override
  Future<Cart> removeItem({
    required String userId,
    required String cartItemId,
  }) async {
    final cart = _ensureCart(userId);
    final updatedCart = cart.copyWith(
      items: cart.items.where((i) => i.cartItemId != cartItemId).toList(),
      updatedAt: DateTime.now(),
    );
    _store.cartsByUserId[userId] = updatedCart;
    _store.emitCart(userId);
    return _hydrateCart(updatedCart);
  }

  @override
  Future<void> clearCart(String userId) async {
    final cart = _ensureCart(userId);
    _store.cartsByUserId[userId] = cart.copyWith(
      items: const [],
      updatedAt: DateTime.now(),
    );
    _store.emitCart(userId);
  }
}
