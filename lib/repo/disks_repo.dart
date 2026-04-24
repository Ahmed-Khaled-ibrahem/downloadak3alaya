import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/disk_model.dart';

class DisksRepository {
  static final _db = Supabase.instance.client;

  static Future<List<DiskModel>> fetchAll() async {
    final response = await _db
        .from('disks')
        .select()
        .order('id', ascending: true);
    return (response as List<dynamic>)
        .map((e) => DiskModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> create(DiskModel disk) async {
    await _db.from('disks').insert(disk.toJson());
  }

  static Future<void> update(DiskModel disk) async {
    await _db.from('disks').update(disk.toJson()).eq('id', disk.id);
  }

  static Future<void> delete(int id) async {
    await _db.from('disks').delete().eq('id', id);
  }
}
