/**
 * Clothing category enumeration matching Clothify Fig. 2 (`MEN`, `WOMEN`, `KIDS`).
 */
enum Category {
  men('MEN', 'Men'),
  women('WOMEN', 'Women'),
  kids('KIDS', 'Kids');

  const Category(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /**
   * Parses a PostgreSQL `clothing_category` value into a [Category].
   *
   * @param value Raw enum string from the database or JSON payload.
   * @return Matching [Category] enum constant.
   * @throws ArgumentError if [value] does not match any category.
   */
  static Category fromDbValue(String value) {
    final normalized = value.trim().toUpperCase();
    return Category.values.firstWhere(
      (c) => c.dbValue == normalized,
      orElse: () => throw ArgumentError.value(value, 'value', 'Unknown Category'),
    );
  }
}
