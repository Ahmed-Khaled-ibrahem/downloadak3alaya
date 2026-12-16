import 'package:downloadak3alaya/core/shell/static_pages.dart';
import 'package:downloadak3alaya/features/admin/presentation/admin_page.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/cart_details_screen.dart';
import 'package:downloadak3alaya/features/catalog/presentation/find/find_screen.dart';
import 'package:downloadak3alaya/features/catalog/presentation/home/home_screen.dart';
import 'package:downloadak3alaya/features/favourites/presentation/favourites_screen.dart';
import 'package:downloadak3alaya/features/orders/presentation/order_items_screen.dart';
import 'package:downloadak3alaya/features/orders/presentation/orders_history_screen.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(),
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final GlobalKey<NavigatorState> rootKey = ref.watch(
    _rootNavigatorKeyProvider,
  );

  // The cart is pushed on top of the current page, so that Back returns there.
  // Without this option the address bar would not show it.
  GoRouter.optionURLReflectsImperativeAPIs = true;

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    redirect: (context, state) {
      final isGoingToAdmin = state.matchedLocation.startsWith('/admin_control');
      if (!isGoingToAdmin) return null;

      if (ref.read(currentUserIdProvider) == null) return '/home';

      final profileAsync = ref.read(myProfileProvider);

      return profileAsync.when(
        data: (profile) {
          if (profile?.isAdmin ?? false) return null;
          return '/home';
        },
        loading: () => null,
        error: (_, _) => '/home',
      );
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(
        path: '/home',
        name: 'home',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const HomeScreen()),
      ),
      GoRoute(
        path: '/admin_control',
        name: 'admin_control',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const AdminPage()),
      ),
      GoRoute(
        path: '/find',
        name: 'find',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const FindScreen()),
      ),
      GoRoute(
        path: '/favourites',
        name: 'favourites',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const FavouritesScreen()),
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const CartDetailsScreen()),
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        pageBuilder: (context, state) => _fadePage(
          context,
          state: state,
          child: const OrdersHistoryScreen(),
        ),
      ),
      GoRoute(
        path: r'/orders/:orderId(\d+)/items',
        name: 'order_items',
        pageBuilder: (context, state) => _fadePage(
          context,
          state: state,
          child: OrderItemsScreen(
            orderId: int.parse(state.pathParameters['orderId']!),
          ),
        ),
      ),
      GoRoute(
        path: '/privacy',
        name: 'privacy',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const PrivacyScreen()),
      ),
      GoRoute(
        path: '/terms',
        name: 'terms',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const TermsScreen()),
      ),
      GoRoute(
        path: '/faq',
        name: 'faq',
        pageBuilder: (context, state) =>
            _fadePage(context, state: state, child: const FAQScreen()),
      ),
    ],
  );

  // Listen to profile changes and refresh the router when data is available
  ref.listen(myProfileProvider, (previous, next) {
    if (next is AsyncData) {
      router.refresh();
    }
  });

  return router;
});

CustomTransitionPage<void> _fadePage(
  BuildContext context, {
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    // A new key per language, because texts are translated only when a widget
    // is built.
    key: ValueKey((state.pageKey.value, context.locale)),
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
