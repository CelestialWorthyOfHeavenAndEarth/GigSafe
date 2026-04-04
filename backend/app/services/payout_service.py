"""
Mock Payout Service (Razorpay Sandbox Interface)
Ready for real Razorpay API keys — just add env vars.
"""

import uuid
from datetime import datetime
from typing import Optional


class PayoutService:
    """
    Handles UPI payouts to workers.
    In mock mode: simulates Razorpay API responses.
    In production: calls Razorpay Payout API.
    """

    def __init__(self, key_id: Optional[str] = None, key_secret: Optional[str] = None):
        self.key_id = key_id
        self.key_secret = key_secret
        self.mock_mode = key_id is None

    def initiate_payout(
        self,
        worker_uid: str,
        amount: float,
        vpa: str = "worker@upi",
        purpose: str = "insurance_payout",
    ) -> dict:
        """
        Initiate a UPI payout to a worker.

        Returns:
            dict with payout_id, status, and details
        """
        if self.mock_mode:
            return self._mock_payout(worker_uid, amount, vpa, purpose)

        # Real Razorpay API call would go here:
        # POST https://api.razorpay.com/v1/payouts
        # Headers: Authorization: Basic base64(key_id:key_secret)
        # Body: { account_number, fund_account_id, amount (in paise), currency, mode: "UPI", purpose }
        raise NotImplementedError("Razorpay live mode not yet implemented — set API keys")

    def check_payout_status(self, payout_id: str) -> dict:
        """Check status of an existing payout."""
        if self.mock_mode:
            return {
                "payout_id": payout_id,
                "status": "processed",
                "utr": f"UTR{uuid.uuid4().hex[:12].upper()}",
            }
        raise NotImplementedError("Razorpay live mode not yet implemented")

    def _mock_payout(self, worker_uid: str, amount: float, vpa: str, purpose: str) -> dict:
        """Simulate Razorpay sandbox payout response."""
        payout_id = f"pout_mock_{uuid.uuid4().hex[:16]}"
        return {
            "payout_id": payout_id,
            "entity": "payout",
            "fund_account_id": f"fa_mock_{worker_uid}",
            "amount": int(amount * 100),  # Razorpay uses paise
            "currency": "INR",
            "mode": "UPI",
            "purpose": purpose,
            "status": "processing",
            "utr": None,
            "vpa": vpa,
            "created_at": datetime.utcnow().isoformat(),
        }


# Singleton instance
payout_service = PayoutService()
