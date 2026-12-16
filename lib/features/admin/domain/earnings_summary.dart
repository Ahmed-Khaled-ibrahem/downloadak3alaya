import 'package:downloadak3alaya/features/admin/domain/withdrawal_model.dart';

/// Completed orders and the money they brought in.
typedef OrderTotals = ({int count, double money});

class EarningsSummary {
  final OrderTotals allTime;
  final OrderTotals sinceLastWithdrawal;
  final List<WithdrawalModel> recentWithdrawals;

  const EarningsSummary({
    required this.allTime,
    required this.sinceLastWithdrawal,
    required this.recentWithdrawals,
  });
}
