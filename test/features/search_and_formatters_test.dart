import 'package:downloadak3alaya/core/formatters/phone.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  test('WhatsApp numbers have the country code once', () {
    for (final phone in [
      '01012345678',
      '1012345678',
      '+201012345678',
      '00201012345678',
      '201012345678',
      '010 1234-5678',
    ]) {
      expect(whatsAppNumber(phone), '201012345678', reason: phone);
    }
    expect(whatsAppNumber('+966 50 123 4567'), '966501234567');
  });

  test('changes that arrive together send one request', () async {
    final items = FakeItemsRepository();
    final ref = ProviderContainer.test(
      overrides: [itemsRepositoryProvider.overrideWithValue(items)],
    );
    ref.listen(searchResultsProvider, (_, _) {});
    ref.listen(searchResultsCountProvider, (_, _) {});
    final filter = ref.read(itemFilterProvider.notifier);
    for (final text in ['a', 'ab', 'abc']) {
      filter.setSearch(text);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await ref.read(searchResultsProvider.future);
    await ref.read(searchResultsCountProvider.future);
    expect(items.searches.map((filter) => filter.search), ['abc']);
    expect(items.counts, 1);

    // Another page has the same count.
    filter.setPage(2);
    await ref.read(searchResultsProvider.future);
    await ref.read(searchResultsCountProvider.future);
    expect(items.searches, hasLength(2));
    expect(items.counts, 1);
  });
}
