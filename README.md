# Clothify — Smart Clothing Store (Version 1.2)

Flutter mobile, web, and desktop client backed by **Supabase Auth** (JWT) and **Supabase PostgreSQL** (Row Level Security, RBAC Admin Dashboard, and atomic transactional RPCs), built with an explicit **MVVM (Model – View – ViewModel)** architecture and documented with **Javadoc-style (`/** ... */`)** comments.

---

## System Functionalities (F1–F7 + Admin RBAC)

| # | Function | Implementation (MVVM) |
|---|----------|------------------------|
| **F1** | Registration, Login & Password Reset | `LoginScreen`, `RegisterScreen`, `ProfileScreen` (Views) → `AuthViewModel` (ViewModel) → `AuthRepository` / `SupabaseAuthRepository` (Model/Data) |
| **F2** | Browse Apparel by Category | `CatalogScreen`, `FilterBottomSheet` → `CatalogFilterViewModel`, `catalogProductsProvider` → `ProductRepository` |
| **F3** | Select Size & Colour | `ProductDetailScreen`, `VariantSelector` → `productDetailProvider` → `ProductRepository` |
| **F4** | Shopping Cart Management | `CartScreen`, `CartItemTile` → `CartViewModel`, `cartProvider` → `CartRepository` |
| **F5** | Checkout & Place Order | `CheckoutScreen`, `OrderConfirmationScreen` → `CheckoutViewModel` → `CheckoutWorkflow` & `place_order` PostgreSQL RPC |
| **F6** | Order Status Tracking | `OrdersScreen`, `OrderDetailScreen`, `OrderStatusStepper` → `OrdersViewModel`, `ordersProvider` → `OrderRepository` |
| **F7** | Rate & Review Products | `ReviewDialog`, `ReviewList` → `ReviewsViewModel`, `productReviewsProvider` → `ReviewRepository` & `recalculate_product_rating` trigger |
| **Admin** | Role-Protected Admin Dashboard | `AdminDashboardScreen` (`/admin`) → `AdminViewModel`, `AdminOrderFilterViewModel` → `AdminRepository` & `003_admin_rbac_and_rpcs.sql` RPCs |

---

## MVVM Architecture & Javadoc Convention

```
lib/
├── core/
│   ├── config/          # SupabaseConfig (--dart-define / --dart-define-from-file)
│   ├── errors/          # Sealed AppException hierarchy
│   ├── providers/       # Riverpod repository switcher (Supabase vs In-Memory)
│   ├── router/          # GoRouter with auth & admin RBAC guards + bottom nav shell
│   ├── theme/           # Material 3 light & dark themes + spacing tokens
│   └── widgets/         # Reusable Error, Empty, ProductImage, RatingStars widgets
├── domain/              # MODEL LAYER (Entities, Enums, Repository Contracts)
│   ├── enums/           # Category, ClothingSize, OrderStatus, UserRole
│   ├── models/          # 8 immutable UML domain classes + AdminMetrics
│   └── repositories/    # Abstract repository interfaces (incl. AdminRepository)
├── data/                # DATA SOURCES (Supabase PostgreSQL / Auth + In-Memory test store)
│   ├── in_memory/       # Seeded test & offline preview repositories
│   └── supabase/        # Live Supabase Auth & PostgREST / RPC implementations
└── features/            # VIEW & VIEWMODEL LAYERS (per feature)
    ├── auth/            # viewmodels/auth_viewmodel.dart + screens/
    ├── admin/           # viewmodels/admin_viewmodel.dart + screens/ + widgets/
    ├── catalog/         # viewmodels/catalog_viewmodel.dart + screens/ + widgets/
    ├── cart/            # viewmodels/cart_viewmodel.dart + screens/ + widgets/
    ├── checkout/        # viewmodels/checkout_viewmodel.dart + services/ + screens/
    ├── orders/          # viewmodels/orders_viewmodel.dart + screens/ + widgets/
    └── reviews/         # viewmodels/reviews_viewmodel.dart + widgets/
```

All domain models, repositories, services, ViewModels, and primary Views use Javadoc-style `/** ... */` comments (`slash_for_doc_comments: false` in `analysis_options.yaml`).

---

## Live Supabase Database (`hntzvgglayjplgewobrm`)

The following migrations are applied to the live Supabase project:
1. `001_initial_schema.sql`: 3 enums, 8 RLS-enabled tables, composite indexes, `handle_new_user` & `recalculate_product_rating` triggers, and atomic `place_order` / `cancel_order` RPCs.
2. `002_seed_catalog.sql`: 12 Men, Women, and Kids apparel products with 41 size/colour variants.
3. `003_admin_rbac_and_rpcs.sql`: `user_role` enum (`CUSTOMER`, `ADMIN`), `is_admin()` helper, role-escalation trigger guard, Admin RLS policies, and `SECURITY DEFINER` admin RPCs.

### Running Connected to Live Supabase

`config/supabase.env.json` is gitignored and holds `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and `REQUIRE_SUPABASE=true`:

```powershell
flutter run -d web-server --web-port 8080 --web-hostname 127.0.0.1 --dart-define-from-file=config/supabase.env.json
```

To promote an account to Admin after registering:
```sql
UPDATE public.users SET role = 'ADMIN' WHERE email = 'your-admin@example.com';
```

---

## Verification & End-to-End Use Cases Tests

- **Unit tests** (`test/unit/`): Domain models, catalog filtering, rating aggregation, admin RBAC, and all 6 CFG basis paths (`P1`–`P6`) of `CheckoutWorkflow`.
- **Widget tests** (`test/widget/`): Auth, catalog/variant stock selection, cart/checkout, orders/reviews, and admin dashboard.
- **End-to-End Use Cases tests** (`test/e2e/use_cases_e2e_test.dart`): Full user journeys UC1–UC10 across registration, login, browsing/filtering, variant stock checks, cart, checkout, order tracking/cancellation, fit reviews, and admin RBAC.

```powershell
flutter analyze
flutter test --coverage
```
