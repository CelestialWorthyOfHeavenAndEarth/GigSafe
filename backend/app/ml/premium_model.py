"""
Premium Calculation Model
Deterministic pricing engine (ready for RandomForest swap).
Factors: zone risk, season, coverage tier, claims history, working hours.
"""

import json
import os
from datetime import datetime
from app.schemas import (
    PremiumCalculateResponse,
    PremiumBreakdown,
    CoverageTier,
)

# Load zone risk data
_ZONE_DATA = {}


def _load_zones():
    global _ZONE_DATA
    if _ZONE_DATA:
        return
    paths = [
        os.path.join(os.path.dirname(__file__), "..", "..", "..", "data", "zone_risk_scores.json"),
        os.path.join(os.path.dirname(__file__), "..", "..", "data", "zone_risk_scores.json"),
    ]
    for p in paths:
        ap = os.path.abspath(p)
        if os.path.exists(ap):
            with open(ap, "r", encoding="utf-8") as f:
                zones = json.load(f)
                _ZONE_DATA = {z["pincode"]: z for z in zones}
                return


# Coverage tier configs
TIER_CONFIG = {
    CoverageTier.BASIC: {"coverage_weekly": 400, "base_premium": 35, "tier_factor": 1.0},
    CoverageTier.STANDARD: {"coverage_weekly": 700, "base_premium": 55, "tier_factor": 1.35},
    CoverageTier.PREMIUM: {"coverage_weekly": 1000, "base_premium": 70, "tier_factor": 1.65},
}


def _get_season_factor(month: int) -> float:
    """Seasonal risk multiplier based on month."""
    # Monsoon (Jun-Sep): highest risk
    if month in [6, 7, 8, 9]:
        return 1.4
    # Summer (Mar-May): high heat risk
    elif month in [3, 4, 5]:
        return 1.2
    # Winter (Nov-Jan): moderate AQI risk
    elif month in [11, 12, 1]:
        return 1.1
    # Post-monsoon (Oct): transitional
    else:
        return 1.0


def _get_zone_multiplier(pincode: str) -> float:
    """Zone risk multiplier based on composite score."""
    _load_zones()
    zone = _ZONE_DATA.get(pincode)
    if not zone:
        return 1.0  # Default for unknown zones
    
    composite = zone.get("composite_score", 0.5)
    # Scale: 0.0 → 0.85x (low risk discount), 1.0 → 1.5x (high risk surcharge)
    return 0.85 + (composite * 0.65)


def _get_claims_adjustment(weeks_without_claim: int = 0) -> float:
    """No-claim discount: rewards workers who haven't claimed recently."""
    if weeks_without_claim >= 12:
        return 0.85  # 15% discount
    elif weeks_without_claim >= 8:
        return 0.90  # 10% discount
    elif weeks_without_claim >= 4:
        return 0.95  # 5% discount
    else:
        return 1.0   # No discount


def _get_working_hours_factor(is_peak_hours: bool = True) -> float:
    """Premium adjustment for workers who primarily work peak hours."""
    return 1.1 if is_peak_hours else 1.0


def calculate_premium(
    worker_uid: str,
    pincode: str,
    coverage_tier: CoverageTier,
    week_start_date: str,
    weeks_without_claim: int = 4,
    is_peak_hours: bool = True,
) -> PremiumCalculateResponse:
    """
    Calculate personalized weekly premium.
    
    Formula: base_rate × zone_multiplier × season_factor × tier_factor × claims_adj × hours_factor
    """
    # Parse week start date for seasonal factor
    try:
        dt = datetime.fromisoformat(week_start_date.replace("Z", "+00:00"))
        month = dt.month
    except (ValueError, AttributeError):
        month = datetime.utcnow().month

    tier = TIER_CONFIG[coverage_tier]
    base_rate = tier["base_premium"]
    zone_multiplier = _get_zone_multiplier(pincode)
    season_factor = _get_season_factor(month)
    tier_factor = tier["tier_factor"]
    claims_adj = _get_claims_adjustment(weeks_without_claim)
    hours_factor = _get_working_hours_factor(is_peak_hours)

    # Calculate final premium
    premium = base_rate * zone_multiplier * season_factor * claims_adj * hours_factor
    # Clamp to reasonable range
    premium = max(35.0, min(premium, 85.0))
    premium = round(premium, 2)

    breakdown = PremiumBreakdown(
        base_rate=base_rate,
        zone_multiplier=round(zone_multiplier, 3),
        season_factor=round(season_factor, 2),
        coverage_tier_factor=round(tier_factor, 2),
        claims_history_adjustment=round(claims_adj, 2),
        working_hours_factor=round(hours_factor, 2),
    )

    # SHAP-like explanations (contribution of each factor to final premium)
    baseline_premium = 50.0  # Average premium across all workers
    shap_values = {
        "base_rate": round(base_rate - baseline_premium, 2),
        "zone_risk": round((zone_multiplier - 1.0) * base_rate, 2),
        "seasonal_risk": round((season_factor - 1.0) * base_rate, 2),
        "coverage_tier": round((tier_factor - 1.0) * 10, 2),
        "no_claim_discount": round((claims_adj - 1.0) * base_rate, 2),
        "working_hours": round((hours_factor - 1.0) * base_rate, 2),
    }

    return PremiumCalculateResponse(
        premium_weekly=premium,
        coverage_amount_weekly=tier["coverage_weekly"],
        breakdown=breakdown,
        shap_values=shap_values,
    )
