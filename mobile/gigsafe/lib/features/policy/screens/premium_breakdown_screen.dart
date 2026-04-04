import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';

/// Premium Breakdown Screen — Shows each factor with visual weight bars
class PremiumBreakdownScreen extends ConsumerWidget {
  const PremiumBreakdownScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policy = ref.watch(currentPolicyProvider);
    final lang = ref.watch(languageProvider);
    final breakdown = policy?.premiumBreakdown;

    final labels = {
      'te': {
        'title': 'ప్రీమియం వివరాలు',
        'total': 'మొత్తం ప్రీమియం',
        'base': 'బేస్ రేటు', 'baseDesc': 'మీ కవరేజ్ టైర్ కోసం బేస్ ప్రీమియం రేటు',
        'zone': 'జోన్ రిస్క్', 'zoneDesc': 'మీ డెలివరీ జోన్ రిస్క్ లెవెల్',
        'season': 'రుతుపవన రిస్క్', 'seasonDesc': 'ఈ వారం రుతుపవనాలు సాధారణం కంటే ఎక్కువగా ఉన్నాయి',
        'tier': 'కవరేజ్ టైర్', 'tierDesc': 'మీరు ఎంచుకున్న కవరేజ్ స్థాయి',
        'claims': 'క్లెయిమ్ హిస్టరీ', 'claimsDesc': 'క్లెయిమ్-ఫ్రీ వారాలకు తగ్గింపు',
        'hours': 'పని గంటలు', 'hoursDesc': 'పీక్ అవర్స్ పని విధానం సర్దుబాటు',
      },
      'hi': {
        'title': 'प्रीमियम विवरण',
        'total': 'कुल प्रीमियम',
        'base': 'बेस रेट', 'baseDesc': 'आपके कवरेज टियर का बेस प्रीमियम दर',
        'zone': 'ज़ोन जोखिम', 'zoneDesc': 'आपके डिलीवरी ज़ोन का जोखिम स्तर',
        'season': 'मौसमी जोखिम', 'seasonDesc': 'इस हफ्ते मानसून सामान्य से अधिक सक्रिय है',
        'tier': 'कवरेज टियर', 'tierDesc': 'आपका चुना हुआ कवरेज स्तर',
        'claims': 'क्लेम इतिहास', 'claimsDesc': 'बिना क्लेम वाले हफ्तों के लिए छूट',
        'hours': 'काम के घंटे', 'hoursDesc': 'पीक समय कार्य पैटर्न समायोजन',
      },
      'ta': {
        'title': 'பிரீமியம் விவரங்கள்',
        'total': 'மொத்த பிரீமியம்',
        'base': 'அடிப்படை விகிதம்', 'baseDesc': 'உங்கள் காப்பீடு நிலைக்கான அடிப்படை பிரீமியம் விகிதம்',
        'zone': 'மண்டல ஆபத்து', 'zoneDesc': 'உங்கள் டெலிவரி மண்டல ஆபத்து நிலை',
        'season': 'பருவகால ஆபத்து', 'seasonDesc': 'இந்த வாரம் பருவமழை வழக்கத்தை விட அதிகமாக உள்ளது',
        'tier': 'காப்பீடு நிலை', 'tierDesc': 'நீங்கள் தேர்ந்தெடுத்த காப்பீடு நிலை',
        'claims': 'க்ளைம் வரலாறு', 'claimsDesc': 'கோரிக்கை இல்லாத வாரங்களுக்கு தள்ளுபடி',
        'hours': 'வேலை நேரம்', 'hoursDesc': 'உச்ச நேர வேலை முறை சரிசெய்தல்',
      },
      'en': {
        'title': 'Premium Breakdown',
        'total': 'Total Premium',
        'base': 'Base Rate', 'baseDesc': 'Base premium rate for your coverage tier',
        'zone': 'Zone Risk', 'zoneDesc': 'Risk level of your delivery zone',
        'season': 'Seasonal Risk', 'seasonDesc': 'Monsoon activity is higher than normal this week',
        'tier': 'Coverage Tier', 'tierDesc': 'Your selected coverage level',
        'claims': 'Claims History', 'claimsDesc': 'Discount for claim-free weeks',
        'hours': 'Working Hours', 'hoursDesc': 'Peak hours working pattern adjustment',
      },
    };
    final apiData = ref.watch(premiumBreakdownProvider);
    final isLoaded = apiData.isNotEmpty;

    // Use API Shap explanations if available
    final shapMap = isLoaded ? (apiData['shap_explanations'][lang] as Map<String, dynamic>?) ?? {} : {};
    
    // Fallbacks
    final l = labels[lang] ?? labels['en']!;
    
    String getShap(String key, String fallback) {
      if(!isLoaded) return fallback;
      return shapMap['${key}_desc'] ?? fallback;
    }

    final factors = [
      _FactorRow(l['base']!, getShap('base_rate', l['baseDesc']!), '₹${breakdown?.baseRate.toInt() ?? 55}', null, AppTheme.accentBlue, 0.7),
      _FactorRow(l['zone']!, getShap('zone_risk', l['zoneDesc']!), '×${breakdown?.zoneMultiplier.toStringAsFixed(2) ?? '1.19'}', null, AppTheme.warning, _normalizedValue(breakdown?.zoneMultiplier ?? 1.0)),
      _FactorRow(l['season']!, getShap('season_factor', l['seasonDesc']!), '×${breakdown?.seasonFactor.toStringAsFixed(2) ?? '1.2'}', null, AppTheme.accentOrange, _normalizedValue(breakdown?.seasonFactor ?? 1.0)),
      _FactorRow(l['tier']!, getShap('coverage_tier', l['tierDesc']!), '×${breakdown?.coverageTierFactor.toStringAsFixed(2) ?? '1.35'}', null, AppTheme.primaryGreen, _normalizedValue(breakdown?.coverageTierFactor ?? 1.0)),
      _FactorRow(l['claims']!, getShap('claims_history', l['claimsDesc']!), '×${breakdown?.claimsHistoryAdjustment.toStringAsFixed(2) ?? '0.95'}', breakdown != null && breakdown.claimsHistoryAdjustment < 1.0 ? true : false, AppTheme.success, _normalizedValue(breakdown?.claimsHistoryAdjustment ?? 1.0)),
      _FactorRow(l['hours']!, getShap('working_hours', l['hoursDesc']!), '×${breakdown?.workingHoursFactor.toStringAsFixed(2) ?? '1.1'}', null, AppTheme.info, _normalizedValue(breakdown?.workingHoursFactor ?? 1.0)),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(l['title']!, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                '${_getTierLabel(policy?.coverageTier ?? 'standard', lang)} • ₹${policy?.coverageAmountWeekly.toInt() ?? 700}/week',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),

              // Factor rows
              ...factors.map((f) => _buildFactorRow(context, f)),

              const SizedBox(height: 16),
              const Divider(color: AppTheme.cardDark, thickness: 2),
              const SizedBox(height: 16),

              // Total
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryGreen.withValues(alpha: 0.15), AppTheme.accentBlue.withValues(alpha: 0.1)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l['total']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text(
                      '₹${policy?.premiumWeekly.toInt() ?? 52}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.primaryGreen),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFactorRow(BuildContext context, _FactorRow factor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(factor.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                Row(
                  children: [
                    Text(
                      factor.value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: factor.isDiscount == true ? AppTheme.success : factor.color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: AppTheme.surfaceDark,
                            title: Text(factor.label),
                            content: Text(factor.description, style: const TextStyle(color: AppTheme.textSecondary)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: factor.color.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.help_outline_rounded, size: 14, color: factor.color),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Visual weight bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: factor.barValue,
                minHeight: 6,
                backgroundColor: AppTheme.surfaceDark,
                valueColor: AlwaysStoppedAnimation(factor.color),
              ),
            ),
            const SizedBox(height: 6),
            Text(factor.description, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }

  double _normalizedValue(double multiplier) {
    // Normalize multiplier to 0-1 range for progress bar (0.8 → 0.0, 1.5 → 1.0)
    return ((multiplier - 0.8) / 0.7).clamp(0.0, 1.0);
  }

  String _getTierLabel(String tier, String lang) {
    final labels = {
      'te': {'basic': 'బేసిక్', 'standard': 'స్టాండర్డ్', 'premium': 'ప్రీమియం'},
      'hi': {'basic': 'बेसिक', 'standard': 'स्टैंडर्ड', 'premium': 'प्रीमियम'},
      'ta': {'basic': 'அடிப்படை', 'standard': 'நிலையான', 'premium': 'பிரீமியம்'},
      'en': {'basic': 'Basic Tier', 'standard': 'Standard Tier', 'premium': 'Premium Tier'},
    };
    return labels[lang]?[tier] ?? tier;
  }
}

class _FactorRow {
  final String label;
  final String description;
  final String value;
  final bool? isDiscount;
  final Color color;
  final double barValue;

  _FactorRow(this.label, this.description, this.value, this.isDiscount, this.color, this.barValue);
}
