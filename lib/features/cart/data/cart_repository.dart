import 'package:downloadak3alaya/data/fetch_all_rows.dart';
import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref.watch(supabaseProvider)),
);

class CartRepository {
  CartRepository(this._client);

  final SupabaseClient _client;

  Future<Set<String>> fetchIds(String userId) => guard(() async {
    final rows = await fetchAllRows(
      () => _client
          .from('cart_items')
          .select('item_id')
          .eq('user_id', userId)
          .order('added_at')
          .order('item_id'),
    );
    return rows.map((row) => row['item_id'] as String).toSet();
  });

  Future<List<CategorySummary>> fetchCategorySummary(String userId) =>
      guard(() async {
        final List<dynamic> rows = await _client.rpc(
          'cart_category_summary',
          params: {'p_user_id': userId},
        );
        return rows
            .map((row) => CategorySummary.fromJson(row as Map<String, dynamic>))
            .toList();
      });

  /// The number of items in the cart whose size is not known yet.
  Future<int> countUnsized(String userId) => guard(() async {
    final answer = await _client
        .from('cart_items')
        .select('items!inner(size)')
        .eq('user_id', userId)
        .eq('items.size', 0)
        .count();
    return answer.count;
  });

  Future<List<ItemModel>> fetchItems(
    String userId, {
    required int page,
    required int pageSize,
    String? category,
  }) => guard(() async {
    var query = _client
        .from('cart_items')
        .select('added_at, items!inner($itemListColumns)')
        .eq('user_id', userId);
    if (category != null) query = query.eq('items.category', category);

    final from = (page - 1) * pageSize;
    // Items added together have the same date. Without the second order, one
    // could be on two pages or on none.
    final rows = await query
        .order('added_at')
        .order('item_id')
        .range(from, from + pageSize - 1);
    return rows
        .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
        .toList();
  });

  /// Items that are already in the cart are left alone.
  Future<void> add(String userId, Iterable<String> itemIds) => guard(
    () => _client
        .from('cart_items')
        .upsert(
          [
            for (final id in itemIds) {'user_id': userId, 'item_id': id},
          ],
          onConflict: 'user_id,item_id',
          ignoreDuplicates: true,
        ),
  );

  Future<void> remove(String userId, String itemId) => guard(
    () => _client
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('item_id', itemId),
  );

  Future<void> clear(String userId) =>
      guard(() => _client.from('cart_items').delete().eq('user_id', userId));

  Stream<ItemChange> watchChanges(String userId) =>
      watchItemChanges(_client, table: 'cart_items', userId: userId);
}
