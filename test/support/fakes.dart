import 'dart:async';

import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/features/admin/data/catalog_stats_repository.dart';
import 'package:downloadak3alaya/features/admin/data/withdrawals_repository.dart';
import 'package:downloadak3alaya/features/admin/domain/catalog_stats.dart';
import 'package:downloadak3alaya/features/admin/domain/earnings_summary.dart';
import 'package:downloadak3alaya/features/admin/domain/withdrawal_model.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/auth/domain/app_user.dart';
import 'package:downloadak3alaya/features/cart/data/cart_repository.dart';
import 'package:downloadak3alaya/features/cart/data/pricing_settings_repository.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:downloadak3alaya/features/cart/domain/pricing_settings.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/favourites/data/favourites_repository.dart';
import 'package:downloadak3alaya/features/favourites/domain/favourite.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/profile/data/profiles_repository.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every item the fakes know: 4 movies of 10 GB and 1 series of 60 GB.
final testItems = [
  for (var i = 1; i <= 5; i++)
    ItemModel(
      id: 'item$i',
      title: 'Title $i',
      description: 'Description $i',
      images: const ['https://example.com/poster.png'],
      category: i == 5 ? 'arabicSeries' : 'englishMovie',
      subCategory: 'comedy,drama',
      size: i == 5 ? 60 : 10,
      quality: 'q1080Hd',
      rate: 7.5,
      addedAt: DateTime(2026),
      year: '2020',
    ),
];

/// 50 piastres per GB and 20% off.
const testPrices = PricingSettings(
  piastresPerGb: 50,
  deliveryPrice: 30,
  discountRate: 0.2,
);

final testOrder = OrderModel(
  id: 7,
  clientId: 'user1-long-id',
  itemIds: const ['item1', 'item5'],
  createdAt: DateTime(2026, 1, 2),
  status: OrderStatus.pending,
  total: 28,
  discount: 7,
);

List<ItemModel> _byIds(Iterable<String> ids) =>
    testItems.where((item) => ids.contains(item.id)).toList();

class FakeAuthRepository extends Fake implements AuthRepository {
  FakeAuthRepository([
    this.currentUser = const AppUser(id: 'user1', email: 'sam@example.com'),
  ]);

  @override
  final AppUser? currentUser;

  @override
  Stream<AppUser?> watchUser() => Stream.value(currentUser);
}

class FakeCartRepository extends Fake implements CartRepository {
  FakeCartRepository(Iterable<String> ids) : ids = {...ids};

  final Set<String> ids;
  final changes = StreamController<ItemChange>.broadcast();

  /// Thrown by every write while it is set.
  Exception? writeError;

  void _write(void Function() change) {
    if (writeError case final error?) throw error;
    change();
  }

  @override
  Future<Set<String>> fetchIds(String userId) async => {...ids};

  @override
  Future<List<CategorySummary>> fetchCategorySummary(String userId) async =>
      CategorySummary.fromItems(_byIds(ids));

  @override
  Future<List<ItemModel>> fetchItems(
    String userId, {
    required int page,
    required int pageSize,
    String? category,
  }) async =>
      _byIds(ids)
          .where((item) => category == null || item.category == category)
          .skip((page - 1) * pageSize)
          .take(pageSize)
          .toList();

  @override
  Future<void> add(String userId, Iterable<String> itemIds) async =>
      _write(() => ids.addAll(itemIds));

  @override
  Future<void> remove(String userId, String itemId) async =>
      _write(() => ids.remove(itemId));

  @override
  Future<void> clear(String userId) async => _write(ids.clear);

  @override
  Stream<ItemChange> watchChanges(String userId) => changes.stream;
}

class FakePricingSettingsRepository extends Fake
    implements PricingSettingsRepository {
  FakePricingSettingsRepository([this.settings = testPrices]);

  final PricingSettings settings;

  @override
  Future<PricingSettings> fetch() async => settings;
}

class FakeOrdersRepository extends Fake implements OrdersRepository {
  final created = <({Set<String> itemIds, PriceQuote quote})>[];
  Exception? error;

  @override
  Future<int> create({
    required String clientId,
    required Set<String> itemIds,
    required PriceQuote quote,
  }) async {
    if (error case final error?) throw error;
    created.add((itemIds: {...itemIds}, quote: quote));
    return 1;
  }

  @override
  Future<List<OrderModel>> fetchForClient(String clientId) async => [testOrder];

  @override
  Future<List<OrderModel>> fetchAll({
    required List<OrderStatus> statuses,
    String? orderId,
    DateTime? date,
    int? limit,
  }) async => [testOrder];

  @override
  Future<void> updateStatus(int orderId, OrderStatus status) async {
    if (error case final error?) throw error;
  }

  @override
  Stream<void> watchForClient(String clientId) => const Stream.empty();

  @override
  Future<List<CategorySummary>> fetchCategorySummary(int orderId) async =>
      CategorySummary.fromItems(_byIds(testOrder.itemIds));

  @override
  Future<List<ItemModel>> fetchItems(
    int orderId, {
    required int page,
    required int pageSize,
    String? category,
  }) async => _byIds(testOrder.itemIds);
}

class FakeProfilesRepository extends Fake implements ProfilesRepository {
  FakeProfilesRepository({this.phone = '01012345678', this.isAdmin = false});

  final String? phone;
  final bool isAdmin;

  @override
  Future<ProfileModel?> fetchById(String id) async => ProfileModel(
    id: id,
    name: 'Sam',
    email: 'sam@example.com',
    phone: phone,
    role: isAdmin ? UserRole.admin : UserRole.user,
  );
}

class FakeFavouritesRepository extends Fake implements FavouritesRepository {
  final changes = StreamController<ItemChange>.broadcast();
  Exception? writeError;

  @override
  Future<List<Favourite>> fetchAll(String userId) async => [
    for (final item in testItems) Favourite.of(item),
  ];

  @override
  Future<void> add(String userId, String itemId) async {}

  @override
  Future<void> remove(String userId, List<String> itemIds) async {
    if (writeError case final error?) throw error;
  }

  @override
  Stream<ItemChange> watchChanges(String userId) => changes.stream;
}

class FakeItemsRepository extends Fake implements ItemsRepository {
  final searches = <ItemFilter>[];
  var counts = 0;

  @override
  Future<List<ItemModel>> search(
    ItemFilter filter, {
    bool withDescription = false,
    Future<void>? cancelled,
  }) async {
    searches.add(filter);
    return testItems;
  }

  @override
  Future<int> count(ItemFilter filter, {Future<void>? cancelled}) async {
    counts++;
    return 500;
  }

  @override
  Future<List<ItemModel>> fetchRecent({int limit = 15}) async => testItems;

  @override
  Future<List<ItemModel>> fetchTopRated({int limit = 10}) async => testItems;

  @override
  Future<List<ItemModel>> fetchFrequent() async => testItems;

  @override
  Future<List<ItemModel>> fetchByIds(List<String> ids) async => _byIds(ids);

  @override
  Future<String> fetchDescription(String id) async => 'Loaded for $id';
}

class FakeCatalogStatsRepository extends Fake
    implements CatalogStatsRepository {
  @override
  Future<CatalogStats> fetch() async => CatalogStats.fromJson(const {
    'total': 5,
    'avgRate': 7.5,
    'maxRate': 8,
    'totalSize': 1100,
    'byCategory': {
      'englishMovie': {'count': 4, 'totalSize': 40},
    },
    'byQuality': {'q1080Hd': 5},
    'addedThisMonth': 1,
  });
}

class FakeWithdrawalsRepository extends Fake implements WithdrawalsRepository {
  @override
  Future<List<WithdrawalModel>> fetchRecent({int limit = 3}) async => [
    WithdrawalModel(id: 1, createdAt: DateTime(2026), money: 100, orders: 2),
  ];

  @override
  Future<OrderTotals> fetchCompletedTotals({DateTime? since}) async =>
      since == null ? (count: 9, money: 900.0) : (count: 3, money: 300.0);
}
