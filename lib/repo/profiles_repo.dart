import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/profile_model.dart';

class ProfilesRepository {
  static Future<ProfileModel?> fetchProfileById(String id) async {
    final response = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;

    return ProfileModel.fromJson(response);
  }
}
