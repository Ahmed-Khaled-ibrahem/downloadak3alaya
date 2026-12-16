/// The price of a number of gigabytes, in Egyptian pounds.
class PriceQuote {
  const PriceQuote({
    required this.sizeGb,
    required this.subtotal,
    required this.discount,
  });

  final double sizeGb;

  /// Before the discount.
  final double subtotal;

  /// The amount taken off, not a percentage.
  final double discount;

  double get total => subtotal - discount;

  bool get hasDiscount => discount > 0;

  /// The discount in percent of the subtotal.
  double get discountPercent => subtotal > 0 ? discount / subtotal * 100 : 0;

  /// An order of 0 EGP means that a size or a price is missing.
  bool get canBeOrdered => total > 0;
}
