import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/app.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      await Supabase.initialize(
        url: 'https://emhyndeyhocmnpjxewpf.supabase.co',
        anonKey: 'sb_publishable_sNo4aKPpy4dBnaoqAs6DSg_16IFQXX2',
      );
      // http://192.168.1.83:8080
      // Initialize Easy Localization
      await EasyLocalization.ensureInitialized();
      // setting orientation
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      // Crashlytics
      FlutterError.onError = (FlutterErrorDetails details) {
        debugPrint('^^^ Uncaught error: $details');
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
    },

    (error, stack) {
      debugPrint('@@@ Uncaught async error: $error');
      debugPrint(stack.toString());
    },
  );
}
