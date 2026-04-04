import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';

/// Screen 2 — OTP Verification
class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _countdown = 30;
  Timer? _timer;
  bool _isVerifying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _countdown = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _otpValue => _controllers.map((c) => c.text).join();

  void _verifyOtp() async {
    if (_otpValue.length != 6) return;

    setState(() {
      _isVerifying = true;
      _error = null;
    });

    // Simulate verification (accept any 6-digit OTP in mock mode)
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() => _isVerifying = false);
      context.go('/onboarding/profile');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    final labels = {
      'te': {
        'title': 'OTP ధృవీకరించండి',
        'subtitle': '${widget.phone} కి OTP పంపబడింది',
        'verify': 'ధృవీకరించు',
        'resend': 'OTP మళ్ళీ పంపండి',
        'error': 'OTP తప్పు — మళ్ళీ ప్రయత్నించండి',
      },
      'hi': {
        'title': 'OTP सत्यापित करें',
        'subtitle': '${widget.phone} पर OTP भेजा गया',
        'verify': 'सत्यापित करें',
        'resend': 'OTP फिर भेजें',
        'error': 'OTP गलत है — फिर से कोशिश करें',
      },
      'ta': {
        'title': 'OTP சரிபார்',
        'subtitle': '${widget.phone} க்கு OTP அனுப்பப்பட்டது',
        'verify': 'சரிபார்',
        'resend': 'OTP மீண்டும் அனுப்பு',
        'error': 'OTP தவறானது — மீண்டும் முயற்சிக்கவும்',
      },
      'en': {
        'title': 'Verify OTP',
        'subtitle': 'OTP sent to ${widget.phone}',
        'verify': 'Verify',
        'resend': 'Resend OTP',
        'error': 'OTP incorrect — try again',
      },
    };

    final l = labels[lang] ?? labels['en']!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding/phone'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(l['title']!, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(l['subtitle']!, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 40),

              // OTP input boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (i) {
                  return SizedBox(
                    width: 48,
                    height: 56,
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: _controllers[i].text.isNotEmpty
                            ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                            : AppTheme.cardDark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: _controllers[i].text.isNotEmpty
                                ? AppTheme.primaryGreen
                                : Colors.transparent,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 2),
                        ),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && i < 5) {
                          _focusNodes[i + 1].requestFocus();
                        }
                        if (_otpValue.length == 6) {
                          _verifyOtp();
                        }
                        setState(() {});
                      },
                    ),
                  );
                }),
              ),

              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: AppTheme.danger), textAlign: TextAlign.center),
              ],

              const SizedBox(height: 32),

              // Countdown / Resend
              Center(
                child: _countdown > 0
                    ? Text(
                        '${l['resend']} (${_countdown}s)',
                        style: const TextStyle(color: AppTheme.textSecondary),
                      )
                    : TextButton(
                        onPressed: () {
                          _startCountdown();
                          for (final c in _controllers) {
                            c.clear();
                          }
                          _focusNodes[0].requestFocus();
                        },
                        child: Text(l['resend']!, style: const TextStyle(color: AppTheme.primaryGreen)),
                      ),
              ),

              const Spacer(),

              // Verify button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _otpValue.length == 6 && !_isVerifying ? _verifyOtp : null,
                  child: _isVerifying
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : Text(l['verify']!, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
