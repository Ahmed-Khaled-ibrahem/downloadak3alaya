import 'package:downloadak3alaya/app/routes/app_router.dart';
import 'package:downloadak3alaya/app/theme/app_theme.dart';
import 'package:downloadak3alaya/app/theme/theme_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

// final appDomain = 'https://wheat-magpie-657659.hostingersite.com/';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final GoRouter router = ref.watch(appRouterProvider);

    return ToastificationWrapper(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Downloadak 3alaya',
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        // themeMode: themeMode,
        themeMode: ThemeMode.light,
        routerConfig: router,
      ),
    );
  }
}
