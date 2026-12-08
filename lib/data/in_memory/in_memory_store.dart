import 'dart:async';

import 'package:clothify/data/in_memory/expanded_seed_catalog.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/domain/models/user_profile.dart';

/// Shared mutable state backing the local Demo Mode / test repositories.
///
/// Each test creates an isolated [InMemoryStore] instance so tests never leak
/// state across runs.
class InMemoryStore {
  InMemoryStore({
    bool startAuthenticated = false,
    bool startAsAdmin = false,
    bool includeExpandedCatalog = false,
  }) {
    final demo = SeedData.createDemoUser();
    usersById[demo.userId] = demo;
    passwordsByEmail[demo.email] = SeedData.demoPassword;

    final admin = SeedData.createAdminUser();
    usersById[admin.userId] = admin;
    passwordsByEmail[admin.email] = SeedData.adminPassword;

    for (final category in Category.defaults) {
      categoriesBySlug[category.dbValue] = category;
    }

    for (final product in SeedData.createProducts()) {
      productsById[product.productId] = product;
      for (final variant in product.variants) {
        variantsById[variant.variantId] = variant;
      }
    }

    if (includeExpandedCatalog) {
      for (final product in ExpandedSeedCatalog.createProducts()) {
        productsById[product.productId] = product;
        for (final variant in product.variants) {
          variantsById[variant.variantId] = variant;
        }
      }
    }

    for (final review in SeedData.createReviews()) {
      reviews.add(review);
    }

    for (final order in SeedData.createInitialOrders()) {
      ordersById[order.orderId] = order;
    }

    cartsByUserId[demo.userId] = Cart(
      cartId: 'cart-${demo.userId}',
      userId: demo.userId,
      updatedAt: DateTime.now(),
    );
    cartsByUserId[admin.userId] = Cart(
      cartId: 'cart-${admin.userId}',
      userId: admin.userId,
      updatedAt: DateTime.now(),
    );

    if (startAsAdmin) {
      currentUserId = admin.userId;
      sessionToken = 'demo-jwt-${admin.userId}';
    } else if (startAuthenticated) {
      currentUserId = demo.userId;
      sessionToken = 'demo-jwt-${demo.userId}';
    }
  }

  final Map<String, UserProfile> usersById = {};
  final Map<String, String> passwordsByEmail = {};
  final Map<String, Category> categoriesBySlug = {};
  final Map<String, Product> productsById = {};
  final Map<String, ProductVariant> variantsById = {};
  final Map<String, Cart> cartsByUserId = {};
  final Map<String, Order> ordersById = {};
  final List<Review> reviews = [];

  String? currentUserId;
  String? sessionToken;
  int _idCounter = 100;

  /// Optional test hook to simulate a database transaction failure (CFG Basis Path P6).
  bool failNextTransaction = false;

  final StreamController<UserProfile?> authController =
      StreamController<UserProfile?>.broadcast();
  final StreamController<String> cartUserChangedController =
      StreamController<String>.broadcast();

  String nextId(String prefix) {
    _idCounter += 1;
    return '$prefix-$_idCounter';
  }

  UserProfile? get currentUser =>
      currentUserId == null ? null : usersById[currentUserId];

  void emitAuth() {
    if (!authController.isClosed) {
      authController.add(currentUser);
    }
  }

  void emitCart(String userId) {
    if (!cartUserChangedController.isClosed) {
      cartUserChangedController.add(userId);
    }
  }

  void syncProductVariants(String productId) {
    final product = productsById[productId];
    if (product == null) return;
    final updatedVariants = variantsById.values
        .where((v) => v.productId == productId)
        .toList();
    productsById[productId] = product.copyWith(variants: updatedVariants);
  }

  void recalculateAverageRating(String productId) {
    final product = productsById[productId];
    if (product == null) return;
    final productReviews =
        reviews.where((r) => r.productId == productId).toList();
    final avg = productReviews.isEmpty
        ? 0.0
        : productReviews.fold<int>(0, (s, r) => s + r.rating) /
            productReviews.length;
    productsById[productId] = product.copyWith(
      averageRating: double.parse(avg.toStringAsFixed(2)),
    );
  }

  void dispose() {
    authController.close();
    cartUserChangedController.close();
  }
}
