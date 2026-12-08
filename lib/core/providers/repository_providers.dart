import 'package:clothify/core/config/supabase_config.dart';
import 'package:clothify/data/in_memory/in_memory_admin_repository.dart';
import 'package:clothify/data/in_memory/in_memory_auth_repository.dart';
import 'package:clothify/data/in_memory/in_memory_cart_repository.dart';
import 'package:clothify/data/in_memory/in_memory_order_repository.dart';
import 'package:clothify/data/in_memory/in_memory_product_repository.dart';
import 'package:clothify/data/in_memory/in_memory_review_repository.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/data/supabase/supabase_admin_repository.dart';
import 'package:clothify/data/supabase/supabase_auth_repository.dart';
import 'package:clothify/data/supabase/supabase_cart_repository.dart';
import 'package:clothify/data/supabase/supabase_order_repository.dart';
import 'package:clothify/data/supabase/supabase_product_repository.dart';
import 'package:clothify/data/supabase/supabase_review_repository.dart';
import 'package:clothify/domain/repositories/admin_repository.dart';
import 'package:clothify/domain/repositories/auth_repository.dart';
import 'package:clothify/domain/repositories/cart_repository.dart';
import 'package:clothify/domain/repositories/order_repository.dart';
import 'package:clothify/domain/repositories/product_repository.dart';
import 'package:clothify/domain/repositories/review_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared in-memory store used when Supabase env vars are not configured.
final inMemoryStoreProvider = Provider<InMemoryStore>((ref) {
  final store = InMemoryStore(includeExpandedCatalog: true);
  ref.onDispose(store.dispose);
  return store;
});

final isSupabaseModeProvider = Provider<bool>((ref) {
  return SupabaseConfig.isConfigured;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(isSupabaseModeProvider)) {
    return SupabaseAuthRepository(Supabase.instance.client);
  }
  return InMemoryAuthRepository(ref.watch(inMemoryStoreProvider));
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  if (ref.watch(isSupabaseModeProvider)) {
    return SupabaseProductRepository(Supabase.instance.client);
  }
  return InMemoryProductRepository(ref.watch(inMemoryStoreProvider));
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  if (ref.watch(isSupabaseModeProvider)) {
    return SupabaseCartRepository(Supabase.instance.client);
  }
  return InMemoryCartRepository(ref.watch(inMemoryStoreProvider));
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  if (ref.watch(isSupabaseModeProvider)) {
    return SupabaseOrderRepository(Supabase.instance.client);
  }
  return InMemoryOrderRepository(ref.watch(inMemoryStoreProvider));
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  if (ref.watch(isSupabaseModeProvider)) {
    return SupabaseReviewRepository(Supabase.instance.client);
  }
  return InMemoryReviewRepository(ref.watch(inMemoryStoreProvider));
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  if (ref.watch(isSupabaseModeProvider)) {
    return SupabaseAdminRepository(Supabase.instance.client);
  }
  return InMemoryAdminRepository(ref.watch(inMemoryStoreProvider));
});
