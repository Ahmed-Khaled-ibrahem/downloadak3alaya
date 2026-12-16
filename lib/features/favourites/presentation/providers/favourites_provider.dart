import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/favourites/data/favourites_repository.dart';
import 'package:downloadak3alaya/features/favourites/domain/favourite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const favouritesPageSize = 32;

final favouritesProvider =
    AsyncNotifierProvider<FavouritesNotifier, List<Favourite>>(
      FavouritesNotifier.new,
    );

/// The id, category and size of every favourite, loaded once. The items are
/// loaded one page at a time. Realtime changes are applied one by one instead
/// of loading the list again.
class FavouritesNotifier extends AsyncNotifier<List<Favourite>> {
  FavouritesRepository get _repository =>
      ref.read(favouritesRepositoryProvider);

  List<Favourite> get _items => state.value ?? const [];

  @override
  Future<List<Favourite>> build() async {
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
        final items = await ref.read(itemsRepositoryProvider).fetchByIds([
          itemId,
        ]);
        if (ref.mounted) items.forEach(_add);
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

  Future<void> toggle(ItemModel item) async {
    if (_contains(item.id)) {
      await _removeAll({item.id});
    } else {
      await _repository.add(ref.requireUserId(), item.id);
      if (ref.mounted) _add(item);
    }
  }

  /// The realtime change for the same item can arrive before or after.
  void _add(ItemModel item) {
    if (_contains(item.id)) return;
    state = AsyncData([..._items, Favourite.of(item)]);
  }

  Future<void> removeCategory(String category) => _removeAll({
    for (final item in _items)
      if (item.category == category) item.itemId,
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

  bool _contains(String itemId) => _items.any((item) => item.itemId == itemId);

  List<Favourite> _without(Set<String> itemIds) =>
      _items.where((item) => !itemIds.contains(item.itemId)).toList();
}

final isFavouriteProvider = Provider.family<bool, String>(
  (ref, itemId) => ref.watch(
    favouritesProvider.select(
      (items) => items.value?.any((item) => item.itemId == itemId) ?? false,
    ),
  ),
);

/// The open category, if any, and its page.
final favouritesPageProvider =
    NotifierProvider<CategoryPageNotifier, CategoryPage>(
      CategoryPageNotifier.new,
    );

final favouritesSummaryProvider = Provider<List<CategorySummary>>(
  (ref) => CategorySummary.fromSizes([
    for (final item in ref.watch(favouritesProvider).value ?? const [])
      (item.category, item.size),
  ]),
);

final paginatedFavouritesProvider = FutureProvider.autoDispose<List<ItemModel>>(
  (ref) {
    final view = ref.watch(favouritesPageProvider);
    final favourites = ref.watch(favouritesProvider).value ?? const [];
    final ids = favourites
        .where((item) => item.category == view.category)
        .skip((view.page - 1) * favouritesPageSize)
        .take(favouritesPageSize)
        .map((item) => item.itemId)
        .toList();
    return ref.watch(itemsRepositoryProvider).fetchByIds(ids);
  },
);
