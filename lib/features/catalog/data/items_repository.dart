import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/arabic_normalizer.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final itemsRepositoryProvider = Provider<ItemsRepository>(
  (ref) => ItemsRepository(ref.watch(supabaseProvider)),
);

class ItemsRepository {
  ItemsRepository(this._client);

  final SupabaseClient _client;

  /// One page of the items that match [filter].
  Future<List<ItemModel>> search(ItemFilter filter) => guard(() async {
    final from = (filter.page - 1) * filter.pageSize;
    final rows = await _where(_client.from('items').select(), filter)
        .order(filter.sortBy, ascending: filter.sortAsc)
        .order('id', ascending: filter.sortAsc)
        .range(from, from + filter.pageSize - 1);
    return _toItems(rows);
  });

  /// The number of items that match [filter], on all pages.
  Future<int> count(ItemFilter filter) =>
      guard(() async => _where(_client.from('items').count(), filter));

  Future<List<ItemModel>> fetchRecent({int limit = 15}) => guard(() async {
    final rows = await _client
        .from('items')
        .select()
        .order('added_at', ascending: false)
        .limit(limit);
    return _toItems(rows);
  });

  Future<List<ItemModel>> fetchTopRated({int limit = 10}) => guard(() async {
    final rows = await _client
        .from('items')
        .select()
        .order('rate', ascending: false)
        .limit(limit);
    return _toItems(rows);
  });

  Future<ItemModel> fetchById(String id) => guard(() async {
    final row = await _client.from('items').select().eq('id', id).single();
    return ItemModel.fromJson(row);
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
        .select()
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
      query = query.or(
        'normalized_title.ilike.%${normalizeArabic(filter.search)}%,'
        'description.ilike.%${filter.search}%',
      );
    }
    if (filter.category case final category?) {
      query = query.eq('category', category);
    }
    if (filter.subCategory case final subCategory?) {
      query = query.ilike('sub_category', '%$subCategory%');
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
