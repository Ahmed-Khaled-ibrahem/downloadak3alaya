import 'package:downloadak3alaya/model/cart_model.dart';
import 'disk_model.dart';

enum OrderStatus { pending, completed, cancelled }

enum PaymentMethod { cash, wallet, instaPay }

class OrderModel {
  final int id;
  final String clientId;
  final CartModel cart;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool diskOrdered;
  final bool deliveryOrdered;
  final String paymentMethod;
  final OrderStatus status;
  final double total;
  final double discount;

  OrderModel({
    required this.id,
    required this.clientId,
    required this.cart,
    required this.createdAt,
    this.updatedAt,
    required this.diskOrdered,
    required this.deliveryOrdered,
    required this.paymentMethod,
    required this.status,
    required this.total,
    required this.discount,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final cartData = json['cart'] as Map<String, dynamic>? ?? {};

    return OrderModel(
      id: json['id'] as int,
      clientId: json['clientId'] as String,
      cart: CartModel(
        itemsIds: (cartData['itemsIds'] as List<dynamic>?)?.cast<String>() ?? [],
        selectedDisk: cartData['selectedDisk'] != null
            ? DiskModel.fromJson(cartData['selectedDisk'] as Map<String, dynamic>)
            : null,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      diskOrdered: json['diskOrdered'] as bool? ?? false,
      deliveryOrdered: json['deliveryOrdered'] as bool? ?? false,
      paymentMethod: json['paymentMethod'] as String? ?? 'cash',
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

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'instaPay':
        return 'InstaPay';
      case 'wallet':
        return 'Wallet';
      case 'cash':
      default:
        return 'Cash';
    }
  }
}
