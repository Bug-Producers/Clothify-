import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/features/catalog/screens/catalog_screen.dart';
import 'package:clothify/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'test_app_harness.dart';

void main() {
  group('Order Status Tracking & Product Reviews (F6, F7)', () {
    testWidgets('views seeded delivered order and submits a product review',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      // Navigate to Orders tab
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();

      expect(find.text('CLF-20261120-9482A1'), findsOneWidget);
      expect(find.text('Delivered'), findsWidgets);

      // Open Order Detail
      await tester.tap(find.byKey(const ValueKey('order-ord-seed-1')));
      await tester.pumpAndSettle();

      expect(find.text('Oxford Tailored Shirt'), findsOneWidget);
      expect(find.text('Selvedge Slim Chino'), findsOneWidget);

      // Rate & Review first order item
      await tester.tap(find.byKey(const ValueKey('rate-item-oi-seed-1')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('review-comment-input')),
        'Clean stitching and accurate fit.',
      );
      await tester.tap(find.byKey(const ValueKey('review-submit-button')));
      await tester.pumpAndSettle();

      expect(
        store.reviews.any(
          (r) => r.comment == 'Clean stitching and accurate fit.',
        ),
        isTrue,
      );
    });

    testWidgets('cancels a pending order from order detail screen',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      // Seed a pending order
      final pendingOrder = store.ordersById['ord-seed-1']!;
      store.ordersById['ord-pending-2'] = pendingOrder.copyWith(
        orderId: 'ord-pending-2',
        trackingId: 'CLF-PENDING-2',
        status: OrderStatus.pending,
      );

      await pumpClothifyApp(tester, store: store);

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('order-ord-pending-2')));
      await tester.pumpAndSettle();

      final cancelBtn = find.byKey(const ValueKey('cancel-order-button'));
      await tester.scrollUntilVisible(cancelBtn, 120);
      await tester.ensureVisible(cancelBtn);
      await tester.pumpAndSettle();
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel Order'));
      await tester.pumpAndSettle();

      expect(find.text('This order has been cancelled.'), findsOneWidget);
    });

    testWidgets(
        'pending order hides tracking until admin accepts, then tracks through delivered',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      final seeded = store.ordersById['ord-seed-1']!;
      store.ordersById['ord-live-1'] = seeded.copyWith(
        orderId: 'ord-live-1',
        trackingId: 'CLF-LIVE-999',
        status: OrderStatus.pending,
      );

      await pumpClothifyApp(tester, store: store);

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();

      // Pending order shows Pending Approval instead of revealing tracking ID yet
      expect(find.text('Order Pending Approval'), findsOneWidget);
      expect(find.text('CLF-LIVE-999'), findsNothing);

      // Open order detail
      await tester.tap(find.byKey(const ValueKey('order-ord-live-1')));
      await tester.pumpAndSettle();
      expect(find.text('Pending Store Approval'), findsOneWidget);
      expect(find.textContaining('CLF-LIVE-999'), findsNothing);

      // Simulate Admin accepting the order (PENDING -> CONFIRMED)
      store.ordersById['ord-live-1'] =
          store.ordersById['ord-live-1']!.copyWith(status: OrderStatus.confirmed);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).last),
      );
      container.invalidate(orderDetailProvider('ord-live-1'));
      container.invalidate(ordersProvider);
      await tester.pumpAndSettle();

      expect(find.text('Tracking ID: CLF-LIVE-999'), findsOneWidget);
      expect(
        find.text('Your order has been accepted and is being prepared for shipment.'),
        findsOneWidget,
      );

      // Simulate Admin marking order delivered (CONFIRMED -> DELIVERED)
      store.ordersById['ord-live-1'] =
          store.ordersById['ord-live-1']!.copyWith(status: OrderStatus.delivered);
      container.invalidate(orderDetailProvider('ord-live-1'));
      container.invalidate(ordersProvider);
      await tester.pumpAndSettle();

      expect(
        find.text('Your order has been delivered! Thank you for shopping with Clothify.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('cancel-order-button')), findsNothing);
    });

    testWidgets(
        'tapping AppBar back button on order detail opened via go() returns to home catalog',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      GoRouter.of(tester.element(find.byType(CatalogScreen)))
          .go('/orders/ord-seed-1');
      await tester.pumpAndSettle();

      expect(find.text('Order Details'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('order-detail-back-button')));
      await tester.pumpAndSettle();

      expect(find.byType(CatalogScreen), findsOneWidget);
      expect(find.text('Order Details'), findsNothing);
    });

    testWidgets(
        'system back on order detail opened via go() returns to home catalog instead of exiting',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      GoRouter.of(tester.element(find.byType(CatalogScreen)))
          .go('/orders/ord-seed-1');
      await tester.pumpAndSettle();

      expect(find.text('Order Details'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(CatalogScreen), findsOneWidget);
      expect(find.text('Order Details'), findsNothing);
    });
  });
}
