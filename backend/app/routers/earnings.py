"""
Earnings Router
GET /earnings/{worker_uid}/baseline → Worker earnings baseline for payout calculation.
"""

from fastapi import APIRouter
from app.schemas import EarningsBaseline

router = APIRouter()

# Mock earnings data (replace with Firestore queries)
MOCK_EARNINGS = {
    "worker_001": {"daily": 650, "weeks": 12, "trend": "stable"},
    "worker_002": {"daily": 720, "weeks": 8, "trend": "rising"},
    "worker_003": {"daily": 580, "weeks": 10, "trend": "declining"},
    "worker_004": {"daily": 690, "weeks": 4, "trend": "stable"},
    "worker_005": {"daily": 610, "weeks": 6, "trend": "rising"},
}


@router.get("/{worker_uid}/baseline", response_model=EarningsBaseline)
async def get_earnings_baseline(worker_uid: str):
    """
    Get worker's earnings baseline for personalized payout calculation.
    Based on rolling 4-week average of daily earnings.
    """
    if worker_uid in MOCK_EARNINGS:
        data = MOCK_EARNINGS[worker_uid]
        return EarningsBaseline(
            worker_uid=worker_uid,
            daily_baseline=data["daily"],
            weekly_baseline=data["daily"] * 6,  # 6 working days
            weeks_of_data=data["weeks"],
            trend=data["trend"],
        )

    # Default for unknown workers
    return EarningsBaseline(
        worker_uid=worker_uid,
        daily_baseline=500.0,
        weekly_baseline=3000.0,
        weeks_of_data=0,
        trend="stable",
    )
