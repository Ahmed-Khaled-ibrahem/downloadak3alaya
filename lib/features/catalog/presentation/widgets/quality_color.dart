import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Green for high, orange for medium and red for low resolutions.
Color qualityColor(String quality) {
  if (quality.contains('1080') || quality.contains('720')) {
    return AppColors.success;
  }
  if (quality.contains('480')) return AppColors.warning;
  if (quality.contains('360')) return AppColors.error;
  return AppColors.accent;
}
