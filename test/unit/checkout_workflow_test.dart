import 'package:clothify/data/in_memory/in_memory_auth_repository.dart';
import 'package:clothify/data/in_memory/in_memory_cart_repository.dart';
import 'package:clothify/data/in_memory/in_memory_order_repository.dart';
import 'package:clothify/data/in_memory/in_memory_product_repository.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/features/checkout/services/checkout_workflow.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests all 6 Cyclomatic Complexity Basis Paths (P1–P6) from Clothify PDF Table V.
void main() {
  late InMemoryStore store;
  late InMemoryAuthRepository authRepo;
  late InMemoryProductRepository productRepo;
  late InMemoryCartRepository cartRepo;
  late InMemoryOrderRepository orderRepo;
  late CheckoutWorkflow workflow;

  setUp(() {
    store = InMemoryStore(startAuthenticated: true);
    authRepo = InMemoryAuthRepository(store);
    productRepo = InMemoryProductRepository(store);
    cartRepo = InMemoryCartRepository(store);
    orderRepo = InMemoryOrderRepository(store);
    workflow = CheckoutWorkflow(
      authRepository: authRepo,
      productRepository: productRepo,
      cartRepository: cartRepo,
      orderRepository: orderRepo,
    );
  });

  tearDown(() => store.dispose());

  Future<ProductVariant> addInStockItem({int qty = 1}) async {
    final variant = store.variantsById['v-m1-m-wht']!; // stockQty = 8
    await cartRepo.addItem(
      userId: SeedData.demoUserId,
      variant: variant,
      unitPrice: 54.0,
      quantity: qty,
    );
    return variant;
  }

  group('CheckoutWorkflow CFG Basis Paths (CC = 6)', () {
    test('P1: Successful order creates order, decrements stock, and clears cart',
        () async {
      final variant = await addInStockItem(qty: 2);
      final initialStock = variant.stockQty;

      final result = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo, Egypt',
      );

      expect(result, isA<CheckoutSuccess>());
      final success = result as CheckoutSuccess;
      expect(success.result.orderId, isNotEmpty);
      expect(success.result.trackingId, startsWith('CLF-'));
      expect(success.result.totalAmount, 108.0);

      // Stock decremented
      expect(store.variantsById[variant.variantId]!.stockQty, initialStock - 2);
      // Cart cleared
      final cart = await cartRepo.getCart(SeedData.demoUserId);
      expect(cart.isEmpty, isTrue);
    });

    test('P2: Empty cart returns CheckoutCartEmpty (n3 -> n4 -> n19)', () async {
      final result = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo, Egypt',
      );

      expect(result, isA<CheckoutCartEmpty>());
    });

    test(
        'P3: Invalid address returns CheckoutInvalidAddress, then corrected address succeeds',
        () async {
      await addInStockItem(qty: 1);

      final invalidResult = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '123',
      );
      expect(invalidResult, isA<CheckoutInvalidAddress>());

      final correctedResult = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '25 Maadi Corniche, Cairo',
      );
      expect(correctedResult, isA<CheckoutSuccess>());
    });

    test('P4: Expired session token returns CheckoutSessionExpired (n9 -> n10 -> n19)',
        () async {
      await addInStockItem(qty: 1);
      await authRepo.logout();

      final result = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo, Egypt',
      );

      expect(result, isA<CheckoutSessionExpired>());
    });

    test('P5: Item out of stock at checkout returns CheckoutOutOfStock (n12 -> n13 -> n19)',
        () async {
      final variant = await addInStockItem(qty: 2);
      // Simulate concurrent buyer depleting stock before checkout
      store.variantsById[variant.variantId] = variant.copyWith(stockQty: 1);
      store.syncProductVariants(variant.productId);

      final result = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo, Egypt',
      );

      expect(result, isA<CheckoutOutOfStock>());
      final outOfStock = result as CheckoutOutOfStock;
      expect(outOfStock.items, hasLength(1));
      expect(outOfStock.items.first.requestedQty, 2);
      expect(outOfStock.items.first.availableQty, 1);

      // Cart remains intact so user can adjust quantity
      final cart = await cartRepo.getCart(SeedData.demoUserId);
      expect(cart.items, hasLength(1));
    });

    test(
        'P6: Database transaction failure rolls back without clearing cart or decrementing stock',
        () async {
      final variant = await addInStockItem(qty: 2);
      final initialStock = variant.stockQty;
      store.failNextTransaction = true;

      final result = await workflow.execute(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo, Egypt',
      );

      expect(result, isA<CheckoutTransactionFailed>());
      expect(store.variantsById[variant.variantId]!.stockQty, initialStock);
      final cart = await cartRepo.getCart(SeedData.demoUserId);
      expect(cart.items, hasLength(1));
    });
  });
}
