import 'dart:async';

import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

    // The dialog closes before the profile is saved.
    final profile = ref.read(myProfileProvider.notifier);
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyOtp(
            email: widget.profile.email,
            otpCode: _otpCtrl.text.trim(),
          );
    } on AppException {
      if (mounted) {
        setState(() {
          _error = 'auth.invalid_code'.tr();
          _loading = false;
        });
      }
      return;
    }

    if (mounted) context.pop();
    final saved = await runAction(
      () =>
          profile.save(name: widget.profile.name, phone: widget.profile.phone),
    );
    if (saved) AppToast.success('auth.account_created'.tr());
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).resendOtp(widget.profile.email);
      if (mounted) _startResendTimer();
    } on AppException {
      if (mounted) setState(() => _error = 'auth.resend_failed'.tr());
    } finally {
      if (mounted) setState(() => _resending = false);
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
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'auth.enter_code'.tr(args: [widget.profile.email]),
                  style: const TextStyle(color: Colors.grey),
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
                      ? const LoadingIcon()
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
                          style: const TextStyle(color: Colors.grey),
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
