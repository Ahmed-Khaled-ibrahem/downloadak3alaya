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
}
