import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final profileProvider = FutureProvider<ProfileModel?>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return null;
  if (kDebugMode) {
    print("### Getting profile");
  }
  final response = await Supabase.instance.client
      .from('profiles')
      .select()
      .eq('id', user.id)
      .single();

  return ProfileModel.fromJson(response);
});
