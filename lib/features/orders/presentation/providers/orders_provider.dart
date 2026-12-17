import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/pricing_settings_provider.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<OrderModel>>(
  OrdersNotifier.new,
);

/// The orders of the signed-in user, loaded again whenever one changes.
class OrdersNotifier extends AsyncNotifier<List<OrderModel>> {
  @override
  Future<List<OrderModel>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return [];

    final repository = ref.watch(ordersRepositoryProvider);
    final changes = repository.watchForClient(userId).listen((_) async {
      final orders = await AsyncValue.guard(
        () => repository.fetchForClient(userId),
      );
      if (ref.mounted) state = orders;
    });
    ref.onDispose(changes.cancel);
    return repository.fetchForClient(userId);
  }

  /// Orders everything in the cart. The server empties it with the order.
  ///
  /// Throws if the order was not created, and then the cart is as it was.
  Future<int> placeOrder() async {
    final userId = ref.requireUserId();
    final itemIds = await ref.read(cartProvider.future);
    final quote = await ref.read(cartQuoteProvider.future);
    if (itemIds.isEmpty || !quote.canBeOrdered) {
      throw const UnexpectedException('The cart has no price');
    }

    final cart = ref.read(cartProvider.notifier);
    final repository = ref.read(ordersRepositoryProvider);
    try {
      // Asked again here, because the loaded orders can be out of date.
      if (await repository.hasPending(userId)) {
        throw const OrderPendingException();
      }
      final orderId = await repository.create(itemIds: itemIds, quote: quote);
      await cart.reload();
      ref.read(cartPageProvider.notifier).reset();
      return orderId;
    } on OrderPendingException {
      // Show that order.
      ref.invalidateSelf();
      rethrow;
    } on CartChangedException {
      // Show what is really in the cart, and the order if there is one.
      await cart.reload();
      ref.invalidateSelf();
      rethrow;
    } on PriceChangedException {
      // Show the new total, so that the customer can agree to it.
      ref.invalidate(pricingSettingsProvider);
      ref.invalidate(cartCategorySummaryProvider);
      rethrow;
    }
  }
}
