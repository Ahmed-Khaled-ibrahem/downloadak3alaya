// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../app/helpers/app_toast.dart';
// import '../../app/helpers/loading_widget.dart';
// import '../../model/order_model.dart';
// import '../../providers/orders/admin_orders_provider.dart';
// import '../../repo/orders_repo.dart';
// import '../orders/order_details_dialog.dart';
// import 'colors.dart';
//
// class OrdersTab extends ConsumerStatefulWidget {
//   const OrdersTab({super.key});
//
//   @override
//   ConsumerState<OrdersTab> createState() => _OrdersTabState();
// }
//
// class _OrdersTabState extends ConsumerState<OrdersTab> {
//   final _searchCtrl = TextEditingController();
//   final _dateFormat = DateFormat('MMM dd, yyyy HH:mm');
//
//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final filter = ref.watch(adminOrderFilterProvider);
//     final ordersAsync = ref.watch(adminOrdersProvider);
//
//     return Column(
//       children: [
//         _buildFilters(filter),
//         Expanded(
//           child: ordersAsync.when(
//             data: (orders) => orders.isEmpty
//                 ? _buildEmptyState()
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: orders.length,
//                     itemBuilder: (context, index) => _OrderCard(
//                       order: orders[index],
//                       onTap: () => _showOrderDetails(orders[index]),
//                       onStatusChange: (status) =>
//                           _updateStatus(orders[index].id, status),
//                     ),
//                   ),
//             loading: () => LoadingIcon(),
//             error: (_, _) => Center(
//               child: Text(
//                 'common.error'.tr(args: ['']),
//                 style: const TextStyle(color: AdminColors.error),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildFilters(AdminOrderFilter filter) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AdminColors.surface,
//         border: const Border(
//           bottom: BorderSide(color: AdminColors.border, width: 0.5),
//         ),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   controller: _searchCtrl,
//                   style: const TextStyle(color: AdminColors.textPrimary),
//                   decoration: InputDecoration(
//                     hintText: 'admin.search_order'.tr(),
//                     hintStyle: const TextStyle(color: AdminColors.textDisabled),
//                     prefixIcon: const Icon(
//                       Icons.search,
//                       color: AdminColors.textSecondary,
//                     ),
//                     filled: true,
//                     fillColor: AdminColors.surfaceRaised,
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: BorderSide.none,
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//                   ),
//                   onSubmitted: (val) {
//                     ref.read(adminOrderFilterProvider.notifier).setOrderId(val);
//                   },
//                 ),
//               ),
//               const SizedBox(width: 12),
//               _buildDatePicker(),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               _buildTabButton(
//                 label: 'admin.pending'.tr(),
//                 isSelected: !filter.showArchived,
//                 onTap: () => ref
//                     .read(adminOrderFilterProvider.notifier)
//                     .toggleArchived(false),
//               ),
//               const SizedBox(width: 8),
//               _buildTabButton(
//                 label: 'admin.archived'.tr(),
//                 isSelected: filter.showArchived,
//                 onTap: () => ref
//                     .read(adminOrderFilterProvider.notifier)
//                     .toggleArchived(true),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDatePicker() {
//     final filter = ref.watch(adminOrderFilterProvider);
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: AdminColors.surfaceRaised,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           IconButton(
//             icon: const Icon(
//               Icons.calendar_today,
//               size: 16,
//               color: AdminColors.textSecondary,
//             ),
//             onPressed: () async {
//               final date = await showDatePicker(
//                 context: context,
//                 initialDate: filter.date ?? DateTime.now(),
//                 firstDate: DateTime(2020),
//                 lastDate: DateTime.now(),
//                 builder: (context, child) {
//                   return Theme(
//                     data: Theme.of(context).copyWith(
//                       colorScheme: const ColorScheme.dark(
//                         primary: AdminColors.primary,
//                         onPrimary: Colors.white,
//                         surface: AdminColors.surface,
//                         onSurface: AdminColors.textPrimary,
//                       ),
//                     ),
//                     child: child!,
//                   );
//                 },
//               );
//               if (date != null) {
//                 ref.read(adminOrderFilterProvider.notifier).setDate(date);
//               }
//             },
//             constraints: const BoxConstraints(),
//             padding: const EdgeInsets.all(8),
//           ),
//           if (filter.date != null) ...[
//             Text(
//               DateFormat('MMM dd').format(filter.date!),
//               style: const TextStyle(
//                 color: AdminColors.textPrimary,
//                 fontSize: 13,
//               ),
//             ),
//             IconButton(
//               icon: const Icon(
//                 Icons.close,
//                 size: 14,
//                 color: AdminColors.textDisabled,
//               ),
//               onPressed: () {
//                 ref.read(adminOrderFilterProvider.notifier).setDate(null);
//               },
//               constraints: const BoxConstraints(),
//               padding: const EdgeInsets.all(8),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTabButton({
//     required String label,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return Expanded(
//       child: InkWell(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             color: isSelected
//                 ? AdminColors.primary.withOpacity(0.1)
//                 : Colors.transparent,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(
//               color: isSelected ? AdminColors.primary : AdminColors.border,
//             ),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             label,
//             style: TextStyle(
//               color: isSelected
//                   ? AdminColors.primary
//                   : AdminColors.textSecondary,
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//               letterSpacing: 1,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.shopping_bag_outlined,
//             size: 64,
//             color: AdminColors.textDisabled.withOpacity(0.5),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'admin.no_orders'.tr(),
//             style: TextStyle(color: AdminColors.textSecondary, fontSize: 16),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showOrderDetails(OrderModel order) {
//     showDialog(
//       context: context,
//       builder: (context) => OrderDetailsDialog(
//         order: order,
//         onStatusChange: (status) async {
//           await _updateStatus(order.id, status);
//         },
//       ),
//     );
//   }
//
//   Future<void> _updateStatus(int orderId, OrderStatus status) async {
//     try {
//       await OrdersRepository.updateOrderStatus(orderId, status);
//       ref.invalidate(adminOrdersProvider);
//       AppToast.info(
//         'admin.order_status_updated'.tr(
//           args: [orderId.toString(), status.name],
//         ),
//       );
//     } catch (e) {
//       AppToast.error('admin.failed_update_status'.tr());
//     }
//   }
// }
//
// class _OrderCard extends StatelessWidget {
//   final OrderModel order;
//   final VoidCallback onTap;
//   final Function(OrderStatus) onStatusChange;
//
//   const _OrderCard({
//     required this.order,
//     required this.onTap,
//     required this.onStatusChange,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final dateFormat = DateFormat('MMM dd, HH:mm');
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       color: AdminColors.surface,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: const BorderSide(color: AdminColors.border, width: 0.5),
//       ),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'orders.order_number'.tr(args: [order.id.toString()]),
//                     style: const TextStyle(
//                       color: AdminColors.textPrimary,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   _buildStatusChip(order.status),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'admin.client'.tr(
//                   args: ['${order.clientId.substring(0, 8)}...'],
//                 ),
//                 style: const TextStyle(
//                   color: AdminColors.textSecondary,
//                   fontSize: 13,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Row(
//                 children: [
//                   const Icon(
//                     Icons.access_time,
//                     size: 14,
//                     color: AdminColors.textDisabled,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     dateFormat.format(order.createdAt),
//                     style: const TextStyle(
//                       color: AdminColors.textDisabled,
//                       fontSize: 12,
//                     ),
//                   ),
//                   const Spacer(),
//                   Text(
//                     '${order.total.toStringAsFixed(2)} EGP',
//                     style: const TextStyle(
//                       color: AdminColors.accent,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 15,
//                     ),
//                   ),
//                 ],
//               ),
//               const Divider(height: 24, color: AdminColors.border),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   if (order.status == OrderStatus.pending) ...[
//                     _buildActionButton(
//                       label: 'orders.cancel'.tr(),
//                       color: AdminColors.error,
//                       onPressed: () => onStatusChange(OrderStatus.cancelled),
//                     ),
//                     const SizedBox(width: 8),
//                     _buildActionButton(
//                       label: 'orders.complete'.tr(),
//                       color: AdminColors.success,
//                       onPressed: () => onStatusChange(OrderStatus.completed),
//                     ),
//                   ] else ...[
//                     Text(
//                       'admin.last_updated'.tr(
//                         args: [
//                           order.updatedAt != null
//                               ? dateFormat.format(order.updatedAt!)
//                               : 'admin.na'.tr(),
//                         ],
//                       ),
//                       style: const TextStyle(
//                         color: AdminColors.textDisabled,
//                         fontSize: 11,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusChip(OrderStatus status) {
//     Color color;
//     switch (status) {
//       case OrderStatus.pending:
//         color = AdminColors.warning;
//         break;
//       case OrderStatus.completed:
//         color = AdminColors.success;
//         break;
//       case OrderStatus.cancelled:
//         color = AdminColors.error;
//         break;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(4),
//         border: Border.all(color: color.withOpacity(0.5)),
//       ),
//       child: Text(
//         status.name.toUpperCase(),
//         style: TextStyle(
//           color: color,
//           fontSize: 10,
//           fontWeight: FontWeight.bold,
//           letterSpacing: 0.5,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildActionButton({
//     required String label,
//     required Color color,
//     required VoidCallback onPressed,
//   }) {
//     return TextButton(
//       onPressed: onPressed,
//       style: TextButton.styleFrom(
//         foregroundColor: color,
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(6),
//           side: BorderSide(color: color.withOpacity(0.5)),
//         ),
//       ),
//       child: Text(
//         label,
//         style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
// }
