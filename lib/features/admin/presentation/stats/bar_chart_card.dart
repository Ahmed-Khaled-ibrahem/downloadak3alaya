import 'dart:math' as math;

import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// One bar. The note is shown next to its value.
typedef BarData = ({String label, int value, String? note});

/// Every bar of a set, the longest first.
class BarChartCard extends StatelessWidget {
  final String title;
  final List<BarData> data;
  final Color color;

  const BarChartCard({
    super.key,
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
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkBorder, width: 0.5),
        ),
        child: Center(
          child: Text(
            'admin.no_data'.tr(),
            style: const TextStyle(color: AppColors.darkTextDisabled),
          ),
        ),
      );
    }
    final maxVal = data.map((bar) => bar.value).reduce(math.max).toDouble();
    final sorted = [...data]..sort((a, b) => b.value.compareTo(a.value));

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
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.darkTextSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          for (final bar in sorted)
            _BarRow(data: bar, max: maxVal, color: color),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final BarData data;
  final double max;
  final Color color;

  const _BarRow({required this.data, required this.max, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? data.value / max : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (data.note case final note?) ...[
                Text(
                  note,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkTextDisabled,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Text(
                '${data.value}',
                style: TextStyle(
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
                  color: AppColors.darkBorder,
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
