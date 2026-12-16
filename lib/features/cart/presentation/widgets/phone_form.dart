import 'package:downloadak3alaya/core/formatters/validators.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Saves the phone number that an order needs to the profile.
class PhoneForm extends ConsumerStatefulWidget {
  const PhoneForm({super.key});

  @override
  ConsumerState<PhoneForm> createState() => _PhoneFormState();
}

class _PhoneFormState extends ConsumerState<PhoneForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final saved = await runAction(
      () => ref
          .read(myProfileProvider.notifier)
          .save(phone: _phoneController.text.trim()),
      errorTitle: 'order.phone_save_failed'.tr(),
    );
    if (saved) AppToast.success('order.phone_saved'.tr());
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(
                alpha: palette.isDark ? 0.1 : 0.05,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.orange, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'order.phone_required_message'.tr(),
                    style: TextStyle(
                      color: palette.isDark
                          ? Colors.orange
                          : Colors.orange[800],
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'order.phone_number'.tr(),
            style: AppTextStyles.labelLarge.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _phoneController,
            validator: validateEgyptianPhone,
            keyboardType: TextInputType.phone,
            style: TextStyle(color: palette.textPrimary),
            decoration: InputDecoration(
              hintText: 'order.phone_hint'.tr(),
              hintStyle: TextStyle(
                color: palette.textSecondary.withValues(alpha: 0.5),
              ),
              prefixIcon: Icon(Icons.phone, color: palette.textSecondary),
              filled: true,
              fillColor: palette.textPrimary.withValues(alpha: 0.03),
              border: border(palette.border),
              enabledBorder: border(palette.border),
              focusedBorder: border(Colors.green, 1.5),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving ? const LoadingIcon() : const Icon(Icons.save),
            label: Text('order.save_continue'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}
