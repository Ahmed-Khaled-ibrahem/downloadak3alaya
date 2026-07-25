import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

const cartPageSize = 24;

final cartPageProvider = StateProvider<int>((ref) => 1);

final cartIdsProvider = StreamProvider<List<String>>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));

  if (userId == null) {
    return Stream.value([]);
  }

  final supabase = Supabase.instance.client;
  final controller = StreamController<List<String>>();

  Future<void> fetchCartIds() async {
    try {
      final data = await supabase
          .from('cart_items')
          .select('item_id')
          .eq('user_id', userId)
          .order('added_at');

      final ids = (data as List)
          .map((row) => row['item_id'] as String)
          .toList();

      if (!controller.isClosed) {
        controller.add(ids);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching cart ids: $e');
      }

      if (!controller.isClosed) {
        controller.add([]);
      }
    }
  }

  fetchCartIds();

  final channel = supabase
      .channel('cart_items:$userId')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'cart_items',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (payload) async {
          if (kDebugMode) {
            print('Cart realtime: ${payload.eventType}');
          }
          await fetchCartIds();
        },
      )
      .subscribe();

  ref.onDispose(() {
    channel.unsubscribe();
    controller.close();
  });

  return controller.stream;
});

final paginatedCartProvider = FutureProvider<List<ItemModel>>((ref) async {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  final page = ref.watch(cartPageProvider);
  ref.watch(cartIdsProvider);

  if (userId == null) {
    return [];
  }

  final from = (page - 1) * cartPageSize;
  final to = from + cartPageSize - 1;

  final data = await Supabase.instance.client
      .from('cart_items')
      .select('item_id, added_at, items(*)')
      .eq('user_id', userId)
      .order('added_at')
      .range(from, to);

  return (data as List)
      .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
      .toList();
});

final cartSummaryProvider = FutureProvider<List<ItemModel>>((ref) async {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  ref.watch(cartIdsProvider);

  if (userId == null) {
    return [];
  }

  final data = await Supabase.instance.client
      .from('cart_items')
      .select('item_id, items(id, size, category)')
      .eq('user_id', userId)
      .order('added_at');

  return (data as List)
      .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
      .toList();
});

final cartCountProvider = Provider<int>((ref) {
  return ref.watch(
    cartIdsProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (ids) => ids.length,
        orElse: () => 0,
      ),
    ),
  );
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

    try {
      await supabase
          .from('cart_items')
          .upsert(
            {'user_id': userId, 'item_id': itemId},
            onConflict: 'user_id,item_id',
            ignoreDuplicates: true,
          );

      if (kDebugMode) {
        print('Added $itemId to cart');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding item: $e');
      }
    }
  }

  Future<void> addItems(List<String> itemIds) async {
    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null || itemIds.isEmpty) return;

    try {
      final items = itemIds
          .map((itemId) => {'user_id': userId, 'item_id': itemId})
          .toList();

      await supabase
          .from('cart_items')
          .upsert(items, onConflict: 'user_id,item_id', ignoreDuplicates: true);
    } catch (e) {
      if (kDebugMode) {
        print('Error adding items to cart: $e');
      }
    }
  }

  Future<void> removeItem(String itemId) async {
    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) return;

    try {
      await supabase
          .from('cart_items')
          .delete()
          .eq('user_id', userId)
          .eq('item_id', itemId);
    } catch (e) {
      if (kDebugMode) {
        print('Error removing item: $e');
      }
    }
  }

  Future<void> clearCart() async {
    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) return;

    try {
      await supabase.from('cart_items').delete().eq('user_id', userId);
      ref.read(cartPageProvider.notifier).state = 1;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing cart: $e');
      }
    }
  }
}

final isInCartProvider = Provider.family<bool, String>((ref, itemId) {
  final cartIds = ref.watch(
    cartIdsProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (ids) => ids.toSet(),
        orElse: () => <String>{},
      ),
    ),
  );

  return cartIds.contains(itemId);
});

final cartCategorySizesProvider = Provider<Map<String, double>>((ref) {
  final items = ref.watch(
    cartSummaryProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (items) => items,
        orElse: () => <ItemModel>[],
      ),
    ),
  );

  final Map<String, double> categorySizes = {};
  for (final item in items) {
    categorySizes[item.category] =
        (categorySizes[item.category] ?? 0) + item.size;
  }

  return categorySizes;
});

final cartItemIdsProvider = Provider<List<String>>((ref) {
  return ref.watch(
    cartIdsProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (ids) => ids,
        orElse: () => <String>[],
      ),
    ),
  );
});

final cartTotalSizeProvider = Provider<double>((ref) {
  return ref.watch(
    cartSummaryProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (items) =>
            items.fold<double>(0, (total, item) => total + item.size),
        orElse: () => 0.0,
      ),
    ),
  );
});
