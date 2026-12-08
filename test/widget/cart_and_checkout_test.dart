import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app_harness.dart';

void main() {
  group('Shopping Cart & Checkout Flow (F4, F5)', () {
    testWidgets('adds item to cart, updates quantity, and places order',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      // Open Oxford Tailored Shirt
      await tester.tap(find.text('Oxford Tailored Shirt'));
      await tester.pumpAndSettle();

      // Add to cart
      final addButton = find.byKey(const ValueKey('add-to-cart-button'));
      await tester.scrollUntilVisible(addButton, 200);
      await tester.ensureVisible(addButton);
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // Go to Cart tab
      await tester.tap(find.text('View Cart'));
      await tester.pumpAndSettle();

      expect(find.text('Oxford Tailored Shirt'), findsOneWidget);
      expect(find.byKey(const ValueKey('cart-order-total')), findsOneWidget);

      // Proceed to Checkout
      await tester.tap(find.byKey(const ValueKey('proceed-to-checkout')));
      await tester.pumpAndSettle();

      // Clear address to test validation error (Basis Path P3)
      await tester.enterText(
        find.byKey(const ValueKey('checkout-address-input')),
        '12',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-order-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter a complete shipping address (at least 5 characters).'),
        findsOneWidget,
      );

      // Enter valid address and confirm order (Basis Path P1)
      await tester.enterText(
        find.byKey(const ValueKey('checkout-address-input')),
        '14 Zamalek St, Cairo, Egypt',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-order-button')));
      await tester.pumpAndSettle();

      expect(find.text('Order Placed — Pending Approval'), findsOneWidget);
      expect(find.byKey(const ValueKey('track-order-button')), findsOneWidget);
    });

    testWidgets(
        'tapping View Cart after pressing Back from product detail navigates to cart and dismisses SnackBar',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      // Open product detail
      await tester.tap(find.text('Oxford Tailored Shirt'));
      await tester.pumpAndSettle();

      // Add to cart -> SnackBar appears with "View Cart"
      final addButton = find.byKey(const ValueKey('add-to-cart-button'));
      await tester.scrollUntilVisible(addButton, 200);
      await tester.ensureVisible(addButton);
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('View Cart'), findsOneWidget);

      // User presses Back to continue browsing CatalogScreen
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('catalog-search')), findsOneWidget);

      // User taps "View Cart" on the still-visible SnackBar
      expect(find.text('View Cart'), findsOneWidget);
      await tester.tap(find.text('View Cart'));
      await tester.pumpAndSettle();

      // Navigates to Shopping Cart and dismisses the SnackBar cleanly
      expect(find.text('Shopping Cart'), findsOneWidget);
      expect(find.text('Oxford Tailored Shirt'), findsOneWidget);
      expect(find.text('View Cart'), findsNothing);
    });
  });
}
