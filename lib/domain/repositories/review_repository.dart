import 'package:clothify/domain/models/review.dart';

/**
 * Product rating and optional fit/fabric review repository contract (Use Case F7).
 */
abstract interface class ReviewRepository {
  /** Lists all reviews submitted for [productId], newest first. */
  Future<List<Review>> getReviewsForProduct(String productId);

  /**
   * Checks whether [userId] has a non-cancelled purchase containing [productId].
   *
   * @param userId Customer UUID.
   * @param productId Product UUID.
   * @return `true` if the customer purchased the product.
   */
  Future<bool> hasUserPurchasedProduct({
    required String userId,
    required String productId,
  });

  /**
   * Submits or updates a customer's rating and optional fit review for [productId].
   *
   * @param userId Customer UUID.
   * @param productId Product UUID.
   * @param rating Mandatory integer rating in `[1, 5]`.
   * @param comment Optional written fit & fabric review.
   * @return Saved [Review].
   */
  Future<Review> submitReview({
    required String userId,
    required String productId,
    required int rating,
    String comment = '',
  });

  /**
   * Edits an existing review identified by [reviewId].
   *
   * @param reviewId Target review UUID.
   * @param rating Updated rating in `[1, 5]`.
   * @param comment Updated optional review text.
   * @return Updated [Review].
   */
  Future<Review> editReview({
    required String reviewId,
    required int rating,
    String comment = '',
  });
}
