"""
Claims Processing Router
POST /claims/process → Fraud scoring + three-tier claim decision.
"""

from fastapi import APIRouter
from app.schemas import ClaimProcessRequest, ClaimProcessResponse
from app.ml.fraud_model import process_claim

router = APIRouter()


@router.post("/process", response_model=ClaimProcessResponse)
async def process_claim_endpoint(req: ClaimProcessRequest):
    """
    Process a new claim:
    1. Run fraud rule engine (5 signals)
    2. Compute fraud score
    3. Determine status: auto_approved / soft_verify / under_review
    4. Calculate personalized payout amount
    5. For under_review: initiate 50% advance payout
    """
    result = process_claim(
        worker_uid=req.worker_uid,
        policy_id=req.policy_id,
        event_id=req.event_id,
        gps_location=req.gps_location,
        ip_address=req.ip_address,
        device_fingerprint=req.device_fingerprint,
    )
    return result


@router.get("/{claim_id}")
async def get_claim(claim_id: str):
    """Get claim details by ID (mock for now)."""
    return {"claim_id": claim_id, "status": "not_found", "message": "Connect Firebase to enable claim lookup"}
