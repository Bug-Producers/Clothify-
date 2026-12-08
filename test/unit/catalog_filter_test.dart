import 'package:clothify/data/in_memory/in_memory_product_repository.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/repositories/product_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryStore store;
  late InMemoryProductRepository repo;

  setUp(() {
    store = InMemoryStore();
    repo = InMemoryProductRepository(store);
  });

  tearDown(() => store.dispose());

  group('Catalog Search & Filtering (F2)', () {
    test('returns all 12 seeded products when filter is empty', () async {
      final products = await repo.getProducts();
      expect(products, hasLength(12));
    });

    test('filters by category (MEN, WOMEN, KIDS)', () async {
      final men = await repo.getProducts(
        const ProductFilter(category: Category.men),
      );
      final women = await repo.getProducts(
        const ProductFilter(category: Category.women),
      );
      final kids = await repo.getProducts(
        const ProductFilter(category: Category.kids),
      );

      expect(men, hasLength(4));
      expect(women, hasLength(4));
      expect(kids, hasLength(4));
      expect(men.every((p) => p.category == Category.men), isTrue);
    });

    test('searches by product title case-insensitively', () async {
      final results = await repo.getProducts(
        const ProductFilter(searchQuery: 'oxford'),
      );
      expect(results, hasLength(1));
      expect(results.first.title, 'Oxford Tailored Shirt');
    });

    test('filters by price range and available size', () async {
      final results = await repo.getProducts(
        const ProductFilter(
          minPrice: 50,
          maxPrice: 80,
          size: ClothingSize.s,
        ),
      );

      expect(results, isNotEmpty);
      for (final p in results) {
        expect(p.price, inInclusiveRange(50, 80));
        expect(
          p.variants.any((v) => v.size == ClothingSize.s && v.stockQty > 0),
          isTrue,
        );
      }
    });

    test('expanded offline catalog provides 150 products (50 per category)',
        () async {
      final expandedStore = InMemoryStore(includeExpandedCatalog: true);
      addTearDown(expandedStore.dispose);
      final expandedRepo = InMemoryProductRepository(expandedStore);

      final all = await expandedRepo.getProducts();
      final men =
          await expandedRepo.getProducts(const ProductFilter(category: Category.men));
      final women = await expandedRepo
          .getProducts(const ProductFilter(category: Category.women));
      final kids =
          await expandedRepo.getProducts(const ProductFilter(category: Category.kids));

      expect(all, hasLength(150));
      expect(men, hasLength(50));
      expect(women, hasLength(50));
      expect(kids, hasLength(50));
      expect(all.every((p) => p.variants.isNotEmpty), isTrue);
    });
  });
}
