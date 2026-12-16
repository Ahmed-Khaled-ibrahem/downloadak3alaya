import 'package:material_ui/material_ui.dart';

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

  // ── Light Theme Surfaces ─────────────────────────────────
  static const Color lightBackground = Color(0xFFF5F5FA); // soft off-white
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceRaised = Color(0xFFEEEEF8);
  static const Color lightBorder = Color(0xFFDDDDEE);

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

  // ── Rating Stars ────────────────────────────────────────
  static const Color ratingStar = Color(0xFFFFB800);

  // ── Gradients ────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primaryDark],
  );
}
