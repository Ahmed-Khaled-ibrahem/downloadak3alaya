/// Every failure a repository can throw. Widgets and notifiers only ever see
/// these types, never the ones of the backend package.
sealed class AppException implements Exception {
  const AppException();

  /// Translation key of a message that is safe to show to the user.
  String get messageKey;
}

/// The server could not be reached. The only failure worth retrying.
class NetworkException extends AppException {
  const NetworkException();

  @override
  String get messageKey => 'errors.network';
}

/// The action needs a signed-in user.
class NotSignedInException extends AppException {
  const NotSignedInException();

  @override
  String get messageKey => 'errors.not_signed_in';
}

/// The server refused the action for this user.
class PermissionException extends AppException {
  const PermissionException();

  @override
  String get messageKey => 'errors.permission';
}

/// A row that has to exist does not.
class NotFoundException extends AppException {
  const NotFoundException(this.what);

  final String what;

  @override
  String get messageKey => 'errors.not_found';

  @override
  String toString() => 'NotFoundException: $what';
}

/// The order contains items that are no longer in the cart. Usually they were
/// ordered already, but the answer of the server got lost.
class CartChangedException extends AppException {
  const CartChangedException();

  @override
  String get messageKey => 'errors.cart_changed';
}

/// The admin changed the prices or a size after the customer saw the total.
class PriceChangedException extends AppException {
  const PriceChangedException();

  @override
  String get messageKey => 'errors.price_changed';
}

/// The customer has an order that is neither completed nor cancelled.
class OrderPendingException extends AppException {
  const OrderPendingException();

  @override
  String get messageKey => 'errors.order_pending';
}

/// Somebody else changed the status of the order in the meantime.
class OrderChangedException extends AppException {
  const OrderChangedException();

  @override
  String get messageKey => 'errors.order_changed';
}

/// The order cannot be pending again, because the client has a newer one that
/// is.
class ClientHasPendingOrderException extends AppException {
  const ClientHasPendingOrderException();

  @override
  String get messageKey => 'errors.client_has_pending_order';
}

/// Sign-in, sign-up or code verification was rejected.
class AuthFailure extends AppException {
  const AuthFailure(this.message);

  /// Explanation from the auth server, written for end users.
  final String message;

  @override
  String get messageKey => 'auth.something_wrong';

  @override
  String toString() => 'AuthFailure: $message';
}

/// Sign-up with an address that already has an account.
class EmailAlreadyRegisteredException extends AppException {
  const EmailAlreadyRegisteredException();

  @override
  String get messageKey => 'auth.email_already_exists';
}

/// Anything else: a rejected query, or an answer that could not be read.
class UnexpectedException extends AppException {
  const UnexpectedException(this.cause);

  final Object cause;

  @override
  String get messageKey => 'errors.unexpected';

  @override
  String toString() => 'UnexpectedException: $cause';
}
