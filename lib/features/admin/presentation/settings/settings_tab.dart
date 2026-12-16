import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/cart/data/pricing_settings_repository.dart';
import 'package:downloadak3alaya/features/cart/domain/pricing_settings.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/pricing_settings_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(pricingSettingsProvider);

    return settings.when(
      data: (settings) => _PricingForm(settings: settings),
      loading: () => const LoadingIcon(),
      error: (_, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text(
              'admin.error_loading_global'.tr(),
              style: const TextStyle(color: AppColors.darkTextSecondary),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => ref.invalidate(pricingSettingsProvider),
              child: Text('admin.retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

class _PricingForm extends ConsumerStatefulWidget {
  const _PricingForm({required this.settings});

  final PricingSettings settings;

  @override
  ConsumerState<_PricingForm> createState() => _PricingFormState();
}

class _PricingFormState extends ConsumerState<_PricingForm> {
  late final _pricePerGbCtrl = TextEditingController(
    text: '${widget.settings.piastresPerGb}',
  );
  late final _deliveryPriceCtrl = TextEditingController(
    text: '${widget.settings.deliveryPrice}',
  );
  late final _discountCtrl = TextEditingController(
    text: '${widget.settings.discountPercent}',
  );
  bool _isSaving = false;

  @override
  void dispose() {
    _pricePerGbCtrl.dispose();
    _deliveryPriceCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  /// The settings as typed, or null while a field is not valid.
  PricingSettings? get _edited {
    final piastresPerGb = int.tryParse(_pricePerGbCtrl.text.trim());
    final deliveryPrice = int.tryParse(_deliveryPriceCtrl.text.trim());
    final discount = double.tryParse(_discountCtrl.text.trim());
    if (piastresPerGb == null || deliveryPrice == null || discount == null) {
      return null;
    }
    if (piastresPerGb <= 0 ||
        deliveryPrice < 0 ||
        discount < 0 ||
        discount > 100) {
      return null;
    }
    return PricingSettings(
      piastresPerGb: piastresPerGb,
      deliveryPrice: deliveryPrice,
      discountRate: discount / 100,
    );
  }

  Future<void> _save() async {
    final edited = _edited;
    if (edited == null) {
      AppToast.error('admin.valid_values_error'.tr());
      return;
    }

    setState(() => _isSaving = true);
    final saved = await runAction(
      () => ref.read(pricingSettingsRepositoryProvider).save(edited),
      errorTitle: 'admin.failed_update'.tr(),
    );
    if (saved) {
      ref.invalidate(pricingSettingsProvider);
      AppToast.success('admin.global_settings_updated'.tr());
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildCard(
            title: 'admin.pricing'.tr(),
            children: [
              _buildNumberField(
                controller: _pricePerGbCtrl,
                label: 'admin.price_per_gb'.tr(),
                hint: 'admin.price_per_gb_hint'.tr(),
                helper: 'admin.price_per_gb_helper'.tr(),
              ),
              const SizedBox(height: 16),
              _buildNumberField(
                controller: _deliveryPriceCtrl,
                label: 'admin.delivery_price'.tr(),
                hint: 'admin.delivery_price_hint'.tr(),
                helper: 'admin.delivery_price_helper'.tr(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCard(
            title: 'admin.discounts'.tr(),
            children: [
              _buildNumberField(
                controller: _discountCtrl,
                label: 'admin.discount_percentage'.tr(),
                hint: 'admin.discount_percentage_hint'.tr(),
                helper: 'admin.discount_percentage_helper'.tr(),
                suffix: '%',
              ),
              const SizedBox(height: 12),
              _buildDiscountPreview(),
            ],
          ),
          const SizedBox(height: 24),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'admin.global_settings'.tr(),
          style: const TextStyle(
            fontSize: 24,
            color: AppColors.darkTextPrimary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'admin.global_settings_subtitle'.tr(),
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.darkTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String helper,
    String? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.darkTextSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: AppColors.darkTextPrimary),
          // Updates the preview.
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.darkTextPrimary),
            suffixText: suffix,
            suffixStyle: const TextStyle(color: AppColors.darkTextSecondary),
            filled: true,
            fillColor: AppColors.darkSurfaceRaised,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.darkBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.darkBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            helperText: helper,
            helperStyle: const TextStyle(
              fontSize: 11,
              color: AppColors.darkTextDisabled,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        child: _isSaving
            ? const LoadingIcon()
            : Text(
                'admin.save_changes'.tr(),
                style: const TextStyle(fontSize: 16, letterSpacing: 1.5),
              ),
      ),
    );
  }

  Widget _buildDiscountPreview() {
    final quote = _edited?.quoteFor(1);
    if (quote == null || !quote.hasDiscount) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_offer_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'admin.price_after_discount'.tr(),
                  style: const TextStyle(color: AppColors.darkTextSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatEgp(quote.subtotal, decimals: 2)} → '
                  '${formatEgp(quote.total, decimals: 2)} / GB',
                  style: const TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
          Text(
            '-${quote.discountPercent.toStringAsFixed(0)}%',
            style: const TextStyle(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}
