"""
GigSafe Backend — Pydantic Schemas
All data models for the GigSafe parametric insurance platform.
"""

from pydantic import BaseModel, Field
from typing import Optional, List, Literal
from datetime import datetime
from enum import Enum


# ---------- Enums ----------

class Language(str, Enum):
    TELUGU = "te"
    HINDI = "hi"
    TAMIL = "ta"
    ENGLISH = "en"


class Platform(str, Enum):
    ZEPTO = "zepto"
    BLINKIT = "blinkit"
    SWIGGY_INSTAMART = "swiggy_instamart"


class KYCStatus(str, Enum):
    PENDING = "pending"
    VERIFIED = "verified"
    FAILED = "failed"


class CoverageTier(str, Enum):
    BASIC = "basic"
    STANDARD = "standard"
    PREMIUM = "premium"


class PolicyStatus(str, Enum):
    ACTIVE = "active"
    PAUSED = "paused"
    EXPIRED = "expired"


class TriggerType(str, Enum):
    HEAVY_RAIN = "heavy_rain"
    EXTREME_HEAT = "extreme_heat"
    SEVERE_AQI = "severe_aqi"
    FLOOD = "flood"
    CURFEW = "curfew"


class Severity(str, Enum):
    PARTIAL = "partial"
    FULL = "full"


class ClaimStatus(str, Enum):
    AUTO_APPROVED = "auto_approved"
    SOFT_VERIFY = "soft_verify"
    UNDER_REVIEW = "under_review"
    APPROVED = "approved"
    REJECTED = "rejected"
    APPEALED = "appealed"


class PaymentStatus(str, Enum):
    PENDING = "pending"
    INITIATED = "initiated"
    COMPLETED = "completed"
    FAILED = "failed"


# ---------- Models ----------

class Worker(BaseModel):
    uid: str
    name: str
    phone: str = Field(..., pattern=r"^\+91\d{10}$")
    preferred_language: Language = Language.TELUGU
    platform: Platform
    pincode: str = Field(..., min_length=6, max_length=6)
    device_fingerprint: str
    earnings_baseline_daily: float = 0.0
    registration_date: datetime
    kyc_status: KYCStatus = KYCStatus.PENDING
    active_policy_id: Optional[str] = None


class PremiumBreakdown(BaseModel):
    base_rate: float
    zone_multiplier: float
    season_factor: float
    coverage_tier_factor: float
    claims_history_adjustment: float
    working_hours_factor: float


class Policy(BaseModel):
    policy_id: str
    worker_uid: str
    coverage_tier: CoverageTier
    coverage_amount_weekly: float  # 400 | 700 | 1000
    premium_weekly: float  # ₹35–₹85
    premium_breakdown: PremiumBreakdown
    start_date: datetime
    status: PolicyStatus = PolicyStatus.ACTIVE
    weeks_without_claim: int = 0


class WeatherReading(BaseModel):
    source: str
    temp_celsius: float
    rainfall_mm_hr: float
    aqi: int
    wind_kmh: float
    humidity_pct: float = 0.0
    timestamp: datetime


class DisruptionEvent(BaseModel):
    event_id: str
    pincode: str
    trigger_type: TriggerType
    severity: Severity
    detected_at: datetime
    resolved_at: Optional[datetime] = None
    data_sources_agreed: List[str]
    raw_readings: dict


class Claim(BaseModel):
    claim_id: str
    worker_uid: str
    policy_id: str
    event_id: str
    submitted_at: datetime
    payout_amount: float
    fraud_score: float = 0.0
    fraud_signals: List[str] = []
    status: ClaimStatus = ClaimStatus.AUTO_APPROVED
    payment_status: PaymentStatus = PaymentStatus.PENDING
    razorpay_payout_id: Optional[str] = None
    advance_paid: float = 0.0
    verification_video_url: Optional[str] = None
    appeal_evidence_url: Optional[str] = None


class ZoneRiskScore(BaseModel):
    pincode: str
    city: str
    area: Optional[str] = None
    flood_risk: float = Field(..., ge=0.0, le=1.0)
    heat_risk: float = Field(..., ge=0.0, le=1.0)
    aqi_risk: float = Field(..., ge=0.0, le=1.0)
    composite_score: float = Field(..., ge=0.0, le=1.0)
    latitude: float = 0.0
    longitude: float = 0.0
    last_updated: datetime


# ---------- Request / Response Models ----------

class PremiumCalculateRequest(BaseModel):
    worker_uid: str
    pincode: str
    coverage_tier: CoverageTier
    week_start_date: str  # ISO date string


class PremiumCalculateResponse(BaseModel):
    premium_weekly: float
    coverage_amount_weekly: float
    breakdown: PremiumBreakdown
    shap_values: dict  # factor_name → contribution


class TriggerCheckRequest(BaseModel):
    pincode: str


class TriggerDecision(BaseModel):
    fired: bool
    trigger_type: Optional[TriggerType] = None
    severity: Optional[Severity] = None
    sources_agreed: List[str] = []
    raw_readings: dict = {}


class TriggerCheckResponse(BaseModel):
    pincode: str
    decisions: List[TriggerDecision]
    checked_at: datetime


class ClaimProcessRequest(BaseModel):
    worker_uid: str
    policy_id: str
    event_id: str
    gps_location: Optional[dict] = None  # {"lat": float, "lng": float}
    ip_address: Optional[str] = None
    device_fingerprint: Optional[str] = None


class ClaimProcessResponse(BaseModel):
    claim: Claim
    fraud_explanation: dict  # Signal-level explanations


class FraudSignalDetail(BaseModel):
    signal_name: str
    fired: bool
    weight: int
    explanation: str


class EarningsBaseline(BaseModel):
    worker_uid: str
    daily_baseline: float
    weekly_baseline: float
    weeks_of_data: int
    trend: Literal["rising", "stable", "declining"]


class WorkerRegistrationRequest(BaseModel):
    name: str
    phone: str
    preferred_language: Language = Language.TELUGU
    platform: Platform
    pincode: str


class WorkerRegistrationResponse(BaseModel):
    uid: str
    worker: Worker
    message: str
