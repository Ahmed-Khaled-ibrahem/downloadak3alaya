import 'package:downloadak3alaya/features/admin/data/withdrawals_repository.dart';
import 'package:downloadak3alaya/features/admin/domain/earnings_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final earningsProvider = FutureProvider<EarningsSummary>((ref) async {
  final repository = ref.watch(withdrawalsRepositoryProvider);
  final withdrawals = await repository.fetchRecent();
  final [allTime, sinceLast] = await Future.wait([
    repository.fetchCompletedTotals(),
    repository.fetchCompletedTotals(since: withdrawals.firstOrNull?.createdAt),
  ]);

  return EarningsSummary(
    allTime: allTime,
    sinceLastWithdrawal: sinceLast,
    recentWithdrawals: withdrawals,
  );
});
