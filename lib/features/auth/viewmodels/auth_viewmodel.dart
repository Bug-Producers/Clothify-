import 'dart:async';

import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/domain/repositories/auth_repository.dart';
import 'package:clothify/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:clothify/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Exposes a reactive stream of the currently authenticated [UserProfile].
 *
 * Emits `null` when no customer or administrator session is active.
 */
final authSessionProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(authRepositoryProvider).watchSession();
});

/**
 * Provides the latest resolved [UserProfile] for the active session, or `null`.
 */
final currentUserProvider = Provider<UserProfile?>((ref) {
  return ref.watch(authSessionProvider).valueOrNull;
});

/**
 * Bridges Riverpod authentication state changes to GoRouter's `refreshListenable`
 * so route guards re-evaluate immediately upon login or logout.
 */
class AuthRouterRefreshListenable extends ChangeNotifier {
  /**
   * Creates a router refresh listener subscribed to [authSessionProvider].
   *
   * @param _ref Riverpod reference used to observe session transitions.
   */
  AuthRouterRefreshListenable(this._ref) {
    _sub = _ref.listen<AsyncValue<UserProfile?>>(
      authSessionProvider,
      (_, _) => Future.microtask(notifyListeners),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AsyncValue<UserProfile?>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

/**
 * Provides the [AuthRouterRefreshListenable] instance consumed by the router.
 */
final authRouterRefreshProvider =
    Provider<AuthRouterRefreshListenable>((ref) {
  final listenable = AuthRouterRefreshListenable(ref);
  ref.onDispose(listenable.dispose);
  return listenable;
});

/**
 * MVVM ViewModel coordinating customer/admin authentication, registration,
 * password resets, profile updates, and session termination (Use Case F1).
 *
 * @see AuthRepository
 */
class AuthViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /**
   * Authenticates an account with [email] and [password] via [AuthRepository].
   *
   * Invalidates session-scoped cart and order ViewModels on completion.
   *
   * @param email Customer or administrator email address.
   * @param password Account password.
   * @return `true` when sign-in succeeds; `false` when [state] holds an error.
   */
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      ref.invalidate(authSessionProvider);
      ref.invalidate(cartProvider);
      ref.invalidate(ordersProvider);
    });
    return !state.hasError;
  }

  /**
   * Registers a new customer account and optionally stores phone/address defaults.
   *
   * @param email Customer email address.
   * @param password Account password (minimum 6 characters).
   * @param fullName Customer display name.
   * @param phone Optional contact phone number.
   * @param defaultAddress Optional default shipping address.
   * @return A [RegistrationResult] on success, or `null` if registration failed.
   */
  Future<RegistrationResult?> register({
    required String email,
    required String password,
    required String fullName,
    String phone = '',
    String defaultAddress = '',
  }) async {
    state = const AsyncLoading();
    RegistrationResult? result;
    state = await AsyncValue.guard(() async {
      result = await ref.read(authRepositoryProvider).register(
            email: email,
            password: password,
            fullName: fullName,
            phone: phone,
            defaultAddress: defaultAddress,
          );
      ref.invalidate(authSessionProvider);
      ref.invalidate(cartProvider);
      ref.invalidate(ordersProvider);
    });
    return state.hasError ? null : result;
  }

  /**
   * Requests a password reset email for [email].
   *
   * @param email Target account email address.
   * @return `true` if the reset request was accepted without error.
   */
  Future<bool> resetPassword(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).resetPassword(email);
    });
    return !state.hasError;
  }

  /**
   * Updates the signed-in user's profile fields.
   *
   * @param fullName Updated display name.
   * @param phone Updated phone number.
   * @param defaultAddress Updated default shipping address.
   * @return `true` if the profile update succeeded.
   */
  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    required String defaultAddress,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).updateProfile(
            fullName: fullName,
            phone: phone,
            defaultAddress: defaultAddress,
          );
      ref.invalidate(authSessionProvider);
    });
    return !state.hasError;
  }

  /**
   * Signs out the active user and clears cached session-scoped state.
   */
  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).logout();
      ref.invalidate(authSessionProvider);
      ref.invalidate(cartProvider);
      ref.invalidate(ordersProvider);
    });
  }

  /**
   * Maps typed [AppException] errors to user-friendly display messages.
   *
   * @param error Exception thrown by a repository or service call.
   * @return Human-readable message suitable for UI banners and snackbars.
   */
  static String readableError(Object error) {
    if (error is AppException) return error.message;
    return error.toString();
  }
}

/**
 * Provides the [AuthViewModel] bound to authentication and profile Views.
 */
final authViewModelProvider =
    AutoDisposeAsyncNotifierProvider<AuthViewModel, void>(AuthViewModel.new);
