import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';

/// Screen 1 — Phone Entry with language selector
class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({super.key});

  @override
  ConsumerState<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends ConsumerState<PhoneEntryScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  final _languages = [
    {'code': 'te', 'label': 'తెలుగు', 'flag': '🇮🇳'},
    {'code': 'hi', 'label': 'हिन्दी', 'flag': '🇮🇳'},
    {'code': 'ta', 'label': 'தமிழ்', 'flag': '🇮🇳'},
    {'code': 'en', 'label': 'English', 'flag': '🌐'},
  ];

  final _greetings = {
    'te': 'GigSafe కి స్వాగతం',
    'hi': 'GigSafe में आपका स्वागत है',
    'ta': 'GigSafe க்கு வரவேற்கிறோம்',
    'en': 'Welcome to GigSafe',
  };

  final _subtitles = {
    'te': 'డెలివరీ పార్ట్‌నర్ల కోసం AI-ఆధారిత ఆదాయ రక్షణ',
    'hi': 'डिलीवरी पार्टनर्स के लिए AI-संचालित आय सुरक्षा',
    'ta': 'டெலிவரி பங்காளர்களுக்கான AI-இயங்கும் வருமான பாதுகாப்பு',
    'en': 'AI-powered income protection for delivery partners',
  };

  final _phoneLabels = {
    'te': 'మీ ఫోన్ నంబర్ ఎంటర్ చేయండి',
    'hi': 'अपना फ़ोन नंबर दर्ज करें',
    'ta': 'உங்கள் தொலைபேசி எண்ணை உள்ளிடவும்',
    'en': 'Enter your phone number',
  };

  final _sendOtpLabels = {
    'te': 'OTP పంపండి',
    'hi': 'OTP भेजें',
    'ta': 'OTP அனுப்பு',
    'en': 'Send OTP',
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideUp,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Language selector
                  _buildLanguageSelector(lang),
                  const SizedBox(height: 48),

                  // Logo & welcome
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryGreen, AppTheme.accentBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.shield_rounded, size: 40, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _greetings[lang] ?? _greetings['en']!,
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _subtitles[lang] ?? _subtitles['en']!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  // Phone input
                  Text(
                    _phoneLabels[lang] ?? _phoneLabels['en']!,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('+91', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          style: const TextStyle(fontSize: 18, letterSpacing: 2),
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            counterText: '',
                            hintText: '98765 43210',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // Send OTP button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _phoneController.text.length == 10
                          ? () {
                              ref.read(onboardingPhoneProvider.notifier).state =
                                  '+91${_phoneController.text}';
                              context.go('/onboarding/otp?phone=+91${_phoneController.text}');
                            }
                          : null,
                      child: Text(
                        _sendOtpLabels[lang] ?? _sendOtpLabels['en']!,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(String selectedLang) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: _languages.map((lang) {
        final isSelected = lang['code'] == selectedLang;
        return GestureDetector(
          onTap: () => ref.read(languageProvider.notifier).state = lang['code']!,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryGreen.withValues(alpha: 0.2) : AppTheme.cardDark,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                width: 2,
              ),
            ),
            child: Text(
              '${lang['flag']} ${lang['label']}',
              style: TextStyle(
                color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
