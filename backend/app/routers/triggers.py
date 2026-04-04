"""
Trigger Monitoring Router
POST /triggers/check → Three-source weather fusion, returns trigger decisions.
"""

from fastapi import APIRouter
from datetime import datetime
from app.schemas import TriggerCheckRequest, TriggerCheckResponse
from app.services.weather_fusion import check_all_triggers

router = APIRouter()


@router.post("/check", response_model=TriggerCheckResponse)
async def check_triggers_endpoint(req: TriggerCheckRequest):
    """
    Check all weather/environmental triggers for a given pincode.
    Uses three-source fusion: 2 of 3 sources must agree for a trigger to fire.
    """
    decisions = check_all_triggers(req.pincode)
    return TriggerCheckResponse(
        pincode=req.pincode,
        decisions=decisions,
        checked_at=datetime.utcnow(),
    )
