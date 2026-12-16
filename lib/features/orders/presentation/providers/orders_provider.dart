import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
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

  /// Orders everything in the cart, then empties it.
  ///
  /// Throws before the cart is touched if the order was not created.
  Future<int> placeOrder() async {
    final userId = ref.requireUserId();
    final itemIds = await ref.read(cartProvider.future);
    final quote = await ref.read(cartQuoteProvider.future);
    if (itemIds.isEmpty || !quote.canBeOrdered) {
      throw const UnexpectedException('The cart has no price');
    }

    final orderId = await ref
        .read(ordersRepositoryProvider)
        .create(clientId: userId, itemIds: itemIds, quote: quote);

    try {
      await ref.read(cartProvider.notifier).clear();
    } on AppException {
      // The order exists, so this must not be reported as a failed order.
      // Reload the cart to show what is really left in it.
      await ref.read(cartProvider.notifier).reload();
    }
    return orderId;
  }
}
