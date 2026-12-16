/// [input] as 01xxxxxxxxx, or null if it is not an Egyptian mobile number.
///
/// Accepts the country code (+20, 0020 or 20), spaces, dashes and Arabic
/// digits. The operators are 010, 011, 012 and 015.
String? egyptianMobile(String input) {
  final number = _westernDigits(input).replaceAll(RegExp(r'[^\d+]'), '');
  final match = RegExp(r'^(?:\+20|0020|20)?0?(1[0125]\d{8})$')
      .firstMatch(number);
  return match == null ? null : '0${match[1]}';
}

/// The form wa.me needs: the country code and the number, digits only.
String whatsAppNumber(String phone) {
  final mobile = egyptianMobile(phone);
  if (mobile != null) return '2$mobile';
  // Saved before the numbers were checked, so maybe from another country.
  final digits = _westernDigits(phone).replaceAll(RegExp(r'\D'), '');
  return digits.startsWith('00') ? digits.substring(2) : digits;
}

/// ٠١٢ as 012, for people who type with an Arabic keyboard.
String _westernDigits(String text) => text.replaceAllMapped(
  RegExp('[\u0660-\u0669]'),
  (match) => '${match[0]!.codeUnitAt(0) - 0x660}',
);
