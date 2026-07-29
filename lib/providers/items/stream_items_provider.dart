import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';

final recentItemsFutureProvider = FutureProvider<List<ItemModel>>((ref) async {
  ref.keepAlive();
  final res = await Supabase.instance.client
      .from('items')
      .select()
      .order('added_at', ascending: false)
      .limit(15);
  return (res as List).map((e) => ItemModel.fromJson(e)).toList();
});

final mostOrderedFutureProvider = FutureProvider<List<ItemModel>>((ref) async {
  ref.keepAlive();
  final res = await Supabase.instance.client
      .from('items')
      .select()
      .order('rate', ascending: false)
      .limit(10);
  return (res as List).map((e) => ItemModel.fromJson(e)).toList();
});

final frequentItemsFutureProvider = FutureProvider<List<ItemModel>>((
  ref,
) async {
  ref.keepAlive();
  final event = await Supabase.instance.client
      .from('frequent_items')
      .select('id');
  if (event.isEmpty) return [];
  final ids = (event as List).map((e) => e['id'] as String).toList();
  final res = await Supabase.instance.client
      .from('items')
      .select()
      .inFilter('id', ids);
  return (res as List).map((e) => ItemModel.fromJson(e)).toList();
});

final itemsByIdsProvider = FutureProvider.family<List<ItemModel>, List<String>>(
  (ref, ids) async {
    ref.keepAlive();
    print('itemsByIdsProvider called with ${ids.length} ids');
    if (ids.isEmpty) return [];
    try {
      final res = await Supabase.instance.client
          .from('items')
          .select()
          .inFilter('id', ids);
      print('itemsByIdsProvider fetched ${res.length} items');
      return (res as List).map((e) => ItemModel.fromJson(e)).toList();
    } catch (e) {
      print('itemsByIdsProvider error: $e');
      rethrow;
    }
  },
);
