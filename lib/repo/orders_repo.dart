// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../model/order_model.dart';
//
// class OrdersRepository {
//   static Future<List<OrderModel>> fetchUserOrders({int limit = 10}) async {
//     final user = Supabase.instance.client.auth.currentUser;
//     if (user == null) {
//       throw Exception('User not authenticated');
//     }
//
//     final response = await Supabase.instance.client
//         .from('orders')
//         .select()
//         .eq('clientId', user.id)
//         .order('createdAt', ascending: false)
//         .limit(limit);
//
//     return (response as List<dynamic>)
//         .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
//         .toList();
//   }
//
//   static Future<List<OrderModel>> fetchAllOrders({
//     List<OrderStatus>? statuses,
//     String? orderId,
//     DateTime? date,
//     int? limit,
//   }) async {
//     // Start building the filter query
//     var query = Supabase.instance.client.from('orders').select();
//
//     if (statuses != null && statuses.isNotEmpty) {
//       query = query.inFilter('status', statuses.map((e) => e.name).toList());
//     }
//
//     if (orderId != null && orderId.isNotEmpty) {
//       final id = int.tryParse(orderId);
//       if (id != null) {
//         query = query.eq('id', id);
//       }
//     }
//
//     if (date != null) {
//       final start = DateTime(date.year, date.month, date.day).toIso8601String();
//       final end = DateTime(
//         date.year,
//         date.month,
//         date.day,
//         23,
//         59,
//         59,
//       ).toIso8601String();
//       query = query.gte('createdAt', start).lte('createdAt', end);
//     }
//
//     // Now apply ordering + optional limit (returns PostgrestTransformBuilder)
//     final response = limit != null
//         ? await query.order('createdAt', ascending: false).limit(limit)
//         : await query.order('createdAt', ascending: false);
//
//     return (response as List<dynamic>)
//         .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
//         .toList();
//   }
//
//   static Future<void> updateOrderStatus(int orderId, OrderStatus status) async {
//     await Supabase.instance.client
//         .from('orders')
//         .update({
//           'status': status.name,
//           'updatedAt': DateTime.now().toIso8601String(),
//         })
//         .eq('id', orderId);
//   }
//
//   static Future<OrderModel> createOrder(OrderModel order) async {
//     final cartData = {
//       'itemsIds': order.itemsIds,
//       'selectedDisk': order.selectedDisk?.toJson(),
//     };
//
//     final response = await Supabase.instance.client
//         .from('orders')
//         .insert({
//           'clientId': order.clientId,
//           'cart': cartData,
//           'diskOrdered': order.diskOrdered,
//           'deliveryOrdered': order.deliveryOrdered,
//           'paymentMethod': order.paymentMethod,
//           'status': order.status.name,
//           'total': order.total,
//           'discount': order.discount,
//           'createdAt': order.createdAt.toIso8601String(),
//         })
//         .select()
//         .single();
//
//     return OrderModel.fromJson(response);
//   }
// }
