import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:downloadak3alaya/features/cart/presentation/confirm_order_dialog.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/widgets/price_breakdown.dart';
import 'package:downloadak3alaya/features/cart/presentation/widgets/storage_warning_card.dart';
import 'package:downloadak3alaya/features/cart/presentation/widgets/summary_tile.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/category_size_tags.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The side panel with the size and the price of the cart.
class CartSummaryDialog extends ConsumerWidget {
  const CartSummaryDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      alignment: context.isArabic
          ? Alignment.centerLeft
          : Alignment.centerRight,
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
          color: palette.background,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: palette.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: palette.isDark ? 0.5 : 0.12,
              ),
              blurRadius: 40,
              offset: const Offset(-8, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(
                alpha: palette.isDark ? 0.3 : 0.06,
              ),
              blurRadius: 80,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Header(),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  physics: const BouncingScrollPhysics(),
                  child: ref
                      .watch(cartQuoteProvider)
                      .when(
                        data: (quote) => _Body(quote: quote),
                        loading: () => const LoadingIcon(),
                        error: (_, _) => const ErrorIcon(),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final count = ref.watch(cartCountProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'cart.title'.tr(),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: palette.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  (count == 1
                          ? 'cart.items_selected'
                          : 'cart.items_selected_plural')
                      .tr(args: ['$count']),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.pop(),
            tooltip: 'item.close'.tr(),
            icon: const Icon(Icons.close_rounded, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: palette.border.withValues(alpha: 0.5),
              foregroundColor: palette.textSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.quote});

  final PriceQuote quote;

  void _openDetails(BuildContext context) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.pushNamed('cart');
  }

  void _openConfirmation(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop();
    showConfirmOrderDialog(navigator.context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final summary = ref.watch(cartCategorySummaryProvider).value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SummaryTile(
                icon: Icons.movie_filter_rounded,
                color: AppColors.primary,
                value: '${ref.watch(cartCountProvider)}',
                label: 'order.items'.tr(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SummaryTile(
                icon: Icons.storage_rounded,
                color: AppColors.info,
                value: formatSize(quote.sizeGb),
                label: 'order.total_size'.tr(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (summary.isNotEmpty) ...[
          _SectionHeader(title: 'cart.by_category'.tr()),
          const SizedBox(height: 10),
          CategorySizeTags(summary: summary),
          const SizedBox(height: 20),
        ],
        StorageWarningCard(totalSizeGb: quote.sizeGb),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _openDetails(context),
          icon: const Icon(Icons.list_alt_rounded, size: 16),
          label: Text('cart.view_full_details'.tr()),
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.textSecondary,
            backgroundColor: palette.surface,
            side: BorderSide(color: palette.border, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 13),
            textStyle: GoogleFonts.alexandria(
              textStyle: AppTextStyles.labelMedium,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _DeliveryNote(),
        const SizedBox(height: 20),
        PriceBreakdown(quote: quote),
        const SizedBox(height: 20),
        _ConfirmButton(
          onPressed: quote.canBeOrdered
              ? () => _openConfirmation(context)
              : null,
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Text(
          title.toUpperCase(),
          style: AppTextStyles.labelSmall.copyWith(
            color: palette.textDisabled,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: palette.border)),
      ],
    );
  }
}

class _DeliveryNote extends StatelessWidget {
  const _DeliveryNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Image.asset('assets/images/delivery.png', width: 50, height: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'cart.delivery_note'.tr(),
              style: AppTextStyles.bodySmall.copyWith(
                color: context.palette.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.onPressed});

  /// Null when the cart cannot be ordered.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'cart.confirm_order'.tr(),
                textAlign: TextAlign.center,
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
    );
  }
}
