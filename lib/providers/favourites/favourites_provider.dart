import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/auth_provider.dart';

final favouritesProvider =
    StateNotifierProvider<FavouritesNotifier, AsyncValue<List<String>>>((ref) {
      final user = ref.watch(currentUserProvider);
      return FavouritesNotifier(user);
    });

class FavouritesNotifier extends StateNotifier<AsyncValue<List<String>>> {
  final User? user;

  FavouritesNotifier(this.user) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    if (user == null) {
      state = const AsyncValue.data([]);
      return;
    }

    try {
      final response = await Supabase.instance.client
          .from('favourites')
          .select('items')
          .eq('id', user!.id)
          .maybeSingle();

      if (response != null && response['items'] != null) {
        state = AsyncValue.data(List<String>.from(response['items']));
      } else {
        state = const AsyncValue.data([]);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleFavourite(String itemId) async {
    if (user == null) return;

    final currentList = state.value ?? [];
    List<String> newList = List.from(currentList);

    if (newList.contains(itemId)) {
      newList.remove(itemId);
    } else {
      newList.add(itemId);
    }

    // Optimistic update
    state = AsyncValue.data(newList);

    try {
      // Upsert to Supabase
      await Supabase.instance.client.from('favourites').upsert({
        'id': user?.id,
        'items': newList,
      });
    } catch (e) {
      // Revert on failure
      state = AsyncValue.data(currentList);
      if (kDebugMode) {
        print("Error updating favourites: $e");
      }
    }
  }
}
