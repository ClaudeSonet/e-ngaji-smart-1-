const functions = require('firebase-functions');
const admin = require('firebase-admin');
const express = require('express');
const audioProcessor = require('./src/audioProcessor');

admin.initializeApp();
const app = express();

// Enqueue an audio processing job (stores job doc in Firestore)
app.post('/enqueue', async (req, res) => {
  try {
    const { userId, submissionId, audioUrl } = req.body;
    const db = admin.firestore();
    const job = await db.collection('jobs').add({
      userId,
      submissionId,
      audioUrl,
      status: 'queued',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    res.json({ jobId: job.id });
  } catch (err) {
    console.error(err);
    res.status(500).send('enqueue error');
  }
});

// Simple health check
app.get('/health', (req, res) => res.send('ok'));

exports.api = functions.https.onRequest(app);

// Export audio processor functions (Firestore triggers)
exports.processAudioSubmission = audioProcessor.processAudioSubmission;
exports.cleanupOldSubmissions = audioProcessor.cleanupOldSubmissions;
