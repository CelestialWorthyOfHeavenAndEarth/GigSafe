"""
Premium Calculation Router
POST /premium/calculate → Dynamic premium based on zone risk, season, tier, claims history.
"""

from fastapi import APIRouter
from app.schemas import (
    PremiumCalculateRequest,
    PremiumCalculateResponse,
    PremiumBreakdown,
    CoverageTier,
)
from app.ml.premium_model import calculate_premium

router = APIRouter()


@router.post("/calculate", response_model=PremiumCalculateResponse)
async def calculate_premium_endpoint(req: PremiumCalculateRequest):
    """
    Calculate dynamic weekly premium for a worker based on:
    - Zone risk score (pincode-based)
    - Seasonal factors (monsoon, summer, winter)
    - Coverage tier (basic/standard/premium)
    - Claims history (no-claim discount)
    - Working hours pattern
    """
    result = calculate_premium(
        worker_uid=req.worker_uid,
        pincode=req.pincode,
        coverage_tier=req.coverage_tier,
        week_start_date=req.week_start_date,
    )
    return result
