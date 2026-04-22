import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../view/admin/items_admin_dashboard.dart';
import '../../view/find/find_screen.dart';
import '../../view/home/home_screen.dart';
import '../../view/favourites/favourites_screen.dart';
import '../../view/splash/splash_screen.dart';
import '../wrapper/app_wrapper.dart';

final _rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(),
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final GlobalKey<NavigatorState> rootKey = ref.watch(
    _rootNavigatorKeyProvider,
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppWrapper(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'splash',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/admin_control',
            name: 'admin_control',
            builder: (context, state) => const ItemsAdminPage(),
          ),
          GoRoute(
            path: '/find',
            name: 'find',
            builder: (context, state) => const FindScreen(),
          ),
          GoRoute(
            path: '/favourites',
            name: 'favourites',
            builder: (context, state) => const FavouritesScreen(),
          ),
        ],
      ),
    ],
  );
});
