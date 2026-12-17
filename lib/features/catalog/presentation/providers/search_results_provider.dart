import 'dart:async';

import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Just enough to turn changes that arrive together into one request, for
/// example when the search page opens and then reads its filter from the URL.
const _debounce = Duration(milliseconds: 50);

/// Sends [request] unless the filter changes first. A request that is already
/// on its way is cancelled when the filter changes.
Future<T> _debounced<T>(
  Ref ref,
  Future<T> Function(Future<void> cancelled) request,
) async {
  final cancelled = Completer<void>();
  ref.onDispose(cancelled.complete);
  await Future<void>.delayed(_debounce);
  // Riverpod has already moved on to the next request and ignores this one.
  if (cancelled.isCompleted) return Completer<T>().future;
  return request(cancelled.future);
}

final searchResultsProvider = FutureProvider<List<ItemModel>>((ref) {
  final filter = ref.watch(itemFilterProvider);
  final repository = ref.watch(itemsRepositoryProvider);
  return _debounced(
    ref,
    (cancelled) => repository.search(filter, cancelled: cancelled),
  );
});

final searchResultsCountProvider = FutureProvider<int>(
  (ref) => _count(ref, itemFilterProvider),
);

/// The page of the admin, with the descriptions, which the admin edits.
final adminSearchResultsProvider = FutureProvider.autoDispose<List<ItemModel>>((
  ref,
) {
  final filter = ref.watch(adminItemFilterProvider);
  final repository = ref.watch(itemsRepositoryProvider);
  return _debounced(
    ref,
    (cancelled) =>
        repository.search(filter, withDescription: true, cancelled: cancelled),
  );
});

final adminSearchResultsCountProvider = FutureProvider.autoDispose<int>(
  (ref) => _count(ref, adminItemFilterProvider),
);

/// The items the admin can add to the frequent ones.
final frequentSearchResultsProvider =
    FutureProvider.autoDispose<List<ItemModel>>((ref) {
      final filter = ref.watch(frequentFilterProvider);
      final repository = ref.watch(itemsRepositoryProvider);
      return _debounced(
        ref,
        (cancelled) => repository.search(filter, cancelled: cancelled),
      );
    });

Future<int> _count(
  Ref ref,
  NotifierProvider<ItemFilterNotifier, ItemFilter> filterProvider,
) {
  // The count is the same on every page and in every order.
  final filter = ref.watch(
    filterProvider.select(
      (filter) => filter.copyWith(
        page: 1,
        sortBy: const ItemFilter().sortBy,
        sortAsc: const ItemFilter().sortAsc,
      ),
    ),
  );
  final repository = ref.watch(itemsRepositoryProvider);
  return _debounced(
    ref,
    (cancelled) => repository.count(filter, cancelled: cancelled),
  );
}

/// Lists do not load the descriptions. The details load the one they show.
final itemDescriptionProvider = FutureProvider.autoDispose
    .family<String, String>(
      (ref, itemId) =>
          ref.watch(itemsRepositoryProvider).fetchDescription(itemId),
    );
