import 'package:clothify/core/config/app_mode.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/features/admin/widgets/admin_catalog_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app_harness.dart';

void main() {
  group('Admin Web vs Customer Mobile Split (RBAC)', () {
    testWidgets('customerMobile hides admin dashboard entry completely',
        (tester) async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);

      await pumpClothifyApp(
        tester,
        store: store,
        appMode: AppMode.customerMobile,
      );

      expect(
        find.byKey(const ValueKey('open-admin-dashboard')),
        findsNothing,
      );

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('profile-open-admin')),
        findsNothing,
      );
    });

    testWidgets(
        'adminWeb blocks non-admin customers and lets admins sign directly into dashboard',
        (tester) async {
      final store = InMemoryStore();
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store, appMode: AppMode.adminWeb);

      // Admin Web Login hides self-registration link
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.byKey(const ValueKey('go-to-register')), findsNothing);

      // Customer account is denied on Admin Web
      final customerFill = find.byKey(const ValueKey('fill-demo-credentials'));
      await tester.ensureVisible(customerFill);
      await tester.pumpAndSettle();
      await tester.tap(customerFill);
      await tester.pump();

      final submitBtn = find.byKey(const ValueKey('login-submit'));
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Administrator Access Required'), findsOneWidget);
      expect(find.text('Overview'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('admin-denied-logout')));
      await tester.pumpAndSettle();

      // Admin logs directly into Admin Dashboard
      final adminFill = find.byKey(const ValueKey('fill-admin-credentials'));
      await tester.ensureVisible(adminFill);
      await tester.pumpAndSettle();
      await tester.tap(adminFill);
      await tester.pump();

      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Overview tab KPIs
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Revenue'), findsOneWidget);

      // Catalog tab: add new product
      await tester.tap(find.text('Catalog'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('admin-add-product')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('admin-product-title')),
        'Wool Overcoat',
      );
      await tester.enterText(
        find.byKey(const ValueKey('admin-product-price')),
        '189.00',
      );
      await tester.tap(find.byKey(const ValueKey('admin-product-save')));
      await tester.pumpAndSettle();

      final overcoatFinder = find.text('Wool Overcoat');
      await tester.scrollUntilVisible(
        overcoatFinder,
        250,
        scrollable: find.descendant(
          of: find.byType(AdminCatalogTab),
          matching: find.byType(Scrollable),
        ),
      );
      expect(overcoatFinder, findsOneWidget);

      // Orders tab
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('CLF-20261120-9482A1'), findsOneWidget);

      // Users tab
      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();
      expect(find.text('demo@clothify.app • Customer'), findsOneWidget);

      // Sign out from Admin Dashboard returns to Login
      await tester.tap(find.byKey(const ValueKey('admin-logout')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('login-submit')), findsOneWidget);
    });

    testWidgets(
        'adminWeb renders desktop sidebar and sections cleanly at 1440x900',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = InMemoryStore();
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store, appMode: AppMode.adminWeb);

      final adminFill = find.byKey(const ValueKey('fill-admin-credentials'));
      await tester.tap(adminFill);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await tester.pumpAndSettle();

      // Desktop left sidebar navigation items
      expect(find.byKey(const ValueKey('admin-nav-overview')), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-orders')), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-catalog')), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-nav-stock')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('admin-nav-categories')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('admin-nav-users')), findsOneWidget);
      expect(find.text('Store Overview'), findsOneWidget);
      expect(find.text('Total Orders'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('admin-nav-orders')));
      await tester.pumpAndSettle();
      expect(find.text('Order Management'), findsOneWidget);
      expect(find.text('CLF-20261120-9482A1'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('admin-nav-catalog')));
      await tester.pumpAndSettle();
      expect(find.text('Catalog & Inventory'), findsOneWidget);
      expect(find.byKey(const ValueKey('admin-catalog-search')), findsOneWidget);

      // Stock Management tab: filter Out of Stock and quick-restock +10
      await tester.tap(find.byKey(const ValueKey('admin-nav-stock')));
      await tester.pumpAndSettle();
      expect(find.text('Stock Management'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('admin-stock-filter-outOfStock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-stock-restock-v-m1-l-wht')));
      await tester.pumpAndSettle();
      expect(store.variantsById['v-m1-l-wht']?.stockQty, 10);

      // Category Management tab: create custom category 'Streetwear'
      await tester.tap(find.byKey(const ValueKey('admin-nav-categories')));
      await tester.pumpAndSettle();
      expect(find.text('Category Management'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('admin-add-category')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('admin-category-label')),
        'Streetwear',
      );
      await tester.tap(find.byKey(const ValueKey('admin-category-save')));
      await tester.pumpAndSettle();
      expect(find.text('Streetwear'), findsOneWidget);
      expect(find.text('STREETWEAR'), findsOneWidget);

      // Custom category appears in Add Product dropdown
      await tester.tap(find.byKey(const ValueKey('admin-nav-catalog')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-add-product')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-product-category')));
      await tester.pumpAndSettle();
      expect(find.text('Streetwear').last, findsOneWidget);
      await tester.tap(find.text('Streetwear').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('admin-nav-users')));
      await tester.pumpAndSettle();
      expect(find.text('User Directory'), findsOneWidget);
      expect(find.text('demo@clothify.app • Customer'), findsOneWidget);
    });
  });
}
