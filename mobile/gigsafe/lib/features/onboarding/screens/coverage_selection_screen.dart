import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/models/models.dart';
import '../../../shared/services/api_service.dart';

/// Screen 5 — Coverage Selection
class CoverageSelectionScreen extends ConsumerStatefulWidget {
  const CoverageSelectionScreen({super.key});

  @override
  ConsumerState<CoverageSelectionScreen> createState() => _CoverageSelectionScreenState();
}

class _CoverageSelectionScreenState extends ConsumerState<CoverageSelectionScreen> {
  String? _selectedTier;
  bool _isLoading = false;

  final _tiers = [
    {
      'id': 'basic',
      'premium': 35,
      'coverage': 400,
      'color': AppTheme.accentBlue,
      'icon': Icons.shield_outlined,
    },
    {
      'id': 'standard',
      'premium': 55,
      'coverage': 700,
      'color': AppTheme.primaryGreen,
      'icon': Icons.shield_rounded,
      'recommended': true,
    },
    {
      'id': 'premium',
      'premium': 75,
      'coverage': 1000,
      'color': AppTheme.accentOrange,
      'icon': Icons.verified_user_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    final labels = {
      'te': {
        'title': 'మీ కవరేజ్ ఎంచుకోండి',
        'basic': 'బేసిక్', 'basicDesc': 'వాతావరణ అంతరాయాలకు అవసరమైన కవరేజ్',
        'standard': 'స్టాండర్డ్', 'standardDesc': 'మితమైన ప్రీమియంతో సమతుల్య కవరేజ్',
        'premium': 'ప్రీమియం', 'premiumDesc': 'అన్ని సంఘటనలకు గరిష్ట రక్షణ',
        'perWeek': '/వారం', 'coverage': 'కవరేజ్', 'start': 'ప్రారంభించండి',
        'recommended': 'సిఫార్సు చేయబడింది',
      },
      'hi': {
        'title': 'अपना कवरेज चुनें',
        'basic': 'बेसिक', 'basicDesc': 'मौसम संबंधी व्यवधानों के लिए कवरेज',
        'standard': 'स्टैंडर्ड', 'standardDesc': 'मध्यम प्रीमियम के साथ संतुलित कवरेज',
        'premium': 'प्रीमियम', 'premiumDesc': 'सभी घटनाओं के लिए अधिकतम सुरक्षा',
        'perWeek': '/सप्ताह', 'coverage': 'कवरेज', 'start': 'शुरू करें',
        'recommended': 'अनुशंसित',
      },
      'ta': {
        'title': 'உங்கள் காப்பீட்டைத் தேர்ந்தெடுக்கவும்',
        'basic': 'அடிப்படை', 'basicDesc': 'வானிலை இடையூறுகளுக்கான காப்பீடு',
        'standard': 'நிலையான', 'standardDesc': 'மிதமான பிரீமியத்துடன் சமநிலை காப்பீடு',
        'premium': 'பிரீமியம்', 'premiumDesc': 'அனைத்து நிகழ்வுகளுக்கும் அதிகபட்ச பாதுகாப்பு',
        'perWeek': '/வாரம்', 'coverage': 'காப்பீடு', 'start': 'தொடங்குங்கள்',
        'recommended': 'பரிந்துரைக்கப்படுகிறது',
      },
      'en': {
        'title': 'Choose Your Coverage',
        'basic': 'Basic', 'basicDesc': 'Essential coverage for weather disruptions',
        'standard': 'Standard', 'standardDesc': 'Balanced coverage with moderate premium',
        'premium': 'Premium', 'premiumDesc': 'Maximum protection for all events',
        'perWeek': '/week', 'coverage': 'Coverage', 'start': 'Get Started',
        'recommended': 'Recommended',
      },
    };
    final l = labels[lang] ?? labels['en']!;

    final tierNames = {'basic': l['basic']!, 'standard': l['standard']!, 'premium': l['premium']!};
    final tierDescs = {'basic': l['basicDesc']!, 'standard': l['standardDesc']!, 'premium': l['premiumDesc']!};

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding/kyc'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l['title']!, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 24),

              ...(_tiers.map((tier) {
                final id = tier['id'] as String;
                final isSelected = _selectedTier == id;
                final color = tier['color'] as Color;
                final isRecommended = tier['recommended'] == true;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTier = id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected ? null : AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? color : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(tier['icon'] as IconData, color: color, size: 28),
                              const SizedBox(width: 12),
                              Text(tierNames[id]!, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
                              const Spacer(),
                              if (isRecommended)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(l['recommended']!, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                                ),
                              if (isSelected)
                                Icon(Icons.check_circle_rounded, color: color),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(tierDescs[id]!, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                '₹${tier['premium']}',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color),
                              ),
                              Text(l['perWeek']!, style: const TextStyle(color: AppTheme.textSecondary)),
                              const Spacer(),
                              Text(
                                '${l['coverage']}: ₹${tier['coverage']}${l['perWeek']}',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              })),

              const Spacer(),

              // Get Started button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedTier != null && !_isLoading
                      ? () async {
                          setState(() => _isLoading = true);
                          try {
                            final name = ref.read(onboardingNameProvider);
                            final platform = ref.read(onboardingPlatformProvider);
                            final pincode = ref.read(onboardingPincodeProvider);
                            
                            final wPincode = pincode.isEmpty ? '500032' : pincode;
                            final wPlatform = platform.isEmpty ? 'zepto' : platform;

                            // Call actual API
                            final apiResponse = await apiService.calculatePremium(
                              'worker_new_001',
                              wPincode,
                              wPlatform,
                              _selectedTier!,
                            );

                            ref.read(premiumBreakdownProvider.notifier).state = apiResponse;

                            final worker = Worker(
                              uid: 'worker_new_001',
                              name: name.isEmpty ? 'Rajan' : name,
                              phone: ref.read(onboardingPhoneProvider),
                              platform: wPlatform,
                              pincode: wPincode,
                              registrationDate: DateTime.now(),
                              kycStatus: 'pending',
                            );

                            final policy = Policy(
                              policyId: 'policy_new_001',
                              workerUid: worker.uid,
                              coverageTier: _selectedTier!,
                              coverageAmountWeekly: (apiResponse['coverage_amount_weekly'] as num).toDouble(),
                              premiumWeekly: (apiResponse['premium_weekly'] as num).toDouble(),
                              premiumBreakdown: PremiumBreakdown.fromJson(apiResponse['premium_breakdown']),
                              startDate: DateTime.now(),
                            );

                            ref.read(currentWorkerProvider.notifier).state = worker;
                            ref.read(currentPolicyProvider.notifier).state = policy;
                            context.go('/dashboard');
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('API Error: $e')));
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        }
                      : null,
                  child: _isLoading 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) 
                      : Text(l['start']!, style: const TextStyle(fontSize: 18)),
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
