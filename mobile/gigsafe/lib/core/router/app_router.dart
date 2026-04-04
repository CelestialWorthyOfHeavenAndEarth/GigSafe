import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/onboarding/screens/phone_entry_screen.dart';
import '../../features/onboarding/screens/otp_screen.dart';
import '../../features/onboarding/screens/profile_setup_screen.dart';
import '../../features/onboarding/screens/kyc_screen.dart';
import '../../features/onboarding/screens/coverage_selection_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/policy/screens/premium_breakdown_screen.dart';
import '../../features/disruption/screens/disruption_alert_screen.dart';
import '../shell/app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/onboarding/phone',
  routes: [
    // Onboarding flow
    GoRoute(
      path: '/onboarding/phone',
      name: 'phone-entry',
      builder: (context, state) => const PhoneEntryScreen(),
    ),
    GoRoute(
      path: '/onboarding/otp',
      name: 'otp-verify',
      builder: (context, state) {
        final phone = state.uri.queryParameters['phone'] ?? '';
        return OtpScreen(phone: phone);
      },
    ),
    GoRoute(
      path: '/onboarding/profile',
      name: 'profile-setup',
      builder: (context, state) => const ProfileSetupScreen(),
    ),
    GoRoute(
      path: '/onboarding/kyc',
      name: 'kyc',
      builder: (context, state) => const KycScreen(),
    ),
    GoRoute(
      path: '/onboarding/coverage',
      name: 'coverage-selection',
      builder: (context, state) => const CoverageSelectionScreen(),
    ),

    // Main app with bottom nav
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          name: 'dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/premium-breakdown',
          name: 'premium-breakdown',
          builder: (context, state) => const PremiumBreakdownScreen(),
        ),
        GoRoute(
          path: '/disruption-alert',
          name: 'disruption-alert',
          builder: (context, state) => const DisruptionAlertScreen(),
        ),
      ],
    ),
  ],
);
