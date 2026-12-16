class WithdrawalModel {
  final int id;
  final DateTime createdAt;
  final int? money;
  final int? orders;

  WithdrawalModel({
    required this.id,
    required this.createdAt,
    this.money,
    this.orders,
  });

  factory WithdrawalModel.fromJson(Map<String, dynamic> json) {
    return WithdrawalModel(
      id: json['id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      money: json['money'] as int?,
      orders: json['orders'] as int?,
    );
  }
}
