import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/cart/data/cart_repository.dart';
import 'package:downloadak3alaya/features/cart/data/pricing_settings_repository.dart';
import 'package:downloadak3alaya/features/cart/domain/pricing_settings.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/favourites/data/favourites_repository.dart';
import 'package:downloadak3alaya/features/favourites/presentation/providers/favourites_provider.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/presentation/providers/orders_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late FakeCartRepository cart;
  late FakeOrdersRepository orders;
  late FakeFavouritesRepository favourites;

  setUp(() {
    cart = FakeCartRepository(['item1', 'item5']);
    orders = FakeOrdersRepository();
    favourites = FakeFavouritesRepository();
  });

  ProviderContainer container({
    AuthRepository? auth,
    PricingSettings prices = testPrices,
  }) {
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
        cartRepositoryProvider.overrideWithValue(cart),
        ordersRepositoryProvider.overrideWithValue(orders),
        favouritesRepositoryProvider.overrideWithValue(favourites),
        itemsRepositoryProvider.overrideWithValue(FakeItemsRepository()),
        pricingSettingsRepositoryProvider.overrideWithValue(
          FakePricingSettingsRepository(prices),
        ),
      ],
    );
    container.listen(cartProvider, (_, _) {});
    container.listen(cartQuoteProvider, (_, _) {});
    container.listen(favouritesProvider, (_, _) {});
    return container;
  }

  group('cart', () {
    test('the price follows the cart', () async {
      final ref = container();
      await ref.read(cartProvider.future);
      expect((await ref.read(cartQuoteProvider.future)).total, 28);

      await ref.read(cartProvider.notifier).removeItem('item5');
      expect(ref.read(cartProvider).value, {'item1'});
      expect((await ref.read(cartQuoteProvider.future)).total, 4);
    });

    test('a refused change leaves the cart as it was', () async {
      final ref = container();
      await ref.read(cartProvider.future);
      cart.writeError = const NetworkException();

      await expectLater(
        ref.read(cartProvider.notifier).removeItem('item1'),
        throwsA(isA<NetworkException>()),
      );
      expect(ref.read(cartProvider).value, {'item1', 'item5'});
    });

    test('changes on other devices are applied', () async {
      final ref = container();
      await ref.read(cartProvider.future);
      cart.changes
        ..add(const ItemChange.added('item2'))
        ..add(const ItemChange.removed('item1'));
      await pumpEventQueue();
      expect(ref.read(cartProvider).value, {'item5', 'item2'});
    });

    test('signed out, the cart is empty and cannot be changed', () async {
      final ref = container(auth: FakeAuthRepository(null));
      expect(await ref.read(cartProvider.future), isEmpty);
      await expectLater(
        ref.read(cartProvider.notifier).addItem('item1'),
        throwsA(isA<NotSignedInException>()),
      );
    });
  });

  group('placing an order', () {
    test('sends the items and the price, then empties the cart', () async {
      final ref = container();
      await ref.read(ordersProvider.notifier).placeOrder();

      expect(orders.created.single.itemIds, {'item1', 'item5'});
      expect(orders.created.single.quote.total, 28);
      expect(orders.created.single.quote.discount, 7);
      expect(cart.ids, isEmpty);
      expect(ref.read(cartProvider).value, isEmpty);
    });

    test('keeps the cart when the order is refused', () async {
      final ref = container();
      orders.error = const PermissionException();

      await expectLater(
        ref.read(ordersProvider.notifier).placeOrder(),
        throwsA(isA<PermissionException>()),
      );
      expect(cart.ids, {'item1', 'item5'});
    });

    test('succeeds even if the cart could not be emptied', () async {
      final ref = container();
      await ref.read(cartProvider.future);
      cart.writeError = const NetworkException();

      await ref.read(ordersProvider.notifier).placeOrder();
      expect(orders.created, hasLength(1));
      expect(ref.read(cartProvider).value, {'item1', 'item5'});
    });

    test('is impossible without a price', () async {
      final ref = container(
        prices: const PricingSettings(
          piastresPerGb: 0,
          deliveryPrice: 0,
          discountRate: 0,
        ),
      );
      await expectLater(
        ref.read(ordersProvider.notifier).placeOrder(),
        throwsA(isA<AppException>()),
      );
      expect(orders.created, isEmpty);
    });
  });

  test('a favourite comes back when the server refuses to remove it', () async {
    final ref = container();
    await ref.read(favouritesProvider.future);
    favourites.writeError = const NetworkException();

    final removal = ref
        .read(favouritesProvider.notifier)
        .toggle(testItems.first);
    expect(ref.read(isFavouriteProvider('item1')), isFalse);
    await expectLater(removal, throwsA(isA<NetworkException>()));
    expect(ref.read(isFavouriteProvider('item1')), isTrue);
  });

  test('a new favourite shows without waiting for realtime', () async {
    final ref = container();
    await ref.read(favouritesProvider.future);
    final notifier = ref.read(favouritesProvider.notifier);
    await notifier.toggle(testItems.first);
    expect(ref.read(isFavouriteProvider('item1')), isFalse);
    await notifier.toggle(testItems.first);
    expect(ref.read(isFavouriteProvider('item1')), isTrue);
  });
}
