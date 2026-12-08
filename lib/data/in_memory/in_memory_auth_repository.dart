import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/data/in_memory/in_memory_store.dart';
import 'package:clothify/domain/models/cart.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/domain/repositories/auth_repository.dart';
import 'package:collection/collection.dart';

class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository(this._store);

  final InMemoryStore _store;

  @override
  Stream<UserProfile?> watchSession() async* {
    yield _store.currentUser;
    yield* _store.authController.stream;
  }

  @override
  Future<UserProfile?> getCurrentUser() async => _store.currentUser;

  @override
  Future<String?> getSessionToken() async => _store.sessionToken;

  @override
  Future<RegistrationResult> register({
    required String email,
    required String password,
    required String fullName,
    String phone = '',
    String defaultAddress = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const ValidationFailure('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const ValidationFailure('Password must be at least 6 characters.');
    }
    if (fullName.trim().isEmpty) {
      throw const ValidationFailure('Full name is required.');
    }
    if (_store.passwordsByEmail.containsKey(normalizedEmail)) {
      throw const AuthFailure('An account with this email already exists.');
    }

    final userId = _store.nextId('user');
    final profile = UserProfile(
      userId: userId,
      email: normalizedEmail,
      fullName: fullName.trim(),
      phone: phone.trim(),
      defaultAddress: defaultAddress.trim(),
    );

    _store.usersById[userId] = profile;
    _store.passwordsByEmail[normalizedEmail] = password;
    _store.cartsByUserId[userId] = Cart(
      cartId: _store.nextId('cart'),
      userId: userId,
      updatedAt: DateTime.now(),
    );
    _store.currentUserId = userId;
    _store.sessionToken = 'demo-jwt-$userId';
    _store.emitAuth();
    return RegistrationResult(user: profile);
  }

  @override
  Future<void> resetPassword(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const ValidationFailure('Please enter a valid email address.');
    }
  }

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final storedPassword = _store.passwordsByEmail[normalizedEmail];
    if (storedPassword == null || storedPassword != password) {
      throw const AuthFailure('Invalid email or password.');
    }

    final user = _store.usersById.values.firstWhereOrNull(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );
    if (user == null) {
      throw const AuthFailure('Account profile not found.');
    }

    _store.currentUserId = user.userId;
    _store.sessionToken = 'demo-jwt-${user.userId}';
    _store.emitAuth();
    return user;
  }

  @override
  Future<void> logout() async {
    _store.currentUserId = null;
    _store.sessionToken = null;
    _store.emitAuth();
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
    required String defaultAddress,
  }) async {
    final user = _store.currentUser;
    if (user == null) {
      throw const SessionExpiredFailure();
    }
    if (fullName.trim().isEmpty) {
      throw const ValidationFailure('Full name cannot be empty.');
    }
    final updated = user.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim(),
      defaultAddress: defaultAddress.trim(),
    );
    _store.usersById[user.userId] = updated;
    _store.emitAuth();
    return updated;
  }
}
