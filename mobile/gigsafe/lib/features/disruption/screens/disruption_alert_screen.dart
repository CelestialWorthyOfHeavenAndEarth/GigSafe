import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/providers/providers.dart';
import '../../../shared/services/api_service.dart';

/// Disruption Alert Screen — Shows active disruption and payout timeline
class DisruptionAlertScreen extends ConsumerStatefulWidget {
  const DisruptionAlertScreen({super.key});

  @override
  ConsumerState<DisruptionAlertScreen> createState() => _DisruptionAlertScreenState();
}

class _DisruptionAlertScreenState extends ConsumerState<DisruptionAlertScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  Map<String, dynamic>? _apiData;
  bool _isLoading = true;

  // Fallback mock disruption data 
  final _mockEvent = {
    'type': 'heavy_rain',
    'severity': 'full',
    'payout': 380.0,
    'status': 'completed',
    'time': '2:35 PM',
    'upiRef': 'UPI2026061400382',
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _fetchClaim();
  }
  
  Future<void> _fetchClaim() async {
     try {
        final res = await apiService.processClaim('worker_new_001', 'policy_new_001', 'evt_hrain_01');
        if (mounted) setState(() { _apiData = res; _isLoading = false; });
     } catch (e) {
        if (mounted) setState(() => _isLoading = false);
     }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context, ) {
    final lang = ref.watch(languageProvider);
    final worker = ref.watch(currentWorkerProvider);
    final pincode = worker?.pincode ?? '500032';

    final labels = {
      'te': {
        'title': 'అవాంతర హెచ్చరిక',
        'detected': 'అవాంతరం గుర్తించబడింది',
        'processing': '₹${_mockEvent['payout']} మీ UPIకి ప్రాసెస్ అవుతోంది',
        'completed': '₹${_mockEvent['payout']} మీ UPIకి జమ చేయబడింది',
        'step_detected': 'గుర్తించబడింది',
        'step_verified': 'ధృవీకరించబడింది',
        'step_paid': 'చెల్లించబడింది',
        'heavy_rain': '🌧️ భారీ వర్షం',
        'extreme_heat': '🔥 తీవ్ర ఉష్ణోగ్రత',
        'severe_aqi': '💨 తీవ్ర వాయు కాలుష్యం',
        'flood': '🌊 వరదలు',
        'upiRef': 'UPI రిఫరెన్స్',
        'sources': 'డేటా సోర్సెస్ అంగీకరించాయి',
      },
      'hi': {
        'title': 'व्यवधान चेतावनी',
        'detected': 'व्यवधान पाया गया',
        'processing': '₹${_mockEvent['payout']} आपके UPI में प्रोसेस हो रहा है',
        'completed': '₹${_mockEvent['payout']} आपके UPI में जमा किया गया',
        'step_detected': 'पता चला',
        'step_verified': 'सत्यापित',
        'step_paid': 'भुगतान हुआ',
        'heavy_rain': '🌧️ भारी बारिश',
        'extreme_heat': '🔥 अत्यधिक गर्मी',
        'severe_aqi': '💨 गंभीर वायु प्रदूषण',
        'flood': '🌊 बाढ़',
        'upiRef': 'UPI रिफरेंस',
        'sources': 'डेटा स्रोत सहमत हुए',
      },
      'ta': {
        'title': 'இடையூறு எச்சரிக்கை',
        'detected': 'இடையூறு கண்டறியப்பட்டது',
        'processing': '₹${_mockEvent['payout']} உங்கள் UPI-க்கு செயலாக்கப்படுகிறது',
        'completed': '₹${_mockEvent['payout']} உங்கள் UPI-க்கு வரவு வைக்கப்பட்டது',
        'step_detected': 'கண்டறியப்பட்டது',
        'step_verified': 'சரிபார்க்கப்பட்டது',
        'step_paid': 'செலுத்தப்பட்டது',
        'heavy_rain': '🌧️ கனமழை',
        'extreme_heat': '🔥 கடுமையான வெப்பம்',
        'severe_aqi': '💨 கடுமையான காற்று மாசு',
        'flood': '🌊 வெள்ளம்',
        'upiRef': 'UPI குறிப்பு',
        'sources': 'தரவு ஆதாரங்கள் ஒப்புக்கொண்டன',
      },
      'en': {
        'title': 'Disruption Alert',
        'detected': 'Disruption Detected',
        'processing': '₹${_mockEvent['payout']} is being processed to your UPI',
        'completed': '₹${_mockEvent['payout']} has been credited to your UPI',
        'step_detected': 'Detected',
        'step_verified': 'Verified',
        'step_paid': 'Paid',
        'heavy_rain': '🌧️ Heavy Rain',
        'extreme_heat': '🔥 Extreme Heat',
        'severe_aqi': '💨 Severe AQI',
        'flood': '🌊 Flood',
        'upiRef': 'UPI Reference',
        'sources': 'Data sources agreed',
      },
      },
    };
    final l = labels[lang] ?? labels['en']!;
    final eventTypeLabel = l[_mockEvent['type'] as String] ?? _mockEvent['type'] as String;
    
    final finalPayout = _apiData != null ? (_apiData!['claim']['payout_amount'] as num).toDouble() : _mockEvent['payout'] as double;
    final claimStatus = _apiData != null ? _apiData!['claim']['status'] : _mockEvent['status'];
    final isCompleted = claimStatus == 'auto_approved' || claimStatus == 'completed';

    if (_isLoading) {
       return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l['title']!, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 24),

              // Alert card with pulsing animation
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: isCompleted ? 1.0 : _pulseAnimation.value,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isCompleted
                              ? [AppTheme.success.withValues(alpha: 0.2), AppTheme.primaryGreen.withValues(alpha: 0.1)]
                              : [AppTheme.warning.withValues(alpha: 0.2), AppTheme.accentOrange.withValues(alpha: 0.1)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isCompleted ? AppTheme.success.withValues(alpha: 0.4) : AppTheme.warning.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            isCompleted ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                            size: 56,
                            color: isCompleted ? AppTheme.success : AppTheme.warning,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            eventTypeLabel,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_getAreaName(pincode)} • ${_mockEvent['time']}',
                            style: const TextStyle(color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '₹${finalPayout.toInt()}',
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              color: isCompleted ? AppTheme.success : AppTheme.warning,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isCompleted ? '₹$finalPayout ${l['completed']!.substring(l['completed']!.indexOf(' ') + 1)}' : '₹$finalPayout ${l['processing']!.substring(l['processing']!.indexOf(' ') + 1)}',
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Status timeline
              _buildTimeline(l, isCompleted),
              const SizedBox(height: 24),

              // Data sources
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l['sources']!, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 12),
                    _buildSourceChip('OpenWeatherMap', true),
                    const SizedBox(height: 6),
                    _buildSourceChip('IMD', true),
                    const SizedBox(height: 6),
                    _buildSourceChip('AQI India', false),
                  ],
                ),
              ),

              // UPI Reference (if completed)
              if (isCompleted) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, color: AppTheme.success, size: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l['upiRef']!, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          Text(
                            _mockEvent['upiRef'] as String,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline(Map<String, String> l, bool isCompleted) {
    final steps = [
      {'label': 'Detected', 'done': true, 'time': '2:35 PM'},
      {'label': 'Fraud Check Passed', 'done': isCompleted, 'time': isCompleted ? '2:36 PM' : '--'},
      {'label': 'Payout Initiated', 'done': isCompleted, 'time': isCompleted ? '2:37 PM' : '--'},
      {'label': 'UPI Credit Pending', 'done': false, 'time': 'In 4 hours'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: steps.asMap().entries.map((entry) {
          final i = entry.key;
          final step = entry.value;
          final isDone = step['done'] as bool;
          final isLast = i == steps.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline dot + line
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isDone ? AppTheme.success : AppTheme.surfaceDark,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDone ? AppTheme.success : AppTheme.textSecondary,
                        width: 2,
                      ),
                    ),
                    child: isDone ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 32,
                      color: isDone ? AppTheme.success : AppTheme.surfaceDark,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              // Label + time
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        step['label'] as String,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: isDone ? FontWeight.w600 : FontWeight.w400,
                          color: isDone ? AppTheme.textPrimary : AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        step['time'] as String,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSourceChip(String name, bool agreed) {
    return Row(
      children: [
        Icon(
          agreed ? Icons.check_circle_rounded : Icons.cancel_rounded,
          size: 16,
          color: agreed ? AppTheme.success : AppTheme.textSecondary,
        ),
        const SizedBox(width: 8),
        Text(name, style: TextStyle(fontSize: 13, color: agreed ? Colors.white : AppTheme.textSecondary)),
      ],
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
}
