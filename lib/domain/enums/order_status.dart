/**
 * Order lifecycle status enumeration matching Clothify Fig. 2 and Use Case F6.
 */
enum OrderStatus {
  pending('PENDING', 'Pending'),
  confirmed('CONFIRMED', 'Confirmed'),
  shipped('SHIPPED', 'Shipped'),
  delivered('DELIVERED', 'Delivered'),
  cancelled('CANCELLED', 'Cancelled');

  const OrderStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /**
   * Parses a PostgreSQL `order_status` value into an [OrderStatus].
   *
   * @param value Raw enum string from the database or JSON payload.
   * @return Matching [OrderStatus] enum constant.
   * @throws ArgumentError if [value] does not match any status.
   */
  static OrderStatus fromDbValue(String value) {
    final normalized = value.trim().toUpperCase();
    return OrderStatus.values.firstWhere(
      (s) => s.dbValue == normalized,
      orElse: () =>
          throw ArgumentError.value(value, 'value', 'Unknown OrderStatus'),
    );
  }
}
