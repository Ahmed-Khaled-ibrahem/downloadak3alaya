enum OrderStatus { pending, completed, cancelled }

class OrderModel {
  final int id;
  final String clientId;
  final List<String> itemsIds;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final OrderStatus status;
  final double total;
  final double discount;

  OrderModel({
    required this.id,
    required this.clientId,
    required this.itemsIds,
    required this.createdAt,
    this.updatedAt,
    required this.status,
    required this.total,
    required this.discount,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final orderItems = json['order_items'] as List<dynamic>? ?? [];

    return OrderModel(
      id: json['id'] as int,
      clientId: json['client_id'] as String,
      itemsIds: orderItems.map((e) => e['item_id'] as String).toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      status: _parseStatus(json['status'] as String?),
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static OrderStatus _parseStatus(String? status) {
    switch (status) {
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      case 'pending':
      default:
        return OrderStatus.pending;
    }
  }

  String get statusLabel {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get statusValue => status.name;

  OrderModel copyWith({
    int? id,
    String? clientId,
    List<String>? itemsIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    OrderStatus? status,
    double? total,
    double? discount,
  }) {
    return OrderModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      itemsIds: itemsIds ?? this.itemsIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      total: total ?? this.total,
      discount: discount ?? this.discount,
    );
  }
}