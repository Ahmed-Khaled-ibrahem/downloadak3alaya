class GlobalVariablesModel {
  final int? id;
  final int pricePerGiGa; // in cents
  final int priceForDelivery; // in pounds
  final double discountPercentage; // 0.1 or 0.2

  GlobalVariablesModel({
    this.id,
    required this.pricePerGiGa,
    required this.priceForDelivery,
    required this.discountPercentage,
  });

  factory GlobalVariablesModel.fromJson(Map<String, dynamic>? json) {
    final data = json?['data'] as Map<String, dynamic>? ?? {};

    return GlobalVariablesModel(
      id: data['id'] as int?,
      pricePerGiGa: data['pricePerGiGa'] as int? ?? 0,
      priceForDelivery: data['priceForDelivery'] as int? ?? 0,
      discountPercentage:
          (data['discountPercentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toUpdate() {
    return {
      'id': 1,
      'data': {
        'pricePerGiGa': pricePerGiGa,
        'priceForDelivery': priceForDelivery,
        'discountPercentage': discountPercentage,
      },
    };
  }

  GlobalVariablesModel copyWith({
    int? id,
    int? pricePerGiGa,
    int? priceForDelivery,
    double? discountPercentage,
  }) {
    return GlobalVariablesModel(
      id: id ?? this.id,
      pricePerGiGa: pricePerGiGa ?? this.pricePerGiGa,
      priceForDelivery: priceForDelivery ?? this.priceForDelivery,
      discountPercentage: discountPercentage ?? this.discountPercentage,
    );
  }
}
