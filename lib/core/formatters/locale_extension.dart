import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

extension LocaleExtension on BuildContext {
  bool get isArabic => locale.languageCode == 'ar';
}
