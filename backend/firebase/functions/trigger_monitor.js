/**
 * Firebase Cloud Function: Trigger Monitor
 * Scheduled to run every 10 minutes.
 * Checks weather conditions for all active zones and creates disruption events.
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

// Weather trigger thresholds
const THRESHOLDS = {
  heavy_rain: { partial: 15, full: 35 },    // mm/hr
  extreme_heat: { partial: 40, full: 44 },   // °C
  severe_aqi: { partial: 200, full: 350 },   // AQI index
  flood: { partial: 40, full: 60 },          // mm/hr sustained
};

/**
 * Scheduled function: Check weather triggers every 10 minutes
 */
exports.checkWeatherTriggers = functions.pubsub
  .schedule("every 10 minutes")
  .onRun(async (context) => {
    console.log("🌦️ Running weather trigger check...");

    try {
      // Get all active zones
      const zonesSnapshot = await db.collection("zone_risk_scores").get();
      const zones = zonesSnapshot.docs.map((doc) => doc.data());

      for (const zone of zones) {
        // In production: call weather fusion API
        // For now: check against backend API
        const response = await fetch(
          `${process.env.BACKEND_URL || "http://localhost:8000"}/triggers/check`,
          {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ pincode: zone.pincode }),
          }
        );

        const result = await response.json();

        // Process any fired triggers
        for (const decision of result.decisions || []) {
          if (decision.fired) {
            await createDisruptionEvent(zone, decision);
          }
        }
      }

      console.log("✅ Weather trigger check complete");
    } catch (error) {
      console.error("❌ Weather trigger check failed:", error);
    }
  });

/**
 * Create a disruption event and notify affected workers
 */
async function createDisruptionEvent(zone, decision) {
  const eventId = `evt_${Date.now()}_${zone.pincode}`;

  const event = {
    event_id: eventId,
    pincode: zone.pincode,
    trigger_type: decision.trigger_type,
    severity: decision.severity,
    detected_at: admin.firestore.FieldValue.serverTimestamp(),
    resolved_at: null,
    data_sources_agreed: decision.sources_agreed || [],
    raw_readings: decision.raw_readings || {},
  };

  // Write disruption event
  await db.collection("disruption_events").doc(eventId).set(event);
  console.log(
    `⚡ Disruption event created: ${decision.trigger_type} in ${zone.pincode}`
  );

  // Find affected workers and trigger auto-claims
  const workersSnapshot = await db
    .collection("workers")
    .where("pincode", "==", zone.pincode)
    .where("active_policy_id", "!=", null)
    .get();

  for (const workerDoc of workersSnapshot.docs) {
    const worker = workerDoc.data();
    // Trigger auto-claim via claim processor
    await db.collection("pending_claims").add({
      worker_uid: worker.uid,
      policy_id: worker.active_policy_id,
      event_id: eventId,
      created_at: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  console.log(
    `📨 Notified ${workersSnapshot.size} workers in pincode ${zone.pincode}`
  );
}
