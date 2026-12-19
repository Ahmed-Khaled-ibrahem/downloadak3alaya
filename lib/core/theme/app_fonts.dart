import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the fonts of the first page from `assets/fonts`.
///
/// Done before the first frame. Otherwise the page is drawn without them, and
/// again for every font that arrives, and Flutter downloads another Arabic font
/// in the meantime.
Future<void> loadAppFonts() async {
  try {
    await GoogleFonts.pendingFonts([
      for (final weight in const [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
        FontWeight.w900,
      ])
        GoogleFonts.alexandria(fontWeight: weight),
      GoogleFonts.zain(fontWeight: FontWeight.w800),
      GoogleFonts.cairoPlay(fontWeight: FontWeight.w700),
    ]).timeout(const Duration(seconds: 3));
  } catch (_) {
    // Without its fonts the app still works.
  }
}
