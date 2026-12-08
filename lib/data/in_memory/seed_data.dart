import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/enums/order_status.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:clothify/domain/models/order.dart';
import 'package:clothify/domain/models/order_item.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';
import 'package:clothify/domain/models/review.dart';
import 'package:clothify/domain/models/user_profile.dart';

/// Deterministic seed catalog, demo accounts, sample order, and reviews
/// matching `supabase/migrations/002_seed_catalog.sql`.
abstract final class SeedData {
  static const String demoUserId = '00000000-0000-4000-8000-000000000001';
  static const String demoEmail = 'demo@clothify.app';
  static const String demoPassword = 'password123';

  static const String adminUserId = '00000000-0000-4000-8000-000000000002';
  static const String adminEmail = 'admin@clothify.app';
  static const String adminPassword = 'admin123';

  static UserProfile createDemoUser() => const UserProfile(
        userId: demoUserId,
        email: demoEmail,
        fullName: 'Khaled Karam',
        phone: '+20 100 555 0199',
        defaultAddress: '14 Zamalek St, Cairo, Egypt',
        role: UserRole.customer,
      );

  static UserProfile createAdminUser() => const UserProfile(
        userId: adminUserId,
        email: adminEmail,
        fullName: 'Store Administrator',
        phone: '+20 100 555 0100',
        defaultAddress: 'Clothify HQ, Cairo, Egypt',
        role: UserRole.admin,
      );

  static List<Product> createProducts() => [
        Product(
          productId: '11111111-1111-4111-8111-111111111101',
          title: 'Oxford Tailored Shirt',
          description:
              'Crisp 100% organic cotton Oxford weave with mother-of-pearl buttons and a relaxed modern collar.',
          price: 54.00,
          category: Category.men,
          imageUrl:
              'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=600',
          averageRating: 4.5,
          variants: const [
            ProductVariant(
              variantId: 'v-m1-s-wht',
              productId: '11111111-1111-4111-8111-111111111101',
              size: ClothingSize.s,
              color: 'White',
              stockQty: 12,
            ),
            ProductVariant(
              variantId: 'v-m1-m-wht',
              productId: '11111111-1111-4111-8111-111111111101',
              size: ClothingSize.m,
              color: 'White',
              stockQty: 8,
            ),
            ProductVariant(
              variantId: 'v-m1-l-wht',
              productId: '11111111-1111-4111-8111-111111111101',
              size: ClothingSize.l,
              color: 'White',
              stockQty: 0,
            ),
            ProductVariant(
              variantId: 'v-m1-m-sky',
              productId: '11111111-1111-4111-8111-111111111101',
              size: ClothingSize.m,
              color: 'Sky Blue',
              stockQty: 6,
            ),
            ProductVariant(
              variantId: 'v-m1-xl-sky',
              productId: '11111111-1111-4111-8111-111111111101',
              size: ClothingSize.xl,
              color: 'Sky Blue',
              stockQty: 4,
            ),
          ],
        ),
        Product(
          productId: '11111111-1111-4111-8111-111111111102',
          title: 'Selvedge Slim Chino',
          description:
              'Stretch Japanese twill chinos built for daily movement with reinforced pocket bags.',
          price: 68.00,
          category: Category.men,
          imageUrl:
              'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600',
          averageRating: 4.0,
          variants: const [
            ProductVariant(
              variantId: 'v-m2-m-khk',
              productId: '11111111-1111-4111-8111-111111111102',
              size: ClothingSize.m,
              color: 'Khaki',
              stockQty: 10,
            ),
            ProductVariant(
              variantId: 'v-m2-l-khk',
              productId: '11111111-1111-4111-8111-111111111102',
              size: ClothingSize.l,
              color: 'Khaki',
              stockQty: 5,
            ),
            ProductVariant(
              variantId: 'v-m2-m-nvy',
              productId: '11111111-1111-4111-8111-111111111102',
              size: ClothingSize.m,
              color: 'Navy',
              stockQty: 7,
            ),
            ProductVariant(
              variantId: 'v-m2-xl-nvy',
              productId: '11111111-1111-4111-8111-111111111102',
              size: ClothingSize.xl,
              color: 'Navy',
              stockQty: 0,
            ),
          ],
        ),
        Product(
          productId: '11111111-1111-4111-8111-111111111103',
          title: 'Merino Crewneck Sweater',
          description:
              'Fine-gauge extra-soft Australian merino knit for breathable all-season layering.',
          price: 85.00,
          category: Category.men,
          imageUrl:
              'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-m3-s-chr',
              productId: '11111111-1111-4111-8111-111111111103',
              size: ClothingSize.s,
              color: 'Charcoal',
              stockQty: 4,
            ),
            ProductVariant(
              variantId: 'v-m3-m-chr',
              productId: '11111111-1111-4111-8111-111111111103',
              size: ClothingSize.m,
              color: 'Charcoal',
              stockQty: 9,
            ),
            ProductVariant(
              variantId: 'v-m3-l-olv',
              productId: '11111111-1111-4111-8111-111111111103',
              size: ClothingSize.l,
              color: 'Olive',
              stockQty: 6,
            ),
            ProductVariant(
              variantId: 'v-m3-xxl-olv',
              productId: '11111111-1111-4111-8111-111111111103',
              size: ClothingSize.xxl,
              color: 'Olive',
              stockQty: 3,
            ),
          ],
        ),
        Product(
          productId: '11111111-1111-4111-8111-111111111104',
          title: 'Canvas Field Jacket',
          description:
              'Weather-resistant waxed cotton utility jacket with four-pocket front and quilted lining.',
          price: 129.00,
          category: Category.men,
          imageUrl:
              'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-m4-m-ter',
              productId: '11111111-1111-4111-8111-111111111104',
              size: ClothingSize.m,
              color: 'Terracotta',
              stockQty: 3,
            ),
            ProductVariant(
              variantId: 'v-m4-l-ter',
              productId: '11111111-1111-4111-8111-111111111104',
              size: ClothingSize.l,
              color: 'Terracotta',
              stockQty: 5,
            ),
            ProductVariant(
              variantId: 'v-m4-xl-chr',
              productId: '11111111-1111-4111-8111-111111111104',
              size: ClothingSize.xl,
              color: 'Charcoal',
              stockQty: 2,
            ),
          ],
        ),
        Product(
          productId: '22222222-2222-4222-8222-222222222201',
          title: 'Linen Wrap Midi Dress',
          description:
              'Breezy European flax linen dress with adjustable waist tie and side seam pockets.',
          price: 78.00,
          category: Category.women,
          imageUrl:
              'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600',
          averageRating: 5.0,
          variants: const [
            ProductVariant(
              variantId: 'v-w1-xs-ter',
              productId: '22222222-2222-4222-8222-222222222201',
              size: ClothingSize.xs,
              color: 'Terracotta',
              stockQty: 6,
            ),
            ProductVariant(
              variantId: 'v-w1-s-ter',
              productId: '22222222-2222-4222-8222-222222222201',
              size: ClothingSize.s,
              color: 'Terracotta',
              stockQty: 9,
            ),
            ProductVariant(
              variantId: 'v-w1-m-ivr',
              productId: '22222222-2222-4222-8222-222222222201',
              size: ClothingSize.m,
              color: 'Ivory',
              stockQty: 5,
            ),
            ProductVariant(
              variantId: 'v-w1-l-ivr',
              productId: '22222222-2222-4222-8222-222222222201',
              size: ClothingSize.l,
              color: 'Ivory',
              stockQty: 0,
            ),
          ],
        ),
        Product(
          productId: '22222222-2222-4222-8222-222222222202',
          title: 'Ribbed Cashmere Cardigan',
          description:
              'Lightweight combed cashmere-blend cardigan with sculpted horn buttons.',
          price: 96.00,
          category: Category.women,
          imageUrl:
              'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-w2-xs-oat',
              productId: '22222222-2222-4222-8222-222222222202',
              size: ClothingSize.xs,
              color: 'Oatmeal',
              stockQty: 4,
            ),
            ProductVariant(
              variantId: 'v-w2-s-oat',
              productId: '22222222-2222-4222-8222-222222222202',
              size: ClothingSize.s,
              color: 'Oatmeal',
              stockQty: 7,
            ),
            ProductVariant(
              variantId: 'v-w2-m-blk',
              productId: '22222222-2222-4222-8222-222222222202',
              size: ClothingSize.m,
              color: 'Black',
              stockQty: 8,
            ),
          ],
        ),
        Product(
          productId: '22222222-2222-4222-8222-222222222203',
          title: 'High-Rise Tailored Trousers',
          description:
              'Fluid drape crepe trousers with front pleats and tailored ankle finish.',
          price: 72.00,
          category: Category.women,
          imageUrl:
              'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-w3-s-blk',
              productId: '22222222-2222-4222-8222-222222222203',
              size: ClothingSize.s,
              color: 'Black',
              stockQty: 11,
            ),
            ProductVariant(
              variantId: 'v-w3-m-blk',
              productId: '22222222-2222-4222-8222-222222222203',
              size: ClothingSize.m,
              color: 'Black',
              stockQty: 6,
            ),
            ProductVariant(
              variantId: 'v-w3-l-sge',
              productId: '22222222-2222-4222-8222-222222222203',
              size: ClothingSize.l,
              color: 'Sage',
              stockQty: 4,
            ),
          ],
        ),
        Product(
          productId: '22222222-2222-4222-8222-222222222204',
          title: 'Oversized Denim Trench',
          description:
              'Washed indigo organic denim coat with storm flap and belted waist.',
          price: 135.00,
          category: Category.women,
          imageUrl:
              'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-w4-s-ind',
              productId: '22222222-2222-4222-8222-222222222204',
              size: ClothingSize.s,
              color: 'Indigo',
              stockQty: 3,
            ),
            ProductVariant(
              variantId: 'v-w4-m-ind',
              productId: '22222222-2222-4222-8222-222222222204',
              size: ClothingSize.m,
              color: 'Indigo',
              stockQty: 5,
            ),
            ProductVariant(
              variantId: 'v-w4-l-ind',
              productId: '22222222-2222-4222-8222-222222222204',
              size: ClothingSize.l,
              color: 'Indigo',
              stockQty: 0,
            ),
          ],
        ),
        Product(
          productId: '33333333-3333-4333-8333-333333333301',
          title: 'Organic Fleece Hoodie',
          description:
              'Brushed French terry pullover hoodie designed for playground durability and softness.',
          price: 38.00,
          category: Category.kids,
          imageUrl:
              'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-k1-xs-sge',
              productId: '33333333-3333-4333-8333-333333333301',
              size: ClothingSize.xs,
              color: 'Sage',
              stockQty: 14,
            ),
            ProductVariant(
              variantId: 'v-k1-s-sge',
              productId: '33333333-3333-4333-8333-333333333301',
              size: ClothingSize.s,
              color: 'Sage',
              stockQty: 10,
            ),
            ProductVariant(
              variantId: 'v-k1-m-crl',
              productId: '33333333-3333-4333-8333-333333333301',
              size: ClothingSize.m,
              color: 'Coral',
              stockQty: 7,
            ),
          ],
        ),
        Product(
          productId: '33333333-3333-4333-8333-333333333302',
          title: 'Striped Breton Tee',
          description:
              'Heavyweight combed jersey long-sleeve tee in classic nautical yarn-dyed stripes.',
          price: 26.00,
          category: Category.kids,
          imageUrl:
              'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-k2-xs-nvy',
              productId: '33333333-3333-4333-8333-333333333302',
              size: ClothingSize.xs,
              color: 'Navy',
              stockQty: 15,
            ),
            ProductVariant(
              variantId: 'v-k2-s-nvy',
              productId: '33333333-3333-4333-8333-333333333302',
              size: ClothingSize.s,
              color: 'Navy',
              stockQty: 9,
            ),
            ProductVariant(
              variantId: 'v-k2-m-red',
              productId: '33333333-3333-4333-8333-333333333302',
              size: ClothingSize.m,
              color: 'Red',
              stockQty: 0,
            ),
          ],
        ),
        Product(
          productId: '33333333-3333-4333-8333-333333333303',
          title: 'Corduroy Pinafore Overall',
          description:
              'Soft cotton corduroy overalls with adjustable brass straps and deep front bib pocket.',
          price: 44.00,
          category: Category.kids,
          imageUrl:
              'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-k3-xs-mst',
              productId: '33333333-3333-4333-8333-333333333303',
              size: ClothingSize.xs,
              color: 'Mustard',
              stockQty: 5,
            ),
            ProductVariant(
              variantId: 'v-k3-s-mst',
              productId: '33333333-3333-4333-8333-333333333303',
              size: ClothingSize.s,
              color: 'Mustard',
              stockQty: 8,
            ),
            ProductVariant(
              variantId: 'v-k3-m-for',
              productId: '33333333-3333-4333-8333-333333333303',
              size: ClothingSize.m,
              color: 'Forest',
              stockQty: 4,
            ),
          ],
        ),
        Product(
          productId: '33333333-3333-4333-8333-333333333304',
          title: 'Quilted Packable Puffer',
          description:
              'Recycled-fill lightweight quilted jacket with water-repellent shell and chin guard.',
          price: 58.00,
          category: Category.kids,
          imageUrl:
              'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600',
          averageRating: 0.0,
          variants: const [
            ProductVariant(
              variantId: 'v-k4-xs-sky',
              productId: '33333333-3333-4333-8333-333333333304',
              size: ClothingSize.xs,
              color: 'Sky Blue',
              stockQty: 6,
            ),
            ProductVariant(
              variantId: 'v-k4-s-sky',
              productId: '33333333-3333-4333-8333-333333333304',
              size: ClothingSize.s,
              color: 'Sky Blue',
              stockQty: 4,
            ),
            ProductVariant(
              variantId: 'v-k4-m-crl',
              productId: '33333333-3333-4333-8333-333333333304',
              size: ClothingSize.m,
              color: 'Coral',
              stockQty: 5,
            ),
          ],
        ),
      ];

  static List<Review> createReviews() => [
        Review(
          reviewId: 'rev-seed-1',
          userId: '00000000-0000-4000-8000-000000000099',
          productId: '11111111-1111-4111-8111-111111111101',
          rating: 5,
          comment: 'True to size on the shoulders and breathable cotton.',
          createdAt: DateTime(2026, 10, 12),
          authorName: 'Mohammed Sayed',
        ),
        Review(
          reviewId: 'rev-seed-2',
          userId: '00000000-0000-4000-8000-000000000098',
          productId: '11111111-1111-4111-8111-111111111101',
          rating: 4,
          comment: 'Great crisp fabric; sleeves run slightly long.',
          createdAt: DateTime(2026, 10, 18),
          authorName: 'Youssef Aiad',
        ),
        Review(
          reviewId: 'rev-seed-3',
          userId: '00000000-0000-4000-8000-000000000097',
          productId: '11111111-1111-4111-8111-111111111102',
          rating: 4,
          comment: 'Comfortable stretch and holds shape after washing.',
          createdAt: DateTime(2026, 10, 20),
          authorName: 'Basmala A.',
        ),
        Review(
          reviewId: 'rev-seed-4',
          userId: '00000000-0000-4000-8000-000000000096',
          productId: '22222222-2222-4222-8222-222222222201',
          rating: 5,
          comment: 'Linen feels substantial and drapes beautifully.',
          createdAt: DateTime(2026, 10, 22),
          authorName: 'Shahd Mohamed',
        ),
      ];

  static List<Order> createInitialOrders() => [
        Order(
          orderId: 'ord-seed-1',
          userId: demoUserId,
          orderDate: DateTime(2026, 11, 20, 15, 30),
          shippingAddress: '14 Zamalek St, Cairo, Egypt',
          totalAmount: 122.00,
          status: OrderStatus.delivered,
          trackingId: 'CLF-20261120-9482A1',
          items: const [
            OrderItem(
              orderItemId: 'oi-seed-1',
              variantId: 'v-m1-m-wht',
              quantity: 1,
              priceAtPurchase: 54.00,
              productId: '11111111-1111-4111-8111-111111111101',
              productTitle: 'Oxford Tailored Shirt',
              size: ClothingSize.m,
              color: 'White',
            ),
            OrderItem(
              orderItemId: 'oi-seed-2',
              variantId: 'v-m2-m-khk',
              quantity: 1,
              priceAtPurchase: 68.00,
              productId: '11111111-1111-4111-8111-111111111102',
              productTitle: 'Selvedge Slim Chino',
              size: ClothingSize.m,
              color: 'Khaki',
            ),
          ],
        ),
      ];
}
