import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/withdrawal_model.dart';

class WithdrawalsRepository {
  static final _db = Supabase.instance.client;

  /// Fetch the last [limit] withdrawals ordered by newest first.
  static Future<List<WithdrawalModel>> fetchWithdrawals({int limit = 3}) async {
    final response = await _db
        .from('withdrawals')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List<dynamic>)
        .map((json) => WithdrawalModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch all-time totals for completed orders: count + sum of total.
  static Future<({int count, double money})> fetchAllTimeTotals() async {
    final response = await _db
        .from('orders')
        .select('total')
        .eq('status', 'completed');

    final list = response as List<dynamic>;
    final count = list.length;
    final money = list.fold<double>(
      0.0,
      (sum, row) => sum + ((row['total'] as num?)?.toDouble() ?? 0.0),
    );
    return (count: count, money: money);
  }

  /// Fetch completed order totals SINCE the last withdrawal (or all-time if none).
  static Future<({int count, double money})> fetchSinceLastWithdrawal(
      DateTime? lastWithdrawalAt) async {
    var query = _db.from('orders').select('total').eq('status', 'completed');

    if (lastWithdrawalAt != null) {
      query = query.gt('createdAt', lastWithdrawalAt.toIso8601String());
    }

    final response = await query;
    final list = response as List<dynamic>;
    final count = list.length;
    final money = list.fold<double>(
      0.0,
      (sum, row) => sum + ((row['total'] as num?)?.toDouble() ?? 0.0),
    );
    return (count: count, money: money);
  }

  /// Insert a new withdrawal row with current since-last-withdrawal values.
  static Future<void> createWithdrawal({
    required int orders,
    required int money,
  }) async {
    await _db.from('withdrawals').insert({
      'orders': orders,
      'money': money,
    });
  }
}
