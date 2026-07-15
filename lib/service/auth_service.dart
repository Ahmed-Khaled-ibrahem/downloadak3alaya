import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _client = Supabase.instance.client;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password);

    if (res.user == null) {
      throw Exception('Sign up failed. Please try again.');
    }

    return res;
  }

  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    final res = await _client.auth.verifyOTP(
      email: email,
      token: otpCode,
      type: OtpType.signup,
    );

    if (res.session == null) {
      throw Exception('Invalid or expired OTP.');
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> resendOtp(String email) async {
    await _client.auth.resend(type: OtpType.signup, email: email);
  }

  Future<void> signOut() async => _client.auth.signOut();

  User? get currentUser => _client.auth.currentUser;
}
