import 'package:downloadak3alaya/model/profile_model.dart';
import 'package:downloadak3alaya/providers/profile/profile_provider.dart';
import 'package:downloadak3alaya/view/admin/statis_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/app_toast.dart';
import '../../model/item_model.dart';
import '../../providers/earnings/earnings_provider.dart';
import '../../providers/global/global_provider.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/items/filtered_items_provider.dart';
import '../../providers/items/states_provider.dart';
import '../../providers/items/stream_items_provider.dart';
import '../../providers/orders/admin_orders_provider.dart';
import '../../repo/items_repo.dart';
import 'colors.dart';
import 'global_page.dart';
import 'items_page.dart';
import 'earnings_admin_tab.dart';
import 'orders_admin_tab.dart';
import 'frequent_items_tab.dart';

class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 6, vsync: this, initialIndex: 3);
    _searchCtrl.addListener(
      () => ref.read(itemFilterProvider.notifier).setSearch(_searchCtrl.text),
    );

  }

  @override
  void dispose() {
    _tab.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myProfileProvider);

    return profile.when(
      data: (p) {
        if (p == null || p.role != UserRole.admin) {
          return const Scaffold(
            body: Center(
              child: Text(
                "Access Denied",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          );
        }
        return Scaffold(
          backgroundColor: AdminColors.bg,
          body: SafeArea(
            child: Column(
              children: [
                _Header(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tab,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      StatsTab(),
                      const OrdersTab(),
                      const EarningsTab(),
                      ItemsTab(onEdit: _showEditDialog, onDelete: _confirmDelete),
                      const FrequentTab(),
                      const GlobalTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AdminColors.primary),
        ),
      ),
      error: (e, s) => Scaffold(
        body: Center(
          child: Text(
            "Error: $e",
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AdminColors.surface,
      child: TabBar(
        controller: _tab,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: AdminColors.primary,
        indicatorWeight: 3,
        labelColor: AdminColors.primary,
        unselectedLabelColor: AdminColors.textSecondary,
        labelStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
        tabs: [
          Tab(icon: Icon(Icons.bar_chart_rounded, size: 18), text: 'admin.tab_stats'.tr()),
          Tab(icon: Icon(Icons.shopping_bag_rounded, size: 18), text: 'admin.tab_orders'.tr()),
          Tab(icon: Icon(Icons.savings_rounded, size: 18), text: 'admin.tab_earnings'.tr()),
          Tab(icon: Icon(Icons.inventory_2_rounded, size: 18), text: 'admin.tab_items'.tr()),
          Tab(icon: Icon(Icons.favorite_rounded, size: 18), text: 'admin.tab_frequent'.tr()),
          Tab(icon: Icon(Icons.settings_rounded, size: 18), text: 'admin.tab_global'.tr()),
        ],
      ),
    );
  }

  void _showEditDialog(ItemModel item) {
    showDialog(
      context: context,
      builder: (_) => ItemFormDialog(
        existingItem: item,
        onSave: (updated) async {
          await ItemsRepository.updateItem(updated);
          if (mounted) context.pop();
          AppToast.success('admin.item_updated'.tr());
        },
      ),
    );
  }

  void _confirmDelete(ItemModel item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'admin.delete_item'.tr(),
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'admin.confirm_delete_item'.tr(args: [item.title]),
          style: const TextStyle(
            color: AdminColors.textSecondary,
            fontFamily: 'DM Sans',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'admin.cancel'.tr(),
              style: TextStyle(color: AdminColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              await ItemsRepository.deleteItem(item.id);
              if (mounted) context.pop();
              AppToast.success('admin.item_deleted'.tr());
            },
            child: Text('admin.delete'.tr()),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        border: const Border(
          bottom: BorderSide(color: AdminColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              context.go('/home');
            },
            icon: Icon(Icons.home),
          ),
          SizedBox(width: 20),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AdminColors.primaryGrad,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.movie_filter_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'admin.admin_control'.tr(),
                style: TextStyle(
                  fontFamily: 'Bebas Neue',
                  fontSize: 20,
                  color: AdminColors.textPrimary,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'admin.dashboard_panel'.tr(),
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AdminColors.textSecondary),
            tooltip: 'admin.refresh'.tr(),
            onPressed: () {
              ref.invalidate(statsProvider);
              ref.invalidate(adminOrdersProvider);
              ref.invalidate(earningsProvider);
              ref.invalidate(paginatedFindProvider);
              ref.invalidate(totalItemsCountProvider);
              ref.invalidate(frequentItemsFutureProvider);
              ref.invalidate(globalVariablesProvider);
              AppToast.info('admin.refreshed'.tr());
            },
          ),
        ],
      ),
    );
  }
}
