import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFE5242E); // cinema red
  static const Color primaryLight = Color(0xFFFF5A5F);
  static const Color primaryDark = Color(0xFFAA0E14);

  static const Color accent = Color(0xFFFFB800); // golden highlight
  static const Color accentSoft = Color(0xFFFFD966);

  // ── Dark Theme Surfaces ──────────────────────────────────
  static const Color darkBackground = Color(0xFF0A0A0F); // near-black
  static const Color darkSurface = Color(0xFF141420); // card/panel base
  static const Color darkSurfaceRaised = Color(0xFF1E1E2E); // elevated cards
  static const Color darkBorder = Color(0xFF2A2A3E);
  static const Color darkOverlay = Color(0xFF1A1A28);

  // ── Light Theme Surfaces ─────────────────────────────────
  static const Color lightBackground = Color(0xFFF5F5FA); // soft off-white
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceRaised = Color(0xFFEEEEF8);
  static const Color lightBorder = Color(0xFFDDDDEE);
  static const Color lightOverlay = Color(0xFFE8E8F5);

  // ── Text – Dark Theme ────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF0F0F8);
  static const Color darkTextSecondary = Color(0xFFAAAAAE);
  static const Color darkTextDisabled = Color(0xFF55555E);

  // ── Text – Light Theme ───────────────────────────────────
  static const Color lightTextPrimary = Color(0xFF0E0E18);
  static const Color lightTextSecondary = Color(0xFF5A5A72);
  static const Color lightTextDisabled = Color(0xFFAAAAAE);

  // ── Semantic Colors (shared) ─────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Genre / Tag Chip Colors ──────────────────────────────
  static const Color tagAction = Color(0xFFE5242E);
  static const Color tagDrama = Color(0xFF7C3AED);
  static const Color tagComedy = Color(0xFFF59E0B);
  static const Color tagHorror = Color(0xFF1E1E2E);
  static const Color tagSciFi = Color(0xFF0EA5E9);
  static const Color tagRomance = Color(0xFFEC4899);
  static const Color tagThriller = Color(0xFF374151);

  // ── Rating Stars ────────────────────────────────────────
  static const Color ratingStar = Color(0xFFFFB800);
  static const Color ratingEmpty = Color(0xFF3A3A4E);

  // ── Gradients ────────────────────────────────────────────
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xE60A0A0F)],
    stops: [0.4, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC0A0A0F)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primaryDark],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, primaryLight],
  );
}

class AppTextStyles {
  AppTextStyles._();

  static const String _displayFont = 'Bebas Neue'; // bold titles
  static const String _bodyFont = 'DM Sans'; // clean body copy

  static const TextStyle displayLarge = TextStyle(
    fontFamily: _displayFont,
    fontSize: 52,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    height: 1.1,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: _displayFont,
    fontSize: 38,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    height: 1.15,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: _displayFont,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    height: 1.2,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    height: 1.3,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.35,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.6,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.6,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );
}


class AppTheme {
  AppTheme._();

  static const double _radiusSm = 8.0;
  static const double _radiusMd = 12.0;
  static const double _radiusLg = 18.0;
  static const double _radiusXl = 24.0;

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      primaryContainer: AppColors.primaryDark,
      onPrimary: Colors.white,
      onPrimaryContainer: AppColors.primaryLight,

      secondary: AppColors.accent,
      secondaryContainer: Color(0xFF3A2E00),
      onSecondary: Colors.black,
      onSecondaryContainer: AppColors.accentSoft,

      surface: AppColors.darkSurface,
      surfaceContainerHighest: AppColors.darkSurfaceRaised,
      onSurface: AppColors.darkTextPrimary,
      onSurfaceVariant: AppColors.darkTextSecondary,

      error: AppColors.error,
      onError: Colors.white,

      outline: AppColors.darkBorder,
      outlineVariant: Color(0xFF1E1E30),

      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: AppColors.lightSurface,
      onInverseSurface: AppColors.lightTextPrimary,
    ),

    scaffoldBackgroundColor: AppColors.darkBackground,

    // ── Typography ──────────────────────────────────────────
    textTheme: _buildTextTheme(
      AppColors.darkTextPrimary,
      AppColors.darkTextSecondary,
    ),
    fontFamily: 'DM Sans',
    fontFamilyFallback: ['NotoArabic'],

    // ── AppBar ──────────────────────────────────────────────
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      foregroundColor: AppColors.darkTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Bebas Neue',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: AppColors.darkTextPrimary,
      ),
      iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
    ),

    // ── Cards ────────────────────────────────────────────────
    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      shadowColor: Colors.black,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusMd),
        side: const BorderSide(color: AppColors.darkBorder, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),

    // ── Elevated Button ──────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shadowColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),

    // ── Outlined Button ──────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkTextPrimary,
        side: const BorderSide(color: AppColors.darkBorder, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),

    // ── Text Button ──────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),

    // ── Icon Button ──────────────────────────────────────────
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.darkTextSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
      ),
    ),

    // ── Input / Search Field ─────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      hintStyle: const TextStyle(color: AppColors.darkTextDisabled),
      labelStyle: const TextStyle(color: AppColors.darkTextSecondary),
      prefixIconColor: AppColors.darkTextSecondary,
      suffixIconColor: AppColors.darkTextSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),

    // ── Chip (genre tags) ────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.darkSurfaceRaised,
      selectedColor: AppColors.primary,
      disabledColor: AppColors.darkBorder,
      labelStyle: AppTextStyles.labelSmall.copyWith(
        color: AppColors.darkTextSecondary,
      ),
      secondaryLabelStyle: AppTextStyles.labelSmall.copyWith(
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.darkBorder, width: 0.5),
      ),
    ),

    // ── Bottom Navigation Bar ────────────────────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.darkTextDisabled,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),

    // ── Navigation Rail (web sidebar) ───────────────────────
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.darkSurface,
      selectedIconTheme: IconThemeData(color: AppColors.primary),
      unselectedIconTheme: IconThemeData(color: AppColors.darkTextDisabled),
      selectedLabelTextStyle: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: TextStyle(color: AppColors.darkTextDisabled),
      indicatorColor: Color(0x22E5242E),
    ),

    // ── Tab Bar ──────────────────────────────────────────────
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.darkTextSecondary,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: AppTextStyles.labelLarge,
      unselectedLabelStyle: AppTextStyles.labelLarge,
    ),

    // ── Drawer ───────────────────────────────────────────────
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.darkSurface,
      scrimColor: Color(0xAA000000),
      elevation: 16,
    ),

    // ── Dialog ───────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkSurfaceRaised,
      elevation: 24,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusLg),
      ),
      titleTextStyle: AppTextStyles.headlineMedium.copyWith(
        color: AppColors.darkTextPrimary,
      ),
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.darkTextSecondary,
      ),
    ),

    // ── Bottom Sheet ─────────────────────────────────────────
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSurface,
      modalBackgroundColor: AppColors.darkSurface,
      dragHandleColor: AppColors.darkBorder,
      showDragHandle: true,
      elevation: 16,
    ),

    // ── Snack Bar / Toast ────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.darkSurfaceRaised,
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.darkTextPrimary,
      ),
      actionTextColor: AppColors.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        side: const BorderSide(color: AppColors.darkBorder, width: 0.5),
      ),
    ),

    // ── Divider ──────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: AppColors.darkBorder,
      thickness: 0.5,
      space: 1,
    ),

    // ── Slider (volume / seek bar) ───────────────────────────
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.darkBorder,
      thumbColor: AppColors.primary,
      overlayColor: Color(0x22E5242E),
      trackHeight: 3,
    ),

    // ── Progress Indicator ───────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.darkBorder,
      circularTrackColor: AppColors.darkBorder,
    ),

    // ── Tooltip ──────────────────────────────────────────────
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceRaised,
        borderRadius: BorderRadius.circular(_radiusSm),
        border: Border.all(color: AppColors.darkBorder, width: 0.5),
      ),
      textStyle: AppTextStyles.bodySmall.copyWith(
        color: AppColors.darkTextPrimary,
      ),
    ),

    // ── Scrollbar ────────────────────────────────────────────
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.darkBorder),
      trackColor: WidgetStateProperty.all(Colors.transparent),
      radius: const Radius.circular(4),
      thickness: WidgetStateProperty.all(4),
    ),

    // ── Switch / Toggle ──────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.darkTextDisabled,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary.withValues(alpha: 0.4)
            : AppColors.darkBorder,
      ),
    ),

    // ── Checkbox ─────────────────────────────────────────────
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : Colors.transparent,
      ),
      checkColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: AppColors.darkBorder, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // ── Color Scheme ────────────────────────────────────────
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      primaryContainer: Color(0xFFFFDAD9),
      onPrimary: Colors.white,
      onPrimaryContainer: AppColors.primaryDark,

      secondary: AppColors.accent,
      secondaryContainer: Color(0xFFFFF3CD),
      onSecondary: Colors.black,
      onSecondaryContainer: Color(0xFF5A3C00),

      surface: AppColors.lightSurface,
      surfaceContainerHighest: AppColors.lightSurfaceRaised,
      onSurface: AppColors.lightTextPrimary,
      onSurfaceVariant: AppColors.lightTextSecondary,

      error: AppColors.error,
      onError: Colors.white,

      outline: AppColors.lightBorder,
      outlineVariant: Color(0xFFEEEEF8),

      shadow: Color(0x1A000000),
      scrim: Color(0x80000000),
      inverseSurface: AppColors.darkSurface,
      onInverseSurface: AppColors.darkTextPrimary,
    ),

    scaffoldBackgroundColor: AppColors.lightBackground,

    // ── Typography ──────────────────────────────────────────
    textTheme: _buildTextTheme(
      AppColors.lightTextPrimary,
      AppColors.lightTextSecondary,
    ),
    fontFamily: 'DM Sans',
    fontFamilyFallback: ['NotoArabic'],
    // ── AppBar ──────────────────────────────────────────────
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.lightSurface,
      foregroundColor: AppColors.lightTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Color(0x1A000000),
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Bebas Neue',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: AppColors.lightTextPrimary,
      ),
      iconTheme: IconThemeData(color: AppColors.lightTextPrimary),
    ),

    // ── Cards ────────────────────────────────────────────────
    cardTheme: CardThemeData(
      color: AppColors.lightSurface,
      shadowColor: Color(0x1A000000),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusMd),
        side: const BorderSide(color: AppColors.lightBorder, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),

    // ── Elevated Button ──────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shadowColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),

    // ── Outlined Button ──────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.lightTextPrimary,
        side: const BorderSide(color: AppColors.lightBorder, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),

    // ── Text Button ──────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),

    // ── Icon Button ──────────────────────────────────────────
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.lightTextSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSm),
        ),
      ),
    ),

    // ── Input / Search Field ─────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightSurface,
      hintStyle: const TextStyle(color: AppColors.lightTextDisabled),
      labelStyle: const TextStyle(color: AppColors.lightTextSecondary),
      prefixIconColor: AppColors.lightTextSecondary,
      suffixIconColor: AppColors.lightTextSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),

    // ── Chip (genre tags) ────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.lightSurfaceRaised,
      selectedColor: AppColors.primary,
      disabledColor: AppColors.lightBorder,
      labelStyle: AppTextStyles.labelSmall.copyWith(
        color: AppColors.lightTextSecondary,
      ),
      secondaryLabelStyle: AppTextStyles.labelSmall.copyWith(
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.lightBorder, width: 0.5),
      ),
    ),

    // ── Bottom Navigation Bar ────────────────────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightSurface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.lightTextDisabled,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),

    // ── Navigation Rail (web sidebar) ───────────────────────
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.lightSurface,
      selectedIconTheme: IconThemeData(color: AppColors.primary),
      unselectedIconTheme: IconThemeData(color: AppColors.lightTextDisabled),
      selectedLabelTextStyle: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: TextStyle(color: AppColors.lightTextDisabled),
      indicatorColor: Color(0x22E5242E),
    ),

    // ── Tab Bar ──────────────────────────────────────────────
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.lightTextSecondary,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: AppTextStyles.labelLarge,
      unselectedLabelStyle: AppTextStyles.labelLarge,
    ),

    // ── Drawer ───────────────────────────────────────────────
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.lightSurface,
      elevation: 8,
    ),

    // ── Dialog ───────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.lightSurface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusLg),
      ),
      titleTextStyle: AppTextStyles.headlineMedium.copyWith(
        color: AppColors.lightTextPrimary,
      ),
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.lightTextSecondary,
      ),
    ),

    // ── Bottom Sheet ─────────────────────────────────────────
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.lightSurface,
      modalBackgroundColor: AppColors.lightSurface,
      dragHandleColor: AppColors.lightBorder,
      showDragHandle: true,
      elevation: 8,
    ),

    // ── Snack Bar / Toast ────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.lightTextPrimary,
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.lightBackground,
      ),
      actionTextColor: AppColors.accentSoft,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusSm),
      ),
    ),

    // ── Divider ──────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: AppColors.lightBorder,
      thickness: 0.5,
      space: 1,
    ),

    // ── Slider ──────────────────────────────────────────────
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.lightBorder,
      thumbColor: AppColors.primary,
      overlayColor: Color(0x22E5242E),
      trackHeight: 3,
    ),

    // ── Progress Indicator ───────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.lightBorder,
      circularTrackColor: AppColors.lightBorder,
    ),

    // ── Tooltip ──────────────────────────────────────────────
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.lightTextPrimary,
        borderRadius: BorderRadius.circular(_radiusSm),
      ),
      textStyle: AppTextStyles.bodySmall.copyWith(
        color: AppColors.lightSurface,
      ),
    ),

    // ── Scrollbar ────────────────────────────────────────────
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.lightBorder),
      trackColor: WidgetStateProperty.all(Colors.transparent),
      radius: const Radius.circular(4),
      thickness: WidgetStateProperty.all(4),
    ),

    // ── Switch / Toggle ──────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.lightTextDisabled,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary.withValues(alpha: 0.3)
            : AppColors.lightBorder,
      ),
    ),

    // ── Checkbox ─────────────────────────────────────────────
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : Colors.transparent,
      ),
      checkColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: AppColors.lightBorder, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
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
}

