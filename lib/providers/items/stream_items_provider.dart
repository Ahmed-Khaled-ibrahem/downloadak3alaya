import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';

final itemsStreamProvider = StreamProvider<List<ItemModel>>((ref) {
  final stream = Supabase.instance.client
      .from('items')
      .stream(primaryKey: ['id'])
      .order('added_at', ascending: false)
      .limit(15);

  return stream.map((rows) => rows.map((r) => ItemModel.fromJson(r)).toList());
});

final recentItemsFutureProvider = FutureProvider<List<ItemModel>>((ref) async {
  final res = await Supabase.instance.client
      .from('items')
      .select()
      .order('added_at', ascending: false)
      .limit(15);
  return (res as List).map((e) => ItemModel.fromJson(e)).toList();
});

final mostOrderedFutureProvider = FutureProvider<List<ItemModel>>((ref) async {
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
    if (ids.isEmpty) return [];
    final res = await Supabase.instance.client
        .from('items')
        .select()
        .inFilter('id', ids);
    return (res as List).map((e) => ItemModel.fromJson(e)).toList();
  },
);
