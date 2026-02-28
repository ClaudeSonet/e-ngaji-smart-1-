# Deployment Guide — iOS & Android

## Pre-Deployment Checklist

- [ ] All unit and widget tests pass
- [ ] No lint/analyzer errors: `flutter analyze`
- [ ] App builds successfully: `flutter build`
- [ ] Firebase config (Android & iOS) added
- [ ] Signing certificates configured
- [ ] Privacy Policy & Terms updated
- [ ] App icons & splash screens ready
- [ ] Parental consent flow tested
- [ ] Auth methods configured (Email, Google, Apple)

## Android Deployment

### 1. Generate Signing Key

```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### 2. Configure Build Settings

Create or update `android/key.properties`:
```properties
storeFile=/path/to/key.jks
storePassword=<your_password>
keyPassword=<your_password>
keyAlias=upload
```

### 3. Update `android/app/build.gradle`

```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile file(keystoreProperties['storeFile'])
        storePassword keystoreProperties['storePassword']
    }
}

buildTypes {
    release {
        signingConfig signingConfigs.release
    }
}
```

### 4. Build APK/AAB

```bash
# Build App Bundle (recommended for Google Play)
flutter build appbundle --release

# Or build APK
flutter build apk --release
```

Output:
- AAB: `build/app/outputs/bundle/release/app-release.aab`
- APK: `build/app/outputs/apk/release/app-release.apk`

### 5. Upload to Google Play

1. Create project at [Google Play Console](https://play.google.com/console)
2. Create release: **Releases** → **Create Release** → **Browse files**
3. Upload `app-release.aab`
4. Fill in:
   - App name: "e-Ngaji Smart"
   - Description: "Platform pembelajaran Al-Qur'an digital"
   - Screenshots (minimum 2)
   - Content rating: ESRB/IAMAI rating
   - Privacy policy URL
5. Review & rollout

## iOS Deployment

### 1. Configure Signing Certificates

```bash
cd ios
pod install
cd ..
```

### 2. Update Version & Build Number

In `pubspec.yaml`:
```yaml
version: 1.0.0+1  # version+buildNumber
```

### 3. Configure Xcode Settings

```bash
open ios/Runner.xcworkspace
```

In Xcode:
- **Signing & Capabilities** → Select team
- **General** → Set Display Name = "e-Ngaji Smart"
- **Info** → Add required permissions:
  - Microphone: NSMicrophoneUsageDescription
  - Camera: NSCameraUsageDescription
  - Biometric: NSFaceIDUsageDescription
  - Photo Library: NSPhotoLibraryUsageDescription

### 4. Build iOS App

```bash
flutter build ios --release
```

Output: `build/ios/iphoneos/Runner.app`

### 5. Upload to App Store

**Option A: Using Xcode**
```bash
open ios/Runner.xcworkspace
# Archive → Distribute App → App Store
```

**Option B: Using Transporter CLI**
```bash
brew install transporter
# Or use App Store Connect directly
# Upload build from Xcode Organizer
```

Steps:
1. Create app at [App Store Connect](https://appstoreconnect.apple.com)
2. Create version (e.g., 1.0)
3. Add screenshots, description, keywords
4. Set pricing and availability
5. Submit for review

### 6. App Store Review Preparation

Required for approval:
- **Privacy Policy:** Clearly state data collection (voice recordings, user info)
- **Parental Consent:** Document for under-18 accounts
- **Content Rating:** Specify IAMAI rating
- **Demo Account:** Provide test credentials (optional but helpful)
- **Screenshots:** Show key features (min 2, max 10 per language)
- **Keywords:** e.g., "quran", "learning", "tajweed"

Typical review time: 24-48 hours

## Configuration Files Setup

### Android (`google-services.json`)

Download from Firebase Console → Project Settings → Add App → Android
Place at: `android/app/google-services.json`

### iOS (`GoogleService-Info.plist`)

Download from Firebase Console → Project Settings → Add App → iOS
Place at: `ios/Runner/GoogleService-Info.plist`

Add to Xcode:
1. Right-click **Runner** in Xcode
2. Select **Add Files**
3. Pick `GoogleService-Info.plist`
4. Check "Copy items if needed"

### Firebase Config in `lib/firebase_options.dart`

Generate automatically:
```bash
flutterfire configure --project=<your-firebase-project-id>
```

## Environment Configuration

Create separate Firebase projects for:
- **Development:** emulator + dev project
- **Staging:** staging Firebase project
- **Production:** production Firebase project

Use flavor builds:
```bash
flutter build apk --flavor prod -t lib/main_prod.dart
```

## Performance Optimization

Before release:
```bash
flutter build apk --release --split-per-abi
flutter build ios --release --no-codesign
```

Reduce app size:
- Enable `shrinkResources` in `android/app/build.gradle`
- Remove unused dependencies from `pubspec.yaml`

## Monitoring & Analytics

Add Firebase Analytics events:
```dart
FirebaseAnalytics.instance.logEvent(
  name: 'submission_created',
  parameters: {'lesson_id': lessonId},
);
```

Monitor in Firebase Console:
- Crashlytics for error tracking
- Performance tab for latency
- Realtime dashboard for active users

## Post-Release

1. **Monitor crashes:** Crashlytics dashboard
2. **Track engagement:** Analytics dashboard
3. **Collect feedback:** In-app surveys or beta testing
4. **Plan updates:** Push new features via OTA (Cloud Functions)

## Cost Summary (Monthly, 1M users target)

| Service | Cost | Notes |
|---------|------|-------|
| Firebase Auth | $0 | Free tier (100K tokens) |
| Firestore | $25-50 | Read/write dependent on queries |
| Cloud Functions | $0-20 | Invocation + compute time |
| Cloud Storage | $5-10 | Audio storage (~500GB) |
| Speech-to-Text | $100-200 | $0.006 per 15s |
| **Total** | **~$150-300** | Scales with users |

## Troubleshooting

**Build fails with "Cannot find config":**
- Regenerate: `flutterfire configure`

**App crashes on startup:**
- Check Firebase initialization in `main.dart`
- Restart emulator/device

**Upload rejected:**
- Verify Privacy Policy URL
- Ensure all permissions documented
- Check content rating

## References
- [Flutter Deployment Docs](https://flutter.dev/deployment)
- [Google Play Policies](https://support.google.com/googleplay/android-developer)
- [App Store Submission](https://developer.apple.com/app-store/submission/)
