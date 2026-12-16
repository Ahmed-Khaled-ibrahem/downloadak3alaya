import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The [AppColors] that depend on the brightness, already resolved.
class AppPalette {
  const AppPalette._({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
  });

  static const _light = AppPalette._(
    isDark: false,
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textDisabled: AppColors.lightTextDisabled,
  );

  static const _dark = AppPalette._(
    isDark: true,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textDisabled: AppColors.darkTextDisabled,
  );

  final bool isDark;
  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
}

extension AppPaletteExtension on BuildContext {
  AppPalette get palette => Theme.of(this).brightness == Brightness.dark
      ? AppPalette._dark
      : AppPalette._light;
}
