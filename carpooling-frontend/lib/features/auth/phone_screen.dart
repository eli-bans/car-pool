import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carpooling_frontend/core/theme/app_theme.dart';
import 'package:carpooling_frontend/providers/auth_provider.dart';
import 'package:carpooling_frontend/shared/widgets.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _isValid = _controller.text.trim().replaceAll(' ', '').length >= 9;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    final raw = _controller.text.trim().replaceAll(' ', '');
    // Normalise to +233 format
    final phone = raw.startsWith('0')
        ? '+233${raw.substring(1)}'
        : raw.startsWith('233')
            ? '+$raw'
            : raw.startsWith('+')
                ? raw
                : '+233$raw';

    try {
      await ref.read(authProvider.notifier).requestOtp(phone);
      if (!context.mounted) return;
      context.pushNamed('otp', extra: phone);
    } catch (_) {
      if (!context.mounted) return;
      final msg = ref.read(authProvider).error ?? 'Something went wrong';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppTheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // Demo — prominent at top
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          await ref.read(authProvider.notifier).loginAsDemo();
                          if (!context.mounted) return;
                          context.goNamed('home');
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accent,
                    side: const BorderSide(color: AppTheme.accent, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Try demo (no sign-in)'),
                ),
              ),
              const SizedBox(height: AppTheme.space24),

              // Logo / brand
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.accentSurface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(Icons.directions_car_filled_rounded,
                    color: AppTheme.accent, size: 26),
              ),
              const SizedBox(height: AppTheme.space32),

              Text(
                'Enter your\nphone number',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: AppTheme.space8),
              Text(
                'We\'ll send you a one-time code to\nverify your number.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),

              const SizedBox(height: AppTheme.space32),

              // Phone field
              Row(
                children: [
                  // Country prefix
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: Text(
                      '🇬🇭  +233',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.space8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      style: Theme.of(context).textTheme.bodyLarge,
                      decoration: const InputDecoration(
                        hintText: '0XX XXX XXXX',
                      ),
                      onSubmitted: (_) => _isValid ? _requestOtp() : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // CTA
              AppButton(
                label: 'Continue',
                isLoading: auth.isLoading,
                onPressed: _isValid ? _requestOtp : null,
              ),
              const SizedBox(height: AppTheme.space16),
              Center(
                child: Text(
                  'By continuing you agree to our Terms & Privacy Policy',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: AppTheme.space24),
            ],
          ),
        ),
      ),
    );
  }
}
