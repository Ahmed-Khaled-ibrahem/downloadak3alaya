import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

const orderItemsPageSize = 24;

final orderDetailsCategoryFilterProvider = StateProvider.family<String?, int>((ref, orderId) => null);
final orderDetailsPageProvider = StateProvider.family<int, int>((ref, orderId) => 1);

class OrderCategorySummary {
  final String category;
  final int itemCount;

  const OrderCategorySummary({
    required this.category,
    required this.itemCount,
  });
}

final orderCategorySummaryProvider = FutureProvider.family<List<OrderCategorySummary>, int>((ref, orderId) async {
  try {
    final res = await Supabase.instance.client
        .from('order_items')
        .select('items!inner(category)')
        .eq('order_id', orderId);

    final List<dynamic> data = res as List<dynamic>;
    final Map<String, int> counts = {};
    
    for (var row in data) {
      final category = row['items']['category'] as String;
      counts[category] = (counts[category] ?? 0) + 1;
    }

    return counts.entries
        .map((e) => OrderCategorySummary(category: e.key, itemCount: e.value))
        .toList();
  } catch (e) {
    if (kDebugMode) debugPrint('orders: failed to load category summary: $e');
    return [];
  }
});

final orderFilteredCountProvider = Provider.family<int, ({int orderId, int totalItems})>((ref, arg) {
  final filter = ref.watch(orderDetailsCategoryFilterProvider(arg.orderId));
  if (filter == null) return arg.totalItems;

  final summary = ref.watch(orderCategorySummaryProvider(arg.orderId)).value ?? [];
  for (final c in summary) {
    if (c.category == filter) return c.itemCount;
  }
  return 0;
});

final paginatedOrderItemsProvider = FutureProvider.family<List<ItemModel>, int>((ref, orderId) async {
  final page = ref.watch(orderDetailsPageProvider(orderId));
  final category = ref.watch(orderDetailsCategoryFilterProvider(orderId));

  final from = (page - 1) * orderItemsPageSize;
  final to = from + orderItemsPageSize - 1;

  try {
    var query = Supabase.instance.client
        .from('order_items')
        .select('items!inner(*)')
        .eq('order_id', orderId);

    if (category != null) {
      query = query.eq('items.category', category);
    }

    final data = await query.range(from, to);

    return (data as List)
        .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
        .toList();
  } catch (e) {
    if (kDebugMode) debugPrint('orders: failed to load order items page: $e');
    return [];
  }
});
