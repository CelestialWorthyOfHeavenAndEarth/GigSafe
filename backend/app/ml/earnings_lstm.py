"""
Earnings LSTM Model (Stub)
Per-worker earnings prediction using LSTM.
Currently uses simple moving average — ready for LSTM upgrade.
"""

from typing import List, Optional


class EarningsPredictor:
    """
    Predicts worker daily earnings using historical data.
    Phase 1: Simple moving average
    Phase 2: LSTM model trained on worker_earnings_history
    """

    def __init__(self):
        self.model = None  # Will hold LSTM model in Phase 2

    def predict_daily_earnings(
        self,
        worker_uid: str,
        historical_earnings: Optional[List[float]] = None,
    ) -> dict:
        """
        Predict expected daily earnings for a worker.
        
        Args:
            worker_uid: Worker identifier
            historical_earnings: List of daily earnings amounts (most recent first)
        
        Returns:
            dict with predicted_daily, confidence, trend
        """
        if not historical_earnings or len(historical_earnings) < 7:
            return {
                "worker_uid": worker_uid,
                "predicted_daily": 500.0,  # Default baseline
                "confidence": 0.3,
                "trend": "insufficient_data",
                "method": "default",
            }

        # Simple moving average (Phase 1)
        recent_7d = historical_earnings[:7]
        recent_30d = historical_earnings[:30] if len(historical_earnings) >= 30 else historical_earnings

        avg_7d = sum(recent_7d) / len(recent_7d)
        avg_30d = sum(recent_30d) / len(recent_30d)

        # Trend detection
        if avg_7d > avg_30d * 1.1:
            trend = "rising"
        elif avg_7d < avg_30d * 0.9:
            trend = "declining"
        else:
            trend = "stable"

        return {
            "worker_uid": worker_uid,
            "predicted_daily": round(avg_7d, 2),
            "confidence": min(0.9, len(historical_earnings) / 60),
            "trend": trend,
            "method": "moving_average",
        }


# Singleton
earnings_predictor = EarningsPredictor()
