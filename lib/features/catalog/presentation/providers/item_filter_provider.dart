import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The filter of the public search page, kept in sync with its URL.
final itemFilterProvider = NotifierProvider<ItemFilterNotifier, ItemFilter>(
  ItemFilterNotifier.new,
);

/// The filter of the items tab of the admin.
final adminItemFilterProvider =
    NotifierProvider<ItemFilterNotifier, ItemFilter>(ItemFilterNotifier.new);

/// The search of the frequent items tab of the admin.
final frequentFilterProvider = NotifierProvider<ItemFilterNotifier, ItemFilter>(
  ItemFilterNotifier.new,
);

class ItemFilterNotifier extends Notifier<ItemFilter> {
  @override
  ItemFilter build() => const ItemFilter();

  void setFromUrl(ItemFilter filter) {
    state = filter;
  }

  void setSearch(String v) => state = state.copyWith(search: v, page: 1);

  void setCategory(String? v) => state = _updateNullable(category: () => v);

  void setSubCategory(String? v) =>
      state = _updateNullable(subCategory: () => v);

  void setQuality(String? v) => state = _updateNullable(quality: () => v);

  ItemFilter _updateNullable({
    String? Function()? category,
    String? Function()? subCategory,
    String? Function()? quality,
  }) {
    return ItemFilter(
      search: state.search,
      category: category != null ? category() : state.category,
      subCategory: subCategory != null ? subCategory() : state.subCategory,
      quality: quality != null ? quality() : state.quality,
      minRate: state.minRate,
      maxRate: state.maxRate,
      sortBy: state.sortBy,
      sortAsc: state.sortAsc,
      page: 1,
      pageSize: state.pageSize,
    );
  }

  void setSortBy(String v) {
    bool asc = state.sortAsc;
    if (v != state.sortBy) {
      if (v == 'title') {
        asc = true;
      } else if (v == 'added_at' || v == 'rate' || v == 'size' || v == 'year') {
        asc = false;
      }
    }
    state = state.copyWith(sortBy: v, sortAsc: asc, page: 1);
  }

  void setSortAsc(bool v) => state = state.copyWith(sortAsc: v, page: 1);

  void setPage(int p) => state = state.copyWith(page: p);

  void toggleSort() => state = state.copyWith(sortAsc: !state.sortAsc, page: 1);

  void reset() => state = const ItemFilter();
}
