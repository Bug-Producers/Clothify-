import 'package:clothify/core/errors/app_exception.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/domain/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

/**
 * Supabase Auth and `public.users` profile implementation of [AuthRepository] (Use Case F1).
 *
 * @see AuthRepository
 */
class SupabaseAuthRepository implements AuthRepository {
  /**
   * Creates a [SupabaseAuthRepository] backed by [_client].
   *
   * @param _client Initialized [SupabaseClient] instance.
   */
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  String? _webRedirectOrigin() {
    if (!kIsWeb) return null;
    final origin = Uri.base.origin;
    if (origin.isEmpty || origin == 'null') return null;
    return origin;
  }

  @override
  Stream<UserProfile?> watchSession() {
    return _client.auth.onAuthStateChange.asyncMap((authState) async {
      final user = authState.session?.user;
      if (user == null) return null;
      return _fetchOrFallbackProfile(user);
    });
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _fetchOrFallbackProfile(user);
  }

  @override
  Future<String?> getSessionToken() async {
    final session = _client.auth.currentSession;
    if (session == null || session.isExpired) {
      return null;
    }
    return session.accessToken;
  }

  @override
  Future<RegistrationResult> register({
    required String email,
    required String password,
    required String fullName,
    String phone = '',
    String defaultAddress = '',
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: _webRedirectOrigin(),
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          'default_address': defaultAddress.trim(),
        },
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Registration failed. Please try again.');
      }
      final profile = await _fetchOrFallbackProfile(
        user,
        fallbackFullName: fullName.trim(),
        fallbackPhone: phone.trim(),
        fallbackAddress: defaultAddress.trim(),
      );
      return RegistrationResult(
        user: profile,
        requiresEmailConfirmation: response.session == null,
      );
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on PostgrestException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      throw const ValidationFailure('Please enter a valid email address.');
    }
    try {
      await _client.auth.resetPasswordForEmail(
        trimmed,
        redirectTo: _webRedirectOrigin(),
      );
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Invalid email or password.');
      }
      return _fetchOrFallbackProfile(user);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on PostgrestException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
    required String defaultAddress,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const SessionExpiredFailure();
    }
    if (fullName.trim().isEmpty) {
      throw const ValidationFailure('Full name cannot be empty.');
    }

    try {
      final data = await _client
          .from('users')
          .update({
            'full_name': fullName.trim(),
            'phone': phone.trim(),
            'default_address': defaultAddress.trim(),
          })
          .eq('user_id', user.id)
          .select()
          .single();
      return UserProfile.fromJson(data);
    } on PostgrestException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  Future<UserProfile> _fetchOrFallbackProfile(
    User user, {
    String fallbackFullName = '',
    String fallbackPhone = '',
    String fallbackAddress = '',
  }) async {
    try {
      final row = await _client
          .from('users')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();
      if (row != null) {
        return UserProfile.fromJson(row);
      }
    } on PostgrestException {
      // Fall back to Auth metadata if profile row hasn't propagated yet.
    }
    final meta = user.userMetadata ?? const <String, dynamic>{};
    return UserProfile(
      userId: user.id,
      email: user.email ?? '',
      fullName: (meta['full_name'] as String?) ?? fallbackFullName,
      phone: (meta['phone'] as String?) ?? fallbackPhone,
      defaultAddress: (meta['default_address'] as String?) ?? fallbackAddress,
    );
  }
}
