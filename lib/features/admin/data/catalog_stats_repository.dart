import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/admin/domain/catalog_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final catalogStatsRepositoryProvider = Provider<CatalogStatsRepository>(
  (ref) => CatalogStatsRepository(ref.watch(supabaseProvider)),
);

class CatalogStatsRepository {
  CatalogStatsRepository(this._client);

  final SupabaseClient _client;

  Future<CatalogStats> fetch() => guard(() async {
    final json = await _client.rpc('get_item_stats');
    return CatalogStats.fromJson(json as Map<String, dynamic>);
  });
}
