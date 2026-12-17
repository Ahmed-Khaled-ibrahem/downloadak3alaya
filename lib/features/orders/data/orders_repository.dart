import 'dart:math' as math;

import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/data/fetch_all_rows.dart';
import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/item_changes.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(supabaseProvider)),
);

typedef OrderPage = ({List<OrderModel> orders, int page, int totalCount});

class OrdersRepository {
  OrdersRepository(this._client);

  static const _orderColumns = '*, order_items(item_id)';

  /// The copy of the item that was made when it was ordered. It stays the same
  /// when the item is edited or deleted.
  static const _orderedItemColumns =
      'item_id, title, images, category, size, quality, year';

  final SupabaseClient _client;

  /// Creates the order and takes its items out of the cart in one transaction,
  /// and returns the id. The server calculates the price.
  ///
  /// Throws a [CartChangedException] if an item is no longer in the cart, for
  /// example because it was ordered already, and a [PriceChangedException] if
  /// the total of [quote] is out of date. Throws an [OrderPendingException] if
  /// the customer already has a pending order.
  Future<int> create({
    required Set<String> itemIds,
    required PriceQuote quote,
  }) => guard(() async {
    try {
      final id = await _client.rpc(
        'place_order',
        params: {
          'p_item_ids': itemIds.toList(),
          'p_expected_total': quote.total,
        },
      );
      return id as int;
    } on PostgrestException catch (error) {
      // Two orders at the same moment.
      if (_isSecondPending(error)) throw const OrderPendingException();
      rethrow;
    }
  });

  Future<bool> hasPending(String clientId) => guard(() async {
    final rows = await _client
        .from('orders')
        .select('id')
        .eq('client_id', clientId)
        .eq('status', OrderStatus.pending.name)
        .limit(1);
    return rows.isNotEmpty;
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

  /// One page of the orders of every client, newest first. Admins only.
  ///
  /// Returns the last page when [page] no longer exists, for example because
  /// its only order was completed.
  Future<OrderPage> fetchPage({
    required List<OrderStatus> statuses,
    required int page,
    required int pageSize,
    int? orderId,
    DateTime? date,
  }) => guard(() async {
    PostgrestFilterBuilder<T> where<T>(PostgrestFilterBuilder<T> query) =>
        _whereOrder(query, statuses: statuses, orderId: orderId, date: date);

    final totalCount = await where(_client.from('orders').count());
    final lastPage = math.max(1, (totalCount / pageSize).ceil());
    final shownPage = math.min(page, lastPage);

    final from = (shownPage - 1) * pageSize;
    final rows = await where(_client.from('orders').select(_orderColumns))
        .order('created_at', ascending: false)
        // Two orders can have the same time.
        .order('id', ascending: false)
        .range(from, from + pageSize - 1);
    return (
      orders: rows.map(OrderModel.fromJson).toList(),
      page: shownPage,
      totalCount: totalCount,
    );
  });

  static PostgrestFilterBuilder<T> _whereOrder<T>(
    PostgrestFilterBuilder<T> query, {
    required List<OrderStatus> statuses,
    int? orderId,
    DateTime? date,
  }) {
    query = query.inFilter(
      'status',
      statuses.map((status) => status.name).toList(),
    );

    if (orderId != null) query = query.eq('id', orderId);

    if (date != null) {
      // The admin's day, sent as UTC: without a time zone the database would
      // read these as UTC times.
      final start = DateTime(date.year, date.month, date.day);
      final nextDay = DateTime(date.year, date.month, date.day + 1);
      query = query
          .gte('created_at', start.toUtc().toIso8601String())
          .lt('created_at', nextDay.toUtc().toIso8601String());
    }

    return query;
  }

  /// Throws an [OrderChangedException] if the status is no longer [from], and
  /// a [ClientHasPendingOrderException] if a second order would be pending.
  Future<void> updateStatus(
    int orderId, {
    required OrderStatus from,
    required OrderStatus to,
  }) => guard(() async {
    try {
      final changed = await _client
          .from('orders')
          // The database reads 'now' as its own current time.
          .update({'status': to.name, 'updated_at': 'now'})
          .eq('id', orderId)
          .eq('status', from.name)
          .select('id');
      if (changed.isEmpty) throw const OrderChangedException();
    } on PostgrestException catch (error) {
      if (_isSecondPending(error)) throw const ClientHasPendingOrderException();
      rethrow;
    }
  });

  /// Whether the index that allows one pending order per client refused.
  static bool _isSecondPending(PostgrestException error) =>
      error.message.contains('orders_one_pending_per_client');

  Future<List<CategorySummary>> fetchCategorySummary(int orderId) =>
      guard(() async {
        final rows = await fetchAllRows(
          () => _client
              .from('order_items')
              .select('category, size')
              .eq('order_id', orderId)
              .order('id'),
        );
        return CategorySummary.fromSizes(
          rows.map(
            (row) =>
                (row['category'] as String, (row['size'] as num).toDouble()),
          ),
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
        .select(_orderedItemColumns)
        .eq('order_id', orderId);
    if (category != null) query = query.eq('category', category);

    final from = (page - 1) * pageSize;
    // Without an order, an item could be on two pages or on none.
    final rows = await query.order('id').range(from, from + pageSize - 1);
    return rows
        // A deleted item has no id anymore.
        .map((row) => ItemModel.fromJson({...row, 'id': row['item_id'] ?? ''}))
        .toList();
  });
}
