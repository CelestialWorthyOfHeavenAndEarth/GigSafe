import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';

/// Screen 3 — Profile Setup
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _pincodeController = TextEditingController();
  String? _selectedPlatform;

  final _platforms = [
    {'id': 'zepto', 'name': 'Zepto', 'icon': Icons.delivery_dining_rounded, 'color': Color(0xFF7B2FF7)},
    {'id': 'blinkit', 'name': 'Blinkit', 'icon': Icons.flash_on_rounded, 'color': Color(0xFFFFCA28)},
    {'id': 'swiggy_instamart', 'name': 'Swiggy Instamart', 'icon': Icons.shopping_bag_rounded, 'color': Color(0xFFFF6D00)},
  ];

  bool get _isFormValid =>
      _nameController.text.isNotEmpty &&
      _selectedPlatform != null &&
      _pincodeController.text.length == 6;

  @override
  void dispose() {
    _nameController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    final labels = {
      'te': {'title': 'మీ ప్రొఫైల్ సెటప్ చేయండి', 'name': 'పేరు', 'platform': 'మీ డెలివరీ ప్లాట్‌ఫామ్', 'pincode': 'పిన్‌కోడ్', 'detect': 'లొకేషన్ గుర్తించండి', 'continue': 'కొనసాగించు'},
      'hi': {'title': 'अपनी प्रोफ़ाइल सेट करें', 'name': 'नाम', 'platform': 'आपका डिलीवरी प्लेटफ़ॉर्म', 'pincode': 'पिनकोड', 'detect': 'लोकेशन पता लगाएं', 'continue': 'जारी रखें'},
      'ta': {'title': 'உங்கள் சுயவிவரத்தை அமைக்கவும்', 'name': 'பெயர்', 'platform': 'உங்கள் டெலிவரி தளம்', 'pincode': 'பின்கோடு', 'detect': 'இருப்பிடம் கண்டறி', 'continue': 'தொடர்க'},
      'en': {'title': 'Set Up Your Profile', 'name': 'Name', 'platform': 'Your delivery platform', 'pincode': 'Pincode', 'detect': 'Detect Location', 'continue': 'Continue'},
    };
    final l = labels[lang] ?? labels['en']!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding/otp?phone=${ref.read(onboardingPhoneProvider)}'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l['title']!, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 32),

              // Name field
              Text(l['name']!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  hintText: l['name'],
                  prefixIcon: const Icon(Icons.person_rounded, color: AppTheme.textSecondary),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 28),

              // Platform selection  
              Text(l['platform']!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...(_platforms.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPlatform = p['id'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _selectedPlatform == p['id']
                          ? (p['color'] as Color).withValues(alpha: 0.15)
                          : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedPlatform == p['id']
                            ? p['color'] as Color
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: (p['color'] as Color).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(p['icon'] as IconData, color: p['color'] as Color),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          p['name'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: _selectedPlatform == p['id'] ? FontWeight.w600 : FontWeight.w400,
                            color: _selectedPlatform == p['id'] ? Colors.white : AppTheme.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        if (_selectedPlatform == p['id'])
                          Icon(Icons.check_circle_rounded, color: p['color'] as Color),
                      ],
                    ),
                  ),
                ),
              ))),
              const SizedBox(height: 16),

              // Pincode
              Text(l['pincode']!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '500032',
                        prefixIcon: const Icon(Icons.location_on_rounded, color: AppTheme.textSecondary),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      // Mock location detection
                      _pincodeController.text = '500032';
                      setState(() {});
                    },
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(l['detect']!, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Continue button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isFormValid
                      ? () {
                          ref.read(onboardingNameProvider.notifier).state = _nameController.text;
                          ref.read(onboardingPlatformProvider.notifier).state = _selectedPlatform!;
                          ref.read(onboardingPincodeProvider.notifier).state = _pincodeController.text;
                          context.go('/onboarding/kyc');
                        }
                      : null,
                  child: Text(l['continue']!, style: const TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
