import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// How a status looks, on every screen that shows one.
extension OrderStatusStyle on OrderStatus {
  Color get color => switch (this) {
    OrderStatus.pending => AppColors.warning,
    OrderStatus.completed => AppColors.success,
    OrderStatus.cancelled => AppColors.error,
  };

  IconData get icon => switch (this) {
    OrderStatus.pending => Icons.access_time_rounded,
    OrderStatus.completed => Icons.check_circle_rounded,
    OrderStatus.cancelled => Icons.cancel_rounded,
  };

  String get label => switch (this) {
    OrderStatus.pending => 'orders.status_pending',
    OrderStatus.completed => 'orders.status_completed',
    OrderStatus.cancelled => 'orders.status_cancelled',
  }.tr();
}

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: status.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 16, color: status.color),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: status.color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
