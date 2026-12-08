import 'package:clothify/app.dart';
import 'package:clothify/core/config/app_mode.dart';
import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Creates an isolated [ClothifyApp] backed by a fresh [InMemoryStore].
Widget buildTestClothifyApp(
  InMemoryStore store, {
  AppMode appMode = AppMode.customerMobile,
}) {
  return ProviderScope(
    overrides: [
      inMemoryStoreProvider.overrideWithValue(store),
      isSupabaseModeProvider.overrideWithValue(false),
      appModeProvider.overrideWithValue(appMode),
    ],
    child: const ClothifyApp(),
  );
}

Future<void> pumpClothifyApp(
  WidgetTester tester, {
  required InMemoryStore store,
  AppMode appMode = AppMode.customerMobile,
}) async {
  await tester.pumpWidget(buildTestClothifyApp(store, appMode: appMode));
  await tester.pumpAndSettle();
}
