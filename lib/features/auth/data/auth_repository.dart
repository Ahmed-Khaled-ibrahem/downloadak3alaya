import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/data/guard.dart';
import 'package:downloadak3alaya/data/supabase_provider.dart';
import 'package:downloadak3alaya/features/auth/domain/app_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseProvider)),
);

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  AppUser? get currentUser => _toAppUser(_client.auth.currentUser);

  Stream<AppUser?> watchUser() => _client.auth.onAuthStateChange.map(
    (state) => _toAppUser(state.session?.user),
  );

  Future<void> signUp({required String email, required String password}) =>
      guard(() async {
        final response = await _client.auth.signUp(
          email: email,
          password: password,
        );
        final user = response.user;
        if (user == null) {
          throw const AuthFailure('Sign up failed. Please try again.');
        }
        // With email confirmation on, Supabase answers a known address with a
        // user that has no identities instead of an error.
        if (user.identities?.isEmpty ?? false) {
          throw const EmailAlreadyRegisteredException();
        }
      });

  Future<void> verifyOtp({required String email, required String otpCode}) =>
      guard(() async {
        final response = await _client.auth.verifyOTP(
          email: email,
          token: otpCode,
          type: OtpType.signup,
        );
        if (response.session == null) {
          throw const AuthFailure('Invalid or expired OTP.');
        }
      });

  Future<void> resendOtp(String email) =>
      guard(() => _client.auth.resend(type: OtpType.signup, email: email));

  Future<void> signIn({required String email, required String password}) =>
      guard(
        () => _client.auth.signInWithPassword(email: email, password: password),
      );

  Future<void> signInWithGoogle() => guard(
    () => _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: Uri.base.origin,
    ),
  );

  Future<void> signOut() => guard(() => _client.auth.signOut());

  static AppUser? _toAppUser(User? user) =>
      user == null ? null : AppUser(id: user.id, email: user.email);
}
