import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/order_model.dart';

class OrdersRepository {
  static Future<List<OrderModel>> fetchUserOrders({int limit = 10}) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    print('[Database] Fetching orders for user: ${user.id}');

    final response = await Supabase.instance.client
        .from('orders')
        .select()
        .eq('clientId', user.id)
        .order('createdAt', ascending: false)
        .limit(limit);

    return (response as List<dynamic>)
        .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
