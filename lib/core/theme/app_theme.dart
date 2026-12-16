import 'package:downloadak3alaya/core/theme/dark_theme.dart';
import 'package:downloadak3alaya/core/theme/light_theme.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final ThemeData light = buildLightTheme();
  static final ThemeData dark = buildDarkTheme();
}
