enum OrderStatus {
  pending,
  completed,
  cancelled;

  /// What the admin can change this status to. A completed order is part of
  /// the earnings, so it cannot simply go back to pending.
  List<OrderStatus> get next => switch (this) {
    pending => const [completed, cancelled],
    completed => const [cancelled],
    cancelled => const [pending],
  };
}

class OrderModel {
  final int id;
  final String clientId;

  /// The items that can still be ordered, so without the deleted ones.
  final List<String> itemIds;

  /// How many items were ordered.
  final int itemCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final OrderStatus status;
  final double total;
  final double discount;

  const OrderModel({
    required this.id,
    required this.clientId,
    required this.itemIds,
    required this.itemCount,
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
      itemIds: [for (final item in orderItems) ?item['item_id'] as String?],
      itemCount: orderItems.length,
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

  /// Before the discount.
  double get subtotal => total + discount;

  /// The discount in percent of the subtotal.
  double get discountPercent => subtotal > 0 ? discount / subtotal * 100 : 0;
}
