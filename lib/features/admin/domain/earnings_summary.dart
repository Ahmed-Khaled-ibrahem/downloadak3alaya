import 'package:downloadak3alaya/features/admin/domain/withdrawal_model.dart';

/// A number of orders and the money they brought in.
typedef OrderTotals = ({int count, double money});

class EarningsSummary {
  final OrderTotals allTime;
  final OrderTotals withdrawn;
  final List<WithdrawalModel> recentWithdrawals;

  const EarningsSummary({
    required this.allTime,
    required this.withdrawn,
    required this.recentWithdrawals,
  });

  /// Completed orders that no withdrawal has covered yet. Not based on dates,
  /// so an order counts whenever it is completed. Goes below zero if an order
  /// is reopened or cancelled after its money was withdrawn.
  ///
  /// In whole pounds, as withdrawals are saved. The rest is not lost, it stays
  /// in the totals and counts next time.
  OrderTotals get pending => (
    count: allTime.count - withdrawn.count,
    money: (allTime.money - withdrawn.money).round().toDouble(),
  );

  bool get canWithdraw => pending.count > 0 && pending.money > 0;
}
