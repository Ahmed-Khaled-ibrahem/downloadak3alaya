import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/auto_direction_text.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/home_items_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FrequentItemsTab extends ConsumerStatefulWidget {
  const FrequentItemsTab({super.key});

  @override
  ConsumerState<FrequentItemsTab> createState() => _FrequentTabState();
}

class _FrequentTabState extends ConsumerState<FrequentItemsTab> {
  late TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(
      text: ref.read(frequentFilterProvider).search,
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frequentItemsAsync = ref.watch(frequentItemsProvider);
    final filter = ref.watch(frequentFilterProvider);

    // Sync controller if search cleared elsewhere
    if (_searchCtrl.text != filter.search && filter.search.isEmpty) {
      _searchCtrl.clear();
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Frequent Items
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'admin.current_frequent'.tr(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkTextSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: frequentItemsAsync.when(
                          data: (items) => _buildFrequentList(items, ref),
                          loading: () => const LoadingIcon(),
                          error: (_, _) => const ErrorIcon(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                // Search and Add Items
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'admin.search_add'.tr(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkTextSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSearchField(ref),
                      const SizedBox(height: 16),
                      Expanded(child: _buildSearchResults(ref)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _add(String itemId) async {
    final added = await runAction(
      () => ref.read(itemsRepositoryProvider).addToFrequent(itemId),
    );
    if (!added) return;
    ref.invalidate(frequentItemsProvider);
    AppToast.success('admin.added_to_frequent'.tr());
  }

  Future<void> _remove(String itemId) async {
    final removed = await runAction(
      () => ref.read(itemsRepositoryProvider).removeFromFrequent(itemId),
    );
    if (!removed) return;
    ref.invalidate(frequentItemsProvider);
    AppToast.info('admin.removed_from_frequent'.tr());
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'admin.frequent_ordered'.tr(),
          style: const TextStyle(
            fontSize: 24,
            color: AppColors.darkTextPrimary,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          'admin.frequent_subtitle'.tr(),
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.darkTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFrequentList(List<ItemModel> items, WidgetRef ref) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Center(
          child: Text(
            'admin.no_frequent_items'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.darkTextDisabled),
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  item.image,
                  width: 40,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.movie),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoDirectionText(
                      item.title,
                      style: const TextStyle(
                        color: AppColors.darkTextPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${item.year} · ${categoryLabel(item.category, isArabic: context.isArabic)}',
                      style: const TextStyle(
                        color: AppColors.darkTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _remove(item.id),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: AppColors.error,
                  size: 20,
                ),
                tooltip: 'admin.remove'.tr(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchField(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: TextField(
        controller: _searchCtrl,
        onSubmitted: (v) {
          final current = ref.read(frequentFilterProvider).search;
          if (v.trim() != current) {
            ref.read(frequentFilterProvider.notifier).setSearch(v.trim());
          }
        },
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: 'admin.search_items_to_add'.tr(),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: 'find.clear_search'.tr(),
                  onPressed: () {
                    _searchCtrl.clear();
                    if (ref.read(frequentFilterProvider).search.isNotEmpty) {
                      ref.read(frequentFilterProvider.notifier).setSearch("");
                    }
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchResults(WidgetRef ref) {
    final filter = ref.watch(frequentFilterProvider);
    if (filter.search.isEmpty) {
      return Center(
        child: Text(
          'admin.type_to_search'.tr(),
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    final itemsAsync = ref.watch(frequentSearchResultsProvider);
    final frequentItemsAsync = ref.watch(frequentItemsProvider);

    return itemsAsync.when(
      data: (items) {
        if (items.isEmpty) return Center(child: Text('admin.no_items'.tr()));

        final frequentIds =
            frequentItemsAsync.whenOrNull(
              data: (list) => list.map((e) => e.id).toList(),
            ) ??
            [];

        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            final isAdded = frequentIds.contains(item.id);

            return Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.darkSurfaceRaised,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      item.image,
                      width: 32,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AutoDirectionText(
                      item.title,
                      style: const TextStyle(
                        color: AppColors.darkTextPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: isAdded ? null : () => _add(item.id),
                    tooltip: 'admin.add'.tr(),
                    icon: Icon(
                      isAdded ? Icons.check_circle : Icons.add_circle_outline,
                      color: isAdded ? AppColors.success : AppColors.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const LoadingIcon(),
      error: (_, _) => const ErrorIcon(),
    );
  }
}
