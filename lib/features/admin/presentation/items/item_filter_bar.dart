import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_quality.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The columns the admin can sort by.
const _sortOptions = ['added_at', 'rate', 'size', 'title'];

class ItemFilterBar extends ConsumerStatefulWidget {
  const ItemFilterBar({super.key});

  @override
  ConsumerState<ItemFilterBar> createState() => _ItemFilterBarState();
}

class _ItemFilterBarState extends ConsumerState<ItemFilterBar> {
  late final _searchCtrl = TextEditingController(
    text: ref.read(adminItemFilterProvider).search,
  );

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminItemFilterProvider);
    final notifier = ref.read(adminItemFilterProvider.notifier);
    final countAsync = ref.watch(adminSearchResultsCountProvider);
    final isArabic = context.isArabic;

    // Sync controller if search cleared elsewhere
    if (_searchCtrl.text != filter.search && filter.search.isEmpty) {
      _searchCtrl.clear();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.darkBorder, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          // Search row
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.darkSurfaceRaised,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (v) {
                      if (v.trim() != filter.search) {
                        notifier.setSearch(v.trim());
                      }
                    },
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'admin.search_hint'.tr(),
                      hintStyle: const TextStyle(fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                if (filter.search.isNotEmpty) {
                                  notifier.setSearch("");
                                }
                                setState(() {});
                              },
                              tooltip: 'find.clear_search'.tr(),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SortButton(
                current: filter.sortBy,
                asc: filter.sortAsc,
                notifier: notifier,
              ),
              const SizedBox(width: 8),
              // Reset filters
              if (filter.category != null ||
                  filter.quality != null ||
                  filter.search.isNotEmpty)
                IconButton(
                  onPressed: () {
                    notifier.reset();
                    _searchCtrl.clear();
                  },
                  icon: const Icon(
                    Icons.filter_alt_off_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  tooltip: 'admin.reset_filters'.tr(),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Chip filters
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6, top: 5),
                  child: Text(
                    'admin.cat_label'.tr(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.darkTextDisabled,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                ...ItemCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: cat.localizedName(isArabic: isArabic),
                      selected: filter.category == cat.name,
                      onTap: () => notifier.setCategory(
                        filter.category == cat.name ? null : cat.name,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 6, top: 5),
                  child: Text(
                    'admin.quality_label'.tr(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.darkTextDisabled,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                ...ItemQuality.values.map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: q.localizedName(isArabic: isArabic),
                      selected: filter.quality == q.name,
                      onTap: () => notifier.setQuality(
                        filter.quality == q.name ? null : q.name,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              countAsync.when(
                data: (count) => Text(
                  'admin.results_count'.tr(args: [count.toString()]),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.darkTextDisabled,
                  ),
                ),
                loading: () => const LoadingIcon(),
                error: (_, _) => const SizedBox(),
              ),
              const Spacer(),
              // Pagination
              IconButton(
                onPressed: filter.page > 1
                    ? () => notifier.setPage(filter.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                tooltip: 'find.prev_page'.tr(),
                visualDensity: VisualDensity.compact,
              ),
              Text(
                '${filter.page}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                onPressed: countAsync.when(
                  data: (count) => filter.page * filter.pageSize < count
                      ? () => notifier.setPage(filter.page + 1)
                      : null,
                  loading: () => null,
                  error: (_, _) => null,
                ),
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                tooltip: 'find.next_page'.tr(),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.darkSurfaceRaised,
        animationDuration: const Duration(milliseconds: 150),
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.darkBorder,
            width: 0.8,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.darkTextSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final String current;
  final bool asc;
  final ItemFilterNotifier notifier;

  const _SortButton({
    required this.current,
    required this.asc,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AppColors.darkSurfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.darkBorder),
      ),
      offset: const Offset(0, 36),
      itemBuilder: (_) => _sortOptions
          .map(
            (s) => PopupMenuItem(
              value: s,
              child: Row(
                children: [
                  Icon(
                    current == s
                        ? Icons.check_rounded
                        : Icons.swap_vert_rounded,
                    color: current == s
                        ? AppColors.primary
                        : AppColors.darkTextSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: current == s
                          ? AppColors.primary
                          : AppColors.darkTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      onSelected: (v) {
        if (v == current) {
          notifier.toggleSort();
        } else {
          notifier.setSortBy(v);
        }
      },
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.darkSurfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.sort_rounded,
              color: AppColors.darkTextSecondary,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              current.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              asc ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: AppColors.primary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
