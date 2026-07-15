import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

final favouritesProvider = StreamProvider<List<ItemModel>>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));

  if (userId == null) {
    return Stream.value([]);
  }

  final supabase = Supabase.instance.client;

  final controller = StreamController<List<ItemModel>>();

  Future<void> fetchFavourites() async {
    try {
      final data = await supabase
          .from('favourites')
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
      if (kDebugMode) {
        print('Error fetching favourites: $e');
      }

      if (!controller.isClosed) {
        controller.add([]);
      }
    }
  }

  // Initial fetch
  fetchFavourites();

  final channel = supabase
      .channel('favourites:$userId')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'favourites',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (payload) async {
          if (kDebugMode) {
            print('Favourites realtime event: ${payload.eventType}');
          }
          await fetchFavourites();
        },
      )
      .subscribe();

  ref.onDispose(() {
    channel.unsubscribe();
    controller.close();
  });

  return controller.stream;
});

final favouritesControllerProvider = Provider<FavouritesController>((ref) {
  return FavouritesController(Supabase.instance.client, ref);
});

class FavouritesController {
  final SupabaseClient supabase;
  final Ref ref;

  FavouritesController(this.supabase, this.ref);

  Future<void> toggle(String itemId) async {
    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) return;

    final isFav = ref.read(isFavouriteProvider(itemId));

    try {
      if (isFav) {
        await supabase
            .from('favourites')
            .delete()
            .eq('user_id', userId)
            .eq('item_id', itemId);

        if (kDebugMode) {
          print('Removed $itemId from favourites');
        }
      } else {
        await supabase
            .from('favourites')
            .upsert(
              {'user_id': userId, 'item_id': itemId},
              onConflict: 'user_id,item_id',
              ignoreDuplicates: true,
            );

        if (kDebugMode) {
          print('Added $itemId to favourites');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error toggling favourite: $e');
      }
    }
  }
}

final isFavouriteProvider = Provider.family<bool, String>((ref, itemId) {
  final favourites = ref.watch(favouritesProvider.select((asyncValue) => 
    asyncValue.maybeWhen(
      data: (items) => items.map((item) => item.id).toSet(),
      orElse: () => <String>{},
    )
  ));

  return favourites.contains(itemId);
});
