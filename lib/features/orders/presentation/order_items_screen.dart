import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/widgets/empty_state.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/page_header.dart';
import 'package:downloadak3alaya/core/widgets/pagination_bar.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_quality.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/category_filter_chips.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/poster_grid.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/quality_color.dart';
import 'package:downloadak3alaya/features/orders/presentation/providers/order_items_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every item of an order, by page and category.
class OrderItemsScreen extends ConsumerStatefulWidget {
  const OrderItemsScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<OrderItemsScreen> createState() => _OrderItemsScreenState();
}

class _OrderItemsScreenState extends ConsumerState<OrderItemsScreen> {
  final _scrollController = ScrollController();

  int get _orderId => widget.orderId;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setPage(int page) {
    ref.read(orderItemsPageProvider(_orderId).notifier).setPage(page);
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(paginatedOrderItemsProvider(_orderId));
    final summary =
        ref.watch(orderCategorySummaryProvider(_orderId)).value ?? const [];
    final view = ref.watch(orderItemsPageProvider(_orderId));
    final totalCount = summary.itemCount;
    final filteredCount = summary.countOf(view.category);

    return Scaffold(
      backgroundColor: context.palette.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  PageHeader(
                    title: 'orders.order_items_title'.tr(args: ['$_orderId']),
                    // Opened from a link, there is no page to return to.
                    onBack: () => context.canPop()
                        ? context.pop()
                        : context.goNamed('orders'),
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    CategoryFilterChips(
                      summary: summary,
                      totalCount: totalCount,
                      selected: view.category,
                      onSelected: ref
                          .read(orderItemsPageProvider(_orderId).notifier)
                          .setCategory,
                    ),
                  ],
                ],
              ),
            ),
          ),
          items.when(
            data: (items) => items.isEmpty
                ? SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'orders.no_items_found'.tr(),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverPosterGrid(
                      items: items,
                      maxColumns: 8,
                      captionFlex: 2,
                      footerBuilder: (item) => _QualityTag(item.quality),
                    ),
                  ),
            loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
            error: (_, _) => const SliverToBoxAdapter(child: ErrorIcon()),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: PaginationBar(
                currentPage: view.page,
                totalPages: pageCount(filteredCount, orderItemsPageSize),
                onPageSelected: _setPage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QualityTag extends StatelessWidget {
  const _QualityTag(this.quality);

  final String quality;

  @override
  Widget build(BuildContext context) {
    final color = qualityColor(quality);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        qualityLabel(quality, isArabic: context.isArabic),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}
