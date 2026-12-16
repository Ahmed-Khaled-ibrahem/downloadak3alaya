import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/admin/data/withdrawals_repository.dart';
import 'package:downloadak3alaya/features/admin/domain/earnings_summary.dart';
import 'package:downloadak3alaya/features/admin/domain/withdrawal_model.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/earnings_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class EarningsTab extends ConsumerWidget {
  const EarningsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(earningsProvider);

    return earningsAsync.when(
      data: (summary) => _EarningsView(summary: summary),
      loading: () => const LoadingIcon(),
      error: (_, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ErrorIcon(),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(earningsProvider),
              icon: const Icon(Icons.refresh),
              label: Text('admin.retry'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EarningsView extends ConsumerStatefulWidget {
  final EarningsSummary summary;

  const _EarningsView({required this.summary});

  @override
  ConsumerState<_EarningsView> createState() => _EarningsViewState();
}

class _EarningsViewState extends ConsumerState<_EarningsView> {
  bool _withdrawing = false;
  final _dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

  Future<void> _confirmWithdraw() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'admin.confirm_withdrawal'.tr(),
          style: const TextStyle(
            color: AppColors.darkTextPrimary,
            fontSize: 20,
            letterSpacing: 1.5,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'admin.withdrawal_message'.tr(),
              style: const TextStyle(color: AppColors.darkTextSecondary),
            ),
            const SizedBox(height: 16),
            _dialogRow(
              'admin.orders_since_last'.tr(),
              '${widget.summary.sinceLastWithdrawal.count}',
            ),
            const SizedBox(height: 8),
            _dialogRow(
              'admin.amount'.tr(),
              formatEgp(widget.summary.sinceLastWithdrawal.money, decimals: 2),
            ),
            const SizedBox(height: 16),
            Text(
              'admin.withdrawal_record_note'.tr(),
              style: const TextStyle(
                color: AppColors.darkTextDisabled,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(false),
            child: Text(
              'admin.cancel'.tr(),
              style: const TextStyle(color: AppColors.darkTextSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => ctx.pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'admin.withdraw'.tr(),
              style: const TextStyle(letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _withdrawing = true);
    final pending = widget.summary.sinceLastWithdrawal;
    final saved = await runAction(
      () => ref
          .read(withdrawalsRepositoryProvider)
          .create(orders: pending.count, money: pending.money.round()),
      errorTitle: 'admin.withdrawal_failed'.tr(),
    );
    if (saved) {
      ref.invalidate(earningsProvider);
      AppToast.success('admin.withdrawal_success'.tr());
    }
    if (mounted) setState(() => _withdrawing = false);
  }

  Widget _dialogRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.darkTextSecondary)),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.darkTextPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Page header ──────────────────────────────────────────────
          Text(
            'admin.earnings'.tr(),
            style: const TextStyle(
              fontSize: 24,
              color: AppColors.darkTextPrimary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'admin.earnings_subtitle'.tr(),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // ── All-time stats ───────────────────────────────────────────
          _buildSectionLabel('admin.all_time'.tr()),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.shopping_bag_rounded,
                  label: 'admin.completed_orders'.tr(),
                  value: '${s.allTime.count}',
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.payments_rounded,
                  label: 'admin.total_revenue'.tr(),
                  value: formatEgp(s.allTime.money),
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Since last withdrawal ────────────────────────────────────
          _buildSectionLabel(
            s.recentWithdrawals.isEmpty
                ? 'admin.since_start'.tr()
                : 'admin.since_last'.tr(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.pending_actions_rounded,
                  label: 'admin.new_orders'.tr(),
                  value: '${s.sinceLastWithdrawal.count}',
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'admin.pending_revenue'.tr(),
                  value: formatEgp(s.sinceLastWithdrawal.money),
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Withdraw button ──────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: s.sinceLastWithdrawal.count == 0 || _withdrawing
                  ? null
                  : _confirmWithdraw,
              icon: _withdrawing
                  ? const LoadingIcon()
                  : const Icon(Icons.savings_rounded),
              label: Text(
                _withdrawing
                    ? 'admin.processing'.tr()
                    : 'admin.create_withdrawal'.tr(),
                style: const TextStyle(fontSize: 16, letterSpacing: 1.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.darkBorder,
                disabledForegroundColor: AppColors.darkTextDisabled,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
            ),
          ),
          if (s.sinceLastWithdrawal.count == 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'admin.no_orders_withdrawal'.tr(),
                style: const TextStyle(
                  color: AppColors.darkTextDisabled,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: 28),

          // ── Recent withdrawals ───────────────────────────────────────
          _buildSectionLabel('admin.recent_withdrawals'.tr()),
          const SizedBox(height: 12),
          if (s.recentWithdrawals.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkBorder, width: 0.5),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 40,
                    color: AppColors.darkTextDisabled,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'admin.no_withdrawals'.tr(),
                    style: const TextStyle(color: AppColors.darkTextSecondary),
                  ),
                ],
              ),
            )
          else
            ...s.recentWithdrawals.map(
              (w) => _WithdrawalCard(withdrawal: w, dateFormat: _dateFormat),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Container(width: 3, height: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.darkTextSecondary,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(fontSize: 22, color: color, letterSpacing: 1),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.darkTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WithdrawalCard extends StatelessWidget {
  final WithdrawalModel withdrawal;
  final DateFormat dateFormat;

  const _WithdrawalCard({required this.withdrawal, required this.dateFormat});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.savings_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'admin.withdrawal_number'.tr(
                    args: [withdrawal.id.toString()],
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  dateFormat.format(withdrawal.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.darkTextDisabled,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${withdrawal.money ?? 0} EGP',
                style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.success,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'admin.orders_count'.tr(
                  args: [(withdrawal.orders ?? 0).toString()],
                ),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
