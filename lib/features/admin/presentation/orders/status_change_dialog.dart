import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/widgets/order_status_style.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before the status of an order changes, and says what that does to the
/// earnings. Closes with true when the admin confirms.
class StatusChangeDialog extends StatelessWidget {
  const StatusChangeDialog({
    super.key,
    required this.order,
    required this.from,
    required this.to,
  });

  final OrderModel order;
  final OrderStatus from;
  final OrderStatus to;

  @override
  Widget build(BuildContext context) {
    final total = isolateDirection(formatEgp(order.total, decimals: 2));
    final (title, effect) = switch (to) {
      OrderStatus.completed => (
        'admin.confirm_complete',
        'admin.confirm_complete_text'.tr(args: [total]),
      ),
      OrderStatus.cancelled when from == OrderStatus.completed => (
        'admin.confirm_cancel',
        'admin.confirm_cancel_completed_text'.tr(args: [total]),
      ),
      OrderStatus.cancelled => (
        'admin.confirm_cancel',
        'admin.confirm_cancel_text'.tr(),
      ),
      OrderStatus.pending => (
        'admin.confirm_reopen',
        'admin.confirm_reopen_text'.tr(),
      ),
    };

    return AlertDialog(
      backgroundColor: AppColors.darkSurfaceRaised,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title.tr(args: ['${order.id}']),
        style: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        effect,
        style: const TextStyle(color: AppColors.darkTextSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          // Not "Cancel", which here could mean cancelling the order.
          child: Text(
            'admin.go_back'.tr(),
            style: const TextStyle(color: AppColors.darkTextSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: to.color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('admin.confirm_status_change'.tr()),
        ),
      ],
    );
  }
}
