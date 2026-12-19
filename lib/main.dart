import 'dart:async';
import 'dart:js_interop';

import 'package:downloadak3alaya/app.dart';
import 'package:downloadak3alaya/core/config/env.dart';
import 'package:downloadak3alaya/core/errors/retry_policy.dart';
import 'package:downloadak3alaya/core/theme/app_fonts.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

Future<void> unregisterServiceWorkers() async {
  try {
    final serviceWorker = web.window.navigator.serviceWorker;
    final registrations = await serviceWorker.getRegistrations().toDart;
    for (final registration in registrations.toDart) {
      await (registration).unregister().toDart;
    }
  } catch (e) {
    // No-op: service worker API unavailable or already unregistered
  }
}

/// Shows the message with the retry button of `web/index.html`, which does not
/// need anything of the app to work.
void showStartFailure() =>
    web.window.dispatchEvent(web.Event('app-start-failed'));

void main() {
  // Outside the guarded zone, which would hide the error.
  Env.ensureConfigured();
  runZonedGuarded(
    () async {
      unregisterServiceWorkers();
      WidgetsFlutterBinding.ensureInitialized();
      final fonts = loadAppFonts();
      try {
        await initializeSupabase();
        await EasyLocalization.ensureInitialized();
      } catch (error, stack) {
        debugPrint('Could not start: $error\n$stack');
        showStartFailure();
        return;
      }
      await fonts;
      // setting orientation
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.dumpErrorToConsole(details);
      };

      ErrorWidget.builder = (FlutterErrorDetails details) {
        return const Text('Error');
      };

      runApp(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translations',
          fallbackLocale: const Locale('ar'),
          startLocale: const Locale('ar'),
          // The translations did not load.
          errorWidget: (_) {
            showStartFailure();
            return const SizedBox.shrink();
          },
          child: const ProviderScope(retry: retryPolicy, child: App()),
        ),
      );
    },
    (error, stack) {
      debugPrint('Uncaught error: $error\n$stack');
    },
  );
}
