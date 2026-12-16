String formatSize(double gigabytes) => '${gigabytes.toStringAsFixed(1)} GB';

String formatEgp(double amount, {int decimals = 0}) =>
    '${amount.toStringAsFixed(decimals)} EGP';

/// 87 -> "87.0", 1234 -> "1.2K", 2500000 -> "2.5M".
String formatCompact(double value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
  return value.toStringAsFixed(1);
}

/// Keeps [text] in its own direction inside a sentence in another language.
/// Without it, "+20…" reads "20…+" in Arabic.
String isolateDirection(String text) => '\u2068$text\u2069';
