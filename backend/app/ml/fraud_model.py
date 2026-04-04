"""
Fraud Detection — Rule Engine + Three-Tier Scoring
5 fraud signals with weighted scoring → auto_approved / soft_verify / under_review
"""

import uuid
from datetime import datetime
from typing import Optional, List
from app.schemas import (
    Claim,
    ClaimProcessResponse,
    ClaimStatus,
    PaymentStatus,
    FraudSignalDetail,
)
from app.services.payout_service import payout_service


# ---------- Fraud Rules ----------

def check_gps_ip_mismatch(
    gps_location: Optional[dict],
    ip_address: Optional[str],
    worker_pincode: str,
) -> FraudSignalDetail:
    """
    Check if GPS location and IP geolocation are in different zones.
    Weight: 20
    """
    fired = False
    explanation = "GPS and IP locations are consistent"

    if gps_location and ip_address:
        # In production: reverse-geocode GPS + geolocate IP → compare pincodes
        # Mock: flag if ip_address contains a known mismatched area name
        mismatched_areas = ["miyapur", "chennai", "mumbai", "delhi"]
        if any(area in (ip_address or "").lower() for area in mismatched_areas):
            fired = True
            explanation = "GPS location does not match IP geolocation area"

    return FraudSignalDetail(
        signal_name="gps_ip_mismatch",
        fired=fired,
        weight=20,
        explanation=explanation,
    )


def check_burst_filing(
    worker_uid: str,
    recent_claims_count: int = 0,
) -> FraudSignalDetail:
    """
    Check if worker has filed multiple claims in a short window.
    Weight: 25
    """
    # Flag if more than 3 claims in the past 7 days
    fired = recent_claims_count > 3
    explanation = (
        f"Worker filed {recent_claims_count} claims in the past 7 days — exceeds threshold"
        if fired
        else f"Normal claim frequency ({recent_claims_count} recent claims)"
    )

    return FraudSignalDetail(
        signal_name="burst_filing",
        fired=fired,
        weight=25,
        explanation=explanation,
    )


def check_device_fingerprint(
    device_fingerprint: Optional[str],
    known_fingerprint: str = "",
) -> FraudSignalDetail:
    """
    Check if device fingerprint matches the registered device.
    Weight: 20
    """
    fired = False
    explanation = "Device fingerprint matches registered device"

    if device_fingerprint and known_fingerprint:
        if device_fingerprint != known_fingerprint:
            fired = True
            explanation = "Claim submitted from an unregistered device"
    elif not device_fingerprint:
        fired = True
        explanation = "No device fingerprint provided with claim"

    return FraudSignalDetail(
        signal_name="device_fingerprint_mismatch",
        fired=fired,
        weight=20,
        explanation=explanation,
    )


def check_ratio_spike(
    payout_amount: float = 0.0,
    premium_paid_total: float = 0.0,
) -> FraudSignalDetail:
    """
    Check if claim-to-premium ratio is suspiciously high.
    Weight: 15
    """
    fired = False
    explanation = "Claim-to-premium ratio is within normal range"

    if premium_paid_total > 0:
        ratio = payout_amount / premium_paid_total
        if ratio > 5.0:
            fired = True
            explanation = f"Claim-to-premium ratio is {ratio:.1f}x — exceeds 5x threshold"

    return FraudSignalDetail(
        signal_name="claim_premium_ratio_spike",
        fired=fired,
        weight=15,
        explanation=explanation,
    )


def check_platform_contradiction(
    claimed_platform: str = "",
    registered_platform: str = "",
) -> FraudSignalDetail:
    """
    Check if the claimed delivery platform contradicts registration.
    Weight: 20
    """
    fired = False
    explanation = "Platform information is consistent"

    if claimed_platform and registered_platform:
        if claimed_platform.lower() != registered_platform.lower():
            fired = True
            explanation = f"Claim references {claimed_platform} but worker registered on {registered_platform}"

    return FraudSignalDetail(
        signal_name="platform_contradiction",
        fired=fired,
        weight=20,
        explanation=explanation,
    )


def compute_fraud_score(signals: List[FraudSignalDetail]) -> tuple:
    """
    Compute total fraud score and determine claim status.
    
    Scoring:
    - 0–35: auto_approved
    - 36–65: soft_verify
    - 66+: under_review (50% advance payout)
    """
    score = sum(s.weight for s in signals if s.fired)
    fired_names = [s.signal_name for s in signals if s.fired]

    if score <= 35:
        status = ClaimStatus.AUTO_APPROVED
    elif score <= 65:
        status = ClaimStatus.SOFT_VERIFY
    else:
        status = ClaimStatus.UNDER_REVIEW

    return score, status, fired_names


def process_claim(
    worker_uid: str,
    policy_id: str,
    event_id: str,
    gps_location: Optional[dict] = None,
    ip_address: Optional[str] = None,
    device_fingerprint: Optional[str] = None,
) -> ClaimProcessResponse:
    """
    Full claim processing pipeline:
    1. Run all fraud signals
    2. Compute score
    3. Determine status
    4. Calculate payout
    5. Initiate payment if auto_approved
    """
    # Run all fraud checks
    signals = [
        check_gps_ip_mismatch(gps_location, ip_address, "500032"),
        check_burst_filing(worker_uid, recent_claims_count=1),
        check_device_fingerprint(device_fingerprint, known_fingerprint=device_fingerprint or ""),
        check_ratio_spike(payout_amount=380, premium_paid_total=200),
        check_platform_contradiction(),
    ]

    score, status, fired_names = compute_fraud_score(signals)

    # Calculate personalized payout (mock: based on coverage tier)
    payout_amount = 380.0  # Would be calculated from earnings baseline + severity

    # Create claim
    claim_id = f"claim_{uuid.uuid4().hex[:12]}"
    claim = Claim(
        claim_id=claim_id,
        worker_uid=worker_uid,
        policy_id=policy_id,
        event_id=event_id,
        submitted_at=datetime.utcnow(),
        payout_amount=payout_amount,
        fraud_score=score,
        fraud_signals=fired_names,
        status=status,
        payment_status=PaymentStatus.PENDING,
    )

    # Auto-approved: initiate full payout
    if status == ClaimStatus.AUTO_APPROVED:
        payout_result = payout_service.initiate_payout(worker_uid, payout_amount)
        claim.razorpay_payout_id = payout_result["payout_id"]
        claim.payment_status = PaymentStatus.INITIATED

    # Under review: initiate 50% advance
    elif status == ClaimStatus.UNDER_REVIEW:
        advance = payout_amount * 0.5
        payout_result = payout_service.initiate_payout(worker_uid, advance)
        claim.advance_paid = advance
        claim.razorpay_payout_id = payout_result["payout_id"]
        claim.payment_status = PaymentStatus.INITIATED

    # Build explanation
    fraud_explanation = {
        "total_score": score,
        "threshold_auto_approve": 35,
        "threshold_soft_verify": 65,
        "signals": [
            {
                "name": s.signal_name,
                "fired": s.fired,
                "weight": s.weight,
                "contribution": s.weight if s.fired else 0,
                "explanation": s.explanation,
            }
            for s in signals
        ],
    }

    return ClaimProcessResponse(claim=claim, fraud_explanation=fraud_explanation)
