import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_theme.dart';
import 'package:downloadak3alaya/core/widgets/auto_direction_text.dart';
import 'package:downloadak3alaya/features/admin/data/catalog_stats_repository.dart';
import 'package:downloadak3alaya/features/admin/data/withdrawals_repository.dart';
import 'package:downloadak3alaya/features/admin/presentation/admin_page.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/item_form_dialog.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/cart/data/cart_repository.dart';
import 'package:downloadak3alaya/features/cart/data/pricing_settings_repository.dart';
import 'package:downloadak3alaya/features/cart/presentation/cart_details_screen.dart';
import 'package:downloadak3alaya/features/cart/presentation/cart_summary_dialog.dart';
import 'package:downloadak3alaya/features/cart/presentation/confirm_order_dialog.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/find/find_screen.dart';
import 'package:downloadak3alaya/features/catalog/presentation/home/hero_section.dart';
import 'package:downloadak3alaya/features/catalog/presentation/home/item_carousel.dart';
import 'package:downloadak3alaya/features/catalog/presentation/item_details/item_details_dialog.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/item_card.dart';
import 'package:downloadak3alaya/features/favourites/data/favourites_repository.dart';
import 'package:downloadak3alaya/features/favourites/presentation/favourites_screen.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/order_details_dialog.dart';
import 'package:downloadak3alaya/features/orders/presentation/order_items_screen.dart';
import 'package:downloadak3alaya/features/orders/presentation/orders_history_screen.dart';
import 'package:downloadak3alaya/features/profile/data/profiles_repository.dart';
import 'package:downloadak3alaya/features/profile/presentation/profile_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'package:video_player/video_player.dart';

import '../support/fakes.dart';

/// Renders the screens with fake repositories, on a phone and on a desktop.
void main() {
  late FakeCartRepository cart;
  late FakeOrdersRepository orders;

  setUpAll(_loadFonts);

  setUp(() {
    cart = FakeCartRepository(['item1', 'item5']);
    orders = FakeOrdersRepository();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(1400, 1000),
    FakeProfilesRepository? profiles,
    String language = 'en',
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    debugNetworkImageHttpClientProvider = _ImageHttpClient.new;
    addTearDown(() => debugNetworkImageHttpClientProvider = null);
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

    final router = GoRouter(
      initialLocation: '/find',
      routes: [
        for (final name in ['find', 'home'])
          GoRoute(path: '/$name', name: name, builder: (_, _) => screen),
        GoRoute(
          path: '/cart',
          name: 'cart',
          builder: (_, _) => const CartDetailsScreen(),
        ),
        GoRoute(
          path: '/orders/:orderId/items',
          name: 'order_items',
          builder: (_, state) => OrderItemsScreen(
            orderId: int.parse(state.pathParameters['orderId']!),
          ),
        ),
      ],
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translations',
          startLocale: Locale(language),
          saveLocale: false,
          child: ProviderScope(
            retry: (_, _) => null,
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              cartRepositoryProvider.overrideWithValue(cart),
              ordersRepositoryProvider.overrideWithValue(orders),
              itemsRepositoryProvider.overrideWithValue(FakeItemsRepository()),
              favouritesRepositoryProvider.overrideWithValue(
                FakeFavouritesRepository(),
              ),
              profilesRepositoryProvider.overrideWithValue(
                profiles ?? FakeProfilesRepository(),
              ),
              pricingSettingsRepositoryProvider.overrideWithValue(
                FakePricingSettingsRepository(),
              ),
              catalogStatsRepositoryProvider.overrideWithValue(
                FakeCatalogStatsRepository(),
              ),
              withdrawalsRepositoryProvider.overrideWithValue(
                FakeWithdrawalsRepository(),
              ),
            ],
            child: ToastificationWrapper(
              child: Builder(
                builder: (context) => MaterialApp.router(
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    ...context.localizationDelegates,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: themeMode,
                  routerConfig: router,
                ),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle(tester);
  }

  final screens = <String, Widget Function()>{
    'search': FindScreen.new,
    'favourites': FavouritesScreen.new,
    'cart details': CartDetailsScreen.new,
    'cart summary': () => const Scaffold(body: CartSummaryDialog()),
    'confirm order': () => const Scaffold(body: ConfirmOrderDialog()),
    'order history': OrdersHistoryScreen.new,
    'order items': () => const OrderItemsScreen(orderId: 7),
    'order details': () => Scaffold(body: OrderDetailsDialog(order: testOrder)),
    'item details': () =>
        Scaffold(body: ItemDetailsDialog(item: testItems.first)),
    'profile': () => const Scaffold(body: ProfileDialog()),
    'item form': () => Scaffold(
      body: ItemFormDialog(existingItem: testItems.first, onSave: (_) async {}),
    ),
  };
  for (final MapEntry(key: name, value: build) in screens.entries) {
    for (final (size, language, themeMode) in const [
      (Size(1400, 1000), 'en', ThemeMode.light),
      (Size(400, 800), 'en', ThemeMode.dark),
      (Size(1400, 1000), 'ar', ThemeMode.dark),
      (Size(400, 800), 'ar', ThemeMode.light),
    ]) {
      testWidgets('$name renders at ${size.width.toInt()}px in $language', (
        tester,
      ) async {
        await pump(
          tester,
          build(),
          size: size,
          language: language,
          themeMode: themeMode,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(ErrorWidget), findsNothing);
      });
    }
  }

  for (final language in ['en', 'ar']) {
    testWidgets('every admin tab renders in $language', (tester) async {
      await pump(
        tester,
        const AdminPage(),
        profiles: FakeProfilesRepository(isAdmin: true),
        language: language,
      );
      for (var tab = 0; tab < 6; tab++) {
        await tester.tap(find.byType(Tab).at(tab));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }
    });
  }

  testWidgets('the cart page opens over the current page, with its own URL', (
    tester,
  ) async {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    await pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const CartSummaryDialog(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    final router = GoRouter.of(tester.element(find.text('open')));
    await tester.tap(find.text('open'));
    await settle(tester);
    await tester.ensureVisible(find.text('View Full Details'));
    await tester.tap(find.text('View Full Details'));
    await settle(tester);
    expect(find.byType(CartSummaryDialog), findsNothing);
    expect(find.byType(CartDetailsScreen), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/cart');

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(CartDetailsScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('Back on a cart opened from a link goes home', (tester) async {
    await pump(tester, const Text('another page'));
    final context = tester.element(find.text('another page'));
    GoRouter.of(context).go('/cart');
    await settle(tester);
    expect(find.byType(CartDetailsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('another page'), findsOneWidget);
  });

  testWidgets('an order opens its items on their own URL', (tester) async {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    await pump(tester, Scaffold(body: OrderDetailsDialog(order: testOrder)));
    final router = GoRouter.of(tester.element(find.byType(OrderDetailsDialog)));
    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await settle(tester);
    expect(find.byType(OrderItemsScreen), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/orders/7/items');
  });

  testWidgets('dates are Arabic in Arabic', (tester) async {
    await pump(tester, const OrdersHistoryScreen(), language: 'ar');
    expect(find.textContaining('يناير'), findsOneWidget);
    expect(find.textContaining('Jan'), findsNothing);
    expect(find.textContaining('2026'), findsOneWidget);
  });

  testWidgets('the details load the description a list left out', (
    tester,
  ) async {
    final item = ItemModel.fromJson(const {'id': 'x', 'title': 'Short'});
    await pump(tester, Scaffold(body: ItemDetailsDialog(item: item)));
    expect(find.text('Loaded for x'), findsOneWidget);
  });

  testWidgets('a carousel moves only while it is visible', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              ItemCarousel(title: 'Row', movies: testItems),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
    bool plays() => tester
        .widget<CarouselSlider>(find.byType(CarouselSlider))
        .options
        .autoPlay;
    final scrollable = Scrollable.of(tester.element(find.byType(ItemCarousel)))
        .position;
    expect(plays(), isTrue);
    scrollable.jumpTo(900);
    await settle(tester);
    expect(plays(), isFalse);
    scrollable.jumpTo(0);
    await settle(tester);
    expect(plays(), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('phones show the poster instead of the video', (tester) async {
    await pump(
      tester,
      const Scaffold(body: SingleChildScrollView(child: HeroSection())),
      size: const Size(400, 800),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(VideoPlayer), findsNothing);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('the cart button of a card works with the keyboard', (
    tester,
  ) async {
    await pump(
      tester,
      Scaffold(
        body: Center(
          child: SizedBox(
            width: 200,
            height: 300,
            child: ItemCard(item: testItems[1]),
          ),
        ),
      ),
    );
    final icon = find.byIcon(Icons.add_rounded);
    Focus.of(tester.element(icon)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
    expect(cart.ids, contains('item2'));
  });

  testWidgets('dialogs follow the light theme and show readable names', (
    tester,
  ) async {
    await pump(
      tester,
      Scaffold(body: ItemDetailsDialog(item: testItems.first)),
    );
    expect(find.text('1080 HD'), findsOneWidget);
    expect(find.text('q1080Hd'), findsNothing);
    expect(
      tester.widget<Text>(find.text('Title 1')).style?.color,
      AppColors.lightTextPrimary,
    );
  });

  testWidgets('titles keep their own direction', (tester) async {
    await pump(
      tester,
      const Column(
        children: [
          AutoDirectionText('12 Monkeys'),
          AutoDirectionText('اللوكاندة 2'),
          AutoDirectionText('1917'),
        ],
      ),
      language: 'ar',
    );
    Text text(String data) => tester.widget(find.text(data));
    expect(text('12 Monkeys').textDirection?.name, 'ltr');
    expect(text('12 Monkeys').textAlign, TextAlign.right);
    expect(text('اللوكاندة 2').textDirection?.name, 'rtl');
    expect(text('1917').textDirection?.name, 'rtl');
  });

  testWidgets('customers cannot see the admin page', (tester) async {
    await pump(tester, const AdminPage());
    expect(find.text('Access denied'), findsOneWidget);
  });

  testWidgets('an order shows the discounted price and is placed once', (
    tester,
  ) async {
    await pump(tester, const Scaffold(body: ConfirmOrderDialog()));
    expect(find.text('28 EGP'), findsNWidgets(2));

    orders.error = const NetworkException();
    await tester.tap(find.text('Place Order'));
    await settle(tester);
    expect(find.text('Failed to place order'), findsOneWidget);
    expect(cart.ids, isNotEmpty);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  });

  testWidgets('an order needs a phone number', (tester) async {
    await pump(
      tester,
      const Scaffold(body: ConfirmOrderDialog()),
      profiles: FakeProfilesRepository(phone: null),
    );
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Place Order'),
    );
    expect(button.onPressed, isNull);
    expect(find.byType(TextFormField), findsOneWidget);
  });

  testWidgets('a status that was not saved is not shown', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: OrderDetailsDialog(
          order: testOrder,
          onStatusChange: (status) async => status == OrderStatus.completed,
        ),
      ),
    );
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Pending'), findsOneWidget);

    await tester.tap(find.text('Complete'));
    await settle(tester);
    expect(find.text('Completed'), findsOneWidget);
  });
}

/// The default test font draws every letter as a wide square, which makes most
/// rows overflow. Roboto from the Flutter SDK is close to the real fonts.
Future<void> _loadFonts() async {
  final folder =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
      'material_fonts';
  final roboto = File('$folder/Roboto-Regular.ttf').readAsBytes();
  for (final family in [
    'Roboto',
    for (final weight in ['regular', '500', '600', '700', '800', '900'])
      'Alexandria_$weight',
  ]) {
    final loader = FontLoader(family)
      ..addFont(roboto.then(ByteData.sublistView));
    await loader.load();
  }
}

/// Enough frames for the fakes to answer. Some screens animate forever, so
/// pumpAndSettle would time out.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _ImageHttpClient extends Fake implements HttpClient {
  @override
  set autoUncompress(bool value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _ImageRequest();
}

class _ImageRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _Headers();

  @override
  Future<HttpClientResponse> close() async => _ImageResponse();
}

class _Headers extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _ImageResponse extends Fake implements HttpClientResponse {
  static final _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
    'WjR9awAAAABJRU5ErkJggg==',
  );

  @override
  int get statusCode => 200;

  @override
  int get contentLength => _pixel.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_pixel).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}
