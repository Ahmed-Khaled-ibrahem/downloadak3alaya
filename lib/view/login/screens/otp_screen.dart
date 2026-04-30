import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../app/helpers/app_toast.dart';
import '../../../model/profile_model.dart';
import '../../../providers/profile/profile_provider.dart';
import '../../../service/auth_service.dart';
import '../../../service/profile_Service.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final ProfileModel profile;

  const OtpScreen({super.key, required this.profile});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendCooldown = 60;

  final _otpCtrl = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;

  int _secondsLeft = _resendCooldown;
  Timer? _timer;

  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft == 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _otpCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otpCtrl.text.trim().length < _otpLength) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _auth.verifyOtp(
        email: widget.profile.email,
        otpCode: _otpCtrl.text.trim(),
      );
      if (!mounted) return;
      context.pop();

      await ProfileService().updateProfile(
        id: Supabase.instance.client.auth.currentUser!.id,
        // email: widget.profile.email,
        name: widget.profile.name,
        phone: widget.profile.phone,
      );
      ref.refresh(profileProvider);
      AppToast.success('auth.account_created'.tr());
    } catch (e) {
      print(e);
      setState(() => _error = 'auth.invalid_code'.tr());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await _auth.resendOtp(widget.profile.email);
      _startResendTimer();
    } catch (e) {
      setState(() => _error = 'auth.resend_failed'.tr());
    } finally {
      setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'auth.check_email'.tr(),
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'auth.enter_code'.tr(args: [widget.profile.email]),
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),

                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: _otpLength,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    letterSpacing: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: OutlineInputBorder(),
                    hintText: '------',
                  ),
                  onChanged: (v) {
                    if (v.length == _otpLength) _verify();
                  },
                ),
                const SizedBox(height: 8),

                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: _loading ? null : _verify,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text('auth.verify'.tr()),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: (_secondsLeft == 0 && !_resending)
                      ? _resend
                      : null,
                  child: _resending
                      ? Text('auth.sending'.tr())
                      : _secondsLeft > 0
                      ? Text(
                          'auth.resend_in'.tr(args: [_secondsLeft.toString()]),
                          style: TextStyle(color: Colors.grey),
                        )
                      : Text('auth.resend_code'.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
