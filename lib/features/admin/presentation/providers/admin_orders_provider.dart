import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminOrderFilter {
  final int? orderId;
  final DateTime? date;
  final bool showArchived;
  final int page;

  const AdminOrderFilter({
    this.orderId,
    this.date,
    this.showArchived = false,
    this.page = 1,
  });

  /// Starts again from the first page, unless [page] is given.
  AdminOrderFilter copyWith({
    int? orderId,
    DateTime? date,
    bool? showArchived,
    int page = 1,
    bool clearDate = false,
    bool clearOrderId = false,
  }) {
    return AdminOrderFilter(
      orderId: clearOrderId ? null : (orderId ?? this.orderId),
      date: clearDate ? null : (date ?? this.date),
      showArchived: showArchived ?? this.showArchived,
      page: page,
    );
  }
}

class AdminOrderFilterNotifier extends Notifier<AdminOrderFilter> {
  @override
  AdminOrderFilter build() => const AdminOrderFilter();

  void setOrderId(int? orderId) {
    if (orderId == null) {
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
    state = state.copyWith(showArchived: show);
  }

  void setPage(int page) => state = state.copyWith(page: page);
}

final adminOrderFilterProvider =
    NotifierProvider<AdminOrderFilterNotifier, AdminOrderFilter>(
      AdminOrderFilterNotifier.new,
    );

const adminOrdersPageSize = 10;

final adminOrdersProvider = FutureProvider<OrderPage>((ref) {
  final filter = ref.watch(adminOrderFilterProvider);

  return ref
      .watch(ordersRepositoryProvider)
      .fetchPage(
        statuses: filter.showArchived
            ? const [OrderStatus.completed, OrderStatus.cancelled]
            : const [OrderStatus.pending],
        orderId: filter.orderId,
        date: filter.date,
        page: filter.page,
        pageSize: adminOrdersPageSize,
      );
});
