import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/auth/domain/app_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _authUserStreamProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

final currentUserProvider = Provider<AppUser?>((ref) {
  final user = ref.watch(_authUserStreamProvider);
  return user.hasValue
      ? user.value
      : ref.watch(authRepositoryProvider).currentUser;
});

/// Changes only when another account signs in or out.
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider)?.id,
);

extension RequireUser on Ref {
  /// The id of the signed-in user, for actions that cannot run without one.
  ///
  /// Asks the repository, because right after signing in the providers above
  /// have not received the new user yet.
  String requireUserId() =>
      read(authRepositoryProvider).currentUser?.id ??
      (throw const NotSignedInException());
}
