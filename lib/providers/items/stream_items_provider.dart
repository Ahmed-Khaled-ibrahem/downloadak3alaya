import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';

final itemsStreamProvider = StreamProvider<List<ItemModel>>((ref) {
  final stream = Supabase.instance.client
      .from('items')
      .stream(primaryKey: ['id'])
      .order('added_at', ascending: false)
      .limit(10);

  return stream.map((rows) => rows.map((r) => ItemModel.fromJson(r)).toList());
});

final mostOrderedStreamProvider = StreamProvider<List<ItemModel>>((ref) {
  final stream = Supabase.instance.client
      .from('items')
      .stream(primaryKey: ['id'])
      .order('rate', ascending: false)
      .limit(10);

  return stream.map((rows) => rows.map((r) => ItemModel.fromJson(r)).toList());
});

final frequentItemsStreamProvider = StreamProvider<List<ItemModel>>((ref) {
  return Supabase.instance.client
      .from('frequent_items')
      .stream(primaryKey: ['id'])
      .asyncMap((event) async {
    if (event.isEmpty) return [];
    final ids = event.map((e) => e['id'] as String).toList();
    final res =
        await Supabase.instance.client.from('items').select().inFilter('id', ids);
    return (res as List).map((e) => ItemModel.fromJson(e)).toList();
  });
});
