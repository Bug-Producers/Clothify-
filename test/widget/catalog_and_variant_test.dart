import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app_harness.dart';

void main() {
  group('Catalog Browsing & Variant Stock Selection (F2, F3)', () {
    testWidgets('filters by category and search query', (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      await tester.tap(find.byKey(const ValueKey('category-WOMEN')));
      await tester.pumpAndSettle();

      expect(find.text('Linen Wrap Midi Dress'), findsOneWidget);
      expect(find.text('Oxford Tailored Shirt'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('category-ALL')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('catalog-search')),
        'Hoodie',
      );
      await tester.pumpAndSettle();

      expect(find.text('Organic Fleece Hoodie'), findsOneWidget);
      expect(find.text('Linen Wrap Midi Dress'), findsNothing);
    });

    testWidgets(
        'product detail disables Add to Cart for out-of-stock variant and enables for in-stock',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      // Tap Oxford Tailored Shirt (size L / White has 0 stock)
      await tester.tap(find.text('Oxford Tailored Shirt'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('size-L')));
      await tester.pumpAndSettle();

      expect(find.text('Out of stock'), findsOneWidget);
      final addButtonFinder = find.byKey(const ValueKey('add-to-cart-button'));
      await tester.scrollUntilVisible(addButtonFinder, 120);
      final unavailableBtn = tester.widget<FilledButton>(addButtonFinder);
      expect(unavailableBtn.onPressed, isNull);

      // Switch to Size M (8 in stock)
      final sizeMFinder = find.byKey(const ValueKey('size-M'));
      await tester.scrollUntilVisible(sizeMFinder, -120);
      await tester.tap(sizeMFinder);
      await tester.pumpAndSettle();

      expect(find.text('8 in stock'), findsOneWidget);
      await tester.scrollUntilVisible(addButtonFinder, 120);
      final enabledBtn = tester.widget<FilledButton>(addButtonFinder);
      expect(enabledBtn.onPressed, isNotNull);
    });

    testWidgets('opens filter bottom sheet and filters by size',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      await tester.tap(find.byKey(const ValueKey('open-filter-sheet')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('XXL'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('apply-filters-button')));
      await tester.pumpAndSettle();

      expect(find.text('Merino Crewneck Sweater'), findsOneWidget);
      expect(find.text('Oxford Tailored Shirt'), findsNothing);
    });
  });
}
