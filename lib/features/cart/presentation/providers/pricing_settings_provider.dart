import 'package:downloadak3alaya/features/cart/data/pricing_settings_repository.dart';
import 'package:downloadak3alaya/features/cart/domain/pricing_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pricingSettingsProvider = FutureProvider<PricingSettings>(
  (ref) => ref.watch(pricingSettingsRepositoryProvider).fetch(),
);
