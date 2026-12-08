import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/domain/repositories/auth_repository.dart';
import 'package:clothify/domain/repositories/cart_repository.dart';
import 'package:clothify/domain/repositories/order_repository.dart';
import 'package:clothify/domain/repositories/product_repository.dart';

/**
 * Sealed result representing every exit path of the Checkout Control Flow Graph
 * (`n1`–`n19`, Clothify PDF Table V, Cyclomatic Complexity `CC = 6`).
 */
sealed class CheckoutResult {
  const CheckoutResult();
}

/** Basis Path P1 / P3 (after correction): order committed, stock decremented, cart cleared. */
final class CheckoutSuccess extends CheckoutResult {
  const CheckoutSuccess(this.result);
  final OrderPlacementResult result;
}

/** Basis Path P2: cart is empty (`n3 -> n4 -> n19`). */
final class CheckoutCartEmpty extends CheckoutResult {
  const CheckoutCartEmpty([
    this.message = 'Your cart is empty. Add items before checking out.',
  ]);
  final String message;
}

/** Basis Path P3: shipping address failed local validation (`n6 -> n7`). */
final class CheckoutInvalidAddress extends CheckoutResult {
  const CheckoutInvalidAddress([
    this.message =
        'Please enter a complete shipping address (at least 5 characters).',
  ]);
  final String message;
}

/** Basis Path P4: session token missing or expired (`n9 -> n10 -> n19`). */
final class CheckoutSessionExpired extends CheckoutResult {
  const CheckoutSessionExpired([
    this.message =
        'Your session expired. Please sign in again to place your order.',
  ]);
  final String message;
}

/** Basis Path P5: one or more variants lack sufficient stock (`n12 -> n13 -> n19`). */
final class CheckoutOutOfStock extends CheckoutResult {
  const CheckoutOutOfStock(this.items);
  final List<UnavailableItem> items;
}

/** Basis Path P6: atomic database transaction failed and rolled back (`n15 -> n16 -> n19`). */
final class CheckoutTransactionFailed extends CheckoutResult {
  const CheckoutTransactionFailed([
    this.message = 'Order failed, please try again.',
  ]);
  final String message;
}

/**
 * Coordinates the Checkout and Place Order workflow (Sequence Diagram Fig. 3,
 * System Flowchart Fig. 5, and CFG Table IV/V).
 */
class CheckoutWorkflow {
  /**
   * Constructs a [CheckoutWorkflow] with required repository dependencies.
   *
   * @param authRepository Provides active JWT session verification (`n8`–`n10`).
   * @param productRepository Queries live variant stock levels (`n11`–`n13`).
   * @param cartRepository Loads the customer's cart items (`n2`–`n4`).
   * @param orderRepository Executes the atomic `place_order` transaction (`n14`–`n18`).
   */
  const CheckoutWorkflow({
    required this.authRepository,
    required this.productRepository,
    required this.cartRepository,
    required this.orderRepository,
  });

  final AuthRepository authRepository;
  final ProductRepository productRepository;
  final CartRepository cartRepository;
  final OrderRepository orderRepository;

  /**
   * Validates whether [address] satisfies the minimum length requirement (`>= 5` chars).
   *
   * @param address Raw shipping address entered by the customer.
   * @return `true` if valid.
   */
  static bool isValidAddress(String address) => address.trim().length >= 5;

  /**
   * Executes the checkout control flow graph (`n1`–`n19`) for [userId].
   *
   * @param userId Authenticated customer UUID.
   * @param shippingAddress Destination delivery address.
   * @return A [CheckoutResult] corresponding to one of basis paths P1–P6.
   */
  Future<CheckoutResult> execute({
    required String userId,
    required String shippingAddress,
  }) async {
    // n2–n4: Load cart items & check if empty
    final cart = await cartRepository.getCart(userId);
    if (cart.isEmpty) {
      return const CheckoutCartEmpty();
    }

    // n5–n7: Validate shipping address locally
    if (!isValidAddress(shippingAddress)) {
      return const CheckoutInvalidAddress();
    }

    // n8–n10: Request and validate session token (JWT)
    final token = await authRepository.getSessionToken();
    if (token == null || token.isEmpty) {
      return const CheckoutSessionExpired();
    }

    // n11–n13: Query live stock for every cart variant
    final variantIds = cart.items.map((item) => item.variantId).toList();
    final liveVariants = await productRepository.getVariantsByIds(variantIds);

    final unavailable = <UnavailableItem>[];
    for (final item in cart.items) {
      final liveVariant = liveVariants[item.variantId];
      if (liveVariant == null || !liveVariant.checkStock(item.quantity)) {
        unavailable.add(
          UnavailableItem(
            variantId: item.variantId,
            productTitle: item.productTitle,
            size: liveVariant?.size.label ?? item.size?.label ?? '',
            color: liveVariant?.color ?? item.color,
            requestedQty: item.quantity,
            availableQty: liveVariant?.stockQty ?? 0,
          ),
        );
      }
    }

    if (unavailable.isNotEmpty) {
      return CheckoutOutOfStock(unavailable);
    }

    // n14–n18: Atomic order creation + stock decrement + cart clear
    try {
      final placement = await orderRepository.placeOrder(
        userId: userId,
        shippingAddress: shippingAddress.trim(),
      );
      return CheckoutSuccess(placement);
    } on OutOfStockFailure catch (e) {
      return CheckoutOutOfStock(e.items);
    } on SessionExpiredFailure catch (e) {
      return CheckoutSessionExpired(e.message);
    } on ValidationFailure catch (e) {
      return CheckoutInvalidAddress(e.message);
    } on TransactionFailure catch (e) {
      return CheckoutTransactionFailed(e.message);
    } on Exception {
      return const CheckoutTransactionFailed();
    }
  }
}
