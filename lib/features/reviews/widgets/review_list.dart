import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/rating_stars.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Displays product customer reviews with optional fit & fabric commentary (F7).
class ReviewList extends StatelessWidget {
  const ReviewList({
    super.key,
    required this.reviews,
  });

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (reviews.isEmpty) {
      return Text(
        'No reviews yet. Be the first verified buyer to share fit notes.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final dateFmt = DateFormat.yMMMd();
    return Column(
      children: reviews.map((review) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        review.authorName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        dateFmt.format(review.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  RatingStars(rating: review.rating.toDouble(), size: 16),
                  if (review.comment.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(review.comment, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
