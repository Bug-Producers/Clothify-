import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/cart_item.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/order_item.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Domain Enums', () {
    test('Category dbValue round-trip & custom categories', () {
      for (final c in Category.defaults) {
        expect(Category.fromDbValue(c.dbValue.toLowerCase()), c);
      }
      final custom = Category.fromDbValue('STREETWEAR');
      expect(custom.dbValue, 'STREETWEAR');
      expect(custom.label, 'Streetwear');
      expect(
        Category.fromDbValue('winter_coats').label,
        'Winter Coats',
      );
      expect(() => Category.fromDbValue('   '), throwsArgumentError);
    });

    test('ClothingSize dbValue round-trip', () {
      for (final s in ClothingSize.values) {
        expect(ClothingSize.fromDbValue(s.dbValue), s);
      }
    });

    test('OrderStatus dbValue round-trip', () {
      for (final status in OrderStatus.values) {
        expect(OrderStatus.fromDbValue(status.dbValue), status);
      }
    });
  });

  group('Domain Models & Business Methods (Fig. 2)', () {
    test('Product.isInStock and ProductVariant.checkStock', () {
      const vZero = ProductVariant(
        variantId: 'v1',
        productId: 'p1',
        size: ClothingSize.s,
        color: 'White',
        stockQty: 0,
      );
      const vThree = ProductVariant(
        variantId: 'v2',
        productId: 'p1',
        size: ClothingSize.m,
        color: 'White',
        stockQty: 3,
      );

      expect(vZero.checkStock(1), isFalse);
      expect(vThree.checkStock(0), isFalse);
      expect(vThree.checkStock(3), isTrue);
      expect(vThree.checkStock(4), isFalse);

      final outProduct = Product(
        productId: 'p1',
        title: 'Shirt',
        description: 'Desc',
        price: 50,
        category: Category.men,
        imageUrl: '',
        variants: const [vZero],
      );
      expect(outProduct.isInStock(), isFalse);

      final inProduct = outProduct.copyWith(variants: const [vZero, vThree]);
      expect(inProduct.isInStock(), isTrue);
    });

    test('Cart.getSubtotal and CartItem.getLineTotal', () {
      final cart = Cart(
        cartId: 'c1',
        userId: 'u1',
        updatedAt: DateTime(2026, 12, 1),
        items: const [
          CartItem(
            cartItemId: 'ci1',
            variantId: 'v1',
            quantity: 2,
            unitPrice: 54.0,
          ),
          CartItem(
            cartItemId: 'ci2',
            variantId: 'v2',
            quantity: 1,
            unitPrice: 68.0,
          ),
        ],
      );

      expect(cart.items.first.getLineTotal(), 108.0);
      expect(cart.totalItemCount, 3);
      expect(cart.getSubtotal(), 176.0);
    });

    test('Order.getTotal and canCancel', () {
      final pending = Order(
        orderId: 'o1',
        userId: 'u1',
        orderDate: DateTime(2026, 12, 1),
        shippingAddress: 'Cairo',
        totalAmount: 100.0,
        status: OrderStatus.pending,
        trackingId: 'CLF-1',
        items: const [
          OrderItem(
            orderItemId: 'oi1',
            variantId: 'v1',
            quantity: 2,
            priceAtPurchase: 50.0,
          ),
        ],
      );

      expect(pending.getTotal(), 100.0);
      expect(pending.canCancel, isTrue);
      expect(pending.copyWith(status: OrderStatus.shipped).canCancel, isFalse);
    });

    test('JSON serialization round-trips for UserProfile and Review', () {
      const profile = UserProfile(
        userId: 'u1',
        email: 'a@b.com',
        fullName: 'Shahd',
        phone: '0100',
        defaultAddress: 'Giza',
      );
      expect(UserProfile.fromJson(profile.toJson()), profile);

      final review = Review(
        reviewId: 'r1',
        userId: 'u1',
        productId: 'p1',
        rating: 5,
        comment: 'Soft cotton',
        createdAt: DateTime.utc(2026, 12, 1),
        authorName: 'Shahd',
      );
      expect(Review.fromJson(review.toJson()), review);
    });

    test('JSON serialization round-trips for Product, Cart, and Order', () {
      const variant = ProductVariant(
        variantId: 'v1',
        productId: 'p1',
        size: ClothingSize.m,
        color: 'White',
        stockQty: 5,
      );
      final product = Product(
        productId: 'p1',
        title: 'Oxford Shirt',
        description: 'Cotton',
        price: 54.0,
        category: Category.men,
        imageUrl: 'https://example.com/shirt.jpg',
        averageRating: 4.5,
        variants: const [variant],
      );
      expect(Product.fromJson(product.toJson()), product);

      final cart = Cart(
        cartId: 'c1',
        userId: 'u1',
        updatedAt: DateTime.utc(2026, 12, 1),
        items: const [
          CartItem(
            cartItemId: 'ci1',
            variantId: 'v1',
            quantity: 2,
            unitPrice: 54.0,
            productId: 'p1',
            productTitle: 'Oxford Shirt',
            size: ClothingSize.m,
            color: 'White',
            availableStock: 5,
          ),
        ],
      );
      expect(Cart.fromJson(cart.toJson()), cart);

      final order = Order(
        orderId: 'o1',
        userId: 'u1',
        orderDate: DateTime.utc(2026, 12, 1),
        shippingAddress: 'Cairo',
        totalAmount: 108.0,
        status: OrderStatus.pending,
        trackingId: 'CLF-123',
        items: const [
          OrderItem(
            orderItemId: 'oi1',
            variantId: 'v1',
            quantity: 2,
            priceAtPurchase: 54.0,
            productId: 'p1',
            productTitle: 'Oxford Shirt',
            size: ClothingSize.m,
            color: 'White',
          ),
        ],
      );
      expect(Order.fromJson(order.toJson()), order);
    });
  });
}
