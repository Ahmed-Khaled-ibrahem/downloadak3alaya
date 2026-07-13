import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/profile_model.dart';
import '../../providers/profile/profile_provider.dart';
import '../../view/admin/items_admin_dashboard.dart';
import '../../view/find/find_screen.dart';
import '../../view/home/home_screen.dart';
import '../../view/favourites/favourites_screen.dart';
import '../../view/orders/orders_history_screen.dart';
import '../../view/splash/splash_screen.dart';
import '../../view/static_pages/static_pages.dart';
import '../wrapper/app_wrapper.dart';

final _rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(),
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final GlobalKey<NavigatorState> rootKey = ref.watch(
    _rootNavigatorKeyProvider,
  );

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/',
    redirect: (context, state) {
      final isGoingToAdmin = state.matchedLocation.startsWith('/admin_control');
      if (!isGoingToAdmin) return null;

      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return '/home';

      // Use read instead of watch to avoid recreating the router
      final profileAsync = ref.read(profileProvider);

      return profileAsync.when(
        data: (profile) {
          if (profile?.role == UserRole.admin) return null;
          return '/home';
        },
        loading: () => null, // Allow it to stay on page while loading if already there
        error: (_, __) => '/home',
      );
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppWrapper(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'splash',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const SplashScreen()),
            // builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const HomeScreen()),
            // builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/admin_control',
            name: 'admin_control',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const AdminPage()),
            // builder: (context, state) => const ItemsAdminPage(),
          ),
          GoRoute(
            path: '/find',
            name: 'find',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const FindScreen()),
            // builder: (context, state) => const FindScreen(),
          ),
          GoRoute(
            path: '/favourites',
            name: 'favourites',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const FavouritesScreen()),
            // builder: (context, state) => const FavouritesScreen(),
          ),
          GoRoute(
            path: '/orders',
            name: 'orders',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const OrdersHistoryScreen()),
          ),
          GoRoute(
            path: '/privacy',
            name: 'privacy',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const PrivacyScreen()),
          ),
          GoRoute(
            path: '/terms',
            name: 'terms',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const TermsScreen()),
          ),
          GoRoute(
            path: '/faq',
            name: 'faq',
            pageBuilder: (context, state) =>
                _fadePage(state: state, child: const FAQScreen()),
          ),
        ],
      ),
    ],
  );

  // Listen to profile changes and refresh the router when data is available
  ref.listen(profileProvider, (previous, next) {
    if (next is AsyncData) {
      router.refresh();
    }
  });

  return router;
});

// Define this once somewhere in your router file
CustomTransitionPage<void> _fadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 400),
    reverseTransitionDuration: const Duration(milliseconds: 400),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(curved),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}
