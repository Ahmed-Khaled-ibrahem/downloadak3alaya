import 'dart:math' as math;

import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class RateDistributionCard extends StatelessWidget {
  final List<int> buckets;

  const RateDistributionCard({super.key, required this.buckets});

  @override
  Widget build(BuildContext context) {
    final maxB = buckets.isEmpty ? 0.0 : buckets.reduce(math.max).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'admin.rate_distribution'.tr(),
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.darkTextSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(10, (i) {
              final pct = maxB > 0 ? buckets[i] / maxB : 0.0;
              final colors = [
                AppColors.error,
                AppColors.error,
                AppColors.warning,
                AppColors.warning,
                AppColors.accent,
                AppColors.accent,
                AppColors.info,
                AppColors.info,
                AppColors.success,
                AppColors.success,
              ];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Text(
                        buckets[i].toString(),
                        style: TextStyle(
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
                              fontSize: 10,
                              color: AppColors.darkTextSecondary,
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
