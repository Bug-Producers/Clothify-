import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/domain/repositories/review_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Supabase PostgREST implementation of [ReviewRepository] backed by `reviews`
 * and the `recalculate_product_rating` database trigger (Use Case F7).
 *
 * @see ReviewRepository
 */
class SupabaseReviewRepository implements ReviewRepository {
  /**
   * Creates a [SupabaseReviewRepository] backed by [_client].
   *
   * @param _client Initialized [SupabaseClient] instance.
   */
  SupabaseReviewRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Review>> getReviewsForProduct(String productId) async {
    final rows = await _client
        .from('reviews')
        .select('*, users(full_name)')
        .eq('product_id', productId)
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((row) => Review.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<bool> hasUserPurchasedProduct({
    required String userId,
    required String productId,
  }) async {
    final rows = await _client
        .from('orders')
        .select('order_id, status, order_items!inner(product_variants!inner(product_id))')
        .eq('user_id', userId)
        .neq('status', 'CANCELLED')
        .eq('order_items.product_variants.product_id', productId)
        .limit(1);
    return (rows as List<dynamic>).isNotEmpty;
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

    final row = await _client
        .from('reviews')
        .upsert(
          {
            'user_id': userId,
            'product_id': productId,
            'rating': rating,
            'comment': comment.trim(),
          },
          onConflict: 'user_id,product_id',
        )
        .select('*, users(full_name)')
        .single();
    return Review.fromJson(row);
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

    final row = await _client
        .from('reviews')
        .update({
          'rating': rating,
          'comment': comment.trim(),
        })
        .eq('review_id', reviewId)
        .select('*, users(full_name)')
        .single();
    return Review.fromJson(row);
  }
}
