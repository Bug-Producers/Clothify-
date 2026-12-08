import 'package:clothify/core/config/app_mode.dart';
import 'package:clothify/domain/repositories/order_repository.dart';
import 'package:clothify/features/admin/screens/admin_access_denied_screen.dart';
import 'package:clothify/features/admin/screens/admin_dashboard_screen.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/auth/screens/login_screen.dart';
import 'package:clothify/features/auth/screens/profile_screen.dart';
import 'package:clothify/features/auth/screens/register_screen.dart';
import 'package:clothify/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:clothify/features/cart/screens/cart_screen.dart';
import 'package:clothify/features/catalog/screens/catalog_screen.dart';
import 'package:clothify/features/catalog/screens/product_detail_screen.dart';
import 'package:clothify/features/checkout/screens/checkout_screen.dart';
import 'package:clothify/features/checkout/screens/order_confirmation_screen.dart';
import 'package:clothify/features/orders/screens/order_detail_screen.dart';
import 'package:clothify/features/orders/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/**
 * Provides the application [GoRouter] configured with reactive authentication
 * and administrator RBAC guards plus a 4-tab bottom navigation shell.
 */
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(authRouterRefreshProvider);
  final appMode = ref.watch(appModeProvider);

  if (appMode == AppMode.adminWeb) {
    return GoRouter(
      initialLocation: '/admin',
      refreshListenable: refreshListenable,
      errorBuilder: (_, _) {
        final user = ref.read(authSessionProvider).valueOrNull;
        if (user == null) return const LoginScreen();
        return user.isAdmin
            ? const AdminDashboardScreen()
            : const AdminAccessDeniedScreen();
      },
      redirect: (context, state) {
        final user = ref.read(authSessionProvider).valueOrNull;
        final location = state.matchedLocation;

        if (user == null) {
          return location == '/login' ? null : '/login';
        }
        if (!user.isAdmin) {
          return location == '/unauthorized' ? null : '/unauthorized';
        }
        if (location != '/admin') {
          return '/admin';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path: '/unauthorized',
          builder: (_, _) => const AdminAccessDeniedScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (_, _) => const AdminDashboardScreen(),
        ),
      ],
    );
  }

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshListenable,
    errorBuilder: (_, _) {
      final isLoggedIn = ref.read(authSessionProvider).valueOrNull != null;
      return isLoggedIn ? const CatalogScreen() : const LoginScreen();
    },
    redirect: (context, state) {
      final user = ref.read(authSessionProvider).valueOrNull;
      final isLoggedIn = user != null;
      final location = state.matchedLocation;
      final isAuthRoute = location == '/login' || location == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _ClothifyShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const CatalogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (_, _) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, _) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/products/:id',
        builder: (context, state) => ProductDetailScreen(
          productId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/checkout',
        builder: (_, _) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-confirmation',
        builder: (context, state) {
          final result = state.extra as OrderPlacementResult?;
          if (result == null) {
            return const OrdersScreen();
          }
          return OrderConfirmationScreen(result: result);
        },
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) => OrderDetailScreen(
          orderId: state.pathParameters['id']!,
        ),
      ),
    ],
  );
});

class _ClothifyShell extends ConsumerWidget {
  const _ClothifyShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: cartCount,
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge.count(
              count: cartCount,
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_bag_rounded),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
