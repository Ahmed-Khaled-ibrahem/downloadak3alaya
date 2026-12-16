import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:easy_localization/easy_localization.dart';

/// The translated text to show for an error.
String errorMessage(Object error) => switch (error) {
  AuthFailure(:final message) => message,
  AppException(:final messageKey) => messageKey.tr(),
  _ => 'errors.unexpected'.tr(),
};

/// Runs something the user asked for. If it fails, shows the reason as a toast
/// and returns false.
Future<bool> runAction(
  Future<void> Function() action, {
  String? errorTitle,
}) async {
  try {
    await action();
    return true;
  } on AppException catch (error) {
    final message = errorMessage(error);
    AppToast.error(
      errorTitle ?? message,
      description: errorTitle == null ? null : message,
    );
    return false;
  }
}
