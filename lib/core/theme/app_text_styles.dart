import 'package:material_ui/material_ui.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle displayLarge = TextStyle(
    fontSize: 52,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    height: 1.1,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    height: 1.15,
  );

  static const TextStyle displaySmall = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    height: 1.2,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    height: 1.3,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.35,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.6,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.6,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );
}

TextTheme buildTextTheme(Color primary, Color secondary) {
  return TextTheme(
    displayLarge: AppTextStyles.displayLarge.copyWith(color: primary),
    displayMedium: AppTextStyles.displayMedium.copyWith(color: primary),
    displaySmall: AppTextStyles.displaySmall.copyWith(color: primary),

    headlineLarge: AppTextStyles.headlineLarge.copyWith(color: primary),
    headlineMedium: AppTextStyles.headlineMedium.copyWith(color: primary),
    headlineSmall: AppTextStyles.headlineSmall.copyWith(color: primary),

    bodyLarge: AppTextStyles.bodyLarge.copyWith(color: primary),
    bodyMedium: AppTextStyles.bodyMedium.copyWith(color: secondary),
    bodySmall: AppTextStyles.bodySmall.copyWith(color: secondary),

    labelLarge: AppTextStyles.labelLarge.copyWith(color: primary),
    labelMedium: AppTextStyles.labelMedium.copyWith(color: secondary),
    labelSmall: AppTextStyles.labelSmall.copyWith(color: secondary),
  );
}
