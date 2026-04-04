import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/services/api_service.dart';

/// Worker Dashboard — Home Screen
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worker = ref.watch(currentWorkerProvider);
    final policy = ref.watch(currentPolicyProvider);
    final lang = ref.watch(languageProvider);
    final zoneStatus = ref.watch(zoneStatusProvider);

    final name = worker?.name ?? 'Worker';
    final pincode = worker?.pincode ?? '500032';

    // Localized labels
    final greetings = {
      'te': 'నమస్కారం, $name! 👋',
      'hi': 'नमस्ते, $name! 👋',
      'ta': 'வணக்கம், $name! 👋',
      'en': 'Hello, $name! 👋',
    };

    final zoneLabels = {
      'te': {'clear': '✅ సురక్షితం', 'alert': '⚠️ హెచ్చరిక', 'disruption': '🔴 అవాంతరం'},
      'hi': {'clear': '✅ सुरक्षित', 'alert': '⚠️ अलर्ट', 'disruption': '🔴 व्यवधान'},
      'ta': {'clear': '✅ பாதுகாப்பு', 'alert': '⚠️ எச்சரிக்கை', 'disruption': '🔴 இடையூறு'},
      'en': {'clear': '✅ Clear', 'alert': '⚠️ Alert', 'disruption': '🔴 Disruption'},
    };

    final sectionLabels = {
      'te': {'coverage': 'కవరేజ్ యాక్టివ్', 'zone': 'జోన్ స్థితి', 'weather': 'ఈ రోజు వాతావరణం', 'premium': 'ఈ వారం ప్రీమియం', 'breakdown': 'వివరాలు చూడండి', 'activity': 'ఇటీవలి కార్యకలాపం'},
      'hi': {'coverage': 'कवरेज सक्रिय', 'zone': 'ज़ोन स्थिति', 'weather': 'आज का मौसम', 'premium': 'इस हफ्ते का प्रीमियम', 'breakdown': 'विवरण देखें', 'activity': 'हाल की गतिविधि'},
      'ta': {'coverage': 'காப்பீடு செயலில்', 'zone': 'மண்டல நிலை', 'weather': 'இன்றைய வானிலை', 'premium': 'இந்த வாரத்தின் பிரீமியம்', 'breakdown': 'விவரங்களைப் பார்', 'activity': 'சமீபத்திய செயல்பாடு'},
      'en': {'coverage': 'Coverage Active', 'zone': 'Zone Status', 'weather': "Today's Weather", 'premium': "This Week's Premium", 'breakdown': 'View Breakdown', 'activity': 'Recent Activity'},
    };
    final sl = sectionLabels[lang] ?? sectionLabels['en']!;
    final zl = zoneLabels[lang] ?? zoneLabels['en']!;

    // Mock weather data
    const weatherTemp = '32°C';
    const weatherDesc = 'Partly Cloudy';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryGreen, AppTheme.accentBlue],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.shield_rounded, size: 22, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Text('GigSafe', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_rounded, size: 14, color: AppTheme.primaryGreen),
                        const SizedBox(width: 4),
                        Text(_getAreaName(pincode), style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Greeting
              Text(
                greetings[lang] ?? greetings['en']!,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              // Coverage status card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryGreen.withValues(alpha: 0.15), AppTheme.accentBlue.withValues(alpha: 0.1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: AppTheme.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(sl['coverage']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          '₹${policy?.coverageAmountWeekly.toInt() ?? 700}/week  •  ${_getTierLabel(policy?.coverageTier ?? 'standard', lang)}',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Zone Status + Weather row
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sl['zone']!, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          const SizedBox(height: 8),
                          Text(
                            zl[zoneStatus] ?? zl['clear']!,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _getStatusColor(zoneStatus),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sl['weather']!, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          const SizedBox(height: 8),
                          const Text(
                            '$weatherTemp, $weatherDesc',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Premium progress card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sl['premium']!, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: (policy?.premiumWeekly ?? 52) / 85,
                              minHeight: 10,
                              backgroundColor: AppTheme.surfaceDark,
                              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryGreen),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '₹${policy?.premiumWeekly.toInt() ?? 52} / ₹85',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => context.go('/premium-breakdown'),
                      child: Row(
                        children: [
                          Text(sl['breakdown']!, style: const TextStyle(color: AppTheme.accentBlue, fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded, size: 16, color: AppTheme.accentBlue),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Recent Activity
              Text(sl['activity']!, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
              const SizedBox(height: 12),
              _buildActivityItem(
                icon: Icons.account_balance_wallet_rounded,
                color: AppTheme.success,
                title: '₹380 credited — Rain event',
                subtitle: 'Jun 14, 2026',
                onTap: () => context.go('/disruption-alert'),
              ),
              const SizedBox(height: 8),
              _buildActivityItem(
                icon: Icons.payment_rounded,
                color: AppTheme.accentBlue,
                title: 'Premium paid — ₹52',
                subtitle: 'Jun 10, 2026',
              ),
              const SizedBox(height: 8),
              _buildActivityItem(
                icon: Icons.check_circle_outline_rounded,
                color: AppTheme.primaryGreen,
                title: 'Policy activated — Standard',
                subtitle: 'Jun 3, 2026',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: GestureDetector(
        onLongPress: () async {
          // Hidden debug trigger
          try {
            final pincode = ref.read(currentWorkerProvider)?.pincode ?? '500032';
            final res = await apiService.checkTriggers(pincode);
            if (res['decisions'].isNotEmpty && res['decisions'][0]['fired'] == true) {
               ref.read(zoneStatusProvider.notifier).state = 'disruption';
               context.go('/disruption-alert');
            } else {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trigger checked, but not fired')));
            }
          } catch(e) {
             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
          }
        },
        child: Container(
          width: 30, height: 30,
          color: Colors.transparent, // Invisible but clickable in corner
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  String _getAreaName(String pincode) {
    const areas = {
      '500032': 'Kukatpally',
      '500081': 'Kondapur',
      '500084': 'Miyapur',
      '500034': 'Secunderabad',
      '500018': 'Ameerpet',
    };
    return areas[pincode] ?? pincode;
  }

  String _getTierLabel(String tier, String lang) {
    final labels = {
      'te': {'basic': 'బేసిక్', 'standard': 'స్టాండర్డ్', 'premium': 'ప్రీమియం'},
      'hi': {'basic': 'बेसिक', 'standard': 'स्टैंडर्ड', 'premium': 'प्रीमियम'},
      'ta': {'basic': 'அடிப்படை', 'standard': 'நிலையான', 'premium': 'பிரீமியம்'},
      'en': {'basic': 'Basic', 'standard': 'Standard', 'premium': 'Premium'},
    };
    return labels[lang]?[tier] ?? tier;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'clear':
        return AppTheme.statusClear;
      case 'alert':
        return AppTheme.statusAlert;
      case 'disruption':
        return AppTheme.statusDisruption;
      default:
        return AppTheme.statusClear;
    }
  }
}
