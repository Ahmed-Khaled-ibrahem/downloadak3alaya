import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AdminBar extends ConsumerWidget {
  const AdminBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myProfileProvider);

    return profile.when(
      data: (p) {
        if (p?.isAdmin ?? false) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

            decoration: const BoxDecoration(color: Colors.black),
            child: Row(
              children: [
                Text(
                  'admin.dashboard'.tr(),
                  style: const TextStyle(color: Colors.white),
                ),
                const Spacer(),
                OutlinedButton(
                  onPressed: () {
                    context.goNamed('admin_control');
                  },
                  child: Text(
                    'admin.open'.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
      error: (e, s) {
        return const SizedBox.shrink();
      },
      loading: () {
        return const SizedBox.shrink();
      },
    );
  }
}
