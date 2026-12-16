import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';

/// How many items of one category a list holds, and their size.
class CategorySummary {
  final String category;
  final int itemCount;
  final double totalSize;

  const CategorySummary({
    required this.category,
    required this.itemCount,
    required this.totalSize,
  });

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      category: json['category'] as String,
      itemCount: (json['item_count'] as num).toInt(),
      totalSize: (json['total_size'] as num).toDouble(),
    );
  }

  static List<CategorySummary> fromItems(Iterable<ItemModel> items) =>
      fromSizes(items.map((item) => (item.category, item.size)));

  static List<CategorySummary> fromSizes(
    Iterable<(String category, double size)> rows,
  ) {
    final totals = <String, CategorySummary>{};
    for (final (category, size) in rows) {
      final previous = totals[category];
      totals[category] = CategorySummary(
        category: category,
        itemCount: (previous?.itemCount ?? 0) + 1,
        totalSize: (previous?.totalSize ?? 0) + size,
      );
    }
    return totals.values.toList();
  }
}

extension CategorySummaries on Iterable<CategorySummary> {
  double get totalSize => fold(0, (sum, entry) => sum + entry.totalSize);

  int get itemCount => fold(0, (sum, entry) => sum + entry.itemCount);

  /// The number of items in [category], or in all of them when it is null.
  int countOf(String? category) => category == null
      ? itemCount
      : where((entry) => entry.category == category).itemCount;
}
