/// The form wa.me needs: the country code and the number, digits only.
///
/// Numbers without a country code are Egyptian: 010… becomes 2010….
String whatsAppNumber(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (phone.trimLeft().startsWith('+')) return digits;
  if (digits.startsWith('00')) return digits.substring(2);
  if (digits.startsWith('0')) return '20${digits.substring(1)}';
  // Without the first zero: 10…, 11…, 12… or 15….
  if (digits.length == 10) return '20$digits';
  return digits;
}
