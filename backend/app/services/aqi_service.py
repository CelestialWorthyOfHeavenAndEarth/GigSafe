"""
AQI India API Service Wrapper
Wraps the AQI India API for air quality data by pincode.
"""

from datetime import datetime
from typing import Optional
import random


class AQIService:
    """AQI India API wrapper - mock mode for development."""

    def __init__(self, api_key: Optional[str] = None):
        self.api_key = api_key
        self.mock_mode = api_key is None

    def get_aqi(self, pincode: str) -> dict:
        """Get AQI reading for a pincode."""
        if self.mock_mode:
            return self._mock_aqi(pincode)
        raise NotImplementedError("AQI India live mode not yet implemented")

    def _mock_aqi(self, pincode: str) -> dict:
        """Generate plausible AQI data for Hyderabad zones."""
        month = datetime.utcnow().month

        # Winter months have worse AQI
        if month in [11, 12, 1]:
            base_aqi = random.randint(140, 200)
            category = "Unhealthy" if base_aqi > 150 else "Unhealthy for Sensitive Groups"
        elif month in [4, 5]:
            base_aqi = random.randint(100, 160)
            category = "Unhealthy for Sensitive Groups" if base_aqi > 100 else "Moderate"
        else:
            base_aqi = random.randint(50, 120)
            category = "Moderate" if base_aqi > 75 else "Good"

        return {
            "pincode": pincode,
            "aqi": base_aqi,
            "category": category,
            "dominant_pollutant": "PM2.5",
            "pm25": base_aqi * 0.8,
            "pm10": base_aqi * 1.2,
            "timestamp": datetime.utcnow().isoformat(),
        }


# Singleton
aqi_service = AQIService()
