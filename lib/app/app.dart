import 'package:downloadak3alaya/app/routes/app_router.dart';
import 'package:downloadak3alaya/app/theme/app_theme.dart';
import 'package:downloadak3alaya/app/theme/theme_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final GoRouter router = ref.watch(appRouterProvider);
    final isArabic = context.locale.languageCode == 'ar';

    return ToastificationWrapper(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'app.title'.tr(),
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: [
          // easy_localization still provides the legacy flutter/material
          // delegates, so the material_ui ones have to be added explicitly.
          ...context.localizationDelegates,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        routerConfig: router,
        // Exposes the app theme to packages that still use
        // flutter/material (toastification). Remove once they migrate.
        // ignore: deprecated_member_use
        builder: (context, child) => MaterialUiCompatibilityBridge(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
