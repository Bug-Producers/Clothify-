import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_auth_repository.dart';
import 'package:clothify/data/in_memory/in_memory_cart_repository.dart';
import 'package:clothify/data/in_memory/in_memory_order_repository.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryStore store;
  late InMemoryAuthRepository authRepo;
  late InMemoryCartRepository cartRepo;
  late InMemoryOrderRepository orderRepo;

  setUp(() {
    store = InMemoryStore(startAuthenticated: true);
    authRepo = InMemoryAuthRepository(store);
    cartRepo = InMemoryCartRepository(store);
    orderRepo = InMemoryOrderRepository(store);
  });

  tearDown(() => store.dispose());

  group('InMemoryCartRepository (F4)', () {
    test('adds, increments, decrements, removes, and clears items', () async {
      final variant = store.variantsById['v-m1-m-wht']!; // stock 8
      final added = await cartRepo.addItem(
        userId: SeedData.demoUserId,
        variant: variant,
        unitPrice: 54.0,
        quantity: 2,
      );
      expect(added.totalItemCount, 2);
      expect(added.getSubtotal(), 108.0);

      final itemId = added.items.first.cartItemId;
      final updated = await cartRepo.updateQuantity(
        userId: SeedData.demoUserId,
        cartItemId: itemId,
        quantity: 4,
      );
      expect(updated.totalItemCount, 4);
      expect(updated.getSubtotal(), 216.0);

      // Exceeding stock throws ValidationFailure
      await expectLater(
        () => cartRepo.updateQuantity(
          userId: SeedData.demoUserId,
          cartItemId: itemId,
          quantity: 99,
        ),
        throwsA(isA<ValidationFailure>()),
      );

      // Setting quantity to 0 removes the item
      final removed = await cartRepo.updateQuantity(
        userId: SeedData.demoUserId,
        cartItemId: itemId,
        quantity: 0,
      );
      expect(removed.isEmpty, isTrue);

      await cartRepo.addItem(
        userId: SeedData.demoUserId,
        variant: variant,
        unitPrice: 54.0,
      );
      await cartRepo.clearCart(SeedData.demoUserId);
      final cleared = await cartRepo.getCart(SeedData.demoUserId);
      expect(cleared.isEmpty, isTrue);
    });
  });

  group('InMemoryOrderRepository cancelOrder (F6)', () {
    test('cancelling a PENDING order restores variant stock', () async {
      final variant = store.variantsById['v-m1-m-wht']!;
      final initialStock = variant.stockQty;

      await cartRepo.addItem(
        userId: SeedData.demoUserId,
        variant: variant,
        unitPrice: 54.0,
        quantity: 3,
      );

      final placed = await orderRepo.placeOrder(
        userId: SeedData.demoUserId,
        shippingAddress: '14 Zamalek St, Cairo',
      );
      expect(store.variantsById[variant.variantId]!.stockQty, initialStock - 3);

      await orderRepo.cancelOrder(placed.orderId);
      final cancelled = await orderRepo.getOrderById(placed.orderId);
      expect(cancelled?.status, OrderStatus.cancelled);
      expect(store.variantsById[variant.variantId]!.stockQty, initialStock);
    });

    test('rejects cancelling a DELIVERED order', () async {
      await expectLater(
        () => orderRepo.cancelOrder('ord-seed-1'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('InMemoryAuthRepository profile & validation (F1)', () {
    test('updates profile and rejects invalid login', () async {
      final updated = await authRepo.updateProfile(
        fullName: 'Khaled Mahmoud',
        phone: '+201001112222',
        defaultAddress: 'New Cairo',
      );
      expect(updated.fullName, 'Khaled Mahmoud');
      expect(updated.defaultAddress, 'New Cairo');

      await expectLater(
        () => authRepo.login(email: SeedData.demoEmail, password: 'wrong'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });
}
