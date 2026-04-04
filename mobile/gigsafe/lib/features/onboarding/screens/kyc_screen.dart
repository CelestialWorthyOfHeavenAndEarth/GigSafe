import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';

/// Screen 4 — KYC Lite (placeholder for camera functionality)
class KycScreen extends ConsumerWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    final labels = {
      'te': {'title': 'మీ గుర్తింపు ధృవీకరించండి', 'aadhaar': 'ఆధార్ కార్డ్ ఫోటో తీయండి', 'selfie': 'త్వరిత సెల్ఫీ ధృవీకరణ', 'skip': 'ఇప్పుడు దాటవేయండి', 'capture': 'క్యాప్చర్'},
      'hi': {'title': 'अपनी पहचान सत्यापित करें', 'aadhaar': 'आधार कार्ड की फोटो लें', 'selfie': 'त्वरित सेल्फी सत्यापन', 'skip': 'अभी छोड़ें', 'capture': 'कैप्चर'},
      'ta': {'title': 'உங்கள் அடையாளத்தை சரிபார்க்கவும்', 'aadhaar': 'ஆதார் கார்டின் புகைப்படம் எடுக்கவும்', 'selfie': 'வேகமாக செல்ஃபி சரிபார்ப்பு', 'skip': 'இப்போது தவிர்க்கவும்', 'capture': 'கேப்சர்'},
      'en': {'title': 'Verify Your Identity', 'aadhaar': 'Take a photo of your Aadhaar card', 'selfie': 'Quick selfie verification', 'skip': 'Skip for now', 'capture': 'Capture'},
    };
    final l = labels[lang] ?? labels['en']!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding/profile'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l['title']!, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 32),

              // Aadhaar capture card
              _buildKycCard(
                context,
                icon: Icons.credit_card_rounded,
                title: l['aadhaar']!,
                color: AppTheme.accentBlue,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Camera integration available on physical device'),
                      backgroundColor: AppTheme.cardDark,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Selfie/liveness card
              _buildKycCard(
                context,
                icon: Icons.face_rounded,
                title: l['selfie']!,
                color: AppTheme.primaryGreen,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Liveness check available on physical device'),
                      backgroundColor: AppTheme.cardDark,
                    ),
                  );
                },
              ),

              const Spacer(),

              // Skip button
              TextButton(
                onPressed: () => context.go('/onboarding/coverage'),
                child: Text(
                  l['skip']!,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
              ),
              const SizedBox(height: 12),

              // Continue button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () => context.go('/onboarding/coverage'),
                  child: Text(l['capture']!, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKycCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.camera_alt_rounded, size: 14, color: color),
                      const SizedBox(width: 4),
                      Text('Tap to capture', style: TextStyle(color: color, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
