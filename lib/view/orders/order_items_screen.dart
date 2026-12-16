import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/theme/app_theme.dart';
import '../../const/items_categories.dart';
import '../../const/items_qualities.dart';
import '../../model/item_model.dart';
import '../../model/order_model.dart';
import '../../providers/orders/order_details_provider.dart';

class OrderItemsScreen extends ConsumerStatefulWidget {
  final OrderModel order;

  const OrderItemsScreen({super.key, required this.order});

  @override
  ConsumerState<OrderItemsScreen> createState() => _OrderItemsScreenState();
}

class _OrderItemsScreenState extends ConsumerState<OrderItemsScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setPage(int page) {
    ref
        .read(orderDetailsPageProvider(widget.order.id).notifier)
        .state = page;
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _setCategoryFilter(String? category) {
    ref
        .read(orderDetailsCategoryFilterProvider(widget.order.id).notifier)
        .state = category;
    ref
        .read(orderDetailsPageProvider(widget.order.id).notifier)
        .state = 1;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(paginatedOrderItemsProvider(widget.order.id));
    final categorySummary = ref
        .watch(orderCategorySummaryProvider(widget.order.id))
        .value ?? [];
    final categoryFilter = ref.watch(
        orderDetailsCategoryFilterProvider(widget.order.id));
    final currentPage = ref.watch(orderDetailsPageProvider(widget.order.id));
    final filteredCount = ref.watch(orderFilteredCountProvider(
        (orderId: widget.order.id, totalItems: widget.order.itemsIds.length)));

    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors
        .lightBackground;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors
        .lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors
        .lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors
        .lightTextSecondary;
    final isMobile = MediaQuery
        .of(context)
        .size
        .width < 700;
    final totalPages = (filteredCount / orderItemsPageSize).ceil();

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'orders.order_items_title'.tr(args: [widget.order.id
                            .toString()
                        ]),
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (categorySummary.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildCategoryChips(
                      categorySummary: categorySummary,
                      selected: categoryFilter,
                      totalCount: widget.order.itemsIds.length,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (widget.order.itemsIds.isEmpty) _buildEmptyState(
                      textSecondary),
                ],
              ),
            ),
          ),
          itemsAsync.when(
            data: (items) {
              if (items.isEmpty) return const SliverToBoxAdapter();
              return SliverMainAxisGroup(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: _buildItemsList(
                      context,
                      items,
                      surfaceColor,
                      borderColor,
                      textPrimary,
                      textSecondary,
                    ),
                  ),
                  if (filteredCount > orderItemsPageSize)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      sliver: SliverToBoxAdapter(
                        child: _buildPagination(
                          currentPage: currentPage,
                          totalPages: totalPages,
                          isMobile: isMobile,
                        ),
                      ),
                    ),
                ],
              );
            },
            loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
            error: (e, s) => const SliverToBoxAdapter(child: ErrorIcon()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildCategoryChips({
    required List<OrderCategorySummary> categorySummary,
    required String? selected,
    required int totalCount,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
  }) {
    final isArabic = context.locale.languageCode == 'ar';

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _CategoryChip(
            label: 'cart.all'.tr(),
            count: totalCount,
            selected: selected == null,
            surfaceColor: surfaceColor,
            borderColor: borderColor,
            textPrimary: textPrimary,
            onTap: () => _setCategoryFilter(null),
          ),
          for (final c in categorySummary)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _CategoryChip(
                label: _getCategoryName(c.category, isArabic),
                count: c.itemCount,
                selected: selected == c.category,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                onTap: () => _setCategoryFilter(c.category),
              ),
            ),
        ],
      ),
    );
  }

  String _getCategoryName(String category, bool isArabic) {
    try {
      final cat = ItemsCategories.values.firstWhere(
            (e) => e.name == category,
        orElse: () => ItemsCategories.arabicMovies,
      );
      return isArabic ? cat.nameAr : cat.nameEn;
    } catch (_) {
      return category;
    }
  }

  Widget _buildPagination({
    required int currentPage,
    required int totalPages,
    required bool isMobile,
  }) {
    return Column(
      children: [
        Text(
          'find.page_info'.tr(
            args: [currentPage.toString(), totalPages.toString()],
          ),
          style: const TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isMobile)
              IconButton(
                onPressed: currentPage > 1 ? () => _setPage(1) : null,
                icon: const Icon(Icons.first_page_rounded, size: 20),
                tooltip: 'find.first_page'.tr(),
              ),
            IconButton(
              onPressed: currentPage > 1
                  ? () => _setPage(currentPage - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              tooltip: 'find.prev_page'.tr(),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: currentPage < totalPages
                  ? () => _setPage(currentPage + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
              tooltip: 'find.next_page'.tr(),
            ),
            if (!isMobile)
              IconButton(
                onPressed: currentPage < totalPages
                    ? () => _setPage(totalPages)
                    : null,
                icon: const Icon(Icons.last_page_rounded, size: 20),
                tooltip: 'find.last_page'.tr(),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 100,
              color: textSecondary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'orders.no_items_found'.tr(),
              style: AppTextStyles.bodyLarge.copyWith(
                color: textSecondary,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(BuildContext context,
      List<ItemModel> items,
      Color surfaceColor,
      Color borderColor,
      Color textPrimary,
      Color textSecondary,) {
    final width = MediaQuery
        .of(context)
        .size
        .width;

    int crossAxisCount = 2;
    if (width > 1600) {
      crossAxisCount = 8;
    } else if (width > 1200) {
      crossAxisCount = 6;
    } else if (width > 900) {
      crossAxisCount = 5;
    } else if (width > 700) {
      crossAxisCount = 4;
    } else if (width > 500) {
      crossAxisCount = 3;
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final item = items[index];
        return Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 0.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    Image.network(
                      item.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      // cacheWidth: 200,
                      errorBuilder: (_, _, _) =>
                          Container(
                            color: borderColor.withValues(alpha: 0.2),
                            child: const Center(
                              child: Icon(Icons.movie_outlined, size: 24),
                            ),
                          ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.3),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.3],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.title,
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.year} • ${_getCategoryName(item.category,
                            context.locale.languageCode == 'ar')}',
                        style: TextStyle(
                          color: textSecondary,
                          overflow: TextOverflow.ellipsis,
                        ),
                        maxLines: 1,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.size.toStringAsFixed(1)} GB',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getQualityColor(
                            item.quality,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getQualityName(item.quality),
                          style: TextStyle(
                            color: _getQualityColor(item.quality),
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }, childCount: items.length),
    );
  }

  String _getQualityName(String quality) {
    try {
      final q = ItemQuality.values.firstWhere(
            (e) => e.name == quality,
        orElse: () => ItemQuality.q720Hd,
      );
      return context.locale.languageCode == 'ar' ? q.nameAr : q.nameEn;
    } catch (_) {
      return quality;
    }
  }

  Color _getQualityColor(String quality) {
    final q = quality.toUpperCase();
    if (q.contains('1080') || q.contains('720')) {
      return AppColors.success;
    } else if (q.contains('480')) {
      return AppColors.warning;
    } else if (q.contains('360')) {
      return AppColors.error;
    }
    return AppColors.accent;
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color surfaceColor;
  final Color borderColor;
  final Color textPrimary;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.surfaceColor,
    required this.borderColor,
    required this.textPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : borderColor,
            width: 1,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            color: selected ? Colors.white : textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

