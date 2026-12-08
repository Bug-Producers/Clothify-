/**
 * Represents a cart line whose requested quantity exceeds current variant stock.
 */
class UnavailableItem {
  /**
   * Creates an [UnavailableItem] stock discrepancy descriptor.
   *
   * @param variantId Unique identifier of the affected product variant.
   * @param productTitle Display title of the product.
   * @param size Size label of the variant.
   * @param color Colour label of the variant.
   * @param requestedQty Quantity requested in the customer's cart.
   * @param availableQty Current available stock in the database.
   */
  const UnavailableItem({
    required this.variantId,
    required this.productTitle,
    required this.size,
    required this.color,
    required this.requestedQty,
    required this.availableQty,
  });

  final String variantId;
  final String productTitle;
  final String size;
  final String color;
  final int requestedQty;
  final int availableQty;

  /** Formatted display label combining product title, size, and colour. */
  String get displayLabel => '$productTitle ($size / $color)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnavailableItem &&
          runtimeType == other.runtimeType &&
          variantId == other.variantId &&
          productTitle == other.productTitle &&
          size == other.size &&
          color == other.color &&
          requestedQty == other.requestedQty &&
          availableQty == other.availableQty;

  @override
  int get hashCode => Object.hash(
        variantId,
        productTitle,
        size,
        color,
        requestedQty,
        availableQty,
      );
}

/**
 * Sealed application exception hierarchy for typed error handling across
 * Model, Repository, Service, and ViewModel layers.
 */
sealed class AppException implements Exception {
  /**
   * Creates an [AppException] carrying a user-facing error [message].
   *
   * @param message Human-readable error explanation.
   */
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/** Authentication or role-authorization failure. */
final class AuthFailure extends AppException {
  const AuthFailure(super.message);
}

/** Input or business-rule validation failure. */
final class ValidationFailure extends AppException {
  const ValidationFailure(super.message);
}

/** Failure raised when an active JWT session is missing or expired. */
final class SessionExpiredFailure extends AppException {
  const SessionExpiredFailure([
    super.message = 'Your session has expired. Please sign in again.',
  ]);
}

/** Failure raised when one or more cart items exceed available stock at checkout. */
final class OutOfStockFailure extends AppException {
  const OutOfStockFailure(
    this.items, [
    super.message =
        'Some items in your cart are no longer available in the requested quantity.',
  ]);

  final List<UnavailableItem> items;
}

/** Failure raised when an atomic checkout database transaction rolls back. */
final class TransactionFailure extends AppException {
  const TransactionFailure([
    super.message = 'Order failed, please try again.',
  ]);
}

/** Failure raised when a requested domain record does not exist. */
final class NotFoundFailure extends AppException {
  const NotFoundFailure(super.message);
}
