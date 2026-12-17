import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/catalog_stats_provider.dart';
import 'package:downloadak3alaya/features/admin/presentation/stats/bar_chart_card.dart';
import 'package:downloadak3alaya/features/admin/presentation/stats/rate_distribution_card.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_quality.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(catalogStatsProvider);

    return statsAsync.when(
      loading: () => const LoadingIcon(),
      error: (_, _) => Center(
        child: Text(
          'common.error'.tr(args: ['']),
          style: const TextStyle(color: AppColors.error),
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
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.avg_rate'.tr(),
                  value: stats.avgRate.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  color: AppColors.ratingStar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.added_this_month'.tr(),
                  value: stats.addedThisMonth.toString(),
                  icon: Icons.calendar_month_rounded,
                  color: AppColors.info,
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
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.total_size'.tr(),
                  value: formatCompact(stats.totalSize),
                  icon: Icons.straighten_rounded,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'admin.categories'.tr(),
                  value: stats.byCategory.length.toString(),
                  icon: Icons.category_rounded,
                  color: AppColors.accentSoft,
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
                child: BarChartCard(
                  title: 'admin.by_category'.tr(),
                  data: [
                    // Also the categories without items.
                    for (final name in {
                      ...ItemCategory.values.asNameMap().keys,
                      ...stats.byCategory.keys,
                    })
                      (
                        label: categoryLabel(name, isArabic: context.isArabic),
                        value: stats.byCategory[name]?.count ?? 0,
                        note: formatCompact(
                          stats.byCategory[name]?.totalSize ?? 0,
                        ),
                      ),
                  ],
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BarChartCard(
                  title: 'admin.by_quality'.tr(),
                  data: [
                    for (final name in {
                      ...ItemQuality.values.asNameMap().keys,
                      ...stats.byQuality.keys,
                    })
                      (
                        label: qualityLabel(name, isArabic: context.isArabic),
                        value: stats.byQuality[name] ?? 0,
                        note: null,
                      ),
                  ],
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Rate distribution
          RateDistributionCard(buckets: stats.rateDistribution),
        ],
      ),
    );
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
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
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
                  style: const TextStyle(
                    fontSize: 9,
                    overflow: TextOverflow.ellipsis,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextDisabled,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(fontSize: 28, color: color, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}
