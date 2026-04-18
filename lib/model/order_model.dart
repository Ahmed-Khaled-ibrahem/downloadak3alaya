import 'package:downloadak3alaya/model/cart_model.dart';

enum OrderStatus { pending, completed, cancelled }

enum PaymentMethod { cash, wallet, instaPay }

class OrderModel {
  final String id;
  final String clientId;
  final CartModel cart;
  final DateTime createdAt;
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
    required this.diskOrdered,
    required this.deliveryOrdered,
    required this.paymentMethod,
    required this.status,
    required this.total,
    required this.discount,
  });
}
