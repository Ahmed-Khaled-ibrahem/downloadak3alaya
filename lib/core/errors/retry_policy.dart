import 'package:downloadak3alaya/core/errors/app_exception.dart';

/// Riverpod retries every failed provider many times by default, which shows
/// an endless loading state for errors that cannot fix themselves. Only a lost
/// connection is worth another try.
Duration? retryPolicy(int retryCount, Object error) =>
    error is NetworkException && retryCount < 2
    ? Duration(milliseconds: 500 * (retryCount + 1))
    : null;
