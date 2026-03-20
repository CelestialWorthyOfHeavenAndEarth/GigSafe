# GigSafe 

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

That's the entire user experience we're designing toward.

---

## Our Persona: The Q-Commerce Delivery Partner

We specifically chose Q-Commerce (Zepto/Blinkit) over food delivery for a reason — these workers operate in tiny hyperlocal zones (10-minute delivery radius), do 15–25 trips a day, and their income is extremely sensitive to even short disruptions. A 3-hour rain event that a Swiggy rider might push through is a complete work stoppage for a Zepto partner who can't keep grocery bags dry.

**Typical worker profile we're designing for:**
- Earns ₹600–₹1,000/day depending on shift and zone
- Works 8–10 hour shifts, often split morning and evening
- Uses a budget Android phone (₹8,000–₹15,000 range)
- Speaks Telugu, Hindi, or Tamil — not comfortable with English-heavy apps
- Has never bought insurance in their life and doesn't trust it

Our app is built around this person. Not around what looks impressive in a demo.

---

## How the Weekly Premium Model Works

We deliberately chose weekly pricing because asking a gig worker for a monthly or annual premium is disconnected from how they actually earn money. They think week to week. So we priced week to week.

**Base weekly premium: ₹35–₹85/week** depending on six factors:

1. **Zone risk score** — We've mapped historical flood, waterlogging, and heat data by pincode. A worker operating in Hyderabad's Kukatpally (historically flood-prone) pays slightly more than one in Jubilee Hills. This is calculated from 3 years of IMD historical data.

2. **Season and forecast** — Monsoon weeks cost more than December weeks. We pull next-week weather forecasts and adjust the premium dynamically every Monday morning.

3. **Coverage tier chosen** — Worker picks Basic (₹400/week coverage), Standard (₹700/week), or Premium (₹1,000/week). Higher coverage = higher premium, straightforwardly.

4. **Personal claim history** — Clean history for 8+ weeks earns a small discount. Frequent claims (legitimate or not) get a modest increase. Like a no-claim bonus, but simpler.

5. **Working hours pattern** — Workers who work peak hours (6–9 PM, weekends) face more income volatility because that's when they earn the most. Premium reflects that.

6. **Platform activity baseline** — New workers start at the standard rate. After 4 weeks we have enough data to personalize their baseline.

**The formula in plain terms:**
> Weekly Premium = Base Rate × Zone Multiplier × Season Factor × Coverage Tier × Claims History Adjustment

We show this breakdown to the worker transparently in the app. They can see exactly why their premium is ₹52 this week and not ₹35. No black boxes.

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

**Important:** We don't trigger on forecast — we trigger on actual real-time conditions. A worker doesn't lose income because rain is predicted. They lose it when rain is actually happening in their zone right now.

We use three data sources simultaneously for every trigger check. If two out of three agree a threshold has been crossed, the trigger fires. One API giving a wrong reading doesn't cause false payouts.

---

## How the Payout Works

When a trigger fires for a specific pincode zone:

1. GigSafe identifies all active policyholders currently located in that zone
2. Calculates each worker's personalized payout based on their earnings baseline and disruption severity
3. Runs fraud checks (more on this below) — takes about 8 seconds
4. Low-risk claims are auto-approved and payment is initiated
5. Worker gets an in-app notification + SMS: "Heavy rain detected in your zone. ₹380 has been credited."

**Payout is personalized, not flat.** Two workers in the same zone during the same flood get different payouts because they have different earning baselines and working patterns. A worker who averages ₹900/day loses more than one who averages ₹600/day — the payout reflects that.

Payout channel: UPI (primary), with bank transfer fallback. We're integrating Razorpay in sandbox mode for the demo.

---

## AI/ML Integration Plan

Here's where we're actually using AI — and more importantly, why.

### 1. Dynamic Premium Calculation (Random Forest model)
We train a Random Forest model on zone-level historical weather data, claim rates, and worker activity patterns. The model outputs a risk score per zone per week, which feeds directly into the premium formula. This isn't AI for the sake of AI — a static pricing table would be wildly inaccurate across 50+ pincodes with different risk profiles.

### 2. Earnings Baseline Model (Per-worker LSTM)
After a worker's first 4 weeks, we build a lightweight LSTM model of their earnings pattern — which days they work, which hours, what their typical daily and weekly income looks like. This powers accurate payout calculation and also serves as the baseline for fraud detection.

### 3. Fraud Detection (Gradient Boosting + rule engine)
Multi-signal fraud scoring that runs on every claim. Described in detail in the Anti-Spoofing section below.

### 4. Explainable AI with SHAP
Every AI decision — premium price, fraud score, claim approval — comes with a SHAP-based explanation. The worker sees "Your premium is ₹58 this week: Zone risk adds ₹14, monsoon season adds ₹9, your clean history saves you ₹5." The admin sees a full SHAP waterfall chart for every fraud score. No black boxes anywhere.

### 5. RAG-based Policy Assistant
Workers have questions — "Will I get paid if there's a bandh?" "What counts as heavy rain?" We're building a RAG chatbot backed by our policy documents. It answers in simple language, supports Hindi and Telugu, and works through WhatsApp so workers don't need to open the app.

---

## Adversarial Defense & Anti-Spoofing Strategy

This section is important. We thought hard about it.

### The Attack We're Defending Against

A coordinated syndicate of workers using GPS spoofing apps to fake their location inside a disruption zone, triggering mass false claims while sitting safely at home. This isn't theoretical — it's exactly the kind of fraud that has drained parametric insurance platforms before.

The weakness these attackers exploited in other systems: **GPS coordinates were the only location signal checked.** GPS is trivially fakeable with a ₹0 app. So we don't rely on GPS alone.

---

### How We Differentiate a Genuinely Stranded Worker from a GPS Spoofer

The core insight is this — **GPS coordinates are easy to fake. Physical behavior is not.**

A genuine worker caught in a storm has a phone that shows all of this:
- Jumpy, inconsistent GPS signal (storms interfere with satellite reception)
- Accelerometer showing natural phone movement and handling
- Barometric pressure reading matching local storm conditions
- Ambient sound (mic analysis) picking up rain and wind
- Cell tower ID matching the claimed zone
- 2+ hours of natural GPS movement history leading into the zone before the disruption

A spoofer sitting at home has:
- Unnaturally clean, stable GPS coordinates (spoofing apps produce perfect, jitter-free output — real GPS doesn't)
- Accelerometer showing indoor sitting/resting patterns
- No movement history into the zone — they "teleported" there at claim time
- Cell tower pointing to their actual home location
- Indoor ambient sound profile

Our fraud model takes all six signals as inputs and produces a composite score. No single signal is decisive — which means no single signal can be faked to defeat the system.

**The cell tower check is our most reliable signal.** Spoofing GPS requires a ₹0 app. Spoofing cell tower triangulation requires hardware most people don't own. If the GPS says Zone A but the nearest cell tower says the phone is in Zone B, that claim gets flagged immediately regardless of everything else.

---

### Data Signals We Analyze to Detect Coordinated Fraud Rings

Individual fraud detection catches one bad actor. Ring detection catches the syndicate. These are different problems and need different solutions.

Beyond the per-claim sensor signals above, we look at these cross-claim signals:

**Claim timing synchronization** — In a genuine disruption, workers file claims over a 20–40 minute window as they each realize they can't work. A syndicate fires claims within a 2–3 minute burst because they're all responding to the same Telegram message. We flag any cluster of 10+ claims filed within a 5-minute window from the same zone.

**Device fingerprinting** — Each device has a hardware fingerprint (combination of device model, screen resolution, GPU renderer, battery characteristics). Multiple worker accounts sharing the same device fingerprint means one person is running multiple fake accounts. We catch this at onboarding and flag it at claim time.

**IP address clustering** — A GPS spoofer's phone reports a location in Kondapur but their API calls come from a home WiFi IP in Miyapur. We log the IP for every claim submission. If 40 claims come from 3 IP addresses, we have a ring — regardless of what the GPS says.

**Claim-to-premium ratio spike detection** — Every zone has a historical baseline of how many claims are filed per 100 active policies per weather event. If a zone suddenly shows 8x that baseline on a moderately bad weather day, our anomaly detection flags the entire zone for review.

**Social graph analysis** — Workers who registered at the same time, used the same referral code, or whose onboarding device fingerprints cluster together form a likely social group. If 30 members of the same social cluster all file claims simultaneously, that's a coordinated ring signal.

**Platform activity contradiction** — We cross-check claims against simulated Zepto/Blinkit platform data. If the platform API shows delivery attempts or completed orders during the "stranded" window, the claim is rejected regardless of GPS location.

---

### How We Handle Flagged Claims Without Punishing Honest Workers

This is the hardest part of fraud detection to get right, and most systems get it wrong by being too aggressive.

A legitimate worker whose GPS was genuinely jumpy due to storm interference, or who had a network drop during the weather event, should not be denied their payout. A false positive here doesn't just lose us a customer — it spreads through word of mouth in the delivery partner community and kills trust in the entire product.

So we use a **three-tier response system**, not a binary approve/reject:

**Score 0–35 → Auto-approve.** Payment goes out in under 60 seconds. No friction, no questions. This will be the majority of legitimate claims.

**Score 36–65 → Soft verification.** We send the worker a friendly in-app message: *"We're seeing some unusual signal from your location — probably just the storm messing with GPS! Can you take a quick 10-second video of where you are?"* Our computer vision model checks for outdoor environment, visible weather conditions, and liveness (can't submit a pre-recorded video). This takes the worker 30 seconds. A fraudster at home cannot fake outdoor rain conditions on a live video. If the video checks out, payment goes out immediately.

**Score 66–100 → Hold with partial advance.** The claim goes to human review with a 2-hour SLA. But — and this is critical — we immediately release 50% of the payout as an advance. We don't leave an honest worker with zero money while we investigate. If the review clears them, the remaining 50% follows. If it confirms fraud, we flag the account.

**Language matters too.** We never use the word "fraud" or "suspicious" when communicating with a flagged worker. The message is always framed as a technical verification need, not an accusation. Workers are assumed innocent until the data proves otherwise.

**One-tap appeal.** Any rejected claim can be appealed immediately. Worker submits any supporting evidence — a photo, a screenshot from the Zepto app showing no order assignments during the disruption window, anything. Our system auto-reviews appeals within 30 minutes. If the appeal succeeds, the worker gets paid plus a small goodwill credit for the inconvenience.

---

* **Platform Justification (Flutter):** We chose a native Flutter mobile app over a web platform because our users—gig workers operating on budget Android devices—live on their phones, not laptops. A web browser is simply not how Rajan accesses his daily tools. Additionally, Flutter allows us to ship the complex Insurer Admin Dashboard as a web app from the exact same codebase, delivering both the worker and admin experiences seamlessly.

* **Phase 1 Minimal Prototype:** We have designed four core screens to define our minimal scope and establish the exact interaction model for our Phase 2 development:
    * **Worker Home Dashboard:** Displays Rajan's active coverage, real-time zone status, and his weekly premium tracker.
    * **Disruption Alert & Payout:** Showcases the real-time weather anomaly detection and the automated payout timeline.
    * **Premium Breakdown:** Provides a fully transparent view of his dynamic pricing factors (e.g., base rate, monsoon risk, and history discounts).
    * **Partner Onboarding Flow:** A zero-friction, one-click policy setup tailored specifically for gig workers.

## Tech Stack

**Mobile App:** Flutter (Android primary, Web for admin dashboard — same codebase)

**Backend:** Firebase (Auth, Firestore, Cloud Functions) + Python FastAPI for ML inference

**ML/AI:** TensorFlow Lite (on-device models for earnings baseline + basic fraud signals), scikit-learn + SHAP (server-side premium and fraud scoring), LangChain + ChromaDB (RAG policy assistant)

**Blockchain:** Polygon Mumbai testnet + Solidity smart contracts for trustless payout execution + Chainlink oracle for weather data on-chain

**Weather Data:** OpenWeatherMap API + IMD data feeds + AQI India API (three-source fusion)

**Payments:** Razorpay sandbox (demo) → production UPI integration

**Maps & Location:** Google Maps Flutter + Geolocator + cell tower triangulation via Android TelephonyManager

**Key Flutter packages:** flutter_riverpod, tflite_flutter, web3dart, geolocator, fl_chart, camera, firebase_auth, cloud_firestore, dio, flutter_local_notifications, sqflite

---

## Development Plan

### Phase 1 (Current — Weeks 1–2): Foundation
- Finalize architecture and data models
- Set up Flutter project structure with Riverpod
- Firebase project setup (Auth, Firestore schema)
- Prototype worker onboarding flow
- Basic weather API integration (single source, expand to three in Phase 2)
- README and 2-minute strategy video

### Phase 2 (Weeks 3–4): Core Build
- Complete worker registration + computer vision KYC
- Policy creation and weekly premium calculation (ML model v1)
- Weather trigger monitoring (three-source fusion)
- Claim auto-trigger and basic fraud scoring (rule engine first, ML layer second)
- Mock payout flow via Razorpay sandbox
- Admin dashboard skeleton

### Phase 3 (Weeks 5–6): Polish and Advanced Features
- Full fraud detection suite (all 6 cross-claim signals + ring detection)
- SHAP explainability layer on all AI decisions
- Smart contract deployment on Polygon testnet
- RAG chatbot (Hindi + Telugu support)
- Complete admin dashboard with live zone map + analytics
- Performance optimization for low-end Android devices
- Final demo video + pitch deck

---

## What We're Not Building

To be very clear about scope:

-  No health insurance
-  No accident coverage
-  No vehicle repair payouts
-  No life insurance
-  No coverage for worker-caused incidents

We cover **income loss from external, uncontrollable disruptions only.** That constraint is what makes the parametric model work — predictable triggers, automated payouts, no subjective claim assessment.

---

## Why We Think This Can Work in the Real World

The Q-Commerce delivery market in India has roughly 800,000 active delivery partners across Zepto, Blinkit, and Swiggy Instamart. Even at a Basic tier premium of ₹35/week, that's a ₹1.4 billion/year addressable market — just from the weekly subscription.

More importantly, these workers currently have zero income protection. The first product to offer something affordable, trustworthy, and genuinely automatic will win their trust. That's the gap we're building toward.

The weekly pricing model, the transparent premium breakdown, the no-forms claim process, and the multilingual support aren't nice-to-haves. They're the entire reason a delivery partner in Hyderabad would actually use this product instead of ignoring it like every other insurance product they've been offered.

---

*Built for Guidewire DEVTrails 2026 — Team GigSafe*
