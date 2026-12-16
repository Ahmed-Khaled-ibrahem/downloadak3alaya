import 'package:supabase_flutter/supabase_flutter.dart';

/// The server never returns more rows at once, and does not say so.
const _maxRows = 1000;

/// Loads every row of [query], also when there are more than the server
/// returns at once. Needed for everything that is counted or added up.
///
/// The query must be sorted by something unique, so that no row is skipped or
/// repeated between two requests.
Future<PostgrestList> fetchAllRows(
  PostgrestTransformBuilder<PostgrestList> Function() query,
) async {
  final all = <PostgrestMap>[];
  while (true) {
    final rows = await query().range(all.length, all.length + _maxRows - 1);
    all.addAll(rows);
    if (rows.length < _maxRows) return all;
  }
}
