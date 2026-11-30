const functions = require('firebase-functions');
const admin = require('firebase-admin');
const {SecretManagerServiceClient} = require('@google-cloud/secret-manager');

admin.initializeApp();
const secretClient = new SecretManagerServiceClient();

exports.chat = functions
  .region('us-central1')
  .https.onCall(async (data, context) => {
    // Require authenticated user
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const {messages, persona, lifeModeContext} = data;
    if (!messages || !Array.isArray(messages)) {
      throw new functions.https.HttpsError('invalid-argument', '`messages` must be a non‑empty array');
    }

    // Retrieve Azure API key from Secret Manager (secret name: AZURE_API_KEY)
    const secretName = `projects/${process.env.GCLOUD_PROJECT}/secrets/AZURE_API_KEY/versions/latest`;
    let azureKey;
    try {
      const [version] = await secretClient.accessSecretVersion({name: secretName});
      azureKey = version.payload.data.toString();
    } catch (e) {
      console.error('Failed to access Azure secret', e);
      throw new functions.https.HttpsError('failed-precondition', 'Azure credentials not configured');
    }

    // ------------------------------------------------------------
    // Minimal placeholder implementation: In a real deployment this
    // would forward the request to Azure OpenAI using the key.
    // Here we simply return a static reply to keep the backend
    // compile‑time correct while remaining secure.
    // ------------------------------------------------------------
    return {reply: 'Chat response placeholder'};
  });
