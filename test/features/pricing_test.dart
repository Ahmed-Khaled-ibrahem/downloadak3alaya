import 'package:downloadak3alaya/features/cart/domain/pricing_settings.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const settings = PricingSettings(
    piastresPerGb: 50,
    deliveryPrice: 30,
    discountRate: 0.2,
  );

  test('a quote has the subtotal, the discount and the total', () {
    final quote = settings.quoteFor(100);
    expect(quote.subtotal, 50);
    expect(quote.discount, 10);
    expect(quote.total, 40);
    expect(quote.discountPercent, closeTo(20, 1e-9));
    expect(quote.hasDiscount, isTrue);
    expect(quote.canBeOrdered, isTrue);
  });

  test('nothing can be ordered for free', () {
    expect(settings.quoteFor(0).canBeOrdered, isFalse);
    expect(settings.quoteFor(0).discountPercent, 0);
  });

  test('a missing price is an error, not a price of 0', () {
    expect(
      () => PricingSettings.fromJson(const {'discountPercentage': 0.2}),
      throwsA(anything),
    );
  });

  test('the settings survive a round trip', () {
    final copy = PricingSettings.fromJson(settings.toJson());
    expect(copy.piastresPerGb, 50);
    expect(copy.deliveryPrice, 30);
    expect(copy.discountRate, 0.2);
  });

  test('an order derives the subtotal from what was paid', () {
    final order = OrderModel(
      id: 1,
      clientId: 'c',
      itemIds: const [],
      createdAt: DateTime(2026),
      status: OrderStatus.pending,
      total: 40,
      discount: 10,
    );
    expect(order.subtotal, 50);
    expect(order.discountPercent, 20);
  });
}
