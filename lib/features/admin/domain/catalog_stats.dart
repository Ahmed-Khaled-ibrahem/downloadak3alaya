class CategoryStats {
  final int count;
  final double totalSize;

  CategoryStats({required this.count, required this.totalSize});

  factory CategoryStats.fromJson(Map<String, dynamic> json) {
    return CategoryStats(
      count: json['count'] ?? 0,
      totalSize: (json['totalSize'] ?? 0).toDouble(),
    );
  }
}

class CatalogStats {
  final int total;
  final double avgRate;
  final double maxRate;
  final double totalSize;
  final Map<String, CategoryStats> byCategory;
  final Map<String, int> byQuality;
  final List<int> rateDistribution;
  final int addedThisMonth;

  CatalogStats({
    required this.total,
    required this.avgRate,
    required this.maxRate,
    required this.totalSize,
    required this.byCategory,
    required this.byQuality,
    required this.rateDistribution,
    required this.addedThisMonth,
  });

  factory CatalogStats.fromJson(Map<String, dynamic> json) {
    final byCategoryJson = json['byCategory'] as Map<String, dynamic>?;
    final Map<String, CategoryStats> byCat = {};
    if (byCategoryJson != null) {
      byCategoryJson.forEach((key, value) {
        byCat[key] = CategoryStats.fromJson(value as Map<String, dynamic>);
      });
    }

    return CatalogStats(
      total: json['total'] ?? 0,
      avgRate: (json['avgRate'] ?? 0).toDouble(),
      maxRate: (json['maxRate'] ?? 0).toDouble(),
      totalSize: (json['totalSize'] ?? 0).toDouble(),
      byCategory: byCat,
      byQuality: Map<String, int>.from(json['byQuality'] ?? {}),
      rateDistribution: List<int>.from(
        json['rateDistribution'] ?? [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      ),
      addedThisMonth: json['addedThisMonth'] ?? 0,
    );
  }
}
