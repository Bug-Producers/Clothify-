import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app_harness.dart';

void main() {
  group('Authentication & Profile Flow (F1)', () {
    testWidgets('unauthenticated user sees Login, uses demo creds, and signs in',
        (tester) async {
      final store = InMemoryStore();
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      expect(find.text('CLOTHIFY'), findsOneWidget);
      final demoBtn = find.byKey(const ValueKey('fill-demo-credentials'));
      expect(demoBtn, findsOneWidget);

      await tester.ensureVisible(demoBtn);
      await tester.pumpAndSettle();
      await tester.tap(demoBtn);
      await tester.pump();

      final loginBtn = find.byKey(const ValueKey('login-submit'));
      await tester.ensureVisible(loginBtn);
      await tester.pumpAndSettle();
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();

      // Redirected to Catalog screen
      expect(find.byKey(const ValueKey('catalog-search')), findsOneWidget);
      expect(find.text('Oxford Tailored Shirt'), findsOneWidget);
    });

    testWidgets('new user can register and update profile', (tester) async {
      final store = InMemoryStore();
      addTearDown(store.dispose);

      await pumpClothifyApp(tester, store: store);

      await tester.tap(find.byKey(const ValueKey('go-to-register')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('register-name')),
        'Basmala Abdelmonem',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email')),
        'basmala@clothify.app',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-password')),
        'secret123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-confirm-password')),
        'secret123',
      );
      final submitBtn = find.byKey(const ValueKey('register-submit'));
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Signed in -> Catalog visible
      expect(find.byKey(const ValueKey('catalog-search')), findsOneWidget);

      // Navigate to Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Basmala Abdelmonem'), findsWidgets);
    });
  });
}
