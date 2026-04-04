/**
 * Firebase Cloud Function: Claim Processor
 * Automatically processes claims when a disruption event fires.
 * Calls backend fraud scoring → determines payout → initiates payment.
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

/**
 * Firestore trigger: Auto-process claims when pending_claims are created
 */
exports.processNewClaim = functions.firestore
  .document("pending_claims/{claimId}")
  .onCreate(async (snap, context) => {
    const pendingClaim = snap.data();
    console.log("📋 Processing new claim:", pendingClaim);

    try {
      // Call backend to process claim with fraud scoring
      const response = await fetch(
        `${process.env.BACKEND_URL || "http://localhost:8000"}/claims/process`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            worker_uid: pendingClaim.worker_uid,
            policy_id: pendingClaim.policy_id,
            event_id: pendingClaim.event_id,
          }),
        }
      );

      const result = await response.json();
      const claim = result.claim;

      // Write processed claim to claims collection
      await db.collection("claims").doc(claim.claim_id).set({
        ...claim,
        processed_at: admin.firestore.FieldValue.serverTimestamp(),
        fraud_explanation: result.fraud_explanation,
      });

      // Update worker's policy with claim info
      if (pendingClaim.policy_id) {
        await db.collection("policies").doc(pendingClaim.policy_id).update({
          weeks_without_claim: 0,
          last_claim_date: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      // Clean up pending claim
      await snap.ref.delete();

      console.log(
        `✅ Claim ${claim.claim_id} processed: status=${claim.status}, payout=₹${claim.payout_amount}`
      );

      // Send push notification to worker
      // In production: use FCM to send notification
      console.log(
        `📱 Would send notification to worker ${pendingClaim.worker_uid}`
      );
    } catch (error) {
      console.error("❌ Claim processing failed:", error);
      // Mark as failed for retry
      await snap.ref.update({
        status: "processing_failed",
        error: error.message,
        failed_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
  });
