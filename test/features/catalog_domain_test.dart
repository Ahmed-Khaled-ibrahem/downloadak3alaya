import 'package:downloadak3alaya/core/widgets/pagination_bar.dart';
import 'package:downloadak3alaya/features/admin/domain/image_urls.dart';
import 'package:downloadak3alaya/features/catalog/domain/arabic_normalizer.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  test('an unknown category is shown as it is', () {
    expect(categoryLabel('plays', isArabic: false), isNot('plays'));
    expect(categoryLabel('somethingNew', isArabic: false), 'somethingNew');
  });

  test('a list of sub-categories is translated one by one', () {
    final label = subCategoryLabel('comedy, unknown', isArabic: false);
    expect(
      label,
      '${ItemSubCategory.comedy.localizedName(isArabic: false)}, unknown',
    );
  });

  test('Arabic spelling variants are unified', () {
    expect(normalizeArabic('أُسْرة'), 'اسره');
    expect(normalizeArabic('ABC'), 'abc');
  });

  test('items are summed up by category', () {
    final summary = CategorySummary.fromItems(testItems);
    expect(summary.totalSize, 100);
    expect(summary.itemCount, 5);
    expect(summary.countOf('englishMovie'), 4);
    expect(summary.countOf('plays'), 0);
    expect(summary.countOf(null), 5);
  });

  test('long page lists have gaps', () {
    expect(visiblePages(1, 3), [1, 2, 3]);
    expect(visiblePages(1, 9), [1, 2, 3, null, 9]);
    expect(visiblePages(5, 9), [1, null, 4, 5, 6, null, 9]);
    expect(visiblePages(9, 9), [1, null, 7, 8, 9]);
  });

  test('image urls are split and trimmed', () {
    expect(parseImageUrls(' a, b,,'), ['a', 'b']);
  });
}
