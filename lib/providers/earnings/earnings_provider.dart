import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/withdrawal_model.dart';
import '../../repo/withdrawals_repo.dart';

class EarningsSummary {
  final int allTimeOrders;
  final double allTimeMoney;
  final int sinceLastOrders;
  final double sinceLastMoney;
  final List<WithdrawalModel> recentWithdrawals;

  EarningsSummary({
    required this.allTimeOrders,
    required this.allTimeMoney,
    required this.sinceLastOrders,
    required this.sinceLastMoney,
    required this.recentWithdrawals,
  });
}

final earningsProvider = FutureProvider<EarningsSummary>((ref) async {
  // Fetch last 3 withdrawals to display and get the latest one's date
  final withdrawals = await WithdrawalsRepository.fetchWithdrawals(limit: 3);
  final lastWithdrawalAt = withdrawals.isNotEmpty ? withdrawals.first.createdAt : null;

  // Fetch all-time and since-last-withdrawal totals in parallel
  final results = await Future.wait([
    WithdrawalsRepository.fetchAllTimeTotals(),
    WithdrawalsRepository.fetchSinceLastWithdrawal(lastWithdrawalAt),
  ]);

  final allTime = results[0];
  final sinceLast = results[1];

  return EarningsSummary(
    allTimeOrders: allTime.count,
    allTimeMoney: allTime.money,
    sinceLastOrders: sinceLast.count,
    sinceLastMoney: sinceLast.money,
    recentWithdrawals: withdrawals,
  );
});
