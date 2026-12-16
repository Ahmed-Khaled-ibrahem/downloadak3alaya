import 'package:easy_localization/easy_localization.dart';

String? validateName(String? val) {
  if (val == null || val.isEmpty) {
    return 'auth.name_required'.tr();
  }
  if (val.length < 3) {
    return 'auth.name_too_short'.tr();
  }
  if (val.length > 50) {
    return 'auth.name_too_long'.tr();
  }
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'auth.email_required'.tr();
  }

  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  if (!emailRegex.hasMatch(value)) {
    return 'auth.email_invalid'.tr();
  }

  return null;
}

String? validateEgyptianPhone(String? value) {
  if (value == null || value.isEmpty) {
    return 'auth.phone_required'.tr();
  }

  final phone = value.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');

  final egyptianRegex = RegExp(r'^(010|011|012|015)[0-9]{8}$');

  if (!egyptianRegex.hasMatch(phone)) {
    return 'auth.phone_invalid'.tr();
  }

  return null;
}

String? validatePassword(String? val) {
  if (val == null || val.isEmpty) {
    return 'auth.password_required'.tr();
  }
  if (val.length < 6) {
    return 'auth.password_min_length'.tr();
  }
  return null;
}

String? validateConfirmPassword(String? val, String password) {
  if (val == null || val.isEmpty) {
    return 'auth.password_required'.tr();
  }

  if (val.length < 6) {
    return 'auth.password_min_length'.tr();
  }

  if (val != password) {
    return 'auth.passwords_dont_match'.tr();
  }

  return null;
}
