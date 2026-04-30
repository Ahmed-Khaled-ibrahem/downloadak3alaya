import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/helpers/app_toast.dart';
import '../../model/global_variables_model.dart';
import '../../providers/global/global_provider.dart';
import '../../repo/global_repo.dart';
import 'colors.dart';

class GlobalTab extends ConsumerWidget {
  const GlobalTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final globalAsync = ref.watch(globalVariablesProvider);

    return globalAsync.when(
      data: (global) =>
          _GlobalEditForm(
            global: global,
            onSave: (updated) async {
              await GlobalRepository.updateGlobal(updated);
              ref.invalidate(globalVariablesProvider);
              AppToast.success('admin.global_settings_updated'.tr());
            },
          ),
      loading: () =>
      const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      ),
      error: (e, _) =>
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                    Icons.error_outline, color: AdminColors.error, size: 48),
                const SizedBox(height: 16),
                Text(
                  'admin.error_loading_global'.tr(),
                  style: TextStyle(color: AdminColors.textSecondary),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => ref.invalidate(globalVariablesProvider),
                  child: Text('admin.retry'.tr()),
                ),
              ],
            ),
          ),
    );
  }
}

class _GlobalEditForm extends StatefulWidget {
  final GlobalVariablesModel global;
  final Future<void> Function(GlobalVariablesModel) onSave;

  const _GlobalEditForm({required this.global, required this.onSave});

  @override
  State<_GlobalEditForm> createState() => _GlobalEditFormState();
}

class _GlobalEditFormState extends State<_GlobalEditForm> {
  late TextEditingController _pricePerGiGaCtrl;
  late TextEditingController _priceForDeliveryCtrl;
  late TextEditingController _discountPercentageCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _pricePerGiGaCtrl =
        TextEditingController(text: widget.global.pricePerGiGa.toString());
    _priceForDeliveryCtrl =
        TextEditingController(text: widget.global.priceForDelivery.toString());
    _discountPercentageCtrl = TextEditingController(
        text: (widget.global.discountPercentage * 100).toString());
  }

  @override
  void dispose() {
    _pricePerGiGaCtrl.dispose();
    _priceForDeliveryCtrl.dispose();
    _discountPercentageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final pricePerGiGa = int.tryParse(_pricePerGiGaCtrl.text) ?? 0;
    final priceForDelivery = int.tryParse(_priceForDeliveryCtrl.text) ?? 0;
    final discountPercentage = (double.tryParse(_discountPercentageCtrl.text) ??
        0) / 100;

    if (pricePerGiGa < 0 || priceForDelivery < 0 || discountPercentage < 0 ||
        discountPercentage > 1) {
      AppToast.error('admin.valid_values_error'.tr());
      return;
    }

    setState(() => _isSaving = true);

    try {
      final updated = widget.global.copyWith(
        pricePerGiGa: pricePerGiGa,
        priceForDelivery: priceForDelivery,
        discountPercentage: discountPercentage,
      );
      await widget.onSave(updated);
    } catch (e) {
      AppToast.error('admin.failed_update'.tr(args: [e.toString()]));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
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
                controller: _pricePerGiGaCtrl,
                label: 'admin.price_per_gb'.tr(),
                hint: 'admin.price_per_gb_hint'.tr(),
                helper: 'admin.price_per_gb_helper'.tr(),
              ),
              const SizedBox(height: 16),
              _buildNumberField(
                controller: _priceForDeliveryCtrl,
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
                controller: _discountPercentageCtrl,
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
          style: TextStyle(
            fontFamily: 'Bebas Neue',
            fontSize: 24,
            color: AdminColors.textPrimary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'admin.global_settings_subtitle'.tr(),
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 13,
            color: AdminColors.textSecondary,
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
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AdminColors.textPrimary,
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
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontFamily: 'DM Sans',
            color: AdminColors.textPrimary,
          ),
          onChanged: (value) {
            setState(() {

            });
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'DM Sans',
              color: AdminColors.textPrimary,
            ),
            suffixText: suffix,
            suffixStyle: TextStyle(
              fontFamily: 'DM Sans',
              color: AdminColors.textSecondary,
            ),
            filled: true,
            fillColor: AdminColors.surfaceRaised,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
            helperText: helper,
            helperStyle: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 11,
              color: AdminColors.textDisabled,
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
          backgroundColor: AdminColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
        child: _isSaving
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Text(
          'admin.save_changes'.tr(),
          style: TextStyle(
            fontFamily: 'Bebas Neue',
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildDiscountPreview() {
    final pricePerGiGa = int.tryParse(_pricePerGiGaCtrl.text) ?? 0;
    final discountPercentage = (double.tryParse(_discountPercentageCtrl.text) ?? 0) / 100;

    if (pricePerGiGa <= 0 || discountPercentage <= 0) {
      return const SizedBox.shrink();
    }

    final discountedPrice = (pricePerGiGa * (1 - discountPercentage)).round();
    final originalPriceDollars = (pricePerGiGa / 100).toStringAsFixed(2);
    final discountedPriceDollars = (discountedPrice / 100).toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AdminColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.local_offer_rounded, color: AdminColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'admin.price_after_discount'.tr(),
                  style: TextStyle(
                    color: AdminColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$$originalPriceDollars → \$$discountedPriceDollars per GB',
                  style: TextStyle(
                    color: AdminColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '-${(discountPercentage * 100).toInt()}%',
            style: TextStyle(
              color: AdminColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
