import 'dart:ui';
import 'package:downloadak3alaya/app/helpers/app_toast.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/theme/app_theme.dart';
import '../../const/items_categories.dart';
import '../../providers/cart/cart_provider.dart';
import '../../providers/global/global_provider.dart';
import '../../model/global_variables_model.dart';
import 'cart_details_screen.dart';
import 'confirm_order_dialog.dart';

class CartSummaryDialog extends ConsumerWidget {
  const CartSummaryDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final categorySizes = ref.watch(cartCategorySizesProvider);
    final globalAsync = ref.watch(globalVariablesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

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
    final textTertiary = isDark
        ? AppColors.darkTextDisabled
        : AppColors.lightTextDisabled;
    final surfaceRaised = isDark
        ? AppColors.darkSurfaceRaised
        : AppColors.lightSurfaceRaised;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
        insetPadding: const EdgeInsets.only(
          right: 20,
          top: 20,
          bottom: 20,
          left: 60,
        ),
        child: Container(
          width: 420,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.5 : 0.12),
                blurRadius: 40,
                offset: const Offset(-8, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                blurRadius: 80,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: globalAsync.when(
              data: (globals) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(
                    context,
                    cart,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSummaryCards(
                            cart,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                          const SizedBox(height: 20),
                          if (categorySizes.isNotEmpty) ...[
                            _buildSectionHeader(
                              'cart.by_category'.tr(),
                              textTertiary: textTertiary,
                              borderColor: borderColor,
                            ),
                            const SizedBox(height: 10),
                            _buildCategorySizes(context, categorySizes),
                            const SizedBox(height: 20),
                          ],
                          _buildMoreDetailsButton(
                            context,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            textSecondary: textSecondary,
                          ),
                          const SizedBox(height: 20),
                          _buildSectionHeader(
                            'cart.payment_method'.tr(),
                            textTertiary: textTertiary,
                            borderColor: borderColor,
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.warning.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                // image icon
                                Image.asset(
                                  'assets/images/delivery.png',
                                  width: 50,
                                  height: 50,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'cart.delivery_note'.tr(),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildConfirmButton(
                            context,
                            ref,
                            cart,
                            globals,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              loading: () => LoadingIcon(),
              error: (e, s) => ErrorIcon(),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────

Widget _buildHeader(
  BuildContext context,
  dynamic cart, {
  required Color surfaceColor,
  required Color borderColor,
  required Color textPrimary,
  required Color textSecondary,
}) {
  return Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
    decoration: BoxDecoration(
      color: surfaceColor,
      border: Border(bottom: BorderSide(color: borderColor)),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'cart.title'.tr(),
              style: AppTextStyles.headlineMedium.copyWith(
                color: textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              cart.itemCount == 1
                  ? 'cart.items_selected'.tr(args: [cart.itemCount.toString()])
                  : 'cart.items_selected_plural'.tr(
                      args: [cart.itemCount.toString()],
                    ),
              style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
            ),
          ],
        ),
        const Spacer(),
        Material(
          color: borderColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => context.pop(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.close_rounded, color: textSecondary, size: 18),
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Section Header ─────────────────────────────────────────────────────────

Widget _buildSectionHeader(
  String title, {
  required Color textTertiary,
  required Color borderColor,
}) {
  return Row(
    children: [
      Text(
        title.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: textTertiary,
          letterSpacing: 1.4,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: Container(height: 1, color: borderColor)),
    ],
  );
}

// ── Summary Cards ──────────────────────────────────────────────────────────

Widget _buildSummaryCards(
  dynamic cart, {
  required Color surfaceColor,
  required Color borderColor,
  required Color textPrimary,
  required Color textSecondary,
}) {
  return Row(
    children: [
      Expanded(
        child: _SummaryTile(
          icon: Icons.movie_filter_rounded,
          iconColor: AppColors.primary,
          iconBg: AppColors.primary.withOpacity(0.1),
          value: '${cart.itemCount}',
          label: 'order.items'.tr(),
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _SummaryTile(
          icon: Icons.storage_rounded,
          iconColor: AppColors.info,
          iconBg: AppColors.info.withOpacity(0.1),
          value: _formatSize(cart.totalSize),
          label: 'order.total_size'.tr(),
          surfaceColor: surfaceColor,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ),
    ],
  );
}

// ── Category Sizes ─────────────────────────────────────────────────────────

Widget _buildCategorySizes(
  BuildContext context,
  Map<String, double> categorySizes,
) {
  return Wrap(
    spacing: 6,
    runSpacing: 6,
    children: categorySizes.entries.map((entry) {
      final translatedCategory = _translateCategory(context, entry.key);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.info.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.info.withOpacity(0.2)),
        ),
        child: Text(
          '$translatedCategory  ${_formatSize(entry.value)}',
          style: AppTextStyles.labelSmall.copyWith(color: AppColors.info),
        ),
      );
    }).toList(),
  );
}

String _translateCategory(BuildContext context, String categoryName) {
  final isArabic = context.locale.languageCode == 'ar';
  final category = ItemsCategories.values.firstWhere(
    (c) => c.name == categoryName,
    orElse: () => ItemsCategories.arabicMovies,
  );
  return isArabic ? category.nameAr : category.nameEn;
}

// ── More Details Button ────────────────────────────────────────────────────

Widget _buildMoreDetailsButton(
  BuildContext context, {
  required Color surfaceColor,
  required Color borderColor,
  required Color textSecondary,
}) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () {
        context.pop();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartDetailsScreen()),
        );
      },
      icon: const Icon(Icons.list_alt_rounded, size: 16),
      label: Text('cart.view_full_details'.tr()),
      style: OutlinedButton.styleFrom(
        foregroundColor: textSecondary,
        backgroundColor: surfaceColor,
        side: BorderSide(color: borderColor, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 13),
        textStyle: AppTextStyles.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

// ── Confirm Button ─────────────────────────────────────────────────────────

Widget _buildConfirmButton(
  BuildContext context,
  WidgetRef ref,
  dynamic cart,
  GlobalVariablesModel globals, {
  required Color surfaceColor,
  required Color borderColor,
  required Color textPrimary,
  required Color textSecondary,
}) {
  final double diskPrice = (cart.diskOrdered && cart.selectedDisk != null)
      ? cart.selectedDisk!.price
      : 0.0;
  final double deliveryFee = cart.deliveryNeeded
      ? globals.priceForDelivery.toDouble()
      : 0.0;

  // Calculate items price
  final double totalSizeGB = cart.totalSize;
  final double itemsPriceBeforeDiscount =
      totalSizeGB * (globals.pricePerGiGa / 100.0);
  final double discount = itemsPriceBeforeDiscount * globals.discountPercentage;
  final double itemsPriceAfterDiscount = itemsPriceBeforeDiscount - discount;

  final double total = itemsPriceAfterDiscount + diskPrice + deliveryFee;

  return Column(
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            _buildPriceRow(
              'cart.items_subtotal'.tr(),
              itemsPriceBeforeDiscount,
              textSecondary: textSecondary,
              color: textPrimary,
            ),
            if (globals.discountPercentage > 0)
              _buildPriceRow(
                'cart.discount'.tr(
                  args: [(globals.discountPercentage * 100).toStringAsFixed(0)],
                ),
                -discount,
                color: AppColors.success,
                textSecondary: textSecondary,
              ),
            if (cart.selectedDisk != null && cart.diskOrdered)
              _buildPriceRow(
                'cart.disk_price'.tr(),
                diskPrice,
                textSecondary: textSecondary,
                color: textPrimary,
              ),
            if (cart.deliveryNeeded)
              _buildPriceRow(
                'cart.delivery_fee'.tr(),
                deliveryFee,
                textSecondary: textSecondary,
                color: textPrimary,
              ),
            const Divider(height: 24),
            _buildPriceRow(
              'cart.total_amount'.tr(),
              total,
              isBold: true,
              fontSize: 18,
              color: AppColors.primary,
              textSecondary: textPrimary,
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              if (cart.diskOrdered && cart.selectedDisk == null) {
                _showError(context, 'cart.select_disk_first'.tr());
                return;
              }
              if (cart.selectedDisk != null &&
                  cart.selectedDisk.realSize < cart.totalSize) {
                _showError(context, 'cart.disk_small_error'.tr());
                return;
              }
              context.pop();
              _showConfirmOrderDialog(context);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'cart.confirm_order'.tr(),
                  style: AppTextStyles.labelLarge.copyWith(
                    color: Colors.white,
                    fontSize: 15,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _buildPriceRow(
  String label,
  double value, {
  bool isBold = false,
  double fontSize = 14,
  Color? color,
  Color? textSecondary,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: fontSize - 1,
            color: textSecondary,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
        Text(
          '${value.abs().toStringAsFixed(0)} EGP',
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: fontSize,
            color: color,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

// ── Helpers ────────────────────────────────────────────────────────────────

String _formatSize(double gb) => '${gb.toStringAsFixed(1)} GB';

void _showError(BuildContext context, String message) {
  AppToast.error(message);
}

void _showConfirmOrderDialog(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    barrierColor: Colors.black.withOpacity(0.55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, anim1, anim2) => const ConfirmOrderDialog(),
    transitionBuilder: (context, anim1, anim2, child) {
      final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim1,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
  );
}

// ── Sub-Widgets ───────────────────────────────────────────────────────────────

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor, iconBg;
  final String value, label;
  final Color surfaceColor, borderColor, textPrimary, textSecondary;

  const _SummaryTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    required this.label,
    required this.surfaceColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.headlineSmall.copyWith(
                  color: textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiskTile extends StatelessWidget {
  final dynamic disk;
  final bool isSelected;
  final Color surfaceColor, borderColor, textPrimary, textTertiary;
  final VoidCallback onTap;

  const _DiskTile({
    required this.disk,
    required this.isSelected,
    required this.surfaceColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textTertiary,
    required this.onTap,
  });

  String _fmt(double gb) => '${gb.toStringAsFixed(1)} GB';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.success.withOpacity(0.08)
              : surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.success.withOpacity(0.45)
                : borderColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            if (disk.image != null && disk.image.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  disk.image,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: textTertiary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.album_rounded,
                      color: textTertiary,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ] else ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.success : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? AppColors.success : textTertiary,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 13,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    disk.englishName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isSelected ? AppColors.success : textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_fmt(disk.maximumSize)}  ·  ${disk.status}  ·  ${disk.condition}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: textTertiary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.success.withOpacity(0.12)
                    : borderColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${disk.price.toStringAsFixed(0)} EGP',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isSelected ? AppColors.success : textTertiary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
