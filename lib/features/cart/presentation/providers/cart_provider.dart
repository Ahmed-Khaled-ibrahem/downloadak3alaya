import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/cart/data/cart_repository.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/pricing_settings_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const cartPageSize = 24;

final cartProvider = AsyncNotifierProvider<CartNotifier, Set<String>>(
  CartNotifier.new,
);

/// The ids of the items in the cart, kept in sync with the user's other
/// devices.
///
/// Every action throws an `AppException` when the server refuses it, and
/// changes the state only after the server accepted it.
class CartNotifier extends AsyncNotifier<Set<String>> {
  CartRepository get _repository => ref.read(cartRepositoryProvider);

  @override
  Future<Set<String>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return {};

    final repository = ref.watch(cartRepositoryProvider);
    final changes = repository.watchChanges(userId).listen(_applyChange);
    ref.onDispose(changes.cancel);
    return repository.fetchIds(userId);
  }

  void _applyChange(ItemChange change) {
    final itemId = change.itemId;
    if (itemId == null) {
      reload();
    } else if (change.isAdded) {
      _add([itemId]);
    } else {
      _remove(itemId);
    }
  }

  /// Loads the ids again without restarting the realtime subscription.
  Future<void> reload() async {
    final userId = ref.requireUserId();
    final ids = await AsyncValue.guard(() => _repository.fetchIds(userId));
    if (ref.mounted) state = ids;
  }

  Future<void> addItem(String itemId) => addItems([itemId]);

  Future<void> addItems(Iterable<String> itemIds) async {
    if (itemIds.isEmpty) return;
    await _repository.add(ref.requireUserId(), itemIds);
    _add(itemIds);
  }

  Future<void> removeItem(String itemId) async {
    await _repository.remove(ref.requireUserId(), itemId);
    _remove(itemId);
  }

  Future<void> clear() async {
    await _repository.clear(ref.requireUserId());
    state = const AsyncData({});
    ref.read(cartPageProvider.notifier).reset();
  }

  void _add(Iterable<String> itemIds) {
    final current = state.value ?? const {};
    if (current.containsAll(itemIds)) return;
    state = AsyncData({...current, ...itemIds});
  }

  void _remove(String itemId) {
    final current = state.value;
    if (current == null || !current.contains(itemId)) return;
    state = AsyncData({...current}..remove(itemId));
  }
}

final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider.select((ids) => ids.value?.length ?? 0)),
);

final isInCartProvider = Provider.family<bool, String>(
  (ref, itemId) => ref.watch(
    cartProvider.select((ids) => ids.value?.contains(itemId) ?? false),
  ),
);

final cartCategorySummaryProvider = FutureProvider<List<CategorySummary>>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  ref.watch(cartProvider);
  if (userId == null) return [];
  return ref.watch(cartRepositoryProvider).fetchCategorySummary(userId);
});

/// The items whose size is missing, so that the cart is larger than it says.
final cartUnsizedCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  ref.watch(cartProvider);
  if (userId == null) return 0;
  return ref.watch(cartRepositoryProvider).countUnsized(userId);
});

/// The price of the whole cart. Stays in loading or error, instead of falling
/// back to 0, until both the sizes and the prices are known.
final cartQuoteProvider = FutureProvider<PriceQuote>((ref) async {
  final summary = ref.watch(cartCategorySummaryProvider.future);
  final settings = ref.watch(pricingSettingsProvider.future);
  return (await settings).quoteFor((await summary).totalSize);
});

final cartPageProvider = NotifierProvider<CategoryPageNotifier, CategoryPage>(
  CategoryPageNotifier.new,
);

/// The number of items in the selected category.
final cartFilteredCountProvider = Provider<int>((ref) {
  final category = ref.watch(cartPageProvider.select((page) => page.category));
  if (category == null) return ref.watch(cartCountProvider);
  return ref.watch(cartCategorySummaryProvider).value?.countOf(category) ?? 0;
});

final paginatedCartProvider = FutureProvider<List<ItemModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final view = ref.watch(cartPageProvider);
  ref.watch(cartProvider);
  if (userId == null) return [];
  return ref
      .watch(cartRepositoryProvider)
      .fetchItems(
        userId,
        page: view.page,
        pageSize: cartPageSize,
        category: view.category,
      );
});
