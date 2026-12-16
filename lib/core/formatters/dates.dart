import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Dates from the server, in the language and the time zone of the user.
extension DateExtension on BuildContext {
  /// For example "Jan 2, 2026".
  String formatDate(DateTime date) => _format(date, DateFormat.yMMMd);

  /// For example "Jan 2".
  String formatDay(DateTime date) => _format(date, DateFormat.MMMd);

  /// For example "14:05".
  String formatTime(DateTime date) => _format(date, DateFormat.Hm);

  String formatDateTime(DateTime date) =>
      '${formatDate(date)} · ${formatTime(date)}';

  String _format(DateTime date, DateFormat Function(String locale) format) =>
      // The rest of the app writes 123, not ١٢٣.
      (format(
        isArabic ? 'ar' : 'en',
      )..useNativeDigits = false).format(date.toLocal());
}
