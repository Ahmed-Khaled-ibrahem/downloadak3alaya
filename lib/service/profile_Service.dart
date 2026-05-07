import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final _client = Supabase.instance.client;

  Future<void> updateProfile({
    required String id,
    String? name,
    String? phone,
    String? email,
  }) async {
    final data = <String, dynamic>{};

    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (email != null) data['email'] = email;

    if (data.isEmpty) return;
    try {
      await _client.from('profiles').update(data).eq('id', id);
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }
}
