import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_radius.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

ThemeData buildDarkTheme() => ThemeData(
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
  textTheme: GoogleFonts.alexandriaTextTheme(
    buildTextTheme(AppColors.darkTextPrimary, AppColors.darkTextSecondary),
  ),

  // ── AppBar ──────────────────────────────────────────────
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.darkBackground,
    foregroundColor: AppColors.darkTextPrimary,
    elevation: 0,
    scrolledUnderElevation: 1,
    shadowColor: Colors.black,
    centerTitle: false,
    titleTextStyle: GoogleFonts.alexandria(
      fontSize: 22,
      fontWeight: FontWeight.w900,
      letterSpacing: 1.5,
      color: AppColors.darkTextPrimary,
    ),
    iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
  ),

  // ── Cards ────────────────────────────────────────────────
  cardTheme: CardThemeData(
    color: AppColors.darkSurface,
    shadowColor: Colors.black,
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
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
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      textStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelLarge),
    ),
  ),

  // ── Outlined Button ──────────────────────────────────────
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.darkTextPrimary,
      side: const BorderSide(color: AppColors.darkBorder, width: 1),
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
      foregroundColor: AppColors.darkTextSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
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
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.darkBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.darkBorder),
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
    backgroundColor: AppColors.darkSurfaceRaised,
    selectedColor: AppColors.primary,
    disabledColor: AppColors.darkBorder,
    labelStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.labelSmall)
        .copyWith(color: AppColors.darkTextSecondary),
    secondaryLabelStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.labelSmall,
    ).copyWith(color: Colors.white),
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
  tabBarTheme: TabBarThemeData(
    labelColor: AppColors.primary,
    unselectedLabelColor: AppColors.darkTextSecondary,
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
    backgroundColor: AppColors.darkSurface,
    scrimColor: Color(0xAA000000),
    elevation: 16,
  ),

  // ── Dialog ───────────────────────────────────────────────
  dialogTheme: DialogThemeData(
    // material_ui defaults to a lighter 32% scrim; keep the original barrier.
    barrierColor: Colors.black54,
    backgroundColor: AppColors.darkSurfaceRaised,
    elevation: 24,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    titleTextStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.headlineMedium,
    ).copyWith(color: AppColors.darkTextPrimary),
    contentTextStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.bodyMedium,
    ).copyWith(color: AppColors.darkTextSecondary),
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
    contentTextStyle: GoogleFonts.alexandria(
      textStyle: AppTextStyles.bodyMedium,
    ).copyWith(color: AppColors.darkTextPrimary),
    actionTextColor: AppColors.primary,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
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
      borderRadius: BorderRadius.circular(AppRadius.sm),
      border: Border.all(color: AppColors.darkBorder, width: 0.5),
    ),
    textStyle: GoogleFonts.alexandria(textStyle: AppTextStyles.bodySmall)
        .copyWith(color: AppColors.darkTextPrimary),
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
