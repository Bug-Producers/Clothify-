/**
 * Aggregate KPI snapshot displayed on the Clothify Admin Overview dashboard.
 */
class AdminMetrics {
  /**
   * Constructs an immutable [AdminMetrics] snapshot.
   *
   * @param totalRevenue Gross non-cancelled order revenue.
   * @param totalOrders Total number of orders placed.
   * @param pendingOrders Count of orders awaiting confirmation.
   * @param totalCustomers Total registered customer and admin accounts.
   * @param totalProducts Total catalog products.
   * @param lowStockVariants Variants with `1..5` units remaining.
   * @param outOfStockVariants Variants with `0` units remaining.
   */
  const AdminMetrics({
    required this.totalRevenue,
    required this.totalOrders,
    required this.pendingOrders,
    required this.totalCustomers,
    required this.totalProducts,
    required this.lowStockVariants,
    required this.outOfStockVariants,
  });

  final double totalRevenue;
  final int totalOrders;
  final int pendingOrders;
  final int totalCustomers;
  final int totalProducts;
  final int lowStockVariants;
  final int outOfStockVariants;

  factory AdminMetrics.fromJson(Map<String, dynamic> json) {
    return AdminMetrics(
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      pendingOrders: (json['pending_orders'] as num?)?.toInt() ?? 0,
      totalCustomers: (json['total_customers'] as num?)?.toInt() ?? 0,
      totalProducts: (json['total_products'] as num?)?.toInt() ?? 0,
      lowStockVariants: (json['low_stock_variants'] as num?)?.toInt() ?? 0,
      outOfStockVariants:
          (json['out_of_stock_variants'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminMetrics &&
          runtimeType == other.runtimeType &&
          totalRevenue == other.totalRevenue &&
          totalOrders == other.totalOrders &&
          pendingOrders == other.pendingOrders &&
          totalCustomers == other.totalCustomers &&
          totalProducts == other.totalProducts &&
          lowStockVariants == other.lowStockVariants &&
          outOfStockVariants == other.outOfStockVariants;

  @override
  int get hashCode => Object.hash(
        totalRevenue,
        totalOrders,
        pendingOrders,
        totalCustomers,
        totalProducts,
        lowStockVariants,
        outOfStockVariants,
      );
}
