/// Data models for GigSafe Flutter app
/// Mirror the backend Pydantic schemas for type safety.

class Worker {
  final String uid;
  final String name;
  final String phone;
  final String preferredLanguage;
  final String platform;
  final String pincode;
  final String deviceFingerprint;
  final double earningsBaselineDaily;
  final DateTime registrationDate;
  final String kycStatus;
  final String? activePolicyId;

  Worker({
    required this.uid,
    required this.name,
    required this.phone,
    this.preferredLanguage = 'te',
    required this.platform,
    required this.pincode,
    this.deviceFingerprint = '',
    this.earningsBaselineDaily = 0,
    required this.registrationDate,
    this.kycStatus = 'pending',
    this.activePolicyId,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      preferredLanguage: json['preferred_language'] ?? 'te',
      platform: json['platform'] ?? 'zepto',
      pincode: json['pincode'] ?? '',
      deviceFingerprint: json['device_fingerprint'] ?? '',
      earningsBaselineDaily: (json['earnings_baseline_daily'] ?? 0).toDouble(),
      registrationDate: DateTime.tryParse(json['registration_date'] ?? '') ?? DateTime.now(),
      kycStatus: json['kyc_status'] ?? 'pending',
      activePolicyId: json['active_policy_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'name': name,
    'phone': phone,
    'preferred_language': preferredLanguage,
    'platform': platform,
    'pincode': pincode,
    'device_fingerprint': deviceFingerprint,
    'earnings_baseline_daily': earningsBaselineDaily,
    'registration_date': registrationDate.toIso8601String(),
    'kyc_status': kycStatus,
    'active_policy_id': activePolicyId,
  };
}


class PremiumBreakdown {
  final double baseRate;
  final double zoneMultiplier;
  final double seasonFactor;
  final double coverageTierFactor;
  final double claimsHistoryAdjustment;
  final double workingHoursFactor;

  PremiumBreakdown({
    required this.baseRate,
    required this.zoneMultiplier,
    required this.seasonFactor,
    required this.coverageTierFactor,
    required this.claimsHistoryAdjustment,
    required this.workingHoursFactor,
  });

  factory PremiumBreakdown.fromJson(Map<String, dynamic> json) {
    return PremiumBreakdown(
      baseRate: (json['base_rate'] ?? 0).toDouble(),
      zoneMultiplier: (json['zone_multiplier'] ?? 1).toDouble(),
      seasonFactor: (json['season_factor'] ?? 1).toDouble(),
      coverageTierFactor: (json['coverage_tier_factor'] ?? 1).toDouble(),
      claimsHistoryAdjustment: (json['claims_history_adjustment'] ?? 1).toDouble(),
      workingHoursFactor: (json['working_hours_factor'] ?? 1).toDouble(),
    );
  }
}


class Policy {
  final String policyId;
  final String workerUid;
  final String coverageTier;
  final double coverageAmountWeekly;
  final double premiumWeekly;
  final PremiumBreakdown premiumBreakdown;
  final DateTime startDate;
  final String status;
  final int weeksWithoutClaim;

  Policy({
    required this.policyId,
    required this.workerUid,
    required this.coverageTier,
    required this.coverageAmountWeekly,
    required this.premiumWeekly,
    required this.premiumBreakdown,
    required this.startDate,
    this.status = 'active',
    this.weeksWithoutClaim = 0,
  });

  factory Policy.fromJson(Map<String, dynamic> json) {
    return Policy(
      policyId: json['policy_id'] ?? '',
      workerUid: json['worker_uid'] ?? '',
      coverageTier: json['coverage_tier'] ?? 'basic',
      coverageAmountWeekly: (json['coverage_amount_weekly'] ?? 0).toDouble(),
      premiumWeekly: (json['premium_weekly'] ?? 0).toDouble(),
      premiumBreakdown: PremiumBreakdown.fromJson(json['premium_breakdown'] ?? {}),
      startDate: DateTime.tryParse(json['start_date'] ?? '') ?? DateTime.now(),
      status: json['status'] ?? 'active',
      weeksWithoutClaim: json['weeks_without_claim'] ?? 0,
    );
  }
}


class WeatherReading {
  final double tempCelsius;
  final double rainfallMmHr;
  final int aqi;
  final double windKmh;
  final DateTime timestamp;

  WeatherReading({
    required this.tempCelsius,
    required this.rainfallMmHr,
    required this.aqi,
    required this.windKmh,
    required this.timestamp,
  });

  factory WeatherReading.fromJson(Map<String, dynamic> json) {
    return WeatherReading(
      tempCelsius: (json['temp_celsius'] ?? 0).toDouble(),
      rainfallMmHr: (json['rainfall_mm_hr'] ?? 0).toDouble(),
      aqi: json['aqi'] ?? 0,
      windKmh: (json['wind_kmh'] ?? 0).toDouble(),
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}


class DisruptionEvent {
  final String eventId;
  final String pincode;
  final String triggerType;
  final String severity;
  final DateTime detectedAt;
  final DateTime? resolvedAt;
  final List<String> dataSourcesAgreed;

  DisruptionEvent({
    required this.eventId,
    required this.pincode,
    required this.triggerType,
    required this.severity,
    required this.detectedAt,
    this.resolvedAt,
    this.dataSourcesAgreed = const [],
  });

  factory DisruptionEvent.fromJson(Map<String, dynamic> json) {
    return DisruptionEvent(
      eventId: json['event_id'] ?? '',
      pincode: json['pincode'] ?? '',
      triggerType: json['trigger_type'] ?? '',
      severity: json['severity'] ?? 'partial',
      detectedAt: DateTime.tryParse(json['detected_at'] ?? '') ?? DateTime.now(),
      resolvedAt: json['resolved_at'] != null ? DateTime.tryParse(json['resolved_at']) : null,
      dataSourcesAgreed: List<String>.from(json['data_sources_agreed'] ?? []),
    );
  }
}


class Claim {
  final String claimId;
  final String workerUid;
  final String policyId;
  final String eventId;
  final DateTime submittedAt;
  final double payoutAmount;
  final double fraudScore;
  final List<String> fraudSignals;
  final String status;
  final String paymentStatus;
  final String? razorpayPayoutId;
  final double advancePaid;

  Claim({
    required this.claimId,
    required this.workerUid,
    required this.policyId,
    required this.eventId,
    required this.submittedAt,
    required this.payoutAmount,
    this.fraudScore = 0,
    this.fraudSignals = const [],
    this.status = 'auto_approved',
    this.paymentStatus = 'pending',
    this.razorpayPayoutId,
    this.advancePaid = 0,
  });

  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      claimId: json['claim_id'] ?? '',
      workerUid: json['worker_uid'] ?? '',
      policyId: json['policy_id'] ?? '',
      eventId: json['event_id'] ?? '',
      submittedAt: DateTime.tryParse(json['submitted_at'] ?? '') ?? DateTime.now(),
      payoutAmount: (json['payout_amount'] ?? 0).toDouble(),
      fraudScore: (json['fraud_score'] ?? 0).toDouble(),
      fraudSignals: List<String>.from(json['fraud_signals'] ?? []),
      status: json['status'] ?? 'auto_approved',
      paymentStatus: json['payment_status'] ?? 'pending',
      razorpayPayoutId: json['razorpay_payout_id'],
      advancePaid: (json['advance_paid'] ?? 0).toDouble(),
    );
  }
}
