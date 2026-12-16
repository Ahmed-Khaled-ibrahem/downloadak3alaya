import 'package:downloadak3alaya/data/fetch_all_rows.dart';
import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/admin/domain/earnings_summary.dart';
import 'package:downloadak3alaya/features/admin/domain/withdrawal_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final withdrawalsRepositoryProvider = Provider<WithdrawalsRepository>(
  (ref) => WithdrawalsRepository(ref.watch(supabaseProvider)),
);

class WithdrawalsRepository {
  WithdrawalsRepository(this._client);

  final SupabaseClient _client;

  Future<List<WithdrawalModel>> fetchRecent({int limit = 3}) => guard(() async {
    final rows = await _client
        .from('withdrawals')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(WithdrawalModel.fromJson).toList();
  });

  /// Totals of the completed orders created after [since], or of all of them.
  Future<OrderTotals> fetchCompletedTotals({DateTime? since}) =>
      guard(() async {
        final rows = await fetchAllRows(() {
          final query = _client
              .from('orders')
              .select('total')
              .eq('status', 'completed');
          return (since == null
                  ? query
                  : query.gt('created_at', since.toIso8601String()))
              .order('id');
        });
        return (
          count: rows.length,
          money: rows.fold<double>(
            0,
            (sum, row) => sum + ((row['total'] as num?)?.toDouble() ?? 0),
          ),
        );
      });

  Future<void> create({required int orders, required int money}) => guard(
    () =>
        _client.from('withdrawals').insert({'orders': orders, 'money': money}),
  );
}
