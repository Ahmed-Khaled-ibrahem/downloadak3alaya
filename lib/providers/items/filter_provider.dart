import 'package:flutter_riverpod/legacy.dart';
import '../../model/item_filter.dart';

final itemFilterProvider =
    StateNotifierProvider<ItemFilterNotifier, ItemFilter>(
      (_) => ItemFilterNotifier(),
    );

class ItemFilterNotifier extends StateNotifier<ItemFilter> {
  ItemFilterNotifier() : super(const ItemFilter());

  void setSearch(String v) => state = state.copyWith(search: v, page: 1);

  void setCategory(String? v) => state = state.copyWith(category: v, page: 1);

  void setSubCategory(String? v) =>
      state = state.copyWith(subCategory: v, page: 1);

  void setQuality(String? v) => state = state.copyWith(quality: v, page: 1);

  void setMinRate(double? v) => state = state.copyWith(minRate: v, page: 1);

  void setMaxRate(double? v) => state = state.copyWith(maxRate: v, page: 1);

  void setSortBy(String v) => state = state.copyWith(sortBy: v, page: 1);

  void setPage(int p) => state = state.copyWith(page: p);

  void toggleSort() => state = state.copyWith(sortAsc: !state.sortAsc, page: 1);

  void reset() => state = const ItemFilter();
}
