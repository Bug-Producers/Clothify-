import 'dart:async';

import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Fetches all customer reviews for a given `productId` (Use Case F7).
 */
final productReviewsProvider =
    FutureProvider.family<List<Review>, String>((ref, productId) async {
  return ref.watch(reviewRepositoryProvider).getReviewsForProduct(productId);
});

/**
 * Checks whether the signed-in user has a non-cancelled purchase of `productId`.
 */
final hasPurchasedProductProvider =
    FutureProvider.family<bool, String>((ref, productId) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return false;
  return ref.watch(reviewRepositoryProvider).hasUserPurchasedProduct(
        userId: user.userId,
        productId: productId,
      );
});

/**
 * MVVM ViewModel for submitting and editing 1–5 star ratings and optional fit
 * reviews, then refreshing product average ratings (Use Case F7).
 *
 * @see ReviewRepository
 */
class ReviewsViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /**
   * Creates a new review or updates [existingReviewId] for [productId].
   *
   * @param productId Target product identifier.
   * @param rating Mandatory integer rating in `[1, 5]`.
   * @param comment Optional written fit & fabric review.
   * @param existingReviewId Present when editing an existing review.
   * @return `true` if the review was saved and average ratings refreshed.
   */
  Future<bool> submitOrEdit({
    required String productId,
    required int rating,
    String comment = '',
    String? existingReviewId,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(reviewRepositoryProvider);
      if (existingReviewId != null) {
        await repo.editReview(
          reviewId: existingReviewId,
          rating: rating,
          comment: comment,
        );
      } else {
        await repo.submitReview(
          userId: user.userId,
          productId: productId,
          rating: rating,
          comment: comment,
        );
      }
      ref.invalidate(productReviewsProvider(productId));
      ref.invalidate(productDetailProvider(productId));
      ref.invalidate(catalogProductsProvider);
    });
    return !state.hasError;
  }
}

/**
 * Provides the [ReviewsViewModel] used by [ReviewDialog].
 */
final reviewsViewModelProvider =
    AutoDisposeAsyncNotifierProvider<ReviewsViewModel, void>(
  ReviewsViewModel.new,
);
