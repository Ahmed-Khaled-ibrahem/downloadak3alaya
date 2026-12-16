import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:material_ui/material_ui.dart';

/// The size of each category, as small tags.
class CategorySizeTags extends StatelessWidget {
  const CategorySizeTags({super.key, required this.summary});

  final List<CategorySummary> summary;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final entry in summary)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
            ),
            child: Text(
              '${categoryLabel(entry.category, isArabic: context.isArabic)}'
              '  ${formatSize(entry.totalSize)}',
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.info),
            ),
          ),
      ],
    );
  }
}
