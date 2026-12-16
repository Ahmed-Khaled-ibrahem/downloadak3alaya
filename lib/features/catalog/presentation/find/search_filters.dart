import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_quality.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:downloadak3alaya/features/catalog/presentation/find/selection_dialog.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The search field and the filters of the search page.
class SearchFilters extends ConsumerStatefulWidget {
  const SearchFilters({super.key});

  @override
  ConsumerState<SearchFilters> createState() => _SearchFiltersState();
}

class _SearchFiltersState extends ConsumerState<SearchFilters> {
  late final _searchController = TextEditingController(
    text: ref.read(itemFilterProvider).search,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String text) {
    final search = text.trim();
    if (search != ref.read(itemFilterProvider).search) {
      ref.read(itemFilterProvider.notifier).setSearch(search);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filter = ref.watch(itemFilterProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;

    // The filter also changes from outside, for example on reset.
    ref.listen(itemFilterProvider.select((filter) => filter.search), (
      _,
      search,
    ) {
      _searchController.text = search;
    });

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          // Search Bar Row
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: _search,
                    style: TextStyle(color: palette.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'find.search_hint'.tr(),
                      hintStyle: TextStyle(color: palette.textSecondary),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              tooltip: 'find.clear_search'.tr(),
                              onPressed: () {
                                _searchController.clear();
                                _search('');
                              },
                            ),
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                            onPressed: () => _search(_searchController.text),
                            tooltip: 'home.search'.tr(),
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 16),
                _ActionButton(
                  icon: Icons.refresh_rounded,
                  label: 'find.reset'.tr(),
                  onPressed: () =>
                      ref.read(itemFilterProvider.notifier).reset(),
                  color: palette.textPrimary.withValues(alpha: 0.05),
                  textColor: palette.textSecondary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          // Advanced Filters Grid
          _FiltersGrid(filter: filter),
          if (isMobile) ...[
            const SizedBox(height: 16),
            _ActionButton(
              icon: Icons.refresh_rounded,
              label: 'find.reset_all'.tr(),
              onPressed: () => ref.read(itemFilterProvider.notifier).reset(),
              color: palette.textPrimary.withValues(alpha: 0.05),
              textColor: palette.textSecondary,
              isFullWidth: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _FiltersGrid extends ConsumerWidget {
  const _FiltersGrid({required this.filter});

  final ItemFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;
    final isTablet = !isMobile && screenWidth < 1100;

    final crossAxisCount = isMobile
        ? 1
        : isTablet
        ? 2
        : 4;

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        // Grows with the text size the user prefers.
        mainAxisExtent: MediaQuery.textScalerOf(context).scale(64),
      ),
      children: [
        _FilterCard(
          label: 'find.filter_category'.tr(),
          icon: Icons.category_rounded,
          value: filter.category,
          items: [null, ...ItemCategory.values.map((e) => e.name)],
          onChanged: (v) =>
              ref.read(itemFilterProvider.notifier).setCategory(v),
          itemLabel: (v) => categoryLabel(v, isArabic: context.isArabic),
        ),
        _FilterCard(
          label: 'find.filter_sub_category'.tr(),
          icon: Icons.movie_filter_rounded,
          value: filter.subCategory,
          items: [null, ...ItemSubCategory.values.map((e) => e.name)],
          onChanged: (v) =>
              ref.read(itemFilterProvider.notifier).setSubCategory(v),
          itemLabel: (v) => subCategoryLabel(v, isArabic: context.isArabic),
        ),
        _FilterCard(
          label: 'find.filter_quality'.tr(),
          icon: Icons.high_quality_rounded,
          value: filter.quality,
          items: [null, ...ItemQuality.values.map((e) => e.name)],
          onChanged: (v) => ref.read(itemFilterProvider.notifier).setQuality(v),
          itemLabel: (v) => qualityLabel(v, isArabic: context.isArabic),
        ),
        _SortCard(filter: filter),
      ],
    );
  }
}

class _FilterCard extends StatelessWidget {
  const _FilterCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.itemLabel,
  });

  final String label;
  final IconData icon;

  /// Null when the filter is off.
  final String? value;
  final List<String?> items;
  final ValueChanged<String?> onChanged;
  final String Function(String value) itemLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final value = this.value;
    final isActive = value != null;
    final displayValue = value == null
        ? 'find.filter_all'.tr()
        : itemLabel(value);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showSelectionDialog<String?>(
          context: context,
          title: label,
          items: items,
          selectedValue: value,
          onChanged: onChanged,
          itemLabel: (item) => item == null ? '' : itemLabel(item),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.1)
                : palette.textPrimary.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : palette.textPrimary.withValues(alpha: 0.05),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive ? AppColors.primary : palette.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: palette.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayValue,
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: isActive
                              ? AppColors.primary
                              : palette.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _sortLabel(String field) => switch (field) {
  'title' => 'find.sort_name',
  'rate' => 'find.sort_rate',
  'year' => 'find.sort_year',
  'size' => 'find.sort_size',
  _ => 'find.sort_date',
}.tr();

class _SortCard extends ConsumerWidget {
  const _SortCard({required this.filter});

  final ItemFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final notifier = ref.read(itemFilterProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: palette.textPrimary.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.textPrimary.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => showSelectionDialog<String>(
                  context: context,
                  title: 'find.sort_by'.tr(),
                  items: const ['title', 'size', 'year', 'added_at', 'rate'],
                  selectedValue: filter.sortBy,
                  onChanged: (v) => notifier.setSortBy(v!),
                  itemLabel: _sortLabel,
                ),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.sort_rounded,
                        size: 20,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'find.sort_by'.tr().toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: palette.textSecondary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _sortLabel(filter.sortBy),
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: notifier.toggleSort,
            tooltip: filter.sortAsc
                ? 'find.sort_ascending'.tr()
                : 'find.sort_descending'.tr(),
            icon: Icon(
              filter.sortAsc
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
    required this.textColor,
    this.isFullWidth = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color textColor;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
      ),
    );
  }
}
