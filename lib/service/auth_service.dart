import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _client = Supabase.instance.client;

  /// Step 1: Register → Supabase auto-sends OTP to email
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
    );

    if (res.user == null) {
      throw Exception('Sign up failed. Please try again.');
    }
    // At this point Supabase has emailed an OTP to the user.
    // Session is null until OTP is verified.
  }

  /// Step 2: Verify the OTP code the user received
  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    final res = await _client.auth.verifyOTP(
      email: email,
      token: otpCode,
      type: OtpType.signup, // use OtpType.email for sign-in re-verification
    );

    if (res.session == null) {
      throw Exception('Invalid or expired OTP.');
    }
  }

  /// Sign In (existing users)
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Resend OTP if user didn't receive it
  Future<void> resendOtp(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email,
    );
  }

  Future<void> signOut() async => _client.auth.signOut();

  User? get currentUser => _client.auth.currentUser;
}