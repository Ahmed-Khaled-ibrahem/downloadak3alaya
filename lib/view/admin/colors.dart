import 'package:flutter/cupertino.dart';

class AdminColors {
  static const primary = Color(0xFFE5242E);
  static const primaryLight = Color(0xFFFF5A5F);
  static const primaryDark = Color(0xFFAA0E14);
  static const accent = Color(0xFFFFB800);
  static const accentSoft = Color(0xFFFFD966);

  static const bg = Color(0xFF0A0A0F);
  static const surface = Color(0xFF141420);
  static const surfaceRaised = Color(0xFF1E1E2E);
  static const border = Color(0xFF2A2A3E);
  static const overlay = Color(0xFF1A1A28);

  static const textPrimary = Color(0xFFF0F0F8);
  static const textSecondary = Color(0xFFAAAAAE);
  static const textDisabled = Color(0xFF55555E);

  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);

  static const ratingStar = Color(0xFFFFB800);

  static const LinearGradient primaryGrad = LinearGradient(
    colors: [primaryLight, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}