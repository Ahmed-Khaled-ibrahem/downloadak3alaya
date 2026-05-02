import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/item_model.dart';

class ItemsRepository {
  static Future<void> addItem(ItemModel item) async {
    await Supabase.instance.client.from('items').insert(item.toInsert());
  }

  static Future<void> updateItem(ItemModel item) async {
    await Supabase.instance.client
        .from('items')
        .update(item.toUpdate())
        .eq('id', item.id);
  }

  static Future<void> deleteItem(String id) async {
    await Supabase.instance.client.from('items').delete().eq('id', id);
  }

  // ── Frequent Items ──────────────────────────────────────────
  static Future<void> addToFrequent(String itemId) async {
    await Supabase.instance.client.from('frequent_items').upsert({'id': itemId});
  }

  static Future<void> removeFromFrequent(String itemId) async {
    await Supabase.instance.client.from('frequent_items').delete().eq('id', itemId);
  }

  static Future<List<String>> getFrequentIds() async {
    final res = await Supabase.instance.client.from('frequent_items').select('id');
    return (res as List).map((e) => e['id'] as String).toList();
  }

  static Future<Map<String, dynamic>> getStats() async {
    final res = await Supabase.instance.client.rpc('get_item_stats');
    return res as Map<String, dynamic>;
  }
}
