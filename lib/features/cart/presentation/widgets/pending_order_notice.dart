import 'package:downloadak3alaya/core/config/contact.dart';
import 'package:downloadak3alaya/core/formatters/phone.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Tells the customer that an order is still pending, and how to reach the
/// shop to cancel it.
class PendingOrderNotice extends StatelessWidget {
  const PendingOrderNotice({super.key, required this.orderId});

  final int orderId;

  void _openWhatsApp() => launchUrl(
    Uri.https('wa.me', '/${whatsAppNumber(shopPhone)}', {
      'text': 'order.pending_whatsapp_message'.tr(args: ['$orderId']),
    }),
  );

  void _call() => launchUrl(Uri(scheme: 'tel', path: shopPhone));

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'order.pending_text'.tr(args: ['$orderId']),
          style: AppTextStyles.bodyMedium.copyWith(
            color: palette.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _openWhatsApp,
          icon: const Icon(Icons.chat_rounded, size: 18),
          label: Text('order.contact_whatsapp'.tr()),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _call,
          icon: const Icon(Icons.phone_rounded, size: 18),
          label: Text('order.call_us'.tr()),
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.textPrimary,
            side: BorderSide(color: palette.border),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
