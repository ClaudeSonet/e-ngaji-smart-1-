# Firebase Emulator Setup & Local Testing

## Prerequisites
- Node.js 14+ installed
- Firebase CLI: `npm install -g firebase-tools`
- Flutter SDK configured

## Start Firebase Emulator Suite

From project root:
```bash
firebase emulators:start --import=./emulator-data --export-on-exit
```

This starts:
- **Authentication Emulator** on port 9099
- **Firestore Emulator** on port 8080
- **Storage Emulator** on port 9199
- **Cloud Functions Emulator** on port 5001

## Run Flutter Tests Against Emulator

1. **Connect app to emulator** (in development build):
   ```bash
   flutter run --flavor dev
   ```

   Or manually in `main.dart`:
   ```dart
   if (kDebugMode) {
     await FirebaseEmulatorConfig.connectToEmulators();
   }
   ```

2. **Run unit tests:**
   ```bash
   flutter test test/unit_tests.dart
   ```

3. **Run widget tests:**
   ```bash
   flutter test test/widget_tests.dart
   ```

4. **Run integration tests (end-to-end):**
   ```bash
   flutter drive --target=test_driver/app.dart
   ```

## Local Testing Workflow

### Step 1: Seed Test Data
```dart
await FirebaseEmulatorConfig.seedTestData();
```

Populates:
- Sample submission record
- Sample user
- Sample Quran ayat

### Step 2: Test Auth Flow
```bash
flutter run
# In app: try "Email Sign-In" with any credentials
# Emulator allows any credentials for testing
```

### Step 3: Test Upload & Processing
```bash
# Record audio → Upload → Check Firestore
# Monitor emulator logs:
firebase emulators:logs
```

### Step 4: Verify Cloud Functions
Local function logs appear in terminal:
```
functions[api]: Processing submission...
functions[api]: Tajwid analysis complete, score: 85
```

## Emulator Data Persistence

Save emulator state:
```bash
firebase emulators:export ./emulator-data
```

Load on next startup:
```bash
firebase emulators:start --import=./emulator-data
```

## Debugging

View logs in real-time:
```bash
firebase emulators:logs
```

Clear all emulator data:
```bash
firebase emulators:start --clear-on-exit
```

Access Firestore UI:
```
http://localhost:4000/firestore
```

## Test Scenarios

### Scenario 1: Full Recording & Processing
1. Start emulator: `firebase emulators:start`
2. Run app: `flutter run`
3. Login (any credentials)
4. Tap "Setoran" → Record audio (5-10 seconds)
5. Upload → Monitor status in SubmissionResultsScreen
6. Verify results in Firestore `submissions.result`

### Scenario 2: Authentication Methods
- Email/Password: use `test@example.com` / `password123`
- Google: use any Gmail account (emulator auto-approves)
- OTP: use any phone number, code `123456`
- Biometric: triggered on device/emulator

### Scenario 3: Data Seeding
```dart
// In AdminDebugScreen
_seedQuranData() // Creates Juz 1-2 data
```

Monitor in Firestore UI: `http://localhost:4000/firestore`

## Troubleshooting

**Emulator won't start:**
- Check ports 8080, 9099, 5001 are not in use
- Restart emulator: `firebase emulators:stop && firebase emulators:start`

**App can't connect to emulator:**
- Ensure app is running in debug mode
- Check `firebase_emulator_config.dart` is imported in `main.dart`

**Cloud Functions not triggering:**
- Verify function code has no syntax errors
- Check logs: `firebase emulators:logs`
- Restart emulator

**Storage emulator issues:**
- Reset: `firebase emulators:start --clear-on-exit`
- Check bucket name in code matches Firebase config

## CI/CD Integration

GitHub Actions example (`.github/workflows/test.yml`):
```yaml
name: Test & Build
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
      - uses: subosito/flutter-action@v2
      - run: npm install -g firebase-tools
      - run: firebase emulators:start &
      - run: flutter test
      - run: flutter build apk
```

## Cost Implications
- **Local emulator:** Free (no GCP charges)
- **Emulator-based testing:** No Firebase usage (safe for testing)
- **Production:** Only charged for actual submissions ($0.006 per STT)
