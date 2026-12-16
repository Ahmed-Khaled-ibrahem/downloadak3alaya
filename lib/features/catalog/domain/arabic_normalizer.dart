/// Mirrors the `normalize_arabic` database function, which fills
/// `items.normalized_title`.
String normalizeArabic(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      // Diacritics and the tatweel.
      .replaceAll(RegExp('[ً-ْـ]'), '');
}
