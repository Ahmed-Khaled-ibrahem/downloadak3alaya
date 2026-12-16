import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lets several quick filter changes settle before the request is sent.
const _settleDelay = Duration(milliseconds: 300);

final searchResultsProvider = FutureProvider<List<ItemModel>>((ref) async {
  final filter = ref.watch(itemFilterProvider);
  final repository = ref.watch(itemsRepositoryProvider);
  await Future<void>.delayed(_settleDelay);
  return repository.search(filter);
});

final searchResultsCountProvider = FutureProvider<int>((ref) async {
  final filter = ref.watch(itemFilterProvider);
  final repository = ref.watch(itemsRepositoryProvider);
  await Future<void>.delayed(_settleDelay);
  return repository.count(filter);
});
