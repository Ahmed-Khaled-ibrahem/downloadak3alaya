import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_theme.dart';
import '../../providers/cart/cart_provider.dart';

class CartDetailsScreen extends ConsumerWidget {
  const CartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            sliver: SliverToBoxAdapter(
              child: Consumer(
                builder: (context, ref, child) {
                  final cart = ref.watch(cartProvider);
                  return cart.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, s) {
                      return Center(child: Text('Error: $error'));
                    },
                    data: (items) => Column(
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
                              tooltip: 'cart.back'.tr(),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'cart.shopping_cart'.tr(),
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            if (items.isNotEmpty)
                              TextButton.icon(
                                onPressed: () =>
                                    _showClearConfirmation(context, ref),
                                icon: const Icon(
                                  Icons.delete_sweep_outlined,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                label: Text(
                                  'cart.clear_cart'.tr(),
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        if (items.isEmpty) _buildEmptyState(textSecondary),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Consumer(
            builder: (context, ref, child) {
              final cart = ref.watch(cartProvider);
              return cart.when(
                data: (items) {
                  if (items.isEmpty) return const SliverToBoxAdapter();
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: _buildItemsList(
                      context,
                      ref,
                      cart,
                      surfaceColor,
                      borderColor,
                      textPrimary,
                      textSecondary,
                    ),
                  );
                },
                error: (e, s) {
                  return const SliverToBoxAdapter();
                },
                loading: () {
                  return const SliverToBoxAdapter();
                },
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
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
              Icons.shopping_basket_outlined,
              size: 100,
              color: textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'cart.empty_title'.tr(),
              style: AppTextStyles.bodyLarge.copyWith(
                color: textSecondary,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'cart.empty_subtitle'.tr(),
              style: AppTextStyles.bodyMedium.copyWith(
                color: textSecondary.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(
    BuildContext context,
    WidgetRef ref,
    dynamic cart,
    Color surfaceColor,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final width = MediaQuery.of(context).size.width;

    // Significantly more compact responsive column count
    int crossAxisCount = 3; // Minimum 3 on very small phones
    if (width > 1600) {
      crossAxisCount = 12;
    } else if (width > 1200) {
      crossAxisCount = 10;
    } else if (width > 900) {
      crossAxisCount = 8;
    } else if (width > 700) {
      crossAxisCount = 6;
    } else if (width > 500) {
      crossAxisCount = 4;
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7, // Compact but vertical
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final item = cart.items[index];
        return RepaintBoundary(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 0.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3, // Smaller image area
                        child: Stack(
                          children: [
                            Image.network(
                              item.image,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              cacheWidth: 200,
                              // Compact grid cards need small cache
                              errorBuilder: (_, __, ___) => Container(
                                color: borderColor.withOpacity(0.2),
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
                                      Colors.black.withOpacity(0.3),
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
                        flex: 2, // Info area
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item.title,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.year} • ${item.category}',
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 9,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                maxLines: 1,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatSize(item.size),
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () {
                        ref.read(cartControllerProvider).removeItem(item.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }, childCount: cart.items.length),
    );
  }

  String _formatSize(double sizeInGB) {
    return '${sizeInGB.toStringAsFixed(1)} GB';
  }

  void _showClearConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'cart.clear_confirm_title'.tr(),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'cart.clear_confirm_message'.tr(),
          style: TextStyle(color: AppColors.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'cart.keep_items'.tr(),
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartControllerProvider).clearCart();
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('cart.clear_all'.tr()),
          ),
        ],
      ),
    );
  }
}
