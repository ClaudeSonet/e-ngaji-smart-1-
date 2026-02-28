# Firebase Setup - Phase 1: Project Creation & Configuration

## Overview
This guide walks through setting up a production Firebase project for e-Ngaji Smart. Complete these steps before developing further.

**Estimated time:** 45 minutes

---

## Prerequisites

### Software Required
- [ ] Google Account (Gmail)
- [ ] Firebase CLI: [Download here](https://firebase.google.com/docs/cli)
  ```powershell
  npm install -g firebase-tools
  firebase --version  # Verify installation
  ```
- [ ] Dart/Flutter SDK (already have)
- [ ] Node.js 18+ (for Firebase Functions)
  ```powershell
  node --version  # Should be v18.0.0 or higher
  ```

### GCP Account Setup
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create a new project named `e-ngaji-smart`
3. Enable billing on the project (required for Firebase)
4. Note your Project ID: `e-ngaji-smart` (or similar)

---

## Step 1: Create Firebase Project

### 1.1 Via Firebase Console
1. Open [Firebase Console](https://console.firebase.google.com)
2. Click "Create a project"
3. Enter project name: `e-Ngaji Smart`
4. Select "Default Account for Firebase" 
5. Click "Create project"
6. Wait for project creation (~2-3 minutes)

### 1.2 Get Project Credentials
1. In Firebase Console, click project settings (gear icon)
2. Go to "Service accounts" tab
3. Click "Generate new private key"
4. Save as `serviceAccountKey.json` in your project root (add to `.gitignore`)
5. Copy the Project ID (you'll need it for `flutterfire configure`)

---

## Step 2: Enable Authentication Services

### 2.1 Email/Password Auth
1. Firebase Console → Authentication → Sign-in method
2. Enable "Email/Password"
3. Allow password-less sign-in (optional): NO
4. Click "Save"

### 2.2 Google OAuth
1. Same page, click "Google"
2. Enable toggle
3. Select default GCP project
4. Click "Save"

### 2.3 Apple Sign-In
1. Click "Apple"
2. Enable toggle
3. You'll need Apple Developer account (required for production)
4. Save Team ID & Bundle ID (from Xcode)
5. Click "Save"

### 2.4 Phone Authentication (OTP)
1. Click "Phone"
2. Enable toggle
3. Add "Test phone numbers" for testing:
   - Format: `+1234567890`
   - Set OTP code: `123456`
4. Click "Save"

### 2.5 Anonymous Auth (Optional)
1. Click "Anonymous"
2. Enable toggle
3. Click "Save"

---

## Step 3: Create Firestore Database

### 3.1 Set Up Database
1. Firebase Console → Firestore Database
2. Click "Create database"
3. Select region: `asia-southeast1` (Singapore - closest to Indonesia)
4. Security rules: Start in **production mode** (we'll update)
5. Click "Create"
6. Create collection: `users`
7. Add document with ID `_settings`:
   ```json
   {
     "version": "1.0",
     "environment": "production"
   }
   ```

### 3.2 Update Security Rules
Replace default rules with this (from `docs/firestore_security_rules.md`):

```json
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      allow read: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Quran collection (public read, admin write)
    match /quran/{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Submissions (user-specific + teacher access)
    match /submissions/{submissionId} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow read: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['teacher', 'admin'];
      allow write: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Teacher classes
    match /classes/{classId} {
      allow read: if request.auth != null && 
                     (request.auth.uid == resource.data.teacherId || 
                      resource.data.studentIds.contains(request.auth.uid));
      allow write: if request.auth != null && 
                      request.auth.uid == resource.data.teacherId;
    }

    // Parent consents
    match /parentalConsents/{consentId} {
      allow read: if request.auth.uid == resource.data.childId || 
                     request.auth.uid == resource.data.parentId;
      allow create: if request.auth.uid == resource.data.childId;
    }
  }
}
```

---

## Step 4: Configure Cloud Storage

### 4.1 Create Storage Bucket
1. Firebase Console → Storage
2. Click "Get started"
3. Region: `asia-southeast1` (same as Firestore)
4. Security rules: **Production mode**
5. Click "Done"

### 4.2 Update Storage Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // User submissions (audio files)
    match /submissions/{userId}/{fileId} {
      allow read: if request.auth.uid == userId || 
                     get(/databases/(default)/documents/users/$(request.auth.uid)).data.role in ['teacher', 'admin'];
      allow write: if request.auth.uid == userId;
      allow delete: if request.auth.uid == userId;
    }

    // Admin uploads (Quran audio)
    match /quran/{fileId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                      get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

---

## Step 5: Enable Cloud Functions

### 5.1 Set Up Functions
1. Firebase Console → Functions
2. Click "Get started"
3. Select billing plan (Blaze - required for external APIs)
4. Click "Create your first function"
5. Name: `audioProcessor`
6. Runtime: `Node.js 18`
7. Trigger: Firestore → `submissions` collection → `onCreate`
8. Authentication: Require authentication
9. Click "Save"

(We'll deploy your actual function later via CLI)

### 5.2 Enable Required APIs
Go to [GCP Console APIs](https://console.cloud.google.com/apis/library):

1. Search for **Cloud Functions API**
   - Click → Enable
   
2. Search for **Cloud Pub/Sub API**
   - Click → Enable
   
3. Search for **Speech-to-Text API**
   - Click → Enable
   - (Go back to project)
   - Create service account for STT
   - Download JSON key → save as `speech-api-key.json` in `functions/` folder
   
4. Search for **Cloud IAM API**
   - Click → Enable

---

## Step 6: Configure FlutterFire (Connect Flutter to Firebase)

### 6.1 Install FlutterFire CLI
```powershell
dart pub global activate flutterfire_cli
```

### 6.2 Connect to Firebase
```powershell
cd c:\Users\User\Documents\My.Portofolio\flutter_application_1
flutterfire configure --project=e-ngaji-smart
```

When prompted:
- ✅ Select platforms: **Android, iOS**
- ✅ iOS app bundle ID: `com.example.flutter_application_1` (if unsure, use default)
- ✅ Android app ID: `com.example.flutter_application_1`
- ✅ Wait for Firebase to create web/Android/iOS apps automatically

### 6.3 Verify Configuration
You should see:
- ✅ `lib/firebase_options.dart` created
- ✅ `android/build.gradle` updated
- ✅ `ios/Firebase/GoogleService-Info.plist` created
- ✅ `google-services.json` created in `android/app/src/` (may need to move)

---

## Step 7: Update Flutter App Configuration

### 7.1 Update main.dart
Already done in our code, but verify:

```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

### 7.2 Update pubspec.yaml
All dependencies are already listed. Just verify they're installed:

```powershell
flutter pub get
```

---

## Step 8: Deploy Cloud Functions

### 8.1 Install Function Dependencies
```powershell
cd c:\Users\User\Documents\My.Portofolio\flutter_application_1\functions
npm install
```

### 8.2 Add Speech API Key
1. In `/functions` folder, create `.env` file:
```
GOOGLE_APPLICATION_CREDENTIALS=./speech-api-key.json
```

2. Copy your downloaded `speech-api-key.json` to `/functions` folder

### 8.3 Deploy to Firebase
```powershell
cd c:\Users\User\Documents\My.Portofolio\flutter_application_1
firebase deploy --only functions
```

Expected output:
```
✔ functions[audioProcessor]: Successful update operation.
✔ functions[cleanupOldSubmissions]: Successful update operation.
```

### 8.4 Monitor Logs
```powershell
firebase functions:log
```

---

## Step 9: Create Test Users

### 9.1 Via Firebase Console
1. Authentication → Users tab
2. Click "Add user"
3. Email: `teacher@example.com` | Password: `Test123!`
4. Email: `student@example.com` | Password: `Test456!`
5. Email: `parent@example.com` | Password: `Test789!`

### 9.2 Assign Roles (via Firestore)
For each user, create a document in `/users/` collection:

**teacher@example.com:**
```json
{
  "uid": "fire_uid_here",
  "email": "teacher@example.com",
  "name": "Ustadz Ahmad",
  "role": "teacher",
  "createdAt": "2025-02-26",
  "language": "id"
}
```

**student@example.com:**
```json
{
  "uid": "fire_uid_here",
  "email": "student@example.com",
  "name": "Muhammad",
  "role": "student",
  "age": 10,
  "createdAt": "2025-02-26",
  "parentEmail": "parent@example.com"
}
```

**parent@example.com:**
```json
{
  "uid": "fire_uid_here",
  "email": "parent@example.com",
  "name": "Ibu Sarah",
  "role": "parent",
  "childrenIds": ["student_uid"],
  "createdAt": "2025-02-26"
}
```

---

## Step 10: Verification Checklist

- [ ] Firebase project created in GCP
- [ ] Email/Password auth enabled
- [ ] Google OAuth configured
- [ ] Apple Sign-In enabled (need Dev account)
- [ ] Phone OTP configured with test numbers
- [ ] Firestore database created in `asia-southeast1`
- [ ] Security rules applied to Firestore
- [ ] Cloud Storage bucket created
- [ ] Storage security rules applied
- [ ] Cloud Functions enabled
- [ ] Speech-to-Text API enabled
- [ ] `flutterfire configure` completed successfully
- [ ] `lib/firebase_options.dart` exists
- [ ] Cloud Functions deployed via `firebase deploy`
- [ ] Test users created with roles
- [ ] Sample Quran data seeded (via Admin Debug Screen)

---

## Troubleshooting

### Error: "flutterfire configure" not found
```powershell
dart pub global activate flutterfire_cli
dart pub global list  # Verify it's installed
```

### Error: "Project not found"
```powershell
firebase projects:list  # Check your project ID
# Then try again with correct project ID
flutterfire configure --project=YOUR_PROJECT_ID
```

### Error: "Speech-to-Text API not enabled"
1. Go to [GCP Console APIs](https://console.cloud.google.com/apis/library)
2. Search "Cloud Speech-to-Text API"
3. Click → Enable
4. Wait 2-3 minutes for activation

### Error: "Cloud Functions deployment failed"
```powershell
firebase deploy --only functions --debug  # See detailed error
npm install -g firebase-tools  # Update to latest Firebase CLI
```

### Google Play Services Exception (Android)
1. In Android emulator, ensure Google Play Services is installed
2. Or use physical device for testing

---

## Next Steps

Once Firebase is configured:
1. ✅ Run emulator: `firebase emulators:start`
2. ✅ Test auth flows with test users
3. ✅ Seed Quran data via AdminDebugScreen
4. ✅ Test recording flow end-to-end
5. ✅ Monitor Cloud Functions logs

**→ Move to Phase 2: Local Emulator Testing**

---

## Reference Documents
- [Firebase Console](https://console.firebase.google.com)
- [GCP Console](https://console.cloud.google.com)
- [Firebase CLI Reference](https://firebase.google.com/docs/cli)
- [Firestore Security Rules](https://firebase.google.com/docs/rules)
- [Cloud Speech-to-Text API](https://cloud.google.com/speech-to-text/docs)

---

**Status:** READY FOR IMPLEMENTATION  
**Last Updated:** February 26, 2026  
**Effort:** ~45 minutes of hands-on work
