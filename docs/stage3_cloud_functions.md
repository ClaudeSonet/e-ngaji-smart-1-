# Stage 3: Cloud Functions & ML Pipeline

## Overview
Stage 3 implements a complete audio processing pipeline triggered by Firestore, including speech-to-text, tajwid analysis, scoring, and real-time result delivery to the Flutter app.

## Components Implemented

### 1. Cloud Functions (nodejs)
**File:** `functions/src/audioProcessor.js`

#### `processAudioSubmission` (Firestore Trigger)
- **Trigger:** `submissions` collection `onCreate`
- **Flow:**
  1. Update status to `processing`
  2. Download audio from Firebase Storage
  3. Call Google Speech-to-Text API (Arabic language)
  4. Analyze tajwid errors (rule-based detector)
  5. Calculate score (0-100)
  6. Store result back in `submissions.result`
  7. Mark status as `completed` or `failed`

#### `cleanupOldSubmissions` (Pub/Sub Schedule)
- **Trigger:** Every 24 hours
- **Action:** Delete old completed submissions after 30 days

### 2. Tajwid Analysis Engine
Detects and categorizes common tajwid errors:
- **Harakat errors** — fathah, dammah, kasrah not pronounced correctly
- **Ghunnah** — nasalization on meem/noon not pronounced
- **Idgham** — assimilation rules violated
- **Ikhfa** — concealment of noon/meem not applied
- **Iqlab** — inversion rule errors

Current: Rule-based detector (production: fine-tuned ML model)

### 3. Scoring Algorithm
```
baseScore = 100
errorPenalty = errorCount × 5
finalScore = max(0, baseScore - errorPenalty)
```

### 4. Flutter Services

#### `SubmissionResultsService` (lib/services/submission_results_service.dart)
- `watchSubmissionResult(submissionId)` — Stream<SubmissionResult> for real-time updates
- `getSubmissionResult(submissionId)` — One-time fetch
- `watchUserSubmissions(userId)` — List of user's past submissions

#### `SubmissionResultsScreen` (lib/screens/submission_results_screen.dart)
- Displays real-time processing status
- Shows final score with color coding (green=80+, orange=60-79, red=<60)
- Lists errors with severity & recommendations
- Provides improvement suggestions

### 5. Result Data Structure (Firestore)
```
submissions/{submissionId}
├── userId: string
├── lessonId: string
├── audioUrl: string
├── status: string (pending|processing|completed|failed)
├── createdAt: timestamp
├── processedAt: timestamp (when started)
├── result: {
│   ├── transcript: string
│   ├── score: number
│   ├── errors: array of {type, position, message, severity}
│   ├── recommendations: array of strings
│   ├── detailedAnalysis: {...}
│   └── completedAt: timestamp
│ }
└── error: string (if failed)
```

## Setup Instructions

### Firebase Console
1. **Enable Firestore Triggers** in Cloud Functions
2. **Set up Google Speech-to-Text API:**
   - GCP Console → APIs & Services → Enable "Speech-to-Text API"
   - Create service account key (JSON)
   - Upload key to Cloud Functions environment

3. **Configure Firestore Rules:**
```firestore
match /submissions/{document=**} {
  allow read: if request.auth.uid == resource.data.userId || request.auth.token.admin == true;
  allow create: if request.auth != null;
  allow update: if request.auth.token.admin == true;
  allow delete: if request.auth.token.admin == true;
}
```

### Cloud Functions Deployment
```bash
cd functions
npm install @google-cloud/speech firebase-functions firebase-admin
firebase deploy --only functions
```

### Flutter App
Simply run `flutter run` — the StreamBuilder in SubmissionResultsScreen will automatically listen to Firestore for updates.

## Workflow
1. User records audio → uploads to Storage
2. Submission doc created in Firestore
3. Cloud Function triggered automatically
4. Status updates to `processing`
5. STT + Analysis happens (typically 3-10s per minute of audio)
6. Result written to Firestore
7. Flutter app receives real-time update via Stream
8. UI displays score, errors, recommendations

## Performance & Scaling
- Cloud Functions autoscales to handle concurrent submissions
- Storage uploading: ~100-500ms per minute of audio (m4a @ 64kbps)
- STT processing: ~2-5s per minute of speech
- ML inference: ~1-2s per minute (depends on model size)
- Total latency: ~5-15s from submission to result

## Future Enhancements (Phase 2)
- **On-device ML:** TensorFlow Lite model for offline tajwid detection (faster response, privacy)
- **Advanced ML:** Fine-tune Wav2Vec2 + phoneme classifier on Arabic Qur'an corpus
- **Custom Qari Comparison:** Compare user's recitation against reference audio from famous qari'
- **Feedback Visualization:** Highlight errors in Arabic text with color coding
- **Histograms:** Show pronunciation difficulty heatmap for problematic ayat

## Files Created/Modified
- `functions/src/audioProcessor.js` — Main processor & triggers
- `functions/index.js` — Updated to export processor functions
- `lib/services/submission_results_service.dart` — Firestore listener service
- `lib/screens/submission_results_screen.dart` — Results UI with streaming
- `lib/screens/record_submission.dart` — Updated to navigate to results screen
- `lib/main.dart` — Import updates

## Testing Checklist
- [ ] Deploy Cloud Functions
- [ ] Create test submission
- [ ] Verify `submissions` doc updates status
- [ ] Confirm `result` field populated within 10s
- [ ] Check SubmissionResultsScreen updates in real-time
- [ ] Verify error/recommendation display
- [ ] Test cleanup function on schedule

## Cost Considerations (GCP)
- Speech-to-Text: $0.006 per 15s (480 requests/month = ~$1.92)
- Cloud Functions invocations: Free tier included (2M/month)
- Firestore reads: ~2 per submission (included in free tier for MVP)

## Known Limitations
- Current tajwid analyzer is rule-based; needs ML model for accuracy
- No multi-qari comparison (requires reference audio library)
- No on-device inference (added in Phase 2)
