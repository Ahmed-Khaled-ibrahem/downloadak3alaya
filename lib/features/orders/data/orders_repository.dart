import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(supabaseProvider)),
);

class OrdersRepository {
  OrdersRepository(this._client);

  static const _orderColumns = '*, order_items(item_id)';

  final SupabaseClient _client;

  /// Creates the order and its items in one transaction, and returns its id.
  Future<int> create({
    required String clientId,
    required Set<String> itemIds,
    required PriceQuote quote,
  }) => guard(() async {
    final id = await _client.rpc(
      'create_order_with_items',
      params: {
        'p_client_id': clientId,
        'p_total': quote.total,
        'p_discount': quote.discount,
        'p_item_ids': itemIds.toList(),
      },
    );
    return id as int;
  });

  Future<List<OrderModel>> fetchForClient(String clientId) => guard(() async {
    final rows = await _client
        .from('orders')
        .select(_orderColumns)
        .eq('client_id', clientId)
        .order('created_at', ascending: false);
    return rows.map(OrderModel.fromJson).toList();
  });

  /// Emits whenever an order of the client is created or changed.
  Stream<void> watchForClient(String clientId) => channelStream<void>(
    _client.channel('orders:$clientId'),
    (channel, add) => channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'orders',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'client_id',
        value: clientId,
      ),
      callback: (_) => add(null),
    ),
  );

  /// The orders of every client. Admins only.
  Future<List<OrderModel>> fetchAll({
    required List<OrderStatus> statuses,
    String? orderId,
    DateTime? date,
    int? limit,
  }) => guard(() async {
    var query = _client
        .from('orders')
        .select(_orderColumns)
        .inFilter('status', statuses.map((status) => status.name).toList());

    final id = int.tryParse(orderId ?? '');
    if (id != null) query = query.eq('id', id);

    if (date != null) {
      final start = DateTime(date.year, date.month, date.day);
      final end = DateTime(date.year, date.month, date.day, 23, 59, 59);
      query = query
          .gte('created_at', start.toIso8601String())
          .lte('created_at', end.toIso8601String());
    }

    final sorted = query.order('created_at', ascending: false);
    final rows = await (limit == null ? sorted : sorted.limit(limit));
    return rows.map(OrderModel.fromJson).toList();
  });

  Future<void> updateStatus(int orderId, OrderStatus status) => guard(
    () => _client
        .from('orders')
        .update({
          'status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', orderId),
  );

  Future<List<CategorySummary>> fetchCategorySummary(int orderId) =>
      guard(() async {
        final rows = await _client
            .from('order_items')
            .select('items!inner(category, size)')
            .eq('order_id', orderId);
        return CategorySummary.fromSizes(
          rows.map((row) {
            final item = row['items'] as Map<String, dynamic>;
            return (
              item['category'] as String? ?? '',
              (item['size'] as num?)?.toDouble() ?? 0,
            );
          }),
        );
      });

  Future<List<ItemModel>> fetchItems(
    int orderId, {
    required int page,
    required int pageSize,
    String? category,
  }) => guard(() async {
    var query = _client
        .from('order_items')
        .select('items!inner($itemListColumns)')
        .eq('order_id', orderId);
    if (category != null) query = query.eq('items.category', category);

    final from = (page - 1) * pageSize;
    final rows = await query.range(from, from + pageSize - 1);
    return rows
        .map((row) => ItemModel.fromJson(row['items'] as Map<String, dynamic>))
        .toList();
  });
}
