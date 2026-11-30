/**
 * provision_admin.js
 *
 * Usage: node provision_admin.js <FIREBASE_UID>
 *
 * This script sets the custom claim `admin: true` on the given Firebase UID.
 * It preserves any existing custom claims on the user.
 *
 * IMPORTANT:
 *   - Do NOT commit any service account JSON file to the repository.
 *   - The script expects the Firebase Admin SDK credentials to be provided via
 *     Application Default Credentials (e.g., GOOGLE_APPLICATION_CREDENTIALS env
 *     variable) or by placing a service‑account file at a path you specify at
 *     runtime.
 *   - Run this script locally on a trusted machine after you have generated a
 *     service‑account with `firebase-admin` permissions.
 */

const admin = require('firebase-admin');
const path = require('path');

// Initialize the Admin SDK. It will pick up credentials automatically from
// the environment (GOOGLE_APPLICATION_CREDENTIALS) or from the default
// application credentials on Google Cloud.
admin.initializeApp();

async function provisionAdmin(uid) {
  if (!uid || typeof uid !== 'string') {
    console.error('Error: A valid Firebase UID must be supplied as an argument.');
    process.exit(1);
  }

  try {
    // Retrieve the current custom claims (if any) without overwriting them.
    const userRecord = await admin.auth().getUser(uid);
    const existingClaims = userRecord.customClaims || {};
    // Merge with the admin claim.
    const newClaims = { ...existingClaims, admin: true };
    await admin.auth().setCustomUserClaims(uid, newClaims);
    console.log(`Successfully set admin claim for UID ${uid}.`);
    process.exit(0);
  } catch (err) {
    console.error('Failed to set admin claim:', err.message);
    process.exit(1);
  }
}

// Entry point
const args = process.argv.slice(2);
if (args.length !== 1) {
  console.error('Usage: node provision_admin.js <FIREBASE_UID>');
  process.exit(1);
}
const uid = args[0];
provisionAdmin(uid);
