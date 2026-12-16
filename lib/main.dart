import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/app.dart';
import 'app/env.dart';
import 'dart:js_interop';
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

void main() {
  // Outside the guarded zone, which would hide the error.
  Env.ensureConfigured();
  runZonedGuarded(() async {
    unregisterServiceWorkers();
    WidgetsFlutterBinding.ensureInitialized();
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    // Initialize Easy Localization
    await EasyLocalization.ensureInitialized();
    // setting orientation
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    // Crashlytics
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
        child: const ProviderScope(child: App()),
      ),
    );
  }, (error, stack) {});
}
