// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_riverpod/legacy.dart';
// import '../../model/order_model.dart';
// import '../../repo/orders_repo.dart';
//
// class AdminOrderFilter {
//   final OrderStatus? status;
//   final String? orderId;
//   final DateTime? date;
//   final bool showArchived;
//
//   AdminOrderFilter({
//     this.status,
//     this.orderId,
//     this.date,
//     this.showArchived = false,
//   });
//
//   AdminOrderFilter copyWith({
//     OrderStatus? status,
//     String? orderId,
//     DateTime? date,
//     bool? showArchived,
//     bool clearDate = false,
//     bool clearOrderId = false,
//   }) {
//     return AdminOrderFilter(
//       status: status ?? this.status,
//       orderId: clearOrderId ? null : (orderId ?? this.orderId),
//       date: clearDate ? null : (date ?? this.date),
//       showArchived: showArchived ?? this.showArchived,
//     );
//   }
// }
//
// class AdminOrderFilterNotifier extends StateNotifier<AdminOrderFilter> {
//   AdminOrderFilterNotifier() : super(AdminOrderFilter());
//
//   void setStatus(OrderStatus? status) {
//     state = state.copyWith(status: status);
//   }
//
//   void setOrderId(String? orderId) {
//     if (orderId == null || orderId.isEmpty) {
//       state = state.copyWith(clearOrderId: true);
//     } else {
//       state = state.copyWith(orderId: orderId);
//     }
//   }
//
//   void setDate(DateTime? date) {
//     if (date == null) {
//       state = state.copyWith(clearDate: true);
//     } else {
//       state = state.copyWith(date: date);
//     }
//   }
//
//   void toggleArchived(bool show) {
//     state = AdminOrderFilter(
//       showArchived: show,
//       date: state.date,
//       orderId: state.orderId,
//       status: null,
//     );
//   }
// }
//
// final adminOrderFilterProvider =
//     StateNotifierProvider<AdminOrderFilterNotifier, AdminOrderFilter>((ref) {
//       return AdminOrderFilterNotifier();
//     });
//
// final adminOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
//   final filter = ref.watch(adminOrderFilterProvider);
//
//   List<OrderStatus>? statuses;
//   int? limit;
//
//   if (filter.showArchived) {
//     statuses = [OrderStatus.completed, OrderStatus.cancelled];
//     limit = 10;
//   } else {
//     statuses = [OrderStatus.pending];
//     limit = null; // Show all pending results
//   }
//
//   // If a specific status is explicitly selected, it overrides
//   if (filter.status != null) {
//     statuses = [filter.status!];
//   }
//
//   return await OrdersRepository.fetchAllOrders(
//     statuses: statuses,
//     orderId: filter.orderId,
//     date: filter.date,
//     limit: limit,
//   );
// });
