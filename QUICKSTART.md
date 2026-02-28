# Quick Start Guide - e-Ngaji Smart

## Langkah Awal Cepat

### ✅ Prasyarat
- Flutter 3.13.0+ installed
- Dart 3.x
- Firebase account
- Supported platforms: Android, iOS, Web, Windows

---

## 🚀 Opsi 1: GitHub Actions Build (RECOMMENDED)

Cara termudah - biarkan GitHub Actions build APK otomatis.

### Step 1: Push ke GitHub
```bash
# Dari project folder
git remote add origin https://github.com/YOUR_USERNAME/e-ngaji-smart.git
git branch -M main
git push -u origin main
```

### Step 2: Wait for GitHub Actions
- Go to github.com/YOUR_USERNAME/e-ngaji-smart
- Click "Actions" tab
- Wait 5-10 minutes untuk build selesai

### Step 3: Download APK
- Click latest workflow
- Scroll ke "Artifacts"
- Download `app-debug.apk` atau `app-release.apk`

### Step 4: Install di Device/Emulator
```bash
# Install debug APK
adb install path/to/app-debug.apk

# Atau gunakan emulator
flutter run -d emulator-5554
```

---

## 🚀 Opsi 2: Local Build (Requires Android SDK)

Jika sudah install Android Studio & SDK:

```bash
# Get dependencies
flutter pub get

# Build debug APK
flutter build apk --debug

# Output: build/app/outputs/apk/debug/app-debug.apk

# Build release APK
flutter build apk --release

# Output: build/app/outputs/apk/release/app-release.apk
```

---

## 🚀 Opsi 3: Run dari Source (Development)

Untuk development & testing:

```bash
# Windows desktop (requires Visual Studio)
flutter run -d windows

# Web (Chrome/Edge)
flutter run -d chrome

# Android emulator
flutter run -d emulator-5554

# Physical device (USB debugging on)
flutter devices  # List devices
flutter run -d <device_id>
```

---

## 🔐 Firebase Setup (Required)

Aplikasi ini perlu Firebase untuk:
- Authentication
- Firestore Database
- Cloud Storage

### Quick Firebase Setup:

1. **Create Project**
   - Go to [firebase.google.com](https://firebase.google.com)
   - Click "Go to console"
   - Create new project "e-ngaji-smart"

2. **Add Apps**
   - Android: Follow prompts, download `google-services.json`
   - iOS: Download `GoogleService-Info.plist`
   - Web: Copy config to `web/index.html`

3. **Enable Services**
   - Authentication → Enable Email/Password, Google, Apple
   - Firestore → Create database (start in test mode)
   - Storage → Create storage bucket

4. **Update Config Files**
   ```
   android/app/google-services.json
   ios/Runner/GoogleService-Info.plist
   lib/config/firebase_config.dart
   ```

---

## 🧪 Testing Fitur

### 1. Login dengan berbagai metode
- Email/Password
- Google
- Apple (iOS only)
- OTP (SMS)
- Biometric

### 2. View Quran
- Buka "Quran Viewer"
- Search ayat (ketik keyword)
- Dengarkan audio
- Scroll through surahs

### 3. Submit Hafalan
- Click "Record Submission"
- Izinkan microphone access
- Record hafalan/tilawah
- Submit → lihat score instant

### 4. Teacher Dashboard (BARU!)
- Login sebagai teacher
- Create kelas + Add students
- View leaderboard ranking
- Check student progress

### 5. Leaderboard & Badges (BARU!)
- View global ranking (top 100)
- Lihat achievement badges
- Track progress terhadap goals

### 6. Seed Complete Quran (BARU!)
- Open "Admin Debug Screen"
- Click "🚀 Seed Complete Quran"
- Wait 2-5 menit (1st time only)
- All 30 juz akan tersimpan di Firestore

---

## 📝 Development Notes

### Project Structure
```
e-ngaji-smart/
├── lib/              # Flutter code
├── android/          # Android native
├── ios/              # iOS native
├── web/              # Web code
├── test/             # Unit tests
├── .github/workflows # CI/CD
├── pubspec.yaml      # Dependencies
└── README.md         # This file
```

### Running Tests
```bash
# All tests
flutter test

# Specific test file
flutter test test/unit_tests.dart

# With verbose output
flutter test -v
```

### Code Analysis
```bash
# Check code quality
flutter analyze

# Fix issues automatically
dart fix --apply

# Format code
dart format lib/
```

---

## 🐛 Troubleshooting

### "No devices found"
```bash
flutter doctor  # Check setup
flutter devices # List devices
flutter emulators  # List emulators
```

### Firebase connection errors
- [ ] Check internet connection
- [ ] Verify Firebase config files (google-services.json)
- [ ] Check Firestore security rules
- [ ] Clear app cache: `adb shell pm clear com.example.flutter_application_1`

### Build errors
```bash
# Clean & rebuild
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

### APK install fails on device
- [ ] Device API level ≥ 21
- [ ] Enough storage space
- [ ] Uninstall previous version: `adb uninstall com.example.flutter_application_1`

---

## 📦 APK Info

**Minimum Android**: API 21 (Android 5.0)
**Target Android**: API 34 (Android 14)
**Expected Size**: ~50-80 MB

**Signing**: Release APK signed with keystore (configured in `android/app/build.gradle.kts`)

---

## 🎮 Demo Features

### Quick Demo Flow (2 minutes)
1. **Login** → Email/SocialAuth
2. **Quran** → Search "Alhamdulillah" → Play audio
3. **Submit** → Record 10 detik → See score
4. **Leaderboard** → Scroll ranking, click badge
5. **Teacher** → Create class, list students

### Testing Data
- Dummy students pre-populated (jika menggunakan Admin Debug Screen)
- Sample Quran ayat loaded dari seeding
- Audio URLs dari CDN (instant playback)

---

## 📱 Supported Platforms

| Platform | Status | Notes |
|----------|--------|-------|
| Android | ✅ Full | Min API 21 |
| iOS | ✅ Full | Min iOS 11 |
| Web | ⚠️ Partial | Auth works, some features limited |
| Windows | ✅ Full | With Visual Studio |
| macOS | ✅ Full | With Xcode |
| Linux | ✅ Build only | No audio/camera |

---

## 🎯 Next Steps

1. **Push to GitHub** → Trigger CI/CD
2. **Download APK** → From GitHub Actions
3. **Test on Device** → Verify all features
4. **Gather Feedback** → From users
5. **Deploy to Play Store** → For public release

---

## 💡 Tips & Tricks

### Performance
- First run slow karena Quran seeding (2-5 min)
- Subsequent runs ~2s cold start
- Audio cached locally after first play

### Development
- Use `flutter run -u chrome` untuk quick testing UI changes
- `flutter pub global activate very_good_cli` untuk better project setup
- Enable Hot Reload (Shift+R) for instant preview

### Firebase
- Start with "Test Mode" security rules (no auth required)
- Switch to production rules sebelum publish
- Monitor Firestore usage di console (Spark plan free tier)

---

## 📞 Support

- **GitHub Issues**: Bug reports & feature requests
- **Email**: [your-email]
- **Documentation**: See `FEATURES.md` untuk lengkap feature list

---

**Selamat mencoba! منصة الأحمدلله** 🎉

For more details, see:
- [`FEATURES.md`](FEATURES.md) - Complete feature guide  
- [`GITHUB_SETUP.md`](GITHUB_SETUP.md) - GitHub & CI/CD setup
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) - Technical architecture
