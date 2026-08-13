import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

const favouritesPageSize = 32;

/// ---------------------------------------------------------------------
/// SINGLE SOURCE OF TRUTH
/// ---------------------------------------------------------------------
/// One realtime channel, one initial fetch. Every other provider below
/// derives from this in memory — no extra DB round trips.
///
/// Realtime changes are applied as DELTAS instead of full refetches:
///  - INSERT -> fetch just the one new item row (tiny request)
///  - DELETE -> remove locally using the payload's old row (no request)
/// ---------------------------------------------------------------------
class FavouritesNotifier extends AsyncNotifier<List<ItemModel>> {
  RealtimeChannel? _channel;
  String? _userId;

  @override
  Future<List<ItemModel>> build() async {
    final userId = ref.watch(currentUserProvider.select((u) => u?.id));
    _userId = userId;

    ref.onDispose(() {
      _channel?.unsubscribe();
      _channel = null;
    });

    if (userId == null) {
      _channel?.unsubscribe();
      _channel = null;
      return [];
    }

    _subscribeRealtime(userId);
    return _fetchAll(userId);
  }

  Future<List<ItemModel>> _fetchAll(String userId) async {
    final data = await Supabase.instance.client
        .from('favourites')
        .select('item_id, added_at, items(*)')
        .eq('user_id', userId)
        .order('added_at');

    return (data as List)
        .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
        .toList();
  }

  void _subscribeRealtime(String userId) {
    _channel?.unsubscribe();

    _channel = Supabase.instance.client
        .channel('favourites:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'favourites',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: _handleInsert,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'favourites',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: _handleDelete,
        )
        .subscribe();
  }

  Future<void> _handleInsert(PostgresChangePayload payload) async {
    final itemId = payload.newRecord['item_id'] as String?;
    if (itemId == null) return;

    final current = state.value ?? [];
    // Already present (e.g. from our own optimistic update) -> nothing to do.
    if (current.any((i) => i.id == itemId)) return;

    try {
      // Fetch only the single new row, not the whole favourites list.
      final row = await Supabase.instance.client
          .from('items')
          .select()
          .eq('id', itemId)
          .single();

      final item = ItemModel.fromJson(row);
      final latest = state.value ?? [];
      if (latest.any((i) => i.id == itemId)) return; // race guard
      state = AsyncData([...latest, item]);
    } catch (_) {
      // Item may have been removed again already; safe to ignore.
    }
  }

  void _handleDelete(PostgresChangePayload payload) {
    // Requires item_id to be part of the favourites table's primary key
    // (default REPLICA IDENTITY includes PK columns in the old row).
    final itemId = payload.oldRecord['item_id'] as String?;
    if (itemId == null) return;

    final current = state.value ?? [];
    state = AsyncData(current.where((i) => i.id != itemId).toList());
  }

  /// Add/remove a favourite with an optimistic local update, so the UI
  /// reacts instantly instead of waiting on the realtime round trip.
  Future<void> toggle(String itemId) async {
    final userId = _userId;
    if (userId == null) return;

    final current = state.value ?? [];
    final isFav = current.any((i) => i.id == itemId);

    if (isFav) {
      state = AsyncData(current.where((i) => i.id != itemId).toList());
      try {
        await Supabase.instance.client
            .from('favourites')
            .delete()
            .eq('user_id', userId)
            .eq('item_id', itemId);
      } catch (_) {
        state = AsyncData(current); // revert on failure
      }
    } else {
      try {
        await Supabase.instance.client
            .from('favourites')
            .upsert(
              {'user_id': userId, 'item_id': itemId},
              onConflict: 'user_id,item_id',
              ignoreDuplicates: true,
            );
        // The realtime INSERT handler above will append the item
        // (single small fetch) once the write is committed.
      } catch (_) {
        // no-op; UI simply won't show it as favourited
      }
    }
  }

  Future<void> removeCategory(String category) async {
    final userId = _userId;
    if (userId == null) return;

    final current = state.value ?? [];
    final idsToRemove = current
        .where((i) => i.category == category)
        .map((i) => i.id)
        .toList();
    if (idsToRemove.isEmpty) return;

    // Optimistic removal.
    state = AsyncData(current.where((i) => i.category != category).toList());

    try {
      const batchSize = 50;
      for (int i = 0; i < idsToRemove.length; i += batchSize) {
        final end = (i + batchSize > idsToRemove.length)
            ? idsToRemove.length
            : i + batchSize;
        final batch = idsToRemove.sublist(i, end);

        await Supabase.instance.client
            .from('favourites')
            .delete()
            .eq('user_id', userId)
            .inFilter('item_id', batch);
      }
    } catch (_) {
      state = AsyncData(current); // revert all on failure
      rethrow;
    }
  }
}

final favouritesProvider =
    AsyncNotifierProvider<FavouritesNotifier, List<ItemModel>>(
      FavouritesNotifier.new,
    );

/// ---------------------------------------------------------------------
/// DERIVED STATE — all computed in memory, no additional DB requests
/// ---------------------------------------------------------------------

final favouriteIdsProvider = Provider<Set<String>>((ref) {
  final items = ref.watch(favouritesProvider).value ?? const [];
  return items.map((e) => e.id).toSet();
});

final favouritesCountProvider = Provider<int>((ref) {
  return ref.watch(favouritesProvider.select((v) => v.value?.length ?? 0));
});

final isFavouriteProvider = Provider.family<bool, String>((ref, itemId) {
  return ref.watch(
    favouritesProvider.select(
      (v) => v.value?.any((i) => i.id == itemId) ?? false,
    ),
  );
});

final favouritesPageProvider = StateProvider<int>((ref) => 1);

/// In-memory pagination — was previously a fresh Supabase query per page.
final paginatedFavouritesProvider = Provider<List<ItemModel>>((ref) {
  final items = ref.watch(favouritesProvider).value ?? const [];
  final page = ref.watch(favouritesPageProvider);

  final from = (page - 1) * favouritesPageSize;
  if (from >= items.length) return const [];
  final to = (from + favouritesPageSize).clamp(0, items.length);

  return items.sublist(from, to);
});

final selectedFavouriteCategoryProvider = StateProvider<String?>((ref) => null);

final favouritesCategoriesSummaryProvider =
    Provider<Map<String, Map<String, dynamic>>>((ref) {
      final items = ref.watch(favouritesProvider).value ?? const [];
      final map = <String, Map<String, dynamic>>{};

      for (final it in items) {
        final cat = it.category.isNotEmpty ? it.category : 'unknown';
        final entry = map.putIfAbsent(cat, () => {'count': 0, 'size': 0.0});
        entry['count'] = (entry['count'] as int) + 1;
        entry['size'] = (entry['size'] as double) + it.size;
      }

      return map;
    });

final paginatedFavouritesByCategoryProvider =
    Provider.family<List<ItemModel>, String>((ref, category) {
      final items = ref.watch(favouritesProvider).value ?? const [];
      final page = ref.watch(favouritesPageProvider);

      final filtered = items.where((i) => i.category == category).toList();

      final from = (page - 1) * favouritesPageSize;
      if (from >= filtered.length) return const [];
      final to = (from + favouritesPageSize).clamp(0, filtered.length);

      return filtered.sublist(from, to);
    });

/// Kept for API compatibility with existing call sites
/// (`ref.read(favouritesControllerProvider).toggle(id)` etc still works).
final favouritesControllerProvider = Provider<FavouritesNotifier>((ref) {
  return ref.watch(favouritesProvider.notifier);
});
