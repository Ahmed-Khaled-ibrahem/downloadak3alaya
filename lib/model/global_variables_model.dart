class GlobalVariablesModel {
  final int pricePerGiGa; // in cents
  final int priceForDelivery; // in pounds
  final double discountPercentage; // 0.1 or 0.2

  GlobalVariablesModel({
    required this.pricePerGiGa,
    required this.priceForDelivery,
    required this.discountPercentage,
  });
}
