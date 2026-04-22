import 'package:downloadak3alaya/providers/items/stream_items_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/item_model.dart';
import 'filter_provider.dart';

final filteredItemsProvider = Provider<AsyncValue<List<ItemModel>>>((ref) {
  final raw = ref.watch(itemsStreamProvider);
  final filter = ref.watch(itemFilterProvider);

  return raw.whenData((items) {
    var list = items.where((item) {
      final q = filter.search.toLowerCase();
      if (q.isNotEmpty &&
          !item.title.toLowerCase().contains(q) &&
          !item.description.toLowerCase().contains(q) &&
          !item.category.toLowerCase().contains(q)) {
        return false;
      }
      if (filter.category != null && item.category != filter.category) {
        return false;
      }
      if (filter.quality != null && item.quality != filter.quality) {
        return false;
      }
      if (filter.minRate != null && item.rate < filter.minRate!) return false;
      if (filter.maxRate != null && item.rate > filter.maxRate!) return false;
      return true;
    }).toList();

    list.sort((a, b) {
      int cmp;
      switch (filter.sortBy) {
        case 'rate':
          cmp = a.rate.compareTo(b.rate);
          break;
        case 'size':
          cmp = a.size.compareTo(b.size);
          break;
        case 'title':
          cmp = a.title.compareTo(b.title);
          break;
        default:
          cmp = a.addedAt.compareTo(b.addedAt);
      }
      return filter.sortAsc ? cmp : -cmp;
    });

    return list;
  });
});
