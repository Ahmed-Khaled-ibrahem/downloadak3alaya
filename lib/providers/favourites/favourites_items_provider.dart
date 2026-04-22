import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import 'favourites_provider.dart';

final favouriteItemsProvider = FutureProvider<List<ItemModel>>((ref) async {
  final favouritesAsync = ref.watch(favouritesProvider);

  return favouritesAsync.when(
    data: (favouriteIds) async {
      if (favouriteIds.isEmpty) return [];

      final response = await Supabase.instance.client
          .from('items')
          .select()
          .inFilter('id', favouriteIds);

      return response.map((json) => ItemModel.fromJson(json)).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
