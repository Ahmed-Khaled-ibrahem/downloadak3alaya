import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// The subtotal, the discount and the total of a quote.
class PriceBreakdown extends StatelessWidget {
  const PriceBreakdown({super.key, required this.quote});

  final PriceQuote quote;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          _PriceRow(
            label: 'cart.items_subtotal'.tr(),
            value: formatEgp(quote.subtotal),
            labelColor: palette.textSecondary,
            valueColor: palette.textPrimary,
          ),
          if (quote.hasDiscount)
            _PriceRow(
              label: 'cart.discount'.tr(
                args: [quote.discountPercent.toStringAsFixed(0)],
              ),
              value: '-${formatEgp(quote.discount)}',
              labelColor: palette.textSecondary,
              valueColor: AppColors.success,
            ),
          const Divider(height: 24),
          _PriceRow(
            label: 'cart.total_amount'.tr(),
            value: formatEgp(quote.total),
            labelColor: palette.textPrimary,
            valueColor: AppColors.primary,
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: isTotal ? 17 : 13,
              color: labelColor,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: isTotal ? 18 : 14,
              color: valueColor,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
