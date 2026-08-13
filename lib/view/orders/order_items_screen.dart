import 'package:flutter/material.dart';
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
import '../../providers/items/stream_items_provider.dart';

const _orderItemsPageSize = 32;

class OrderItemsScreen extends ConsumerStatefulWidget {
  final OrderModel order;

  const OrderItemsScreen({super.key, required this.order});

  @override
  ConsumerState<OrderItemsScreen> createState() => _OrderItemsScreenState();
}

class _OrderItemsScreenState extends ConsumerState<OrderItemsScreen> {
  int _currentPage = 1;
  final _scrollController = ScrollController();
  List<String>? _cachedPaginatedIds;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<String> get _paginatedIds {
    final start = (_currentPage - 1) * _orderItemsPageSize;
    if (start >= widget.order.itemsIds.length) {
      _cachedPaginatedIds = [];
      return [];
    }
    final end = (start + _orderItemsPageSize).clamp(
      0,
      widget.order.itemsIds.length,
    );
    final newIds = widget.order.itemsIds.sublist(start, end);
    if (_cachedPaginatedIds == null ||
        !_listEquals(_cachedPaginatedIds!, newIds)) {
      _cachedPaginatedIds = newIds;
    }
    return _cachedPaginatedIds!;
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _setPage(int page) {
    setState(() => _currentPage = page);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = widget.order.itemsIds.length;
    final paginatedIds = _paginatedIds;
    final itemsAsync = ref.watch(itemsByIdsProvider(paginatedIds));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final isMobile = MediaQuery.of(context).size.width < 700;
    final totalPages = (totalCount / _orderItemsPageSize).ceil();

    if (_currentPage > totalPages && totalPages > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _setPage(totalPages);
      });
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textPrimary),
        ),
        title: Text(
          'orders.order_items_title'.tr(args: [widget.order.id.toString()]),
          style: AppTextStyles.headlineSmall.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: totalCount == 0
          ? Center(
              child: Text(
                'orders.no_items_found'.tr(),
                style: TextStyle(color: textSecondary),
              ),
            )
          : itemsAsync.when(
              data: (orderItems) {
                return SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      _buildItemsGrid(
                        context,
                        orderItems,
                        surfaceColor,
                        borderColor,
                        textPrimary,
                        textSecondary,
                      ),
                      if (totalCount > _orderItemsPageSize) ...[
                        const SizedBox(height: 32),
                        _buildPagination(
                          currentPage: _currentPage,
                          totalPages: totalPages,
                          isMobile: isMobile,
                        ),
                      ],
                    ],
                  ),
                );
              },
              loading: () => const LoadingIcon(),
              error: (e, s) => const ErrorIcon(),
            ),
    );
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

  Widget _buildItemsGrid(
    BuildContext context,
    List<ItemModel> items,
    Color surfaceColor,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    if (width > 1600) {
      crossAxisCount = 9;
    } else if (width > 1200) {
      crossAxisCount = 8;
    } else if (width > 900) {
      crossAxisCount = 6;
    } else if (width > 700) {
      crossAxisCount = 5;
    } else if (width > 500) {
      crossAxisCount = 3;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (context, index) {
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
                      errorBuilder: (_, _, _) => Container(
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
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: FittedBox(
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
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              child: Text(
                                '${item.year} • ${_getCategoryName(item.category)}',
                                style: TextStyle(
                                  color: textSecondary,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                maxLines: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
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
                      const SizedBox(height: 2),
                      Expanded(
                        child: FittedBox(
                          child: Text(
                            '${item.size.toStringAsFixed(1)} GB',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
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
      },
    );
  }

  String _getCategoryName(String category) {
    try {
      final cat = ItemsCategories.values.firstWhere(
        (e) => e.name == category,
        orElse: () => ItemsCategories.arabicMovies,
      );
      return context.locale.languageCode == 'ar' ? cat.nameAr : cat.nameEn;
    } catch (_) {
      return category;
    }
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
