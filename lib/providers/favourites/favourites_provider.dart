import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

const favouritesPageSize = 24;

final favouritesPageProvider = StateProvider<int>((ref) => 1);

final favouriteIdsProvider = StreamProvider<Set<String>>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));

  if (userId == null) {
    return Stream.value({});
  }

  final supabase = Supabase.instance.client;
  final controller = StreamController<Set<String>>();

  Future<void> fetchFavouriteIds() async {
    try {
      final data = await supabase
          .from('favourites')
          .select('item_id')
          .eq('user_id', userId)
          .order('added_at');

      final ids = (data as List)
          .map((row) => row['item_id'] as String)
          .toSet();

      if (!controller.isClosed) {
        controller.add(ids);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching favourite ids: $e');
      }

      if (!controller.isClosed) {
        controller.add({});
      }
    }
  }

  fetchFavouriteIds();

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
          await fetchFavouriteIds();
        },
      )
      .subscribe();

  ref.onDispose(() {
    channel.unsubscribe();
    controller.close();
  });

  return controller.stream;
});

final paginatedFavouritesProvider = FutureProvider<List<ItemModel>>((ref) async {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  final page = ref.watch(favouritesPageProvider);
  ref.watch(favouriteIdsProvider);

  if (userId == null) {
    return [];
  }

  final from = (page - 1) * favouritesPageSize;
  final to = from + favouritesPageSize - 1;

  final data = await Supabase.instance.client
      .from('favourites')
      .select('item_id, added_at, items(*)')
      .eq('user_id', userId)
      .order('added_at')
      .range(from, to);

  return (data as List)
      .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
      .toList();
});

final favouritesCountProvider = Provider<int>((ref) {
  return ref.watch(
    favouriteIdsProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (ids) => ids.length,
        orElse: () => 0,
      ),
    ),
  );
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
  final favourites = ref.watch(
    favouriteIdsProvider.select(
      (asyncValue) => asyncValue.maybeWhen(
        data: (ids) => ids,
        orElse: () => <String>{},
      ),
    ),
  );

  return favourites.contains(itemId);
});
