import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminOrderFilter {
  final String? orderId;
  final DateTime? date;
  final bool showArchived;

  const AdminOrderFilter({this.orderId, this.date, this.showArchived = false});

  AdminOrderFilter copyWith({
    String? orderId,
    DateTime? date,
    bool? showArchived,
    bool clearDate = false,
    bool clearOrderId = false,
  }) {
    return AdminOrderFilter(
      orderId: clearOrderId ? null : (orderId ?? this.orderId),
      date: clearDate ? null : (date ?? this.date),
      showArchived: showArchived ?? this.showArchived,
    );
  }
}

class AdminOrderFilterNotifier extends Notifier<AdminOrderFilter> {
  @override
  AdminOrderFilter build() => const AdminOrderFilter();

  void setOrderId(String? orderId) {
    if (orderId == null || orderId.isEmpty) {
      state = state.copyWith(clearOrderId: true);
    } else {
      state = state.copyWith(orderId: orderId);
    }
  }

  void setDate(DateTime? date) {
    if (date == null) {
      state = state.copyWith(clearDate: true);
    } else {
      state = state.copyWith(date: date);
    }
  }

  void toggleArchived(bool show) {
    state = AdminOrderFilter(
      showArchived: show,
      date: state.date,
      orderId: state.orderId,
    );
  }
}

final adminOrderFilterProvider =
    NotifierProvider<AdminOrderFilterNotifier, AdminOrderFilter>(
      AdminOrderFilterNotifier.new,
    );

/// Archived orders are shown up to this number.
const _archiveLimit = 10;

final adminOrdersProvider = FutureProvider<List<OrderModel>>((ref) {
  final filter = ref.watch(adminOrderFilterProvider);

  return ref
      .watch(ordersRepositoryProvider)
      .fetchAll(
        statuses: filter.showArchived
            ? const [OrderStatus.completed, OrderStatus.cancelled]
            : const [OrderStatus.pending],
        orderId: filter.orderId,
        date: filter.date,
        limit: filter.showArchived ? _archiveLimit : null,
      );
});
