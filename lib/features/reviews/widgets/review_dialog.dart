import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/rating_stars.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/features/reviews/viewmodels/reviews_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Modal dialog View bound to [ReviewsViewModel] for submitting or editing a
 * mandatory 1–5 star rating and optional fit & fabric review (Use Case F7).
 */
class ReviewDialog extends ConsumerStatefulWidget {
  const ReviewDialog({
    super.key,
    required this.productId,
    required this.productTitle,
    this.existingReview,
  });

  final String productId;
  final String productTitle;
  final Review? existingReview;

  @override
  ConsumerState<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends ConsumerState<ReviewDialog> {
  late int _rating;
  late final TextEditingController _commentController;

  @override
  void initState() {
    super.initState();
    _rating = widget.existingReview?.rating ?? 5;
    _commentController =
        TextEditingController(text: widget.existingReview?.comment ?? '');
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await ref.read(reviewsViewModelProvider.notifier).submitOrEdit(
          productId: widget.productId,
          rating: _rating,
          comment: _commentController.text,
          existingReviewId: widget.existingReview?.reviewId,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reviewState = ref.watch(reviewsViewModelProvider);

    return AlertDialog(
      title: Text(
        widget.existingReview != null ? 'Edit Your Review' : 'Rate Product',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.productTitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Star Rating (required)',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.xxs),
            RatingStars(
              rating: _rating.toDouble(),
              size: 30,
              onSelected: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const ValueKey('review-comment-input'),
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Fit & fabric review (optional)',
                hintText: 'How does it fit? How is the fabric quality?',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: reviewState.isLoading
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('review-submit-button'),
          onPressed: reviewState.isLoading ? null : _submit,
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
