import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

const cartPageSize = 24;

final cartCategoryFilterProvider = StateProvider<String?>((ref) => null);

final cartPageProvider = StateProvider<int>((ref) => 1);

class CartCategorySummary {
  final String category;
  final int itemCount;
  final double totalSize;

  const CartCategorySummary({
    required this.category,
    required this.itemCount,
    required this.totalSize,
  });

  factory CartCategorySummary.fromJson(Map<String, dynamic> json) {
    return CartCategorySummary(
      category: json['category'] as String,
      itemCount: (json['item_count'] as num).toInt(),
      totalSize: (json['total_size'] as num).toDouble(),
    );
  }
}

class CartIdsNotifier extends AsyncNotifier<Set<String>> {
  RealtimeChannel? _channel;

  @override
  Future<Set<String>> build() async {
    final userId = ref.watch(currentUserProvider.select((u) => u?.id));

    ref.onDispose(() {
      _channel?.unsubscribe();
      _channel = null;
    });

    if (userId == null) return {};

    _subscribe(userId);
    return _fetchIds(userId);
  }

  Future<Set<String>> _fetchIds(String userId) async {
    try {
      final data = await Supabase.instance.client
          .from('cart_items')
          .select('item_id')
          .eq('user_id', userId)
          .order('added_at');

      return (data as List).map((row) => row['item_id'] as String).toSet();
    } catch (e) {
      if (kDebugMode) debugPrint('cart: failed to load ids: $e');
      return {};
    }
  }

  void _subscribe(String userId) {
    _channel = Supabase.instance.client
        .channel('cart_items:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'cart_items',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final id = payload.newRecord['item_id'] as String?;
            if (id != null) add(id);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'cart_items',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final id = payload.oldRecord['item_id'] as String?;
            if (id != null) {
              remove(id);
            } else {
              // Replica identity not FULL — fall back to a real refetch
              // just this once instead of silently going stale.
              _fetchIds(userId).then((ids) => state = AsyncData(ids));
            }
          },
        )
        .subscribe();
  }

  void add(String itemId) {
    final current = state.value ?? {};
    if (current.contains(itemId)) return;
    state = AsyncData({...current, itemId});
  }

  void addAll(Iterable<String> itemIds) {
    final current = state.value ?? {};
    state = AsyncData({...current, ...itemIds});
  }

  void remove(String itemId) {
    final current = state.value;
    if (current == null || !current.contains(itemId)) return;
    Set<String> afterEdit = current;
    afterEdit.remove(itemId);
    state = AsyncData(afterEdit);
  }

  void clear() {
    state = const AsyncData({});
  }
}

final cartIdsProvider = AsyncNotifierProvider<CartIdsNotifier, Set<String>>(
  CartIdsNotifier.new,
);

final cartCountProvider = Provider<int>((ref) {
  return ref.watch(
    cartIdsProvider.select(
      (s) => s.maybeWhen(data: (ids) => ids.length, orElse: () => 0),
    ),
  );
});

final isInCartProvider = Provider.family<bool, String>((ref, itemId) {
  return ref.watch(
    cartIdsProvider.select(
      (s) =>
          s.maybeWhen(data: (ids) => ids.contains(itemId), orElse: () => false),
    ),
  );
});

final cartCategorySummaryProvider = FutureProvider<List<CartCategorySummary>>((
  ref,
) async {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  // Re-run only when the cart's contents actually change.
  ref.watch(cartIdsProvider.select((s) => s.value?.length));

  if (userId == null) return [];

  try {
    final data = await Supabase.instance.client.rpc(
      'cart_category_summary',
      params: {'p_user_id': userId},
    );

    return (data as List)
        .map((row) => CartCategorySummary.fromJson(row as Map<String, dynamic>))
        .toList();
  } catch (e) {
    if (kDebugMode) debugPrint('cart: failed to load category summary: $e');
    return [];
  }
});

final cartTotalSizeProvider = Provider<double>((ref) {
  final summary = ref.watch(cartCategorySummaryProvider).value ?? [];
  return summary.fold<double>(0, (total, c) => total + c.totalSize);
});

/// Count for whatever's currently selected (a category chip, or "All").
/// Drives pagination so filtering by category paginates correctly too.
final cartFilteredCountProvider = Provider<int>((ref) {
  final filter = ref.watch(cartCategoryFilterProvider);
  if (filter == null) return ref.watch(cartCountProvider);

  final summary = ref.watch(cartCategorySummaryProvider).value ?? [];
  for (final c in summary) {
    if (c.category == filter) return c.itemCount;
  }
  return 0;
});

final paginatedCartProvider = FutureProvider<List<ItemModel>>((ref) async {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  final page = ref.watch(cartPageProvider);
  final category = ref.watch(cartCategoryFilterProvider);
  ref.watch(cartIdsProvider.select((s) => s.value?.length));

  if (userId == null) return [];

  final from = (page - 1) * cartPageSize;
  final to = from + cartPageSize - 1;

  try {
    var query = Supabase.instance.client
        .from('cart_items')
        .select('added_at, items!inner(*)')
        .eq('user_id', userId);

    if (category != null) {
      query = query.eq('items.category', category);
    }

    final data = await query.order('added_at').range(from, to);

    return (data as List)
        .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
        .toList();
  } catch (e) {
    if (kDebugMode) debugPrint('cart: failed to load page: $e');
    return [];
  }
});

final cartControllerProvider = Provider<CartController>((ref) {
  return CartController(Supabase.instance.client, ref);
});

class CartController {
  final SupabaseClient supabase;
  final Ref ref;

  CartController(this.supabase, this.ref);

  Future<void> addItem(String itemId) async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return;

    ref.read(cartIdsProvider.notifier).add(itemId);

    try {
      await supabase
          .from('cart_items')
          .upsert(
            {'user_id': userId, 'item_id': itemId},
            onConflict: 'user_id,item_id',
            ignoreDuplicates: true,
          );
    } catch (e) {
      ref.read(cartIdsProvider.notifier).remove(itemId);
      if (kDebugMode) debugPrint('cart: failed to add item: $e');
    }
  }

  Future<void> addItems(List<String> itemIds) async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null || itemIds.isEmpty) return;

    ref.read(cartIdsProvider.notifier).addAll(itemIds);

    try {
      final rows = itemIds
          .map((id) => {'user_id': userId, 'item_id': id})
          .toList();
      await supabase
          .from('cart_items')
          .upsert(rows, onConflict: 'user_id,item_id', ignoreDuplicates: true);
    } catch (e) {
      for (final id in itemIds) {
        ref.read(cartIdsProvider.notifier).remove(id);
      }
      if (kDebugMode) debugPrint('cart: failed to add items: $e');
    }
  }

  Future<void> removeItem(String itemId) async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return;

    ref.read(cartIdsProvider.notifier).remove(itemId);

    try {
      await supabase
          .from('cart_items')
          .delete()
          .eq('user_id', userId)
          .eq('item_id', itemId);
    } catch (e) {
      ref.read(cartIdsProvider.notifier).add(itemId);
      if (kDebugMode) debugPrint('cart: failed to remove item: $e');
    }
  }

  Future<void> clearCart() async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return;

    final previous = ref.read(cartIdsProvider).value ?? {};
    ref.read(cartIdsProvider.notifier).clear();
    ref.read(cartPageProvider.notifier).state = 1;

    try {
      await supabase.from('cart_items').delete().eq('user_id', userId);
    } catch (e) {
      ref.read(cartIdsProvider.notifier).addAll(previous);
      if (kDebugMode) debugPrint('cart: failed to clear cart: $e');
    }
  }
}
