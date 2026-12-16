import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/cart/domain/pricing_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final pricingSettingsRepositoryProvider = Provider<PricingSettingsRepository>(
  (ref) => PricingSettingsRepository(ref.watch(supabaseProvider)),
);

class PricingSettingsRepository {
  PricingSettingsRepository(this._client);

  final SupabaseClient _client;

  Future<PricingSettings> fetch() => guard(() async {
    final row = await _client
        .from('global')
        .select('data')
        .order('id')
        .limit(1)
        .maybeSingle();
    final data = row?['data'] as Map<String, dynamic>?;
    if (data == null) throw const NotFoundException('pricing settings');
    return PricingSettings.fromJson(data);
  });

  Future<void> save(PricingSettings settings) => guard(
    () => _client.from('global').upsert({'id': 1, 'data': settings.toJson()}),
  );
}
