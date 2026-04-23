import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/order_model.dart';
import '../../repo/orders_repo.dart';

final userOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  return await OrdersRepository.fetchUserOrders(limit: 10);
});
