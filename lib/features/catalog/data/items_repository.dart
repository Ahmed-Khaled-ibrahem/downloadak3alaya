import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/arabic_normalizer.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/domain/search_pattern.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final itemsRepositoryProvider = Provider<ItemsRepository>(
  (ref) => ItemsRepository(ref.watch(supabaseProvider)),
);

/// What the lists show: everything except the description, which is the
/// longest column.
const itemListColumns =
    'id, title, images, category, sub_category, size, quality, rate, added_at, '
    'year, number_of_sessions, number_of_episodes';

class ItemsRepository {
  ItemsRepository(this._client);

  final SupabaseClient _client;

  /// One page of the items that match [filter].
  ///
  /// The request is aborted when [cancelled] completes first.
  Future<List<ItemModel>> search(
    ItemFilter filter, {
    bool withDescription = false,
    Future<void>? cancelled,
  }) => guard(() async {
    final from = (filter.page - 1) * filter.pageSize;
    final columns = withDescription
        ? '$itemListColumns, description'
        : itemListColumns;
    final query = _where(_client.from('items').select(columns), filter)
        .order(filter.sortBy, ascending: filter.sortAsc)
        .order('id', ascending: filter.sortAsc)
        .range(from, from + filter.pageSize - 1);
    return _toItems(
      await (cancelled == null ? query : query.abortSignal(cancelled)),
    );
  });

  /// The number of items that match [filter], on all pages.
  Future<int> count(ItemFilter filter, {Future<void>? cancelled}) =>
      guard(() async {
        final query = _where(_client.from('items').count(), filter);
        return cancelled == null ? query : query.abortSignal(cancelled);
      });

  Future<List<ItemModel>> fetchRecent({int limit = 15}) => guard(() async {
    final rows = await _client
        .from('items')
        .select(itemListColumns)
        .order('added_at', ascending: false)
        .limit(limit);
    return _toItems(rows);
  });

  Future<List<ItemModel>> fetchTopRated({int limit = 10}) => guard(() async {
    final rows = await _client
        .from('items')
        .select(itemListColumns)
        .order('rate', ascending: false)
        .limit(limit);
    return _toItems(rows);
  });

  /// The items with these ids, in the same order. Ids travel in the URL, so
  /// this is meant for one page of items.
  Future<List<ItemModel>> fetchByIds(List<String> ids) => guard(() async {
    if (ids.isEmpty) return [];
    final rows = await _client
        .from('items')
        .select(itemListColumns)
        .inFilter('id', ids);
    final items = {for (final item in _toItems(rows)) item.id: item};
    return [for (final id in ids) ?items[id]];
  });

  Future<String> fetchDescription(String id) => guard(() async {
    final row = await _client
        .from('items')
        .select('description')
        .eq('id', id)
        .single();
    return row['description'] as String? ?? '';
  });

  Future<void> add(ItemModel item) =>
      guard(() => _client.from('items').insert(item.toRow()));

  Future<void> update(ItemModel item) =>
      guard(() => _client.from('items').update(item.toRow()).eq('id', item.id));

  Future<void> delete(String id) =>
      guard(() => _client.from('items').delete().eq('id', id));

  // ── Frequently ordered items, chosen by the admin ──────────

  Future<List<ItemModel>> fetchFrequent() => guard(() async {
    final ids = await _client.from('frequent_items').select('id');
    if (ids.isEmpty) return [];
    final rows = await _client
        .from('items')
        .select(itemListColumns)
        .inFilter('id', ids.map((row) => row['id']).toList());
    return _toItems(rows);
  });

  Future<void> addToFrequent(String id) =>
      guard(() => _client.from('frequent_items').upsert({'id': id}));

  Future<void> removeFromFrequent(String id) =>
      guard(() => _client.from('frequent_items').delete().eq('id', id));

  /// Shared by the page and the count, so that they always agree.
  PostgrestFilterBuilder<T> _where<T>(
    PostgrestFilterBuilder<T> query,
    ItemFilter filter,
  ) {
    if (filter.search.isNotEmpty) {
      final title = containsPattern(normalizeArabic(filter.search));
      final description = containsPattern(filter.search);
      query = query.or(
        'normalized_title.ilike.${quoteForOr(title)},'
        'description.ilike.${quoteForOr(description)}',
      );
    }
    if (filter.category case final category?) {
      query = query.eq('category', category);
    }
    if (filter.subCategory case final subCategory?) {
      query = query.ilike('sub_category', containsPattern(subCategory));
    }
    if (filter.quality case final quality?) {
      query = query.eq('quality', quality);
    }
    if (filter.minRate case final minRate?) {
      query = query.gte('rate', minRate);
    }
    if (filter.maxRate case final maxRate?) {
      query = query.lte('rate', maxRate);
    }
    return query;
  }

  static List<ItemModel> _toItems(List<Map<String, dynamic>> rows) =>
      rows.map(ItemModel.fromJson).toList();
}
