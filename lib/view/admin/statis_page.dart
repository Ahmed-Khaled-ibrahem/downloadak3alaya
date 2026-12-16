import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/helpers/loading_widget.dart';
import '../../model/items_status.dart';
import '../../providers/items/states_provider.dart';
import 'colors.dart';

class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);

    return statsAsync.when(
      loading: () => LoadingIcon(),
      error: (_, _) => Center(
        child: Text(
          'common.error'.tr(args: ['']),
          style: const TextStyle(color: AdminColors.error),
        ),
      ),
      data: (stats) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI row 1
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'admin.total_items'.tr(),
                  value: stats.total.toString(),
                  icon: Icons.inventory_2_rounded,
                  color: AdminColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.avg_rate'.tr(),
                  value: stats.avgRate.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  color: AdminColors.ratingStar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.added_this_month'.tr(),
                  value: stats.addedThisMonth.toString(),
                  icon: Icons.calendar_month_rounded,
                  color: AdminColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // KPI row 2
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'admin.top_rate'.tr(),
                  value: stats.maxRate.toStringAsFixed(1),
                  icon: Icons.military_tech_rounded,
                  color: AdminColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.total_size'.tr(),
                  value: _fmtSize(stats.totalSize),
                  icon: Icons.straighten_rounded,
                  color: AdminColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.categories'.tr(),
                  value: stats.byCategory.length.toString(),
                  icon: Icons.category_rounded,
                  color: AdminColors.accentSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Charts row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CategoryBarChartCard(
                  title: 'admin.by_category'.tr(),
                  data: stats.byCategory,
                  color: AdminColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BarChartCard(
                  title: 'admin.by_quality'.tr(),
                  data: stats.byQuality,
                  color: AdminColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Rate distribution
          _RateDistributionCard(buckets: stats.rateDistribution),
        ],
      ),
    );
  }

  String _fmtSize(double s) {
    if (s >= 1000000) return '${(s / 1000000).toStringAsFixed(1)}M';
    if (s >= 1000) return '${(s / 1000).toStringAsFixed(1)}K';
    return s.toString();
  }
}

// ──────────────────────────────────────────────
//  KPI CARD
// ──────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 9,
                    overflow: TextOverflow.ellipsis,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textDisabled,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 28,
              color: color,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  CATEGORY BAR CHART CARD
// ──────────────────────────────────────────────
class _CategoryBarChartCard extends StatelessWidget {
  final String title;
  final Map<String, CategoryStats> data;
  final Color color;

  const _CategoryBarChartCard({
    required this.title,
    required this.data,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border, width: 0.5),
        ),
        child: Center(
          child: Text(
            'admin.no_data'.tr(),
            style: TextStyle(
              color: AdminColors.textDisabled,
              fontFamily: 'DM Sans',
            ),
          ),
        ),
      );
    }
    final maxCount = data.values
        .map((e) => e.count)
        .reduce(math.max)
        .toDouble();
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.count.compareTo(a.value.count));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 15,
              color: AdminColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          ...sorted
              .take(6)
              .map(
                (e) => _CategoryBarRow(
                  label: e.key,
                  count: e.value.count,
                  totalSize: e.value.totalSize,
                  max: maxCount,
                  color: color,
                ),
              ),
        ],
      ),
    );
  }
}

class _CategoryBarRow extends StatelessWidget {
  final String label;
  final int count;
  final double totalSize;
  final double max;
  final Color color;

  const _CategoryBarRow({
    required this.label,
    required this.count,
    required this.totalSize,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? count / max : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textSecondary,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _fmtSize(totalSize),
                    style: const TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textDisabled,
                    ),
                  ),
                  SizedBox(width: 20),
                  Text(
                    count.toString(),
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 3),
          Stack(
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: AdminColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmtSize(double s) {
    if (s >= 1000000) return '${(s / 1000000).toStringAsFixed(1)}M';
    if (s >= 1000) return '${(s / 1000).toStringAsFixed(1)}K';
    return s.toString();
  }
}

// ──────────────────────────────────────────────
//  BAR CHART CARD
// ──────────────────────────────────────────────
class _BarChartCard extends StatelessWidget {
  final String title;
  final Map<String, int> data;
  final Color color;

  const _BarChartCard({
    required this.title,
    required this.data,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border, width: 0.5),
        ),
        child: Center(
          child: Text(
            'admin.no_data'.tr(),
            style: TextStyle(
              color: AdminColors.textDisabled,
              fontFamily: 'DM Sans',
            ),
          ),
        ),
      );
    }
    final maxVal = data.values.reduce(math.max).toDouble();
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 15,
              color: AdminColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          ...sorted
              .take(6)
              .map(
                (e) => _BarRow(
                  label: e.key,
                  value: e.value,
                  max: maxVal,
                  color: color,
                ),
              ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value;
  final double max;
  final Color color;

  const _BarRow({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? value / max : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textSecondary,
                ),
              ),
              Text(
                value.toString(),
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Stack(
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: AdminColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  RATE DISTRIBUTION CARD
// ──────────────────────────────────────────────
class _RateDistributionCard extends StatelessWidget {
  final List<int> buckets;

  const _RateDistributionCard({required this.buckets});

  @override
  Widget build(BuildContext context) {
    final maxB = buckets.isEmpty ? 0.0 : buckets.reduce(math.max).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'admin.rate_distribution'.tr(),
            style: TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 15,
              color: AdminColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(10, (i) {
              final pct = maxB > 0 ? buckets[i] / maxB : 0.0;
              final colors = [
                AdminColors.error,
                AdminColors.error,
                AdminColors.warning,
                AdminColors.warning,
                AdminColors.accent,
                AdminColors.accent,
                AdminColors.info,
                AdminColors.info,
                AdminColors.success,
                AdminColors.success,
              ];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Text(
                        buckets[i].toString(),
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors[i],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 80 * pct + 4,
                        decoration: BoxDecoration(
                          color: colors[i].withValues(alpha: 0.7),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star_rounded, color: colors[i], size: 11),
                          Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: 10,
                              color: AdminColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
