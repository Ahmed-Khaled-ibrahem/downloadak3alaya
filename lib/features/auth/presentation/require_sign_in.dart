import 'package:downloadak3alaya/features/auth/presentation/login_dialog.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// True when somebody is signed in. Opens the login dialog otherwise.
bool requireSignIn(BuildContext context, WidgetRef ref) {
  if (ref.read(currentUserIdProvider) != null) return true;
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    pageBuilder: (_, _, _) => const LoginDialog(),
  );
  return false;
}
