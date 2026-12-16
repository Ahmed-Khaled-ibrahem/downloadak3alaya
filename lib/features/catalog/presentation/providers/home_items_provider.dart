import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final recentItemsProvider = FutureProvider<List<ItemModel>>(
  (ref) => ref.watch(itemsRepositoryProvider).fetchRecent(),
);

final topRatedItemsProvider = FutureProvider<List<ItemModel>>(
  (ref) => ref.watch(itemsRepositoryProvider).fetchTopRated(),
);

final frequentItemsProvider = FutureProvider<List<ItemModel>>(
  (ref) => ref.watch(itemsRepositoryProvider).fetchFrequent(),
);
