import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Tells `web/index.html` to take away its loading screen, once the app can
/// really be read.
///
/// The first frame is too early: it is empty until the translations are there,
/// and Arabic is drawn as empty boxes until its font is.
class StartAnnouncer extends StatefulWidget {
  const StartAnnouncer({super.key, required this.child});

  final Widget child;

  @override
  State<StartAnnouncer> createState() => _StartAnnouncerState();
}

class _StartAnnouncerState extends State<StartAnnouncer> {
  @override
  void initState() {
    super.initState();
    // Most fonts are there already: see app_fonts.dart. This waits for any other
    // that the first page asks for.
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  Future<void> _announce() async {
    try {
      await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Without its font the app still works.
    }
    // The frame that uses the fonts.
    WidgetsBinding.instance.scheduleFrame();
    await WidgetsBinding.instance.endOfFrame;
    web.window.dispatchEvent(web.Event('app-ready'));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
