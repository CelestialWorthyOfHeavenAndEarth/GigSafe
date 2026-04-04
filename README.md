# GigSafe — AI-Powered Parametric Income Insurance

> Built for Guidewire DEVTrails 2026

### AI-Powered Parametric Income Insurance for Zepto & Blinkit Delivery Partners

---

## 🎥 Pitch & Prototype Video
**Watch our Phase 1 Demo:** [GigSafe - 2 Minute Pitch](https://youtu.be/_UDa3ZAweVs)

## The Problem We're Actually Solving

Picture this — it's a Tuesday evening, peak delivery hours. Rajan, a Zepto delivery partner in Hyderabad, is ready to work his usual shift. Then the sky opens up. Heavy rain, flooded streets, zero deliveries possible. He sits at home watching his earnings for the day disappear.

That's not a rare edge case. That's every monsoon season, every heatwave, every unexpected curfew. Rajan loses 20–30% of his monthly income to events completely outside his control, and nobody does anything about it.

There's no safety net. No insurance product built for him. Traditional insurance is too expensive, too complicated, and designed for people with salaries — not gig workers who earn week to week.

That's the gap we're plugging with GigSafe.

---

## What GigSafe Does

GigSafe is a parametric income insurance platform built exclusively for Q-Commerce delivery partners (Zepto, Blinkit, Swiggy Instamart). When an external disruption — heavy rain, extreme heat, flooding, AQI spike, curfew — hits a worker's delivery zone, GigSafe detects it automatically and sends them money. No claim forms. No phone calls. No waiting.

The worker just opens the app, sees "Disruption detected in your zone — ₹320 credited," and moves on with their day.

---

## 🏗️ Architecture

```
┌─────────────────────────────┐
│      Flutter App (Mobile)    │  Telugu / Hindi / Tamil / English
│  Onboarding → Dashboard     │
│  Premium → Disruption Alert  │
├──────────────┬──────────────┤
│              │ HTTP (Dio)    │
│              ▼              │
│    FastAPI Backend (:8000)   │  Premium ML, Fraud Detection, Weather Fusion
├──────────────────────────────┤
│    Firebase (Firestore)      │  User data, policies, claims
├──────────────────────────────┤
│    Blockchain (Polygon)      │  GigSafePayout.sol + WeatherOracle.sol
└──────────────────────────────┘
```

## 🚀 Quick Start

### Backend (FastAPI)
```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
API docs at: http://localhost:8000/docs

### Flutter App (Priority 1)
```bash
cd mobile/gigsafe
flutter pub get
flutter run -d chrome    # or -d <device>
```

### Web Demo (Priority 2)
The web demo is fully self-contained. Open `web_demo/index.html` in Chrome!

### Blockchain
```bash
cd blockchain
npm install
npx hardhat compile
npx hardhat test
```

## 🔑 Key Features

| Feature | Status | Description |
|---------|--------|-------------|
| Onboarding (5 screens) | ✅ | Phone OTP → Profile → KYC → Coverage Selection |
| Worker Dashboard | ✅ | Zone status, coverage info, premium progress |
| Premium Breakdown | ✅ | 6-factor pricing with SHAP explanations |
| Disruption Alerts | ✅ | Auto-detection with payout timeline |
| Weather Fusion | ✅ | 3-source, 2-of-3 voting trigger logic |
| Fraud Detection | ✅ | 5-signal rule engine, 3-tier scoring |
| 4-Language Support | ✅ | Telugu, Hindi, Tamil, English |
| Blockchain Contracts | ✅ | Payout + Oracle ready for Polygon |
| Web Dashboard UI | ✅ | Tailwind HTML frontend communicating dynamically |

## 🌐 API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/premium/calculate` | POST | Dynamic premium with SHAP values |
| `/triggers/check` | POST | Weather trigger check (3-source fusion) |
| `/claims/process` | POST | Fraud scoring + claim decision |
| `/earnings/{uid}/baseline` | GET | Worker earnings baseline |
| `/zones` | GET | All zone risk scores |
| `/zones/{pincode}` | GET | Single zone risk score |

---

## Parametric Triggers We're Covering

These are the specific external events that trigger an automatic claim. We're not covering everything — we're covering the events that actually stop a Zepto/Blinkit partner from working.

| Trigger | Threshold | Data Source |
|--------|-----------|-------------|
| Heavy rainfall | > 15mm/hr (partial) / > 35mm/hr (full) | OpenWeatherMap + IMD |
| Extreme heat | > 43°C sustained for 2+ hours | OpenWeatherMap |
| Severe AQI | AQI > 300 (partial) / > 400 (full) | AQI India API |
| Flash flooding | Flood alert issued for pincode | IMD + NDMA alerts |
| Unplanned curfew / bandh | Local authority notification | Government alert feeds |

**Important:** We don't trigger on forecast — we trigger on actual real-time conditions.

---

## AI/ML Integration Plan

### 1. Dynamic Premium Calculation (Random Forest model)
We train a Random Forest model on zone-level historical weather data, claim rates, and worker activity patterns.

### 2. Earnings Baseline Model (Per-worker LSTM)
After a worker's first 4 weeks, we build a lightweight LSTM model of their earnings pattern.

### 3. Fraud Detection (Gradient Boosting + rule engine)
Multi-signal fraud scoring that runs on every claim.

### 4. Explainable AI with SHAP
Every AI decision — premium price, fraud score, claim approval — comes with a SHAP-based explanation.

### 5. RAG-based Policy Assistant
Workers have questions — "Will I get paid if there's a bandh?" "What counts as heavy rain?" We're building a RAG chatbot backed by our policy documents.

---

## Adversarial Defense & Anti-Spoofing Strategy

A coordinated syndicate of workers using GPS spoofing apps to fake their location inside a disruption zone, triggering mass false claims while sitting safely at home. This isn't theoretical — it's exactly the kind of fraud that has drained parametric insurance platforms before.

**The cell tower check is our most reliable signal.** Spoofing GPS requires a ₹0 app. Spoofing cell tower triangulation requires hardware most people don't own. If the GPS says Zone A but the nearest cell tower says the phone is in Zone B, that claim gets flagged immediately regardless of everything else.

### How We Handle Flagged Claims Without Punishing Honest Workers

**Score 0–35 → Auto-approve.** Payment goes out in under 60 seconds.
**Score 36–65 → Soft verification.** We send the worker a friendly in-app message prompting them for a 10-second proof video.
**Score 66–100 → Hold with partial advance.** The claim goes to human review with a 2-hour SLA. But we immediately release 50% of the payout as an advance.

**One-tap appeal.** Any rejected claim can be appealed immediately.

---

## Why We Think This Can Work in the Real World

The Q-Commerce delivery market in India has roughly 800,000 active delivery partners across Zepto, Blinkit, and Swiggy Instamart. Even at a Basic tier premium of ₹35/week, that's a ₹1.4 billion/year addressable market — just from the weekly subscription.

More importantly, these workers currently have zero income protection. The first product to offer something affordable, trustworthy, and genuinely automatic will win their trust. That's the gap we're building toward.

---

*Built for Guidewire DEVTrails 2026 — Team GigSafe*
