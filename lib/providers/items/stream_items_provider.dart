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
