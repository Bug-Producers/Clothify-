import 'package:clothify/domain/enums/user_role.dart';

/**
 * Customer or administrator profile matching the `User` class in Clothify Fig. 2.
 */
class UserProfile {
  /**
   * Creates an immutable [UserProfile].
   *
   * @param userId Supabase Auth / `public.users` UUID.
   * @param email Registered email address.
   * @param fullName Customer or administrator display name.
   * @param phone Contact phone number.
   * @param defaultAddress Default delivery address.
   * @param role Access role (`CUSTOMER` or `ADMIN`).
   */
  const UserProfile({
    required this.userId,
    required this.email,
    required this.fullName,
    this.phone = '',
    this.defaultAddress = '',
    this.role = UserRole.customer,
  });

  final String userId;
  final String email;
  final String fullName;
  final String phone;
  final String defaultAddress;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;

  UserProfile copyWith({
    String? userId,
    String? email,
    String? fullName,
    String? phone,
    String? defaultAddress,
    UserRole? role,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      defaultAddress: defaultAddress ?? this.defaultAddress,
      role: role ?? this.role,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['user_id'] as String,
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      defaultAddress: json['default_address'] as String? ?? '',
      role: UserRole.fromDbValue(json['role'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'default_address': defaultAddress,
        'role': role.dbValue,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          email == other.email &&
          fullName == other.fullName &&
          phone == other.phone &&
          defaultAddress == other.defaultAddress &&
          role == other.role;

  @override
  int get hashCode => Object.hash(
        userId,
        email,
        fullName,
        phone,
        defaultAddress,
        role,
      );
}
