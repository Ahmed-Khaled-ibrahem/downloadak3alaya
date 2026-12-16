import 'dart:math' as math;

import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final favouritesRepositoryProvider = Provider<FavouritesRepository>(
  (ref) => FavouritesRepository(ref.watch(supabaseProvider)),
);

class FavouritesRepository {
  FavouritesRepository(this._client);

  /// Ids travel in the URL, which has a limited length.
  static const _deleteBatchSize = 50;

  final SupabaseClient _client;

  Future<List<ItemModel>> fetchAll(String userId) => guard(() async {
    final rows = await _client
        .from('favourites')
        .select('item_id, added_at, items(*)')
        .eq('user_id', userId)
        .order('added_at');
    return rows
        .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
        .toList();
  });

  Future<void> add(String userId, String itemId) => guard(
    () => _client
        .from('favourites')
        .upsert(
          {'user_id': userId, 'item_id': itemId},
          onConflict: 'user_id,item_id',
          ignoreDuplicates: true,
        ),
  );

  Future<void> remove(String userId, List<String> itemIds) => guard(() async {
    for (var from = 0; from < itemIds.length; from += _deleteBatchSize) {
      final to = math.min(from + _deleteBatchSize, itemIds.length);
      await _client
          .from('favourites')
          .delete()
          .eq('user_id', userId)
          .inFilter('item_id', itemIds.sublist(from, to));
    }
  });

  Stream<ItemChange> watchChanges(String userId) =>
      watchItemChanges(_client, table: 'favourites', userId: userId);
}
