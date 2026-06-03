import 'package:downloadak3alaya/providers/items/stream_items_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/item_model.dart';
import 'filter_provider.dart';

String normalizeArabic(String input) {
  var text = input.toLowerCase();

  // Replace Alefs
  text = text.replaceAll(RegExp(r'[أإآٱ]'), 'ا');

  // Replace Teh Marbuta
  text = text.replaceAll('ة', 'ه');

  // Replace Alef Maksura
  text = text.replaceAll('ى', 'ي');

  // Remove diacritics
  text = text.replaceAll(RegExp(r'[\u064B\u064C\u064D\u064E\u064F\u0650\u0651\u0652\u0640]'), '');

  return text;
}

final filteredItemsProvider = Provider<AsyncValue<List<ItemModel>>>((ref) {
  final raw = ref.watch(itemsStreamProvider);
  final filter = ref.watch(itemFilterProvider);

  return raw.whenData((items) {
    var list = items.where((item) {
      final q = filter.search.toLowerCase();
      final qNormalized = normalizeArabic(filter.search);
      if (q.isNotEmpty &&
          !normalizeArabic(item.title).contains(qNormalized) &&
          !item.description.toLowerCase().contains(q) &&
          !item.category.toLowerCase().contains(q)) {
        return false;
      }
      if (filter.category != null && item.category != filter.category) {
        return false;
      }
      if (filter.subCategory != null &&
          !item.subCategory.split(',').contains(filter.subCategory)) {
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
        case 'year':
          cmp = a.year.compareTo(b.year);
          break;
        default:
          cmp = a.addedAt.compareTo(b.addedAt);
      }
      return filter.sortAsc ? cmp : -cmp;
    });

    return list;
  });
});

final paginatedFindProvider = FutureProvider<List<ItemModel>>((ref) async {
  final filter = ref.watch(itemFilterProvider);
  final client = Supabase.instance.client;

  var query = client.from('items').select();

  if (filter.search.isNotEmpty) {
    final normalizedSearch = normalizeArabic(filter.search);
    query = query.or('normalized_title.ilike.%$normalizedSearch%,description.ilike.%${filter.search}%');
  }

  if (filter.category != null) {
    query = query.eq('category', filter.category!);
  }

  if (filter.subCategory != null) {
    query = query.ilike('sub_category', '%${filter.subCategory!}%');
  }

  if (filter.quality != null) {
    query = query.eq('quality', filter.quality!);
  }

  if (filter.minRate != null) {
    query = query.gte('rate', filter.minRate!);
  }

  if (filter.maxRate != null) {
    query = query.lte('rate', filter.maxRate!);
  }

  // Pagination
  final from = (filter.page - 1) * filter.pageSize;
  final to = from + filter.pageSize - 1;

  final response = await query
      .order(filter.sortBy, ascending: filter.sortAsc)
      .range(from, to);

  return response.map((r) => ItemModel.fromJson(r)).toList();
});

final totalItemsCountProvider = FutureProvider<int>((ref) async {
  final filter = ref.watch(itemFilterProvider);
  final client = Supabase.instance.client;

  var query = client.from('items').select('*');

  if (filter.search.isNotEmpty) {
    final normalizedSearch = normalizeArabic(filter.search);
    query = query.or('normalized_title.ilike.%$normalizedSearch%,description.ilike.%${filter.search}%');
  }

  if (filter.category != null) {
    query = query.eq('category', filter.category!);
  }

  if (filter.subCategory != null) {
    query = query.ilike('sub_category', '%${filter.subCategory!}%');
  }

  if (filter.quality != null) {
    query = query.eq('quality', filter.quality!);
  }

  final response = await query.count(CountOption.exact);
  return response.count;
});
