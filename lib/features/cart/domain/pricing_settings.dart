import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';

/// Prices set by the admin, stored in the `data` column of `global`.
class PricingSettings {
  /// 100 piastres are one Egyptian pound.
  final int piastresPerGb;

  /// In Egyptian pounds. Not part of any price yet.
  final int deliveryPrice;

  /// A fraction: 0.2 is 20% off.
  final double discountRate;

  const PricingSettings({
    required this.piastresPerGb,
    required this.deliveryPrice,
    required this.discountRate,
  });

  /// [discountRate] in percent. Rounded, because 0.07 * 100 is not exactly 7.
  double get discountPercent =>
      double.parse((discountRate * 100).toStringAsFixed(2));

  /// The one place where a price is calculated.
  PriceQuote quoteFor(double sizeGb) {
    final subtotal = sizeGb * piastresPerGb / 100;
    return PriceQuote(
      sizeGb: sizeGb,
      subtotal: subtotal,
      discount: subtotal * discountRate,
    );
  }

  /// Fails without a price per gigabyte, because a default of 0 would make
  /// every item free.
  factory PricingSettings.fromJson(Map<String, dynamic> json) {
    return PricingSettings(
      piastresPerGb: (json['pricePerGiGa'] as num).toInt(),
      deliveryPrice: (json['priceForDelivery'] as num?)?.toInt() ?? 0,
      discountRate: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'pricePerGiGa': piastresPerGb,
    'priceForDelivery': deliveryPrice,
    'discountPercentage': discountRate,
  };
}
