import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_radius.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

ThemeData buildLightTheme() => ThemeData(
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
  textTheme: GoogleFonts.alexandriaTextTheme(
    buildTextTheme(AppColors.lightTextPrimary, AppColors.lightTextSecondary),
  ),
  // ── AppBar ──────────────────────────────────────────────
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.lightSurface,
    foregroundColor: AppColors.lightTextPrimary,
    elevation: 0,
    scrolledUnderElevation: 1,
    shadowColor: const Color(0x1A000000),
    centerTitle: false,
    titleTextStyle: GoogleFonts.alexandria(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
      color: AppColors.darkTextPrimary,
    ),
    iconTheme: const IconThemeData(color: AppColors.lightTextPrimary),
  ),

  // ── Cards ────────────────────────────────────────────────
  cardTheme: CardThemeData(
    color: AppColors.lightSurface,
    shadowColor: const Color(0x1A000000),
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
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
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      textStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelLarge),
    ),
  ),

  // ── Outlined Button ──────────────────────────────────────
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.lightTextPrimary,
      side: const BorderSide(color: AppColors.lightBorder, width: 1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      textStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelLarge),
    ),
  ),

  // ── Text Button ──────────────────────────────────────────
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      textStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelLarge),
    ),
  ),

  // ── Icon Button ──────────────────────────────────────────
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      foregroundColor: AppColors.lightTextSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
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
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.lightBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.lightBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.error),
    ),
  ),

  // ── Chip (genre tags) ────────────────────────────────────
  chipTheme: ChipThemeData(
    backgroundColor: AppColors.lightSurfaceRaised,
    selectedColor: AppColors.primary,
    disabledColor: AppColors.lightBorder,
    labelStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelSmall)
        .copyWith(color: AppColors.lightTextSecondary),
    secondaryLabelStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.labelSmall,
    ).copyWith(color: Colors.white),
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
  tabBarTheme: TabBarThemeData(
    labelColor: AppColors.primary,
    unselectedLabelColor: AppColors.lightTextSecondary,
    indicator: const UnderlineTabIndicator(
      borderSide: BorderSide(color: AppColors.primary, width: 2),
    ),
    indicatorSize: TabBarIndicatorSize.label,
    labelStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelLarge),
    unselectedLabelStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.labelLarge,
    ),
  ),

  // ── Drawer ───────────────────────────────────────────────
  drawerTheme: const DrawerThemeData(
    backgroundColor: AppColors.lightSurface,
    elevation: 8,
  ),

  // ── Dialog ───────────────────────────────────────────────
  dialogTheme: DialogThemeData(
    // material_ui defaults to a lighter 32% scrim; keep the original barrier.
    barrierColor: Colors.black54,
    backgroundColor: AppColors.lightSurface,
    elevation: 8,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    titleTextStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.headlineMedium,
    ).copyWith(color: AppColors.lightTextPrimary),
    contentTextStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.bodyMedium,
    ).copyWith(color: AppColors.lightTextSecondary),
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
    contentTextStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.bodyMedium,
    ).copyWith(color: AppColors.lightBackground),
    actionTextColor: AppColors.accentSoft,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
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
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    textStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.bodySmall)
        .copyWith(color: AppColors.lightSurface),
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
