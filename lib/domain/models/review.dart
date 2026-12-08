/**
 * Customer product rating and optional fit/fabric review (`Review` in Clothify Fig. 2).
 */
class Review {
  const Review({
    required this.reviewId,
    required this.userId,
    required this.productId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.authorName = 'Verified Buyer',
  });

  final String reviewId;
  final String userId;
  final String productId;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final String authorName;

  Review copyWith({
    String? reviewId,
    String? userId,
    String? productId,
    int? rating,
    String? comment,
    DateTime? createdAt,
    String? authorName,
  }) {
    return Review(
      reviewId: reviewId ?? this.reviewId,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      authorName: authorName ?? this.authorName,
    );
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    final userObj = json['users'] as Map<String, dynamic>?;
    final fullName = userObj?['full_name'] as String?;
    return Review(
      reviewId: json['review_id'] as String,
      userId: json['user_id'] as String,
      productId: json['product_id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      authorName: (fullName != null && fullName.trim().isNotEmpty)
          ? fullName
          : (json['author_name'] as String? ?? 'Verified Buyer'),
    );
  }

  Map<String, dynamic> toJson() => {
        'review_id': reviewId,
        'user_id': userId,
        'product_id': productId,
        'rating': rating,
        'comment': comment,
        'created_at': createdAt.toIso8601String(),
        'author_name': authorName,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Review &&
          runtimeType == other.runtimeType &&
          reviewId == other.reviewId &&
          userId == other.userId &&
          productId == other.productId &&
          rating == other.rating &&
          comment == other.comment &&
          createdAt == other.createdAt &&
          authorName == other.authorName;

  @override
  int get hashCode => Object.hash(
        reviewId,
        userId,
        productId,
        rating,
        comment,
        createdAt,
        authorName,
      );
}
