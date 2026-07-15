import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';
import 'dart:async';

final cartProvider = StreamProvider<List<ItemModel>>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));

  if (userId == null) {
    return Stream.value([]);
  }

  final supabase = Supabase.instance.client;
  final controller = StreamController<List<ItemModel>>();

  Future<void> fetchCart() async {
    try {
      final data = await supabase
          .from('cart_items')
          .select('item_id, added_at, items(*)')
          .eq('user_id', userId)
          .order('added_at');

      final items = (data as List)
          .map(
            (row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>),
          )
          .toList();

      if (!controller.isClosed) {
        controller.add(items);
      }
    } catch (e) {
      if (!controller.isClosed) {
        controller.add([]);
      }
    }
  }

  // Initial load
  fetchCart();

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

          await fetchCart();
        },
      )
      .subscribe();

  ref.onDispose(() {
    channel.unsubscribe();
    controller.close();
  });

  return controller.stream;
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
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing cart: $e');
      }
    }
  }
}

final isInCartProvider = Provider.family<bool, String>((ref, itemId) {
  final cart = ref.watch(cartProvider.select((asyncValue) => 
    asyncValue.maybeWhen(
      data: (items) => items.map((item) => item.id).toSet(),
      orElse: () => <String>{},
    )
  ));

  return cart.contains(itemId);
});

final cartCategorySizesProvider = Provider<Map<String, double>>((ref) {
  final cart = ref.watch(cartProvider.select((asyncValue) => 
    asyncValue.maybeWhen(
      data: (items) => items,
      orElse: () => <ItemModel>[],
    )
  ));

  final Map<String, double> categorySizes = {};
  for (final item in cart) {
    final category = item.category;
    categorySizes[category] = (categorySizes[category] ?? 0) + item.size;
  }

  return categorySizes;
});

final cartItemIdsProvider = Provider<List<String>>((ref) {
  final cart = ref.watch(cartProvider.select((asyncValue) => 
    asyncValue.maybeWhen(
      data: (items) => items.map((item) => item.id).toList(),
      orElse: () => <String>[],
    )
  ));

  return cart;
});

final cartTotalSizeProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider.select((asyncValue) => 
    asyncValue.maybeWhen(
      data: (items) => items.fold<double>(0, (total, item) => total + item.size),
      orElse: () => 0.0,
    )
  ));

  return cart;
});
