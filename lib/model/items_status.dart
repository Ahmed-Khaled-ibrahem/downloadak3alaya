import 'item_model.dart';

class Stats {
  final int total;
  final double avgRate;
  final double maxRate;
  final double totalSize;
  final Map<String, int> byCategory;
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
    final Map<String, int> byCat = {};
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
      byCat[i.category] = (byCat[i.category] ?? 0) + 1;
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
    return Stats(
      total: json['total'] ?? 0,
      avgRate: (json['avgRate'] ?? 0).toDouble(),
      maxRate: (json['maxRate'] ?? 0).toDouble(),
      totalSize: (json['totalSize'] ?? 0).toDouble(),
      byCategory: Map<String, int>.from(json['byCategory'] ?? {}),
      byQuality: Map<String, int>.from(json['byQuality'] ?? {}),
      rateDistribution: List<int>.from(json['rateDistribution'] ?? [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
      addedThisMonth: json['addedThisMonth'] ?? 0,
    );
  }
}
