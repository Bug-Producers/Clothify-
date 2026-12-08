/**
 * Clothing size enumeration matching Clothify Fig. 2 (`XS` to `XXL`).
 */
enum ClothingSize {
  xs('XS'),
  s('S'),
  m('M'),
  l('L'),
  xl('XL'),
  xxl('XXL');

  const ClothingSize(this.dbValue);

  final String dbValue;

  /** Human-readable size label. */
  String get label => dbValue;

  /**
   * Parses a PostgreSQL `clothing_size` value into a [ClothingSize].
   *
   * @param value Raw enum string from the database or JSON payload.
   * @return Matching [ClothingSize] enum constant.
   * @throws ArgumentError if [value] does not match any size.
   */
  static ClothingSize fromDbValue(String value) {
    final normalized = value.trim().toUpperCase();
    return ClothingSize.values.firstWhere(
      (s) => s.dbValue == normalized,
      orElse: () =>
          throw ArgumentError.value(value, 'value', 'Unknown ClothingSize'),
    );
  }
}
