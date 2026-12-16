import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// A row of chips that narrows a list of items down to one category.
class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.summary,
    required this.totalCount,
    required this.selected,
    required this.onSelected,
  });

  final List<CategorySummary> summary;
  final int totalCount;

  /// Null when every category is shown.
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _CategoryChip(
            label: 'cart.all'.tr(),
            count: totalCount,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final entry in summary)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: _CategoryChip(
                label: categoryLabel(
                  entry.category,
                  isArabic: context.isArabic,
                ),
                count: entry.itemCount,
                selected: selected == entry.category,
                onTap: () => onSelected(entry.category),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : palette.surface,
        animationDuration: const Duration(milliseconds: 150),
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : palette.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              '$label ($count)',
              style: TextStyle(
                color: selected ? Colors.white : palette.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
