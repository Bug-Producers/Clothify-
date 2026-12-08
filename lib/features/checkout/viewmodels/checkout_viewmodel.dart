import 'dart:async';

import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:clothify/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:clothify/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:clothify/features/checkout/services/checkout_workflow.dart';
import 'package:clothify/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Provides the [CheckoutWorkflow] domain service wired to active repositories.
 */
final checkoutWorkflowProvider = Provider<CheckoutWorkflow>((ref) {
  return CheckoutWorkflow(
    authRepository: ref.watch(authRepositoryProvider),
    productRepository: ref.watch(productRepositoryProvider),
    cartRepository: ref.watch(cartRepositoryProvider),
    orderRepository: ref.watch(orderRepositoryProvider),
  );
});

/**
 * MVVM ViewModel driving the Checkout & Place Order flow (Use Case F5).
 *
 * Delegates validation, JWT verification, live stock checks, and atomic order
 * persistence to [CheckoutWorkflow], then refreshes cart, orders, and catalog
 * state upon [CheckoutSuccess].
 *
 * @see CheckoutWorkflow
 */
class CheckoutViewModel extends AutoDisposeAsyncNotifier<CheckoutResult?> {
  @override
  FutureOr<CheckoutResult?> build() => null;

  /**
   * Executes checkout for the signed-in user with [shippingAddress].
   *
   * @param shippingAddress Destination delivery address entered by the customer.
   * @return Sealed [CheckoutResult] corresponding to CFG basis paths P1–P6.
   */
  Future<CheckoutResult> confirmOrder(String shippingAddress) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      const expired = CheckoutSessionExpired();
      state = const AsyncData(expired);
      return expired;
    }

    state = const AsyncLoading();
    final result = await ref.read(checkoutWorkflowProvider).execute(
          userId: user.userId,
          shippingAddress: shippingAddress,
        );

    if (result is CheckoutSuccess) {
      ref.invalidate(cartProvider);
      ref.invalidate(ordersProvider);
      ref.invalidate(catalogProductsProvider);
    }

    state = AsyncData(result);
    return result;
  }

  /**
   * Resets any previous [CheckoutResult] held by this ViewModel.
   */
  void reset() {
    state = const AsyncData(null);
  }
}

/**
 * Provides the [CheckoutViewModel] observed by [CheckoutScreen].
 */
final checkoutViewModelProvider =
    AutoDisposeAsyncNotifierProvider<CheckoutViewModel, CheckoutResult?>(
  CheckoutViewModel.new,
);
