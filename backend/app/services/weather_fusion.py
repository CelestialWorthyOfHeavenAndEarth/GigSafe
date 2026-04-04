"""
Three-Source Weather Fusion Service
Implements 2-of-3 voting logic for trigger decisions.
Sources: OpenWeatherMap (real/mock), IMD (mock), AQI India (mock)
"""

import random
from datetime import datetime
from typing import List
from app.schemas import WeatherReading, TriggerDecision, TriggerType, Severity


# --- Trigger Thresholds ---
THRESHOLDS = {
    "heavy_rain": {"partial": 15.0, "full": 35.0},   # mm/hr
    "extreme_heat": {"partial": 40.0, "full": 44.0},  # °C
    "severe_aqi": {"partial": 200, "full": 350},       # AQI index
    "flood": {"partial": 40.0, "full": 60.0},          # mm/hr sustained
}


def get_mock_openweathermap(pincode: str) -> WeatherReading:
    """Mock OpenWeatherMap API response."""
    # Simulate slightly different readings per source
    base = _get_base_weather(pincode)
    return WeatherReading(
        source="openweathermap",
        temp_celsius=base["temp"] + random.uniform(-1, 1),
        rainfall_mm_hr=base["rain"] + random.uniform(-2, 2),
        aqi=int(base["aqi"] + random.uniform(-10, 10)),
        wind_kmh=base["wind"] + random.uniform(-3, 3),
        humidity_pct=base["humidity"],
        timestamp=datetime.utcnow(),
    )


def get_mock_imd(pincode: str) -> WeatherReading:
    """Mock IMD (India Meteorological Department) response."""
    base = _get_base_weather(pincode)
    return WeatherReading(
        source="imd",
        temp_celsius=base["temp"] + random.uniform(-1.5, 1.5),
        rainfall_mm_hr=base["rain"] + random.uniform(-3, 3),
        aqi=int(base["aqi"] + random.uniform(-15, 15)),
        wind_kmh=base["wind"] + random.uniform(-2, 2),
        humidity_pct=base["humidity"] + random.uniform(-5, 5),
        timestamp=datetime.utcnow(),
    )


def get_mock_aqi_india(pincode: str) -> WeatherReading:
    """Mock AQI India API response."""
    base = _get_base_weather(pincode)
    return WeatherReading(
        source="aqi_india",
        temp_celsius=base["temp"] + random.uniform(-0.5, 0.5),
        rainfall_mm_hr=base["rain"] + random.uniform(-1, 1),
        aqi=int(base["aqi"] + random.uniform(-5, 5)),
        wind_kmh=base["wind"],
        humidity_pct=base["humidity"],
        timestamp=datetime.utcnow(),
    )


def _get_base_weather(pincode: str) -> dict:
    """
    Base weather conditions by pincode.
    In production, this would come from real API calls.
    For dev, returns plausible Hyderabad data based on current month.
    """
    month = datetime.utcnow().month

    # Monsoon months (June-September): heavy rain
    if month in [6, 7, 8, 9]:
        return {"temp": 28.5, "rain": 22.0, "aqi": 75, "wind": 18.0, "humidity": 85}
    # Summer (March-May): extreme heat
    elif month in [3, 4, 5]:
        return {"temp": 38.5, "rain": 0.0, "aqi": 130, "wind": 8.0, "humidity": 35}
    # Winter (November-January): AQI concern
    elif month in [11, 12, 1]:
        return {"temp": 22.0, "rain": 0.0, "aqi": 165, "wind": 7.0, "humidity": 50}
    # Post-monsoon (October)
    else:
        return {"temp": 30.0, "rain": 5.0, "aqi": 95, "wind": 10.0, "humidity": 65}


def check_rainfall_trigger(readings: List[WeatherReading]) -> TriggerDecision:
    """Check if heavy rain / flood trigger fires (2-of-3 voting)."""
    votes_full = sum(1 for r in readings if r.rainfall_mm_hr > THRESHOLDS["flood"]["full"])
    votes_partial_flood = sum(1 for r in readings if r.rainfall_mm_hr > THRESHOLDS["flood"]["partial"])
    votes_heavy = sum(1 for r in readings if r.rainfall_mm_hr > THRESHOLDS["heavy_rain"]["full"])
    votes_partial_rain = sum(1 for r in readings if r.rainfall_mm_hr > THRESHOLDS["heavy_rain"]["partial"])

    agreed = [r.source for r in readings if r.rainfall_mm_hr > THRESHOLDS["heavy_rain"]["partial"]]
    raw = {r.source: {"rainfall_mm_hr": r.rainfall_mm_hr} for r in readings}

    if votes_full >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.FLOOD, severity=Severity.FULL,
                               sources_agreed=agreed, raw_readings=raw)
    elif votes_partial_flood >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.FLOOD, severity=Severity.PARTIAL,
                               sources_agreed=agreed, raw_readings=raw)
    elif votes_heavy >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.HEAVY_RAIN, severity=Severity.FULL,
                               sources_agreed=agreed, raw_readings=raw)
    elif votes_partial_rain >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.HEAVY_RAIN, severity=Severity.PARTIAL,
                               sources_agreed=agreed, raw_readings=raw)

    return TriggerDecision(fired=False, raw_readings=raw)


def check_heat_trigger(readings: List[WeatherReading]) -> TriggerDecision:
    """Check if extreme heat trigger fires (2-of-3 voting)."""
    votes_full = sum(1 for r in readings if r.temp_celsius > THRESHOLDS["extreme_heat"]["full"])
    votes_partial = sum(1 for r in readings if r.temp_celsius > THRESHOLDS["extreme_heat"]["partial"])

    agreed = [r.source for r in readings if r.temp_celsius > THRESHOLDS["extreme_heat"]["partial"]]
    raw = {r.source: {"temp_celsius": r.temp_celsius} for r in readings}

    if votes_full >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.EXTREME_HEAT, severity=Severity.FULL,
                               sources_agreed=agreed, raw_readings=raw)
    elif votes_partial >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.EXTREME_HEAT, severity=Severity.PARTIAL,
                               sources_agreed=agreed, raw_readings=raw)

    return TriggerDecision(fired=False, raw_readings=raw)


def check_aqi_trigger(readings: List[WeatherReading]) -> TriggerDecision:
    """Check if severe AQI trigger fires (2-of-3 voting)."""
    votes_full = sum(1 for r in readings if r.aqi > THRESHOLDS["severe_aqi"]["full"])
    votes_partial = sum(1 for r in readings if r.aqi > THRESHOLDS["severe_aqi"]["partial"])

    agreed = [r.source for r in readings if r.aqi > THRESHOLDS["severe_aqi"]["partial"]]
    raw = {r.source: {"aqi": r.aqi} for r in readings}

    if votes_full >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.SEVERE_AQI, severity=Severity.FULL,
                               sources_agreed=agreed, raw_readings=raw)
    elif votes_partial >= 2:
        return TriggerDecision(fired=True, trigger_type=TriggerType.SEVERE_AQI, severity=Severity.PARTIAL,
                               sources_agreed=agreed, raw_readings=raw)

    return TriggerDecision(fired=False, raw_readings=raw)


def check_all_triggers(pincode: str) -> List[TriggerDecision]:
    """
    Run all trigger checks against three weather sources for a pincode.
    Returns list of all trigger decisions (fired and not-fired).
    """
    # Fetch readings from all three sources
    readings = [
        get_mock_openweathermap(pincode),
        get_mock_imd(pincode),
        get_mock_aqi_india(pincode),
    ]

    decisions = [
        check_rainfall_trigger(readings),
        check_heat_trigger(readings),
        check_aqi_trigger(readings),
    ]

    # Only return fired triggers + a summary of non-fired
    return [d for d in decisions if d.fired] or [TriggerDecision(fired=False, raw_readings={
        r.source: {
            "temp_celsius": r.temp_celsius,
            "rainfall_mm_hr": r.rainfall_mm_hr,
            "aqi": r.aqi,
        } for r in readings
    })]
