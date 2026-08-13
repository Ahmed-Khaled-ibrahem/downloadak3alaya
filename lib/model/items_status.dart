import 'item_model.dart';

class CategoryStats {
  final int count;
  final double totalSize;

  CategoryStats({
    required this.count,
    required this.totalSize,
  });

  factory CategoryStats.fromJson(Map<String, dynamic> json) {
    return CategoryStats(
      count: json['count'] ?? 0,
      totalSize: (json['totalSize'] ?? 0).toDouble(),
    );
  }
}

class Stats {
  final int total;
  final double avgRate;
  final double maxRate;
  final double totalSize;
  final Map<String, CategoryStats> byCategory;
  final Map<String, int> byQuality;
  final List<int> rateDistribution;
  final int addedThisMonth;

  Stats({
    required this.total,
    required this.avgRate,
    required this.maxRate,
    required this.totalSize,
    required this.byCategory,
    required this.byQuality,
    required this.rateDistribution,
    required this.addedThisMonth,
  });

  factory Stats.from(List<ItemModel> items) {
    if (items.isEmpty) {
      return Stats(
        total: 0,
        avgRate: 0,
        maxRate: 0,
        totalSize: 0,
        byCategory: {},
        byQuality: {},
        rateDistribution: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        addedThisMonth: 0,
      );
    }
    final now = DateTime.now();
    final Map<String, CategoryStats> byCat = {};
    final Map<String, int> byQ = {};
    double rateSum = 0;
    double maxR = 0;
    double sizeSum = 0;
    int thisMonth = 0;

    final buckets = List<int>.filled(10, 0);
    for (final i in items) {
      rateSum += i.rate;
      if (i.rate > maxR) maxR = i.rate;
      sizeSum += i.size;
      final existing = byCat[i.category];
      if (existing != null) {
        byCat[i.category] = CategoryStats(
          count: existing.count + 1,
          totalSize: existing.totalSize + i.size,
        );
      } else {
        byCat[i.category] = CategoryStats(
          count: 1,
          totalSize: i.size,
        );
      }
      byQ[i.quality] = (byQ[i.quality] ?? 0) + 1;
      if (i.addedAt.year == now.year && i.addedAt.month == now.month) {
        thisMonth++;
      }
      final b = (i.rate.clamp(0, 9.99)).floor();
      buckets[b]++;
    }

    return Stats(
      total: items.length,
      avgRate: rateSum / items.length,
      maxRate: maxR,
      totalSize: sizeSum,
      byCategory: byCat,
      byQuality: byQ,
      rateDistribution: buckets,
      addedThisMonth: thisMonth,
    );
  }

  factory Stats.fromJson(Map<String, dynamic> json) {
    final byCategoryJson = json['byCategory'] as Map<String, dynamic>?;
    final Map<String, CategoryStats> byCat = {};
    if (byCategoryJson != null) {
      byCategoryJson.forEach((key, value) {
        byCat[key] = CategoryStats.fromJson(value as Map<String, dynamic>);
      });
    }

    return Stats(
      total: json['total'] ?? 0,
      avgRate: (json['avgRate'] ?? 0).toDouble(),
      maxRate: (json['maxRate'] ?? 0).toDouble(),
      totalSize: (json['totalSize'] ?? 0).toDouble(),
      byCategory: byCat,
      byQuality: Map<String, int>.from(json['byQuality'] ?? {}),
      rateDistribution: List<int>.from(json['rateDistribution'] ?? [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
      addedThisMonth: json['addedThisMonth'] ?? 0,
    );
  }
}
