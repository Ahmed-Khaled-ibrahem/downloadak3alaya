import 'package:downloadak3alaya/core/formatters/phone.dart';

/// The order number in [input], or null if it is not one. Accepts "#38" and
/// Arabic digits.
int? parseOrderNumber(String input) {
  final text = westernDigits(input).trim();
  final match = RegExp(r'^#?\s*(\d{1,15})$').firstMatch(text);
  return match == null ? null : int.parse(match[1]!);
}
