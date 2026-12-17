import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_theme.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/admin/presentation/earnings/earnings_tab.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/frequent_items_tab.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/items_tab.dart';
import 'package:downloadak3alaya/features/admin/presentation/orders/orders_tab.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/admin_orders_provider.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/catalog_stats_provider.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/earnings_provider.dart';
import 'package:downloadak3alaya/features/admin/presentation/settings/settings_tab.dart';
import 'package:downloadak3alaya/features/admin/presentation/stats/stats_tab.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/pricing_settings_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/home_items_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 6, vsync: this, initialIndex: 3);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myProfileProvider);

    return profile.when(
      data: (p) {
        if (p == null || !p.isAdmin) {
          return Scaffold(
            body: Center(
              child: Text(
                'admin.access_denied'.tr(),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          );
        }
        // The dashboard is always dark, so its text and fields must be too.
        return Theme(
          data: AppTheme.dark,
          child: Scaffold(
            backgroundColor: AppColors.darkBackground,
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
                        const StatsTab(),
                        const OrdersTab(),
                        const EarningsTab(),
                        const ItemsTab(),
                        const FrequentItemsTab(),
                        const SettingsTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (e, s) => Scaffold(
        body: Center(
          child: Text(
            errorMessage(e),
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.darkSurface,
      child: TabBar(
        controller: _tab,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.darkTextSecondary,
        labelStyle: GoogleFonts.alexandria(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
        tabs: [
          Tab(
            icon: const Icon(Icons.bar_chart_rounded, size: 18),
            text: 'admin.tab_stats'.tr(),
          ),
          Tab(
            icon: const Icon(Icons.shopping_bag_rounded, size: 18),
            text: 'admin.tab_orders'.tr(),
          ),
          Tab(
            icon: const Icon(Icons.savings_rounded, size: 18),
            text: 'admin.tab_earnings'.tr(),
          ),
          Tab(
            icon: const Icon(Icons.inventory_2_rounded, size: 18),
            text: 'admin.tab_items'.tr(),
          ),
          Tab(
            icon: const Icon(Icons.favorite_rounded, size: 18),
            text: 'admin.tab_frequent'.tr(),
          ),
          Tab(
            icon: const Icon(Icons.settings_rounded, size: 18),
            text: 'admin.tab_global'.tr(),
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
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.darkBorder, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              context.go('/home');
            },
            tooltip: 'nav.home'.tr(),
            icon: const Icon(Icons.home),
          ),
          const SizedBox(width: 20),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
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
                style: const TextStyle(
                  fontSize: 20,
                  color: AppColors.darkTextPrimary,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'admin.dashboard_panel'.tr(),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.darkTextSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.darkTextSecondary,
            ),
            tooltip: 'admin.refresh'.tr(),
            onPressed: () {
              ref.invalidate(catalogStatsProvider);
              ref.invalidate(adminOrdersProvider);
              ref.invalidate(earningsProvider);
              ref.invalidate(searchResultsProvider);
              ref.invalidate(adminSearchResultsProvider);
              ref.invalidate(adminSearchResultsCountProvider);
              ref.invalidate(frequentSearchResultsProvider);
              ref.invalidate(searchResultsCountProvider);
              ref.invalidate(frequentItemsProvider);
              ref.invalidate(pricingSettingsProvider);
              AppToast.info('admin.refreshed'.tr());
            },
          ),
        ],
      ),
    );
  }
}
