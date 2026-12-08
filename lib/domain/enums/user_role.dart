/**
 * Role-based access control level for Clothify accounts (`CUSTOMER`, `ADMIN`).
 */
enum UserRole {
  customer('CUSTOMER', 'Customer'),
  admin('ADMIN', 'Admin');

  const UserRole(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /**
   * Parses a PostgreSQL `user_role` value into a [UserRole].
   *
   * Defaults to [UserRole.customer] when [value] is null or unrecognized.
   *
   * @param value Raw enum string from the database or JSON payload.
   * @return Matching [UserRole] enum constant.
   */
  static UserRole fromDbValue(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UserRole.customer;
    }
    final normalized = value.trim().toUpperCase();
    return UserRole.values.firstWhere(
      (r) => r.dbValue == normalized,
      orElse: () => UserRole.customer,
    );
  }
}
