import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/domain/repositories/review_repository.dart';
import 'package:collection/collection.dart';

class InMemoryReviewRepository implements ReviewRepository {
  InMemoryReviewRepository(this._store);

  final InMemoryStore _store;

  @override
  Future<List<Review>> getReviewsForProduct(String productId) async {
    final list = _store.reviews
        .where((r) => r.productId == productId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<bool> hasUserPurchasedProduct({
    required String userId,
    required String productId,
  }) async {
    return _store.ordersById.values.any(
      (order) =>
          order.userId == userId &&
          order.status != OrderStatus.cancelled &&
          order.items.any((item) => item.productId == productId),
    );
  }

  @override
  Future<Review> submitReview({
    required String userId,
    required String productId,
    required int rating,
    String comment = '',
  }) async {
    if (rating < 1 || rating > 5) {
      throw const ValidationFailure('Rating must be between 1 and 5 stars.');
    }

    final existingIdx = _store.reviews.indexWhere(
      (r) => r.userId == userId && r.productId == productId,
    );
    if (existingIdx != -1) {
      return editReview(
        reviewId: _store.reviews[existingIdx].reviewId,
        rating: rating,
        comment: comment,
      );
    }

    final author = _store.usersById[userId]?.fullName ?? 'Verified Buyer';
    final review = Review(
      reviewId: _store.nextId('rev'),
      userId: userId,
      productId: productId,
      rating: rating,
      comment: comment.trim(),
      createdAt: DateTime.now(),
      authorName: author,
    );
    _store.reviews.add(review);
    _store.recalculateAverageRating(productId);
    return review;
  }

  @override
  Future<Review> editReview({
    required String reviewId,
    required int rating,
    String comment = '',
  }) async {
    if (rating < 1 || rating > 5) {
      throw const ValidationFailure('Rating must be between 1 and 5 stars.');
    }
    final existing =
        _store.reviews.firstWhereOrNull((r) => r.reviewId == reviewId);
    if (existing == null) {
      throw const NotFoundFailure('Review not found.');
    }
    final idx = _store.reviews.indexOf(existing);
    final updated = existing.copyWith(
      rating: rating,
      comment: comment.trim(),
    );
    _store.reviews[idx] = updated;
    _store.recalculateAverageRating(existing.productId);
    return updated;
  }
}
