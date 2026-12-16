import 'package:downloadak3alaya/model/profile_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/profile/profile_provider.dart';

class AdminBar extends ConsumerWidget {
  const AdminBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(myProfileProvider);

    return profile.when(
      data: (p) {
        if (p != null && p.role == UserRole.admin) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

            decoration: BoxDecoration(color: Colors.black),
            child: Row(
              children: [
                Text(
                  "Admin Dashboard",
                  style: const TextStyle(color: Colors.white),
                ),
                const Spacer(),
                OutlinedButton(
                  onPressed: () {
                    context.goNamed('admin_control');
                  },
                  child: const Text(
                    'Navigate',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox.shrink();
      },
      error: (e, s) {
        return SizedBox.shrink();
      },
      loading: () {
        return SizedBox.shrink();
      },
    );
  }
}
