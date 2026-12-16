import 'package:downloadak3alaya/features/admin/data/catalog_stats_repository.dart';
import 'package:downloadak3alaya/features/admin/domain/catalog_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final catalogStatsProvider = FutureProvider<CatalogStats>(
  (ref) => ref.watch(catalogStatsRepositoryProvider).fetch(),
);
