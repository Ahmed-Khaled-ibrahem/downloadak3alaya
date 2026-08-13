import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/order_model.dart';
import '../auth/auth_provider.dart';

final ordersProvider = StreamProvider<List<OrderModel>>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  if (userId == null) {
    return Stream.value([]);
  }

  final supabase = Supabase.instance.client;

  final controller = StreamController<List<OrderModel>>();

  Future<void> fetchOrders() async {
    try {
      final data = await supabase
          .from('orders')
          .select('*, order_items(item_id)')
          .eq('client_id', userId)
          .order('created_at', ascending: false);

      final orders = (data as List)
          .map((row) => OrderModel.fromJson(row as Map<String, dynamic>))
          .toList();

      if (!controller.isClosed) {
        controller.add(orders);
      }
    } catch (e) {
      if (kDebugMode) {

      }

      if (!controller.isClosed) {
        controller.add([]);
      }
    }
  }

  // Initial fetch
  fetchOrders();

  final channel = supabase
      .channel('orders:$userId')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'orders',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'client_id',
          value: userId,
        ),
        callback: (payload) async {
          if (kDebugMode) {

          }

          await fetchOrders();
        },
      )
      .subscribe();

  ref.onDispose(() {
    channel.unsubscribe();

    controller.close();
  });

  return controller.stream;
});

final ordersControllerProvider = Provider<OrdersController>((ref) {
  return OrdersController(Supabase.instance.client, ref);
});

class OrdersController {
  final SupabaseClient supabase;

  final Ref ref;

  OrdersController(this.supabase, this.ref);

  /// Creates an order + order_items using RPC
  Future<int?> createOrder({
    required Set<String> itemsIds,
    required double total,
    required double discount,
  }) async {
    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) {
      return null;
    }

    try {
      final orderId = await supabase.rpc(
        'create_order_with_items',
        params: {
          'p_client_id': userId,
          'p_total': total,
          'p_discount': discount,
          'p_item_ids': itemsIds.toList(),
        },
      );

      if (kDebugMode) {

      }

      return orderId as int;
    } catch (e) {
      if (kDebugMode) {

      }

      return null;
    }
  }

  /// Cancel pending order
  Future<void> cancelOrder(int orderId) async {
    try {
      await supabase
          .from('orders')
          .update({
            'status': 'cancelled',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId)
          .eq('status', 'pending');

      if (kDebugMode) {

      }
    } catch (e) {
      if (kDebugMode) {

      }
    }
  }
}
