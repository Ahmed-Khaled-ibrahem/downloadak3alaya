import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../app/helpers/error_widget.dart';
import '../../model/withdrawal_model.dart';
import '../../providers/earnings/earnings_provider.dart';
import '../../repo/withdrawals_repo.dart';
import 'colors.dart';

class EarningsTab extends ConsumerWidget {
  const EarningsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(earningsProvider);

    return earningsAsync.when(
      data: (summary) => _EarningsView(summary: summary),
      loading: () => const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      ),
      error: (_, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ErrorIcon(),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(earningsProvider),
              icon: const Icon(Icons.refresh),
              label: Text('admin.retry'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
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
        backgroundColor: AdminColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'admin.confirm_withdrawal'.tr(),
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontFamily: 'Bebas Neue',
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
              style: TextStyle(
                color: AdminColors.textSecondary,
                fontFamily: 'DM Sans',
              ),
            ),
            const SizedBox(height: 16),
            _dialogRow(
              'admin.orders_since_last'.tr(),
              '${widget.summary.sinceLastOrders}',
            ),
            const SizedBox(height: 8),
            _dialogRow(
              'admin.amount'.tr(),
              '${widget.summary.sinceLastMoney.toStringAsFixed(2)} EGP',
            ),
            const SizedBox(height: 16),
            Text(
              'admin.withdrawal_record_note'.tr(),
              style: TextStyle(
                color: AdminColors.textDisabled,
                fontSize: 12,
                fontFamily: 'DM Sans',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(false),
            child: Text(
              'admin.cancel'.tr(),
              style: TextStyle(color: AdminColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'admin.withdraw'.tr(),
              style: TextStyle(fontFamily: 'Bebas Neue', letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _withdrawing = true);
    try {
      await WithdrawalsRepository.createWithdrawal(
        orders: widget.summary.sinceLastOrders,
        money: widget.summary.sinceLastMoney.round(),
      );
      ref.invalidate(earningsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('admin.withdrawal_success'.tr()),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('admin.withdrawal_failed'.tr(args: [e.toString()])),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _withdrawing = false);
    }
  }

  Widget _dialogRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AdminColors.textSecondary,
            fontFamily: 'DM Sans',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AdminColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontFamily: 'DM Sans',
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
            style: TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 24,
              color: AdminColors.textPrimary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'admin.earnings_subtitle'.tr(),
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 13,
              color: AdminColors.textSecondary,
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
                  value: '${s.allTimeOrders}',
                  color: AdminColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.payments_rounded,
                  label: 'admin.total_revenue'.tr(),
                  value: '${s.allTimeMoney.toStringAsFixed(0)} EGP',
                  color: AdminColors.success,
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
                  value: '${s.sinceLastOrders}',
                  color: AdminColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'admin.pending_revenue'.tr(),
                  value: '${s.sinceLastMoney.toStringAsFixed(0)} EGP',
                  color: AdminColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Withdraw button ──────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: s.sinceLastOrders == 0 || _withdrawing
                  ? null
                  : _confirmWithdraw,
              icon: _withdrawing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.savings_rounded),
              label: Text(
                _withdrawing
                    ? 'admin.processing'.tr()
                    : 'admin.create_withdrawal'.tr(),
                style: const TextStyle(
                  fontFamily: 'Bebas Neue',
                  fontSize: 16,
                  letterSpacing: 1.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AdminColors.border,
                disabledForegroundColor: AdminColors.textDisabled,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
            ),
          ),
          if (s.sinceLastOrders == 0)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'admin.no_orders_withdrawal'.tr(),
                style: TextStyle(
                  color: AdminColors.textDisabled,
                  fontSize: 12,
                  fontFamily: 'DM Sans',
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
                color: AdminColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminColors.border, width: 0.5),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 40,
                    color: AdminColors.textDisabled,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'admin.no_withdrawals'.tr(),
                    style: TextStyle(
                      color: AdminColors.textSecondary,
                      fontFamily: 'DM Sans',
                    ),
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
        Container(width: 3, height: 16, color: AdminColors.primary),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AdminColors.textSecondary,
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
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 22,
              color: color,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 11,
              color: AdminColors.textSecondary,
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
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AdminColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.savings_rounded,
              color: AdminColors.primary,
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
                    fontFamily: 'DM Sans',
                    fontWeight: FontWeight.w700,
                    color: AdminColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  dateFormat.format(withdrawal.createdAt),
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 11,
                    color: AdminColors.textDisabled,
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
                  fontFamily: 'Bebas Neue',
                  fontSize: 18,
                  color: AdminColors.success,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'admin.orders_count'.tr(
                  args: [(withdrawal.orders ?? 0).toString()],
                ),
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
