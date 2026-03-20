import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/providers/auth_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  String _otp = '';
  late Timer _timer;
  int _seconds = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _canResend = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_seconds > 0) {
          _seconds--;
        } else {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otp.length != 6) return;
    final success =
        await ref.read(authProvider.notifier).verifyOtp(widget.phoneNumber, _otp);
    if (mounted) {
      if (success) {
        context.goNamed('home');
      } else {
        final error = ref.read(authProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? 'Invalid code. Try again.'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _resend() async {
    if (!_canResend) return;
    try {
      await ref.read(authProvider.notifier).requestOtp(widget.phoneNumber);
      _startTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New code sent!')),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final displayPhone = widget.phoneNumber.replaceFirst('+233', '0');

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppTheme.space16),
              Text('Verify your number',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: AppTheme.space8),
              Text(
                'Enter the 6-digit code we sent to\n$displayPhone',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: AppTheme.space32),

              // OTP Input
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: _otpController,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  fieldHeight: 56,
                  fieldWidth: 48,
                  activeFillColor: AppTheme.surfaceElevated,
                  inactiveFillColor: AppTheme.surfaceElevated,
                  selectedFillColor: AppTheme.surface,
                  activeColor: AppTheme.accent,
                  inactiveColor: AppTheme.divider,
                  selectedColor: AppTheme.accent,
                ),
                enableActiveFill: true,
                cursorColor: AppTheme.accent,
                textStyle: Theme.of(context).textTheme.titleLarge,
                onChanged: (val) => setState(() => _otp = val),
                onCompleted: (_) => _verify(),
              ),

              const SizedBox(height: AppTheme.space24),

              // Resend
              Center(
                child: _canResend
                    ? TextButton(
                        onPressed: _resend,
                        child: const Text('Resend code'),
                      )
                    : Text(
                        'Resend in ${_seconds}s',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppTheme.textTertiary),
                      ),
              ),

              const Spacer(),

              AppButton(
                label: 'Verify',
                isLoading: auth.isLoading,
                onPressed: _otp.length == 6 ? _verify : null,
              ),
              const SizedBox(height: AppTheme.space8),
            ],
          ),
        ),
      ),
    );
  }
}
