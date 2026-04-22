import 'package:flutter_riverpod/legacy.dart';
import '../../model/item_filter.dart';

final itemFilterProvider =
    StateNotifierProvider<ItemFilterNotifier, ItemFilter>(
      (_) => ItemFilterNotifier(),
    );

class ItemFilterNotifier extends StateNotifier<ItemFilter> {
  ItemFilterNotifier() : super(const ItemFilter());

  void setSearch(String v) => state = state.copyWith(search: v);

  void setCategory(String? v) => state = state.copyWith(category: v);

  void setQuality(String? v) => state = state.copyWith(quality: v);

  void setMinRate(double? v) => state = state.copyWith(minRate: v);

  void setMaxRate(double? v) => state = state.copyWith(maxRate: v);

  void setSortBy(String v) => state = state.copyWith(sortBy: v);

  void toggleSort() => state = state.copyWith(sortAsc: !state.sortAsc);

  void reset() => state = const ItemFilter();
}
