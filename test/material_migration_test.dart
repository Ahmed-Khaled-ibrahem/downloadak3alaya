import 'package:downloadak3alaya/app/app.dart';
import 'package:downloadak3alaya/app/helpers/app_toast.dart';
import 'package:downloadak3alaya/app/routes/app_router.dart';
import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guards the parts of the flutter/material -> material_ui migration that the
/// analyzer cannot check.
void main() {
  late BuildContext page;

  Future<void> pumpApp(WidgetTester tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Builder(
              builder: (context) {
                page = context;
                return const TextField();
              },
            ),
          ),
        ),
      ],
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translations',
          fallbackLocale: const Locale('ar'),
          startLocale: const Locale('ar'),
          child: ProviderScope(
            overrides: [appRouterProvider.overrideWithValue(router)],
            child: const App(),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('Arabic localizations, theme bridge and dialogs work', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(Directionality.of(page).name, 'rtl');
    expect(MaterialLocalizations.of(page).cancelButtonLabel, 'الإلغاء');
    expect(legacy.MaterialLocalizations.of(page).cancelButtonLabel, 'الإلغاء');
    expect(
      legacy.Theme.of(page).colorScheme.primary,
      Theme.of(page).colorScheme.primary,
    );

    showDatePicker(
      context: page,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialDate: DateTime(2026),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(
      tester.widgetList<ModalBarrier>(find.byType(ModalBarrier)).last.color,
      Colors.black54,
    );
  });

  testWidgets('toasts are shown', (tester) async {
    await pumpApp(tester);
    AppToast.success('toast-title');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('toast-title'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
