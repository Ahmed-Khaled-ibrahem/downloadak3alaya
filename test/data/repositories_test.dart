import 'dart:convert';

import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/features/admin/data/withdrawals_repository.dart';
import 'package:downloadak3alaya/features/cart/data/pricing_settings_repository.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs the repositories against a fake server.
void main() {
  late List<http.Request> requests;

  SupabaseClient client(http.Response Function(http.Request) answer) {
    requests = [];
    return SupabaseClient(
      'https://example.com',
      'key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        requests.add(request);
        final response = answer(request);
        return http.Response.bytes(
          response.bodyBytes,
          response.statusCode,
          headers: {'content-type': 'application/json', ...response.headers},
          request: request,
        );
      }),
    );
  }

  http.Response json(Object? body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  test('the page and the count use the same filter', () async {
    final repository = ItemsRepository(
      client(
        (request) => request.method == 'HEAD'
            ? http.Response('', 200, headers: {'content-range': '0-9/42'})
            : json([]),
      ),
    );
    final filter = const ItemFilter().copyWith(
      search: 'أب',
      category: 'plays',
      quality: 'q480',
      minRate: 5,
      maxRate: 9,
    );

    expect(await repository.search(filter), isEmpty);
    expect(await repository.count(filter), 42);

    Map<String, List<String>> conditions(http.Request request) =>
        {...request.url.queryParametersAll}..removeWhere(
          (key, _) => ['select', 'order', 'offset', 'limit'].contains(key),
        );
    expect(conditions(requests[0]), conditions(requests[1]));
    expect(conditions(requests[0])['rate'], ['gte.5.0', 'lte.9.0']);
    expect(conditions(requests[0])['or']!.single, contains('%اب%'));
  });

  test('failures become typed errors, never an empty result', () async {
    Future<void> expectError(
      http.Response Function(http.Request) answer,
      Matcher matcher,
    ) => expectLater(
      ItemsRepository(client(answer)).fetchTopRated(),
      throwsA(matcher),
    );

    await expectError(
      (_) => throw http.ClientException('offline'),
      isA<NetworkException>(),
    );
    await expectError(
      (_) => json({'code': '42501', 'message': 'denied'}, 403),
      isA<PermissionException>(),
    );
    await expectError(
      (_) => json({'code': 'XX000', 'message': 'broken'}, 400),
      isA<UnexpectedException>(),
    );
    await expectError(
      (_) => json([
        {'title': 'a row without an id'},
      ]),
      isA<UnexpectedException>(),
    );
  });

  test('missing prices are reported', () async {
    await expectLater(
      PricingSettingsRepository(client((_) => json([]))).fetch(),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('earnings are counted from the last withdrawal', () async {
    final repository = WithdrawalsRepository(
      client(
        (_) => json([
          {'total': 10},
          {'total': 5.5},
        ]),
      ),
    );
    final totals = await repository.fetchCompletedTotals(
      since: DateTime.utc(2026),
    );
    expect(totals, (count: 2, money: 15.5));
    expect(
      requests.single.url.queryParameters['created_at'],
      startsWith('gt.2026-01-01'),
    );
  });

  test('lists do not load the descriptions, the admin list does', () async {
    final repository = ItemsRepository(client((_) => json([])));
    await repository.fetchRecent();
    await repository.fetchTopRated();
    await repository.fetchByIds(['a']);
    await repository.search(const ItemFilter());
    expect(requests, hasLength(4));
    for (final request in requests) {
      final columns = request.url.queryParameters['select']!;
      expect(columns, isNot(contains('description')));
      expect(columns, isNot(contains('*')));
    }
    await repository.search(const ItemFilter(), withDescription: true);
    expect(
      requests.last.url.queryParameters['select'],
      contains('description'),
    );
  });

  test('items come back in the order of their ids', () async {
    final repository = ItemsRepository(
      client(
        (_) => json([
          {'id': 'a'},
          {'id': 'b'},
        ]),
      ),
    );
    final items = await repository.fetchByIds(['b', 'deleted', 'a']);
    expect(items.map((item) => item.id), ['b', 'a']);
    // A description that was not loaded must not be saved as empty.
    expect(items.first.toRow().containsKey('description'), isFalse);
  });
}
