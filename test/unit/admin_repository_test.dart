import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_admin_repository.dart';
import 'package:clothify/data/in_memory/in_memory_cart_repository.dart';
import 'package:clothify/data/in_memory/in_memory_order_repository.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdminRepository RBAC & Operations', () {
    test('rejects customer access to all admin operations', () async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);
      final adminRepo = InMemoryAdminRepository(store);

      await expectLater(
        () => adminRepo.getDashboardMetrics(),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        () => adminRepo.getAllOrders(),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        () => adminRepo.getAllUsers(),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        () => adminRepo.upsertProduct(
          title: 'Unauthorized',
          description: '',
          price: 10,
          category: Category.men,
          imageUrl: '',
        ),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('computes dashboard metrics and manages products & variants', () async {
      final store = InMemoryStore(startAsAdmin: true);
      addTearDown(store.dispose);
      final adminRepo = InMemoryAdminRepository(store);

      final metrics = await adminRepo.getDashboardMetrics();
      expect(metrics.totalProducts, 12);
      expect(metrics.totalOrders, 1);
      expect(metrics.totalRevenue, 122.0);
      expect(metrics.totalCustomers, 2);

      final productId = await adminRepo.upsertProduct(
        title: 'Cashmere Scarf',
        description: 'Winter essential',
        price: 49.0,
        category: Category.women,
        imageUrl: '',
      );
      expect(store.productsById[productId]?.title, 'Cashmere Scarf');

      final variantId = await adminRepo.upsertVariant(
        productId: productId,
        size: ClothingSize.m,
        color: 'Camel',
        stockQty: 15,
      );
      expect(store.variantsById[variantId]?.stockQty, 15);

      await adminRepo.deleteProduct(productId);
      expect(store.productsById.containsKey(productId), isFalse);
      expect(store.variantsById.containsKey(variantId), isFalse);
    });

    test('updates order status and restores stock when admin cancels', () async {
      final store = InMemoryStore(startAuthenticated: true);
      addTearDown(store.dispose);
      final cartRepo = InMemoryCartRepository(store);
      final orderRepo = InMemoryOrderRepository(store);
      final adminRepo = InMemoryAdminRepository(store);

      final variant = store.variantsById['v-m1-m-wht']!;
      final initialStock = variant.stockQty;
      await cartRepo.addItem(
        userId: SeedData.demoUserId,
        variant: variant,
        unitPrice: 54.0,
        quantity: 2,
      );
      final placed = await orderRepo.placeOrder(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo',
      );
      expect(store.variantsById[variant.variantId]!.stockQty, initialStock - 2);

      // Switch session to Admin
      store.currentUserId = SeedData.adminUserId;
      store.sessionToken = 'demo-jwt-${SeedData.adminUserId}';

      await adminRepo.updateOrderStatus(
        orderId: placed.orderId,
        newStatus: OrderStatus.confirmed,
      );
      expect(store.ordersById[placed.orderId]!.status, OrderStatus.confirmed);

      await adminRepo.updateOrderStatus(
        orderId: placed.orderId,
        newStatus: OrderStatus.cancelled,
      );
      expect(store.ordersById[placed.orderId]!.status, OrderStatus.cancelled);
      expect(store.variantsById[variant.variantId]!.stockQty, initialStock);
    });

    test('promotes customer and prevents self-demotion', () async {
      final store = InMemoryStore(startAsAdmin: true);
      addTearDown(store.dispose);
      final adminRepo = InMemoryAdminRepository(store);

      await adminRepo.setUserRole(
        userId: SeedData.demoUserId,
        role: UserRole.admin,
      );
      expect(store.usersById[SeedData.demoUserId]!.isAdmin, isTrue);

      await expectLater(
        () => adminRepo.setUserRole(
          userId: SeedData.adminUserId,
          role: UserRole.customer,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('manages customizable categories and blocks deleting assigned ones',
        () async {
      final store = InMemoryStore(startAsAdmin: true);
      addTearDown(store.dispose);
      final adminRepo = InMemoryAdminRepository(store);

      final slug = await adminRepo.upsertCategory(
        label: 'Streetwear',
        sortOrder: 4,
      );
      expect(slug, 'STREETWEAR');
      expect(store.categoriesBySlug[slug]?.label, 'Streetwear');

      // Assign a product to the custom category
      final productId = await adminRepo.upsertProduct(
        title: 'Graphic Hoodie',
        description: 'Heavyweight fleece',
        price: 79.0,
        category: Category.fromDbValue(slug),
        imageUrl: '',
      );

      // Cannot delete while a product uses it
      await expectLater(
        () => adminRepo.deleteCategory(slug),
        throwsA(isA<ValidationFailure>()),
      );

      // Rename syncs to assigned product
      await adminRepo.upsertCategory(
        slug: slug,
        label: 'Urban Streetwear',
        sortOrder: 2,
      );
      expect(
        store.productsById[productId]?.category.label,
        'Urban Streetwear',
      );

      // Delete product then category succeeds
      await adminRepo.deleteProduct(productId);
      await adminRepo.deleteCategory(slug);
      expect(store.categoriesBySlug.containsKey(slug), isFalse);
    });

    test('adjusts variant stock atomically and rejects negative quantities',
        () async {
      final store = InMemoryStore(startAsAdmin: true);
      addTearDown(store.dispose);
      final adminRepo = InMemoryAdminRepository(store);

      const variantId = 'v-m1-l-wht'; // starts at 0
      expect(store.variantsById[variantId]!.stockQty, 0);

      final restocked = await adminRepo.adjustVariantStock(
        variantId: variantId,
        delta: 10,
      );
      expect(restocked, 10);
      expect(store.variantsById[variantId]!.stockQty, 10);

      final decremented = await adminRepo.adjustVariantStock(
        variantId: variantId,
        delta: -3,
      );
      expect(decremented, 7);

      final exact = await adminRepo.adjustVariantStock(
        variantId: variantId,
        newStockQty: 25,
      );
      expect(exact, 25);

      await expectLater(
        () => adminRepo.adjustVariantStock(
          variantId: variantId,
          delta: -30,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
