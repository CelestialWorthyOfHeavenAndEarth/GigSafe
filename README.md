# GigSafe — AI-Powered Parametric Income Insurance

> Built for Guidewire DEVTrails 2026

## 🎯 What is GigSafe?

GigSafe provides **automatic, parametric income insurance** for gig delivery workers (Zepto, Blinkit, Swiggy Instamart) in India. When weather events (heavy rain, extreme heat, poor AQI) disrupt a worker's ability to earn, GigSafe **automatically detects the event, calculates personalized payout, and sends money to their UPI** — no claim filing needed.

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

### Flutter App
```bash
cd mobile/gigsafe
flutter pub get
flutter run -d chrome    # or -d <device>
```

### Blockchain
```bash
cd blockchain
npm install
npx hardhat compile
npx hardhat test
```

## 📁 Project Structure

```
gigsafe/
├── mobile/gigsafe/          # Flutter app
│   ├── lib/
│   │   ├── core/            # Theme, router, providers
│   │   ├── features/        # Onboarding, dashboard, policy, disruption
│   │   └── shared/          # Models, services, widgets
│   └── assets/translations/ # 4-language ARB files
├── backend/                 # Python FastAPI
│   ├── app/routers/         # Premium, triggers, claims, earnings
│   ├── app/ml/              # Premium model, fraud detection, SHAP
│   └── app/services/        # Weather fusion, payout service
├── blockchain/              # Solidity smart contracts
│   └── contracts/           # GigSafePayout.sol, WeatherOracle.sol
└── data/                    # Seed data (zone risks, mock workers)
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
| Mock Services | ✅ | Firebase + Razorpay mocks for testing |

## 🌐 API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/premium/calculate` | POST | Dynamic premium with SHAP values |
| `/triggers/check` | POST | Weather trigger check (3-source fusion) |
| `/claims/process` | POST | Fraud scoring + claim decision |
| `/earnings/{uid}/baseline` | GET | Worker earnings baseline |
| `/zones` | GET | All zone risk scores |
| `/zones/{pincode}` | GET | Single zone risk score |
