import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/favourites/data/favourites_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const favouritesPageSize = 32;

final favouritesProvider =
    AsyncNotifierProvider<FavouritesNotifier, List<ItemModel>>(
      FavouritesNotifier.new,
    );

/// All favourites of the user, loaded once. The providers below derive from
/// this list in memory. Realtime changes are applied one item at a time
/// instead of loading the list again.
class FavouritesNotifier extends AsyncNotifier<List<ItemModel>> {
  FavouritesRepository get _repository =>
      ref.read(favouritesRepositoryProvider);

  List<ItemModel> get _items => state.value ?? const [];

  @override
  Future<List<ItemModel>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return [];

    final repository = ref.watch(favouritesRepositoryProvider);
    final changes = repository.watchChanges(userId).listen(_applyChange);
    ref.onDispose(changes.cancel);
    return repository.fetchAll(userId);
  }

  Future<void> _applyChange(ItemChange change) async {
    final itemId = change.itemId;
    if (itemId == null) {
      await _reload();
    } else if (!change.isAdded) {
      state = AsyncData(_without({itemId}));
    } else if (!_contains(itemId)) {
      try {
        final item = await ref.read(itemsRepositoryProvider).fetchById(itemId);
        if (!ref.mounted || _contains(itemId)) return;
        state = AsyncData([..._items, item]);
      } on AppException {
        // One new row could not be read. Load the list again, which shows
        // the error if it persists.
        if (ref.mounted) await _reload();
      }
    }
  }

  /// Loads the list again without restarting the realtime subscription.
  Future<void> _reload() async {
    final userId = ref.requireUserId();
    final items = await AsyncValue.guard(() => _repository.fetchAll(userId));
    if (ref.mounted) state = items;
  }

  Future<void> toggle(String itemId) async {
    if (_contains(itemId)) {
      await _removeAll({itemId});
    } else {
      // The realtime change adds the item to the list.
      await _repository.add(ref.requireUserId(), itemId);
    }
  }

  Future<void> removeCategory(String category) => _removeAll({
    for (final item in _items)
      if (item.category == category) item.id,
  });

  /// Removes the items at once and puts them back if the server refuses.
  Future<void> _removeAll(Set<String> itemIds) async {
    if (itemIds.isEmpty) return;
    final userId = ref.requireUserId();
    final previous = _items;
    state = AsyncData(_without(itemIds));
    try {
      await _repository.remove(userId, itemIds.toList());
    } on AppException {
      state = AsyncData(previous);
      rethrow;
    }
  }

  bool _contains(String itemId) => _items.any((item) => item.id == itemId);

  List<ItemModel> _without(Set<String> itemIds) =>
      _items.where((item) => !itemIds.contains(item.id)).toList();
}

final isFavouriteProvider = Provider.family<bool, String>(
  (ref, itemId) => ref.watch(
    favouritesProvider.select(
      (items) => items.value?.any((item) => item.id == itemId) ?? false,
    ),
  ),
);

/// The open category, if any, and its page.
final favouritesPageProvider =
    NotifierProvider<CategoryPageNotifier, CategoryPage>(
      CategoryPageNotifier.new,
    );

final favouritesSummaryProvider = Provider<List<CategorySummary>>(
  (ref) => CategorySummary.fromItems(
    ref.watch(favouritesProvider).value ?? const [],
  ),
);

final paginatedFavouritesProvider = Provider<List<ItemModel>>((ref) {
  final view = ref.watch(favouritesPageProvider);
  final items = ref.watch(favouritesProvider).value ?? const [];
  return items
      .where((item) => item.category == view.category)
      .skip((view.page - 1) * favouritesPageSize)
      .take(favouritesPageSize)
      .toList();
});
