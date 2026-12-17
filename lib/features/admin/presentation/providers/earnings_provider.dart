import 'package:downloadak3alaya/features/admin/data/withdrawals_repository.dart';
import 'package:downloadak3alaya/features/admin/domain/earnings_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final earningsProvider = FutureProvider<EarningsSummary>((ref) async {
  final repository = ref.watch(withdrawalsRepositoryProvider);
  final (recent, allTime, withdrawn) = await (
    repository.fetchRecent(),
    repository.fetchCompletedTotals(),
    repository.fetchWithdrawnTotals(),
  ).wait;

  return EarningsSummary(
    allTime: allTime,
    withdrawn: withdrawn,
    recentWithdrawals: recent,
  );
});
