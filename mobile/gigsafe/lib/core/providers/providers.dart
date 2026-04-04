import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/models.dart';

/// Current worker state
final currentWorkerProvider = StateProvider<Worker?>((ref) => null);

/// Selected language
final languageProvider = StateProvider<String>((ref) => 'te');

/// Current policy
final currentPolicyProvider = StateProvider<Policy?>((ref) => null);

/// Weather reading for worker's zone
final weatherProvider = StateProvider<WeatherReading?>((ref) => null);

/// Active disruption events
final disruptionEventsProvider = StateProvider<List<DisruptionEvent>>((ref) => []);

/// Claims history
final claimsProvider = StateProvider<List<Claim>>((ref) => []);

/// Zone status: 'clear', 'alert', 'disruption'
final zoneStatusProvider = StateProvider<String>((ref) => 'clear');

/// Onboarding state
final onboardingPhoneProvider = StateProvider<String>((ref) => '');
final onboardingNameProvider = StateProvider<String>((ref) => '');
final onboardingPlatformProvider = StateProvider<String>((ref) => '');
final onboardingPincodeProvider = StateProvider<String>((ref) => '');

/// Premium breakdown from backend
final premiumBreakdownProvider = StateProvider<Map<String, dynamic>>((ref) => {});
