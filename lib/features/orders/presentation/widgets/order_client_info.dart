import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// The phone number of the client, for the admin.
class OrderClientInfo extends ConsumerWidget {
  const OrderClientInfo({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'orders.client_info'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        ref
            .watch(profileByIdProvider(clientId))
            .when(
              data: (profile) => profile != null && profile.hasPhone
                  ? _PhoneRow(phone: profile.phone!)
                  : Text(
                      'orders.no_phone'.tr(),
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
              loading: () => const LoadingIcon(),
              error: (_, _) => const ErrorIcon(),
            ),
      ],
    );
  }
}

class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.phone});

  final String phone;

  Future<void> _openWhatsApp() async {
    var number = phone.replaceAll(RegExp(r'[^\d+]'), '');
    // Numbers without a country code are Egyptian.
    if (!number.startsWith('+')) number = '+20$number';

    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.phone, size: 18, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              phone,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            onPressed: _openWhatsApp,
            icon: SvgPicture.asset(
              'assets/svg/whatsapp.svg',
              width: 28,
              height: 28,
            ),
            tooltip: 'orders.open_whatsapp'.tr(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
