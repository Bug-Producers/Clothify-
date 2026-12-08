import 'package:clothify/app.dart';
import 'package:clothify/core/config/app_mode.dart';
import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:clothify/features/admin/widgets/admin_catalog_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/**
 * End-to-End Use Case test suite exercising the full [ClothifyApp] widget tree,
 * GoRouter navigation & RBAC guards, and MVVM ViewModels across all Clothify
 * Use Cases (UC1–UC10 / F1–F7 + Admin).
 */
void main() {
  Future<void> launchApp(
    WidgetTester tester,
    InMemoryStore store, {
    AppMode appMode = AppMode.customerMobile,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inMemoryStoreProvider.overrideWithValue(store),
          isSupabaseModeProvider.overrideWithValue(false),
          appModeProvider.overrideWithValue(appMode),
        ],
        child: const ClothifyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('End-to-End Use Cases Suite (UC1–UC10)', () {
    testWidgets(
      'UC1 & UC2: Register account, update profile, logout, invalid login, and sign in',
      (tester) async {
        final store = InMemoryStore();
        addTearDown(store.dispose);
        await launchApp(tester, store);

        // Unauthenticated guard redirects to /login
        expect(find.text('CLOTHIFY'), findsOneWidget);

        // Navigate to Register
        await tester.tap(find.byKey(const ValueKey('go-to-register')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('register-name')),
          'Shahd Mohamed',
        );
        await tester.enterText(
          find.byKey(const ValueKey('register-email')),
          'shahd@clothify.app',
        );
        await tester.enterText(
          find.byKey(const ValueKey('register-password')),
          'securePass1',
        );
        await tester.enterText(
          find.byKey(const ValueKey('register-confirm-password')),
          'securePass1',
        );
        await tester.enterText(
          find.byKey(const ValueKey('register-address')),
          '10 Dokki St, Giza',
        );
        final registerSubmit = find.byKey(const ValueKey('register-submit'));
        await tester.ensureVisible(registerSubmit);
        await tester.pumpAndSettle();
        await tester.tap(registerSubmit);
        await tester.pumpAndSettle();

        // Signed in -> Catalog
        expect(find.byKey(const ValueKey('catalog-search')), findsOneWidget);

        // Update Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('profile-name')),
          'Shahd M. Hamd',
        );
        final saveProfile = find.byKey(const ValueKey('profile-save'));
        await tester.ensureVisible(saveProfile);
        await tester.pumpAndSettle();
        await tester.tap(saveProfile);
        await tester.pumpAndSettle();
        expect(find.text('Profile updated'), findsOneWidget);

        // Let the confirmation SnackBar auto-dismiss so it doesn't obscure Sign Out
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // Logout -> redirected back to /login
        final logoutBtn = find.byKey(const ValueKey('profile-logout'));
        await tester.ensureVisible(logoutBtn);
        await tester.pumpAndSettle();
        await tester.tap(logoutBtn);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('login-submit')), findsOneWidget);

        // Invalid login fails validation/credentials
        await tester.enterText(
          find.byKey(const ValueKey('login-email')),
          'shahd@clothify.app',
        );
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          'wrongpass',
        );
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.text('Invalid email or password.'), findsOneWidget);

        // Valid login succeeds
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          'securePass1',
        );
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('catalog-search')), findsOneWidget);
      },
    );

    testWidgets(
      'UC3 & UC4: Browse apparel by category, search by name, and filter by price/size',
      (tester) async {
        final store = InMemoryStore(startAuthenticated: true);
        addTearDown(store.dispose);
        await launchApp(tester, store);

        // Category filter: Women
        await tester.tap(find.byKey(const ValueKey('category-WOMEN')));
        await tester.pumpAndSettle();
        expect(find.text('Linen Wrap Midi Dress'), findsOneWidget);
        expect(find.text('Oxford Tailored Shirt'), findsNothing);

        // Search by name across All categories
        await tester.tap(find.byKey(const ValueKey('category-ALL')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('catalog-search')),
          'Field Jacket',
        );
        await tester.pumpAndSettle();
        expect(find.text('Canvas Field Jacket'), findsOneWidget);
        expect(find.text('Linen Wrap Midi Dress'), findsNothing);

        // Clear search and apply Size XXL filter via FilterBottomSheet
        await tester.enterText(
          find.byKey(const ValueKey('catalog-search')),
          '',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('open-filter-sheet')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('XXL'));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('apply-filters-button')));
        await tester.pumpAndSettle();

        expect(find.text('Merino Crewneck Sweater'), findsOneWidget);
        expect(find.text('Oxford Tailored Shirt'), findsNothing);
      },
    );

    testWidgets(
      'UC5, UC6, UC7 & UC8: Variant stock check, cart management, checkout CFG, order tracking & cancel',
      (tester) async {
        final store = InMemoryStore(startAuthenticated: true);
        addTearDown(store.dispose);
        await launchApp(tester, store);

        // Open Oxford Tailored Shirt
        await tester.tap(find.text('Oxford Tailored Shirt'));
        await tester.pumpAndSettle();

        // UC5: Check out-of-stock variant disables Add to Cart
        await tester.tap(find.byKey(const ValueKey('size-L')));
        await tester.pumpAndSettle();
        expect(find.text('Out of stock'), findsOneWidget);
        final addBtn = find.byKey(const ValueKey('add-to-cart-button'));
        await tester.scrollUntilVisible(addBtn, 150);
        await tester.ensureVisible(addBtn);
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(addBtn).onPressed, isNull);

        // Select in-stock Size M (8 in stock) and add 2 units
        final sizeM = find.byKey(const ValueKey('size-M'));
        await tester.scrollUntilVisible(sizeM, -150);
        await tester.ensureVisible(sizeM);
        await tester.pumpAndSettle();
        await tester.tap(sizeM);
        await tester.pumpAndSettle();
        expect(find.text('8 in stock'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('detail-qty-inc')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(addBtn, 150);
        await tester.ensureVisible(addBtn);
        await tester.pumpAndSettle();
        await tester.tap(addBtn);
        await tester.pumpAndSettle();

        // UC6: Open Cart and adjust quantities
        await tester.tap(find.text('View Cart'));
        await tester.pumpAndSettle();
        expect(find.text(r'$108.00'), findsWidgets);

        final cartItemId =
            store.cartsByUserId[SeedData.demoUserId]!.items.first.cartItemId;
        await tester.tap(find.byKey(ValueKey('dec-$cartItemId')));
        await tester.pumpAndSettle();
        expect(find.text(r'$54.00'), findsWidgets);

        await tester.tap(find.byKey(ValueKey('inc-$cartItemId')));
        await tester.pumpAndSettle();
        expect(find.text(r'$108.00'), findsWidgets);

        // UC7: Checkout CFG P3 invalid address -> valid address -> P1 success
        await tester.tap(find.byKey(const ValueKey('proceed-to-checkout')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('checkout-address-input')),
          '12',
        );
        await tester.tap(find.byKey(const ValueKey('confirm-order-button')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Please enter a complete shipping address (at least 5 characters).',
          ),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey('checkout-address-input')),
          '25 Maadi Corniche, Cairo',
        );
        await tester.tap(find.byKey(const ValueKey('confirm-order-button')));
        await tester.pumpAndSettle();

        expect(find.text('Order Placed — Pending Approval'), findsOneWidget);
        expect(store.variantsById['v-m1-m-wht']!.stockQty, 6);
        expect(store.cartsByUserId[SeedData.demoUserId]!.isEmpty, isTrue);

        // UC8: Track placed order and cancel it -> stock restored to 8
        await tester.tap(find.byKey(const ValueKey('track-order-button')));
        await tester.pumpAndSettle();
        expect(find.text('Order Details'), findsOneWidget);

        final cancelBtn = find.byKey(const ValueKey('cancel-order-button'));
        await tester.scrollUntilVisible(cancelBtn, 150);
        await tester.ensureVisible(cancelBtn);
        await tester.pumpAndSettle();
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel Order'));
        await tester.pumpAndSettle();

        expect(find.text('This order has been cancelled.'), findsOneWidget);
        expect(store.variantsById['v-m1-m-wht']!.stockQty, 8);
      },
    );

    testWidgets(
      'UC9: Verified buyer rates delivered order item with fit review and sees it on product detail',
      (tester) async {
        final store = InMemoryStore(startAuthenticated: true);
        addTearDown(store.dispose);
        await launchApp(tester, store);

        // Open Orders tab -> delivered seeded order
        await tester.tap(find.text('Orders'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('order-ord-seed-1')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('rate-item-oi-seed-1')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('review-comment-input')),
          'Great tailored fit and crisp cotton.',
        );
        await tester.tap(find.byKey(const ValueKey('review-submit-button')));
        await tester.pumpAndSettle();

        // Navigate back to Shop -> Oxford Tailored Shirt -> verify review visible
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Shop'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Oxford Tailored Shirt'));
        await tester.pumpAndSettle();

        final reviewText = find.text('Great tailored fit and crisp cotton.');
        await tester.scrollUntilVisible(reviewText, 250);
        expect(reviewText, findsOneWidget);
      },
    );

    testWidgets(
      'UC10: Mobile app hides Admin Dashboard; Admin Web blocks customers and lets Admin manage catalog, orders & users',
      (tester) async {
        final mobileStore = InMemoryStore(startAuthenticated: true);
        addTearDown(mobileStore.dispose);
        await launchApp(
          tester,
          mobileStore,
          appMode: AppMode.customerMobile,
        );

        // Mobile app never exposes Admin Dashboard
        expect(find.byKey(const ValueKey('open-admin-dashboard')), findsNothing);

        // Admin Web portal blocks non-admin customers
        final adminStore = InMemoryStore();
        addTearDown(adminStore.dispose);
        await launchApp(tester, adminStore, appMode: AppMode.adminWeb);

        expect(find.byKey(const ValueKey('go-to-register')), findsNothing);
        final customerFill = find.byKey(const ValueKey('fill-demo-credentials'));
        await tester.ensureVisible(customerFill);
        await tester.pumpAndSettle();
        await tester.tap(customerFill);
        await tester.pump();
        final loginBtn = find.byKey(const ValueKey('login-submit'));
        await tester.ensureVisible(loginBtn);
        await tester.pumpAndSettle();
        await tester.tap(loginBtn);
        await tester.pumpAndSettle();

        expect(find.text('Administrator Access Required'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('admin-denied-logout')));
        await tester.pumpAndSettle();

        // Sign in as Admin on Admin Web -> opens Admin Dashboard directly
        final adminFill = find.byKey(const ValueKey('fill-admin-credentials'));
        await tester.ensureVisible(adminFill);
        await tester.pumpAndSettle();
        await tester.tap(adminFill);
        await tester.pump();
        await tester.ensureVisible(loginBtn);
        await tester.pumpAndSettle();
        await tester.tap(loginBtn);
        await tester.pumpAndSettle();

        expect(find.text('Admin Dashboard'), findsOneWidget);
        expect(find.text('Revenue'), findsOneWidget);

        // Catalog CRUD: add product
        await tester.tap(find.text('Catalog'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('admin-add-product')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('admin-product-title')),
          'Cashmere Coat',
        );
        await tester.enterText(
          find.byKey(const ValueKey('admin-product-price')),
          '220.00',
        );
        await tester.tap(find.byKey(const ValueKey('admin-product-save')));
        await tester.pumpAndSettle();

        final coatFinder = find.text('Cashmere Coat');
        await tester.scrollUntilVisible(
          coatFinder,
          250,
          scrollable: find.descendant(
            of: find.byType(AdminCatalogTab),
            matching: find.byType(Scrollable),
          ),
        );
        expect(coatFinder, findsOneWidget);

        // Users tab: promote demo customer to Admin
        await tester.tap(find.text('Users'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('toggle-role-${SeedData.demoUserId}')),
        );
        await tester.pumpAndSettle();
        expect(find.text('demo@clothify.app • Admin'), findsOneWidget);

        // Admin sign out
        await tester.tap(find.byKey(const ValueKey('admin-logout')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('login-submit')), findsOneWidget);
      },
    );
  });
}
