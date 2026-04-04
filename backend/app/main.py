"""
GigSafe Backend — FastAPI Application Entry Point
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import json
import os

from app.routers import premium, triggers, claims, earnings

# Load zone risk scores on startup
ZONE_RISK_DATA = {}


def load_zone_data():
    global ZONE_RISK_DATA
    data_path = os.path.join(os.path.dirname(__file__), "..", "..", "data", "zone_risk_scores.json")
    # Also try relative to backend dir
    alt_path = os.path.join(os.path.dirname(__file__), "..", "data", "zone_risk_scores.json")
    # Try the project root data dir
    root_path = os.path.join(os.path.dirname(__file__), "..", "..", "..", "data", "zone_risk_scores.json")

    for path in [data_path, alt_path, root_path]:
        abs_path = os.path.abspath(path)
        if os.path.exists(abs_path):
            with open(abs_path, "r", encoding="utf-8") as f:
                zones = json.load(f)
                ZONE_RISK_DATA = {z["pincode"]: z for z in zones}
                print(f"✅ Loaded {len(ZONE_RISK_DATA)} zone risk scores from {abs_path}")
                return

    print("⚠️ zone_risk_scores.json not found — using empty zone data")


app = FastAPI(
    title="GigSafe API",
    description="AI-Powered Parametric Income Insurance for Gig Workers",
    version="0.1.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS — allow Flutter app (any origin in dev)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(premium.router, prefix="/premium", tags=["Premium"])
app.include_router(triggers.router, prefix="/triggers", tags=["Triggers"])
app.include_router(claims.router, prefix="/claims", tags=["Claims"])
app.include_router(earnings.router, prefix="/earnings", tags=["Earnings"])


@app.on_event("startup")
async def startup_event():
    load_zone_data()
    print("🚀 GigSafe API is running")


@app.get("/")
async def root():
    return {
        "app": "GigSafe API",
        "version": "0.1.0",
        "status": "running",
        "zones_loaded": len(ZONE_RISK_DATA),
    }


@app.get("/health")
async def health():
    return {"status": "healthy"}


@app.get("/zones")
async def list_zones():
    """List all loaded zone risk scores."""
    return list(ZONE_RISK_DATA.values())


@app.get("/zones/{pincode}")
async def get_zone(pincode: str):
    """Get risk score for a specific pincode."""
    if pincode in ZONE_RISK_DATA:
        return ZONE_RISK_DATA[pincode]
    return {"error": f"Pincode {pincode} not found"}
