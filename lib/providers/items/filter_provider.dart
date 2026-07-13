import 'package:flutter_riverpod/legacy.dart';
import '../../model/item_filter.dart';

final itemFilterProvider =
    StateNotifierProvider<ItemFilterNotifier, ItemFilter>(
      (ref) => ItemFilterNotifier(),
    );

class ItemFilterNotifier extends StateNotifier<ItemFilter> {
  ItemFilterNotifier([ItemFilter? initialFilter]) 
      : super(initialFilter ?? const ItemFilter());

  void setFromUrl(ItemFilter filter) {
    state = filter;
  }

  void setSearch(String v) => state = state.copyWith(search: v, page: 1);

  void setCategory(String? v) => state = _updateNullable(category: () => v);

  void setSubCategory(String? v) =>
      state = _updateNullable(subCategory: () => v);

  void setQuality(String? v) => state = _updateNullable(quality: () => v);

  void setMinRate(double? v) => state = _updateNullable(minRate: () => v);

  void setMaxRate(double? v) => state = _updateNullable(maxRate: () => v);

  ItemFilter _updateNullable({
    String? Function()? category,
    String? Function()? subCategory,
    String? Function()? quality,
    double? Function()? minRate,
    double? Function()? maxRate,
  }) {
    return ItemFilter(
      search: state.search,
      category: category != null ? category() : state.category,
      subCategory: subCategory != null ? subCategory() : state.subCategory,
      quality: quality != null ? quality() : state.quality,
      minRate: minRate != null ? minRate() : state.minRate,
      maxRate: maxRate != null ? maxRate() : state.maxRate,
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
