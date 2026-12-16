import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => ProfilesRepository(ref.watch(supabaseProvider)),
);

class ProfilesRepository {
  ProfilesRepository(this._client);

  final SupabaseClient _client;

  Future<ProfileModel?> fetchById(String id) => guard(() async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : ProfileModel.fromJson(row);
  });

  /// Only the given fields are changed.
  Future<void> update({required String id, String? name, String? phone}) =>
      guard(() async {
        final changes = {'name': ?name, 'phone': ?phone};
        if (changes.isEmpty) return;
        await _client.from('profiles').update(changes).eq('id', id);
      });
}
