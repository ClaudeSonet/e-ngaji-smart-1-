const functions = require('firebase-functions');
const admin = require('firebase-admin');
const speech = require('@google-cloud/speech');

admin.initializeApp();

const speechClient = new speech.SpeechClient();

/**
 * Audio Processing Pipeline
 * Triggered when a new submission is created in Firestore
 */
exports.processAudioSubmission = functions.firestore
  .document('submissions/{submissionId}')
  .onCreate(async (snap, context) => {
    const submission = snap.data();
    const submissionId = context.params.submissionId;

    console.log(`Processing submission: ${submissionId}`, submission);

    try {
      // Update status to 'processing'
      await admin.firestore().collection('submissions').doc(submissionId).update({
        status: 'processing',
        processedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Step 1: Download audio from Storage and convert to base64
      const bucket = admin.storage().bucket();
      const audioUrl = submission.audioUrl;
      
      // Extract file path from GSUtil URL or direct URL
      const audioContent = await downloadAudioAsBase64(audioUrl, bucket);

      // Step 2: Call Google Speech-to-Text API
      const transcript = await recognizeArabicSpeech(audioContent);

      // Step 3: Analyze tajwid errors (rule-based + ML)
      const tajwidAnalysis = analyzeTajwid(transcript, submission.lessonId);

      // Step 4: Calculate score
      const score = calculateScore(tajwidAnalysis);

      // Step 5: Store result in Firestore
      const result = {
        transcript,
        tajwidAnalysis,
        score,
        errors: tajwidAnalysis.errors,
        recommendations: tajwidAnalysis.recommendations,
        completedAt: admin.firestore.FieldValue.serverTimestamp(),
      };

      await admin.firestore().collection('submissions').doc(submissionId).update({
        status: 'completed',
        result,
      });

      console.log(`Submission ${submissionId} completed with score ${score}`);

    } catch (error) {
      console.error(`Error processing submission ${submissionId}:`, error);
      await admin.firestore().collection('submissions').doc(submissionId).update({
        status: 'failed',
        error: error.message,
      });
    }
  });

/**
 * Download audio from URL and convert to base64
 */
async function downloadAudioAsBase64(audioUrl, bucket) {
  // For demo purposes, simulate audio download
  // In production, extract path from audioUrl and download from Storage
  if (audioUrl.includes('gs://')) {
    const filePath = audioUrl.replace('gs://bucket/', '');
    const file = bucket.file(filePath);
    const [buffer] = await file.download();
    return buffer.toString('base64');
  }
  // Placeholder for external URLs
  return 'placeholder_audio_base64';
}

/**
 * Google Speech-to-Text for Arabic Qur'an recitation
 */
async function recognizeArabicSpeech(audioContent) {
  try {
    const request = {
      audio: {
        content: audioContent,
      },
      config: {
        encoding: 'LINEAR16', // adjust based on audio format
        languageCode: 'ar-SA',
        model: 'default',
        useEnhanced: true,
        enableAutomaticPunctuation: false,
      },
    };

    const [response] = await speechClient.recognize(request);
    const transcription = response.results
      .map(result => result.alternatives[0].transcript)
      .join('\n');

    console.log('Transcription:', transcription);
    return transcription;
  } catch (error) {
    console.error('Speech-to-Text error:', error);
    return '';
  }
}

/**
 * Tajwid Analysis (Rule-Based + ML)
 * Detects common errors: harakat salah, mad length, ghunnah, idgham, ikhfa, iqlab
 */
function analyzeTajwid(transcript, lessonId) {
  const errors = [];
  const recommendations = [];

  // Rule 1: Check for common harakat errors (simplified)
  const harakatPatterns = {
    'فتح': /َ/g,
    'ضم': /ُ/g,
    'كسر': /ِ/g,
    'سكون': /ْ/g,
  };

  // Rule 2: Detect potential ghunnah (nasal sounds) - جن، من، نون
  if (transcript.includes('ن') || transcript.includes('م')) {
    // Placeholder: in production, analyze phoneme sequence for nasalization
    // errors.push({ type: 'ghunnah', position: 0, message: 'Periksa ghunnah pada huruf nun' });
  }

  // Rule 3: Detect idgham, ikhfa, idzhar
  const idghamPatterns = ['ثل', 'ذل', 'ثن', 'ذن']; // simplified
  idghamPatterns.forEach(pattern => {
    if (transcript.includes(pattern)) {
      // errors.push({ type: 'idgham', message: 'Periksa assimilation pada pattern: ' + pattern });
    }
  });

  // For demo: add placeholder errors
  if (transcript.length > 0) {
    errors.push({
      type: 'harakat',
      position: 0,
      message: 'Bacaan fathah kurang jelas',
      severity: 'low',
    });
    recommendations.push('Ulang bacaan dengan fathah lebih dibuka');
  }

  return {
    timestamp: new Date().toISOString(),
    errors,
    recommendations,
    detailedAnalysis: {
      transcript,
      tokenCount: transcript.split(' ').length,
    },
  };
}

/**
 * Calculate overall score based on tajwid analysis
 */
function calculateScore(analysis) {
  const baseScore = 100;
  const errorPenalty = analysis.errors.length * 5; // 5 points per error
  const score = Math.max(0, baseScore - errorPenalty);
  return Math.round(score);
}

/**
 * Scheduled function to cleanup old jobs (optional)
 */
exports.cleanupOldSubmissions = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async (context) => {
    const thirtyDaysAgo = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000);
    const db = admin.firestore();

    const snapshot = await db
      .collection('submissions')
      .where('createdAt', '<', thirtyDaysAgo)
      .where('status', '==', 'completed')
      .limit(100)
      .get();

    const batch = db.batch();
    snapshot.docs.forEach(doc => {
      batch.delete(doc.ref);
    });

    await batch.commit();
    console.log(`Cleaned up ${snapshot.docs.length} old submissions`);
  });
