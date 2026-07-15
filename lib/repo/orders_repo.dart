import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/order_model.dart';

class OrdersRepository {
  static Future<List<OrderModel>> fetchAllOrders({
    List<OrderStatus>? statuses,
    String? orderId,
    DateTime? date,
    int? limit,
  }) async {
    // Start building the filter query
    var query = Supabase.instance.client
        .from('orders')
        .select('*, order_items(item_id)');

    if (statuses != null && statuses.isNotEmpty) {
      query = query.inFilter('status', statuses.map((e) => e.name).toList());
    }

    if (orderId != null && orderId.isNotEmpty) {
      final id = int.tryParse(orderId);
      if (id != null) {
        query = query.eq('id', id);
      }
    }

    if (date != null) {
      final start = DateTime(date.year, date.month, date.day).toIso8601String();
      final end = DateTime(
        date.year,
        date.month,
        date.day,
        23,
        59,
        59,
      ).toIso8601String();
      query = query.gte('created_at', start).lte('created_at', end);
    }

    // Now apply ordering + optional limit (returns PostgrestTransformBuilder)
    final response = limit != null
        ? await query.order('created_at', ascending: false).limit(limit)
        : await query.order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static Future<void> updateOrderStatus(int orderId, OrderStatus status) async {
    await Supabase.instance.client
        .from('orders')
        .update({
          'status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', orderId);
  }
}
