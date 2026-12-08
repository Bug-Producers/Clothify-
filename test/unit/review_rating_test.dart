import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_review_repository.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryStore store;
  late InMemoryReviewRepository reviewRepo;

  setUp(() {
    store = InMemoryStore(startAuthenticated: true);
    reviewRepo = InMemoryReviewRepository(store);
  });

  tearDown(() => store.dispose());

  group('Product Ratings & Fit Reviews (F7)', () {
    const oxfordId = '11111111-1111-4111-8111-111111111101';
    const hoodieId = '33333333-3333-4333-8333-333333333301';

    test('verifies purchase history from seeded orders', () async {
      final boughtOxford = await reviewRepo.hasUserPurchasedProduct(
        userId: SeedData.demoUserId,
        productId: oxfordId,
      );
      final boughtHoodie = await reviewRepo.hasUserPurchasedProduct(
        userId: SeedData.demoUserId,
        productId: hoodieId,
      );

      expect(boughtOxford, isTrue);
      expect(boughtHoodie, isFalse);
    });

    test('submitting a star-only review updates average rating', () async {
      // Seeded Oxford has ratings 5 and 4 (avg 4.5). Adding 3 -> avg 4.0
      final review = await reviewRepo.submitReview(
        userId: SeedData.demoUserId,
        productId: oxfordId,
        rating: 3,
      );

      expect(review.rating, 3);
      expect(review.comment, isEmpty);
      expect(store.productsById[oxfordId]!.averageRating, 4.0);
    });

    test('editing existing review recalculates average rating', () async {
      final created = await reviewRepo.submitReview(
        userId: SeedData.demoUserId,
        productId: oxfordId,
        rating: 3,
        comment: 'Nice fit',
      );

      final edited = await reviewRepo.editReview(
        reviewId: created.reviewId,
        rating: 5,
        comment: 'Even better after wash',
      );

      expect(edited.rating, 5);
      expect(edited.comment, 'Even better after wash');
      // Ratings: 5, 4, 5 -> 14 / 3 = 4.67
      expect(store.productsById[oxfordId]!.averageRating, 4.67);
    });

    test('rejects ratings outside 1..5', () async {
      expect(
        () => reviewRepo.submitReview(
          userId: SeedData.demoUserId,
          productId: oxfordId,
          rating: 0,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => reviewRepo.submitReview(
          userId: SeedData.demoUserId,
          productId: oxfordId,
          rating: 6,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
