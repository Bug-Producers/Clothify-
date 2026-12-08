/**
 * Customizable clothing category value object backed by `public.categories`,
 * preserving preset constants ([men], [women], [kids]) from Clothify Fig. 2.
 */
class Category {
  /**
   * Creates an immutable [Category] identified by uppercase slug [dbValue] and
   * display [label].
   */
  const Category({
    required this.dbValue,
    required this.label,
    this.sortOrder = 100,
  });

  static const men = Category(dbValue: 'MEN', label: 'Men', sortOrder: 1);
  static const women = Category(dbValue: 'WOMEN', label: 'Women', sortOrder: 2);
  static const kids = Category(dbValue: 'KIDS', label: 'Kids', sortOrder: 3);

  /** Default seeded category presets matching Clothify Fig. 2. */
  static const List<Category> defaults = [men, women, kids];

  final String dbValue;
  final String label;
  final int sortOrder;

  /**
   * Normalizes [raw] into an uppercase alphanumeric/underscore slug.
   *
   * @param raw User-entered category label or raw database slug.
   * @return Normalized slug string (may be empty if no alphanumerics exist).
   */
  static String normalizeSlug(String raw) {
    return raw
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /**
   * Formats an uppercase underscore [slug] into a human-readable title label.
   *
   * @param slug Normalized uppercase slug (e.g. `SUMMER_WEAR`).
   * @return Title-cased label (e.g. `Summer Wear`).
   */
  static String humanizeSlug(String slug) {
    final parts =
        slug.split('_').where((part) => part.isNotEmpty).toList(growable: false);
    if (parts.isEmpty) return slug;
    return parts
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  /**
   * Parses a PostgreSQL category slug [value] into a [Category].
   *
   * @param value Raw category slug string from the database or JSON payload.
   * @param label Optional explicit display label override.
   * @param sortOrder Optional display sort order.
   * @return Matching preset or dynamic [Category] instance.
   * @throws ArgumentError if [value] normalizes to an empty slug.
   */
  factory Category.fromDbValue(
    String value, {
    String? label,
    int sortOrder = 100,
  }) {
    final normalized = normalizeSlug(value);
    if (normalized.isEmpty) {
      throw ArgumentError.value(value, 'value', 'Unknown Category');
    }
    if (label == null) {
      for (final preset in defaults) {
        if (preset.dbValue == normalized) {
          return preset;
        }
      }
      return Category(
        dbValue: normalized,
        label: humanizeSlug(normalized),
        sortOrder: sortOrder,
      );
    }
    return Category(
      dbValue: normalized,
      label: label.trim().isEmpty ? humanizeSlug(normalized) : label.trim(),
      sortOrder: sortOrder,
    );
  }

  /**
   * Deserializes a `public.categories` JSON object.
   *
   * @param json Map containing `slug` (or `dbValue`), `label`, and `sort_order`.
   * @return Parsed [Category] instance.
   */
  factory Category.fromJson(Map<String, dynamic> json) {
    final rawSlug =
        (json['slug'] as String?) ?? (json['dbValue'] as String?) ?? '';
    final rawLabel = json['label'] as String?;
    final sortOrder = (json['sort_order'] as num?)?.toInt() ?? 100;
    return Category.fromDbValue(
      rawSlug,
      label: rawLabel,
      sortOrder: sortOrder,
    );
  }

  /** Serializes this category to a JSON map matching `public.categories`. */
  Map<String, dynamic> toJson() => {
        'slug': dbValue,
        'label': label,
        'sort_order': sortOrder,
      };

  Category copyWith({
    String? dbValue,
    String? label,
    int? sortOrder,
  }) {
    return Category(
      dbValue: dbValue ?? this.dbValue,
      label: label ?? this.label,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          dbValue == other.dbValue;

  @override
  int get hashCode => dbValue.hashCode;

  @override
  String toString() => 'Category($dbValue: $label)';
}
