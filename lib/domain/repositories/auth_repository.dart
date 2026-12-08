import 'package:clothify/domain/models/user_profile.dart';

/**
 * Outcome returned after registering a new customer account.
 */
class RegistrationResult {
  /**
   * Creates a [RegistrationResult].
   *
   * @param user Provisioned [UserProfile].
   * @param requiresEmailConfirmation Whether Supabase requires email verification before sign-in.
   */
  const RegistrationResult({
    required this.user,
    this.requiresEmailConfirmation = false,
  });

  final UserProfile user;
  final bool requiresEmailConfirmation;
}

/**
 * Authentication and customer profile repository contract (Use Case F1).
 */
abstract interface class AuthRepository {
  /** Streams authentication session transitions (`null` when signed out). */
  Stream<UserProfile?> watchSession();

  /** Returns the currently authenticated [UserProfile], or `null` if signed out. */
  Future<UserProfile?> getCurrentUser();

  /**
   * Returns a valid JWT access token for the active session, or `null` when expired.
   *
   * @return Bearer JWT string or `null`.
   */
  Future<String?> getSessionToken();

  /**
   * Creates a new account with [email] and [password] and optional profile defaults.
   *
   * @param email Customer email address.
   * @param password Account password.
   * @param fullName Customer full name.
   * @param phone Optional phone number.
   * @param defaultAddress Optional default shipping address.
   * @return [RegistrationResult] describing the created account and confirmation status.
   */
  Future<RegistrationResult> register({
    required String email,
    required String password,
    required String fullName,
    String phone = '',
    String defaultAddress = '',
  });

  /**
   * Signs in an existing customer or administrator account.
   *
   * @param email Account email address.
   * @param password Account password.
   * @return Authenticated [UserProfile].
   */
  Future<UserProfile> login({
    required String email,
    required String password,
  });

  /**
   * Sends a password recovery email to [email].
   *
   * @param email Target account email address.
   */
  Future<void> resetPassword(String email);

  /** Terminates the current authentication session. */
  Future<void> logout();

  /**
   * Persists updates to the active user's profile fields.
   *
   * @param fullName Updated display name.
   * @param phone Updated phone number.
   * @param defaultAddress Updated default shipping address.
   * @return Updated [UserProfile].
   */
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
    required String defaultAddress,
  });
}
