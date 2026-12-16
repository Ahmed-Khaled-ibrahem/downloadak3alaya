import 'dart:async';

import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs a backend call and rethrows every failure as an [AppException].
///
/// The reading of the answer belongs inside [action] too, so that a malformed
/// row is reported the same way.
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (error, stackTrace) {
    Error.throwWithStackTrace(toAppException(error), stackTrace);
  }
}

AppException toAppException(Object error) => switch (error) {
  AppException() => error,
  ClientException() ||
  TimeoutException() ||
  AuthRetryableFetchException() => const NetworkException(),
  AuthException(:final message) => AuthFailure(message),
  // 42501: insufficient_privilege, also raised by row level security.
  PostgrestException(code: '42501') => const PermissionException(),
  // CART1 and PRIC1 are raised by the database function place_order.
  PostgrestException(code: 'CART1') => const CartChangedException(),
  PostgrestException(code: 'PRIC1') => const PriceChangedException(),
  // PGRST116: a single row was requested and none was found.
  PostgrestException(code: 'PGRST116', :final message) => NotFoundException(
    message,
  ),
  _ => UnexpectedException(error),
};
